# Sentinela 🛡️

**Um mini SOC para casa e pequenas empresas.** O Sentinela vigia o seu computador com o [Wazuh](https://wazuh.com) (código aberto), avisa no Telegram em português simples quando algo sério acontece e deixa **você** decidir, com um toque, se bloqueia o atacante.

> Projeto do **AegisDream**, criado por Michael Oliveira. Esta é a parte aberta do piloto: o instalador, o teste e a integração de alertas. A central com a IA de defesa roda como serviço.

## Como funciona

```
Seu computador (agente Wazuh)  ──Tailscale──▶  Servidor Sentinela (Wazuh + IA)  ──▶  Telegram no seu celular
                                                                                    ◀──  você toca em "Bloquear"
```

1. **Detectar**: o agente oficial do Wazuh observa eventos de segurança do Windows (senhas erradas, contas novas, programas instalados, antivírus desligado).
2. **Avisar**: quando algo sério acontece, chega uma mensagem no Telegram, sem jargão: *"Alguém errou a senha do Windows pelo menos 6 vezes em 2 minutos neste computador."*
3. **Defender**: se o ataque veio de um endereço da internet, aparecem os botões **✅ Bloquear** e **❌ Ignorar**. Nada é bloqueado sem o seu clique.
4. **Conversar**: pergunte à IA Sentinela *"como está a nossa defesa hoje?"* e receba um resumo das últimas 24 horas.

## Quero participar do teste grátis

O piloto está aberto para poucas pessoas, a convite. Se você recebeu o convite:

1. Instale o [Tailscale](https://tailscale.com/download) e aceite o convite que você recebeu. É ele que liga o seu PC ao servidor sem abrir nada para a internet.
2. Baixe esta pasta (botão verde **Code → Download ZIP**) e abra a pasta `windows`.
3. Dê dois cliques em **`instalar-sentinela`** e clique em **Sim** quando o Windows pedir.
4. No celular, abra o robô da Sentinela no Telegram, mande `/start` e aceite o termo.
5. Quando ela disser que está tudo pronto, mande `/testar` e dê dois cliques em **`testar-sentinela`** (fica na sua Área de Trabalho). Em até 1 minuto, o alerta chega.

### O que o instalador faz (e o que não faz)

- Baixa o agente **oficial** do Wazuh e **confere a assinatura digital** ("Wazuh, Inc") antes de instalar. Se não bater, ele para.
- Instala o agente apontando para o servidor do piloto. Só isso.
- **Não** lê seus arquivos, fotos ou senhas. **Não** abre portas no seu computador.
- O `testar-sentinela` tenta entrar 8 vezes com um usuário que **não existe**. Nada é alterado no seu PC.

### Para sair

Mande `/sair` no Telegram e desinstale o **Wazuh Agent** em *Configurações → Apps*.

## Para quem quer montar o próprio servidor

A pasta `servidor/` tem a integração de alertas do Wazuh para o Telegram (`custom-telegram`) e a regra de "várias senhas erradas no mesmo PC" (`local_rules-sentinela.xml`). Instruções no começo de cada arquivo. Os botões, a conversa com a IA e o painel dos clientes fazem parte do serviço e não estão neste repositório.

## Privacidade e segurança

- Nenhuma senha, token ou chave está neste repositório.
- Os alertas ficam no servidor do piloto. Para a IA responder perguntas, um **resumo** dos alertas é enviado ao Gemini (Google).
- Encontrou um problema de segurança? Veja [SECURITY.md](SECURITY.md).

## Licença

[PolyForm Noncommercial 1.0.0](LICENSE.md): você pode usar, estudar e modificar para fins **não comerciais**. **Vender, revender ou oferecer como serviço pago não é permitido** sem autorização. Para uso comercial, fale com o autor.

O Wazuh é de seus autores (licença GPLv2) e é baixado direto do site oficial; este projeto não o modifica.
