# Sentinela: instalador do piloto para o computador do testador.
# O que faz:
#  1. Confere se o servidor da Sentinela responde (pelo Tailscale).
#  2. Baixa o agente OFICIAL do Wazuh e confere a assinatura digital (Wazuh, Inc).
#  3. Instala o agente apontando para o servidor e liga o servico.
#  4. Coloca o "testar-sentinela" na Area de Trabalho.
# Nao muda mais nada no computador. Para remover: Configuracoes > Apps > Wazuh Agent > Desinstalar.
param(
    [string]$Servidor = '__SERVIDOR__',
    [string]$Nome = ''
)
$ErrorActionPreference = 'Stop'
$Versao = '4.14.11'
$Telegram = 'https://t.me/sentinela_michael_bot'

function Escrever($texto, $cor = 'Cyan') { Write-Host "  $texto" -ForegroundColor $cor }

# Precisa de administrador para instalar: reabre pedindo permissao.
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) {
    Start-Process powershell.exe -Verb RunAs -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"", '-Servidor', $Servidor, '-Nome', "`"$Nome`"")
    exit
}

try {
    Write-Host ''
    Escrever 'SENTINELA - instalacao do teste gratis'
    Write-Host ''
    if ($Servidor -eq '__SERVIDOR__' -or -not $Servidor) { throw 'Falta o endereco do servidor. Peca o instalador atualizado ao Michael.' }
    if (-not $Nome) { $Nome = "PC-$env:USERNAME" -replace '[^A-Za-z0-9_-]', '' }

    Escrever "1/4 Conferindo se o servidor $Servidor responde..."
    $ok = Test-NetConnection $Servidor -Port 1515 -InformationLevel Quiet -WarningAction SilentlyContinue
    if (-not $ok) { throw 'O servidor nao respondeu. O Tailscale esta ligado e conectado? O PC do Michael esta ligado?' }

    Escrever "2/4 Baixando o agente oficial do Wazuh $Versao..."
    $pasta = Join-Path $env:TEMP 'sentinela-instalador'
    New-Item -ItemType Directory -Force $pasta | Out-Null
    $msi = Join-Path $pasta "wazuh-agent-$Versao-1.msi"
    Invoke-WebRequest "https://packages.wazuh.com/4.x/windows/wazuh-agent-$Versao-1.msi" -OutFile $msi -UseBasicParsing
    $assinatura = Get-AuthenticodeSignature $msi
    if ($assinatura.Status -ne 'Valid' -or $assinatura.SignerCertificate.Subject -notmatch 'O="?Wazuh, Inc') {
        Remove-Item $msi -Force
        throw 'A assinatura do arquivo nao confere. Por seguranca, parei aqui.'
    }
    Escrever '   Assinatura conferida: Wazuh, Inc.' 'Green'

    Escrever "3/4 Instalando o agente com o nome $Nome..."
    $argumentos = "/i `"$msi`" /q WAZUH_MANAGER=`"$Servidor`" WAZUH_AGENT_NAME=`"$Nome`""
    $p = Start-Process msiexec.exe -ArgumentList $argumentos -Wait -PassThru
    if ($p.ExitCode -ne 0) { throw "O instalador do Wazuh terminou com erro $($p.ExitCode)." }
    Start-Service WazuhSvc
    Set-Service WazuhSvc -StartupType Automatic

    Escrever '4/4 Colocando o "testar-sentinela" na Area de Trabalho...'
    $desk = [Environment]::GetFolderPath('Desktop')
    foreach ($f in 'testar-sentinela.ps1', 'testar-sentinela.cmd') {
        $origem = Join-Path $PSScriptRoot $f
        if (Test-Path $origem) { Copy-Item $origem (Join-Path $desk $f) -Force }
    }

    Write-Host ''
    Escrever 'Pronto! O seu computador ja esta sendo vigiado.' 'Green'
    Escrever "Agora abra no celular: $Telegram" 'Green'
    Escrever 'Mande /start, aceite o termo e espere o Michael liberar.' 'Green'
    Escrever 'Depois, mande /testar e de dois cliques no "testar-sentinela".' 'Green'
}
catch {
    Write-Host ''
    Escrever "Nao deu certo: $($_.Exception.Message)" 'Yellow'
}
Write-Host ''
Read-Host '  Aperte Enter para fechar'
