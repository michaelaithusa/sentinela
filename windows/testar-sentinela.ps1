# Sentinela: teste seguro.
# Tenta entrar no Windows 8 vezes com um usuario que NAO existe e senhas erradas.
# Nada e alterado no computador: so gera o evento "senha errada" que o Wazuh vigia.
# O alerta deve chegar no Telegram em ate 1 minuto.

Add-Type -Namespace Sentinela -Name Teste -MemberDefinition @'
[DllImport("advapi32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
public static extern bool LogonUser(string usuario, string dominio, string senha, int tipo, int provedor, out IntPtr token);
'@

Write-Host ''
Write-Host '  SENTINELA - teste seguro' -ForegroundColor Cyan
Write-Host '  Vou tentar entrar 8 vezes com o usuario falso "teste-sentinela".' -ForegroundColor Cyan
Write-Host ''
$token = [IntPtr]::Zero
for ($i = 1; $i -le 8; $i++) {
    [void][Sentinela.Teste]::LogonUser('teste-sentinela', '.', "senha-errada-$i", 2, 0, [ref]$token)
    Write-Host "  Tentativa $i de 8: senha errada (como esperado)"
    Start-Sleep -Milliseconds 500
}
Write-Host ''
Write-Host '  Pronto! Agora olhe o Telegram: o alerta da Sentinela chega em ate 1 minuto.' -ForegroundColor Green
Write-Host ''
Read-Host '  Aperte Enter para fechar'
