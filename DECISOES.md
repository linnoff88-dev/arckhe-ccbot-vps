# Decisões

| data | decisão | quem |
|---|---|---|
| 12/12/2026 | Incluir `/transcrever` (pelo Groq) e `/content2video`; levar as correções ao pacote Docker | dono |
| 12/12/2026 | Repo novo `inemaccbot-vps`: o bot e os motores direto na VPS, **sem Docker**, com systemd | dono |
| 12/12/2026 | O nome é `inemaccbot-vps`. O redirecionamento antigo do GitHub para `inemaccbot-vps-docker` deixa de valer; o README aponta para a versão Docker | dono |
| 12/12/2026 | A referência é o pacote `inemaccbot-vps-docker` (já no padrão da VPS), não a máquina de origem | dono |
| 12/12/2026 | Sem nome de pessoa e sem a pasta `wifi`; dados gerais em `~/.config/arckhe` | dono |
| 12/12/2026 | Não corrigir os motores na origem: resolver no pacote, por configuração | dono |
| 12/12/2026 | Publicar no portal e nos grupos ARCKHÉ AI.VIBE e ARCKHÉ AI.AGENTES , depois de teste, revisor e guia no ar; inclui criar o remoto | dono |
| 12/12/2026 | Listar no pacote quais comandos do bot ficam de fora  | dono |
| 07/12/2026 | O bot continua um só: o pacote clona o `inemaccbot`, sem cópia do código | dono |
| 07/12/2026 | Sem Whisper local na VPS (memória); transcrição Groq na porta 7871 | dono |

## Desenho técnico

- Serviços **de sistema** com `User=<usuário da caixa>`, não `systemctl --user`.
- Os bind-mounts do `compose.yaml` viram `BindReadOnlyPaths=` na unidade: os substitutos entram por cima dos motores
  só dentro do serviço, os clones continuam limpos e o `git pull --ff-only` funciona.
- Horários: systemd timers no lugar do supercronic, todos passando pelo porteiro `arckhe-timer` (`MOTORES_TIMERS`).
- Caminho fixo nos motores se resolve por variável (`HYPERFRAMES_BROWSER_PATH`, `GPU_FILA`, `R7X_GPU_FILA`) e, nos
  `ia.yaml`, na conversão que já existe (`arquivo_chaves`, `codex_home`).

## Pronto quando

Instalador e README/guia PT/EN/ES aprovados por revisor independente e testados numa máquina limpa.
Remoto no GitHub só depois disso.

## Requisitos achados na leitura do código (12/12/2026)

1. **Um ambiente só para tudo**: o mesmo drop-in (binds, variáveis, PATH, slice) vale para o bot, para `arckhe-timer@.service`
   e para o comando de execução manual. Timer é outra unidade, com outro namespace: sem o drop-in, perde os substitutos.
2. **`systemd-run` e `claude` da caixa** ficam numa pasta privada (`libexec/`) que só entra no PATH das unidades. Nunca em
   `/usr/local/bin`: numa VPS real quebrariam o sistema. Os motores chamam `systemd-run --user` (explicavideos `bot/avatar.sh:77`,
   `bot/entrega.sh:45`, `explica.py`; `auto/rodar.sh` dos nichos); o substituto mantém o filho no mesmo namespace.
3. **Portas só em `127.0.0.1`** (8202, 8090, 7871). No Docker quem prendia era o compose; o `entrypoint.sh` usa `0.0.0.0` e `--rede`.
4. **Tetos** numa slice (`MemoryMax`, `CPUQuota`): o `mem_limit` do compose não existe aqui e o substituto ignora o `MemoryMax`.
5. **Filas**: `GPU_FILA` e `R7X_GPU_FILA` recebem `nome -- comando`; `VAGA_CMD` recebe `classe nome -- comando`. Um repassador
   que pula até o `--` e executa atende as duas. Sem `VAGA_CMD`, os nichos já rodam direto; o bot e o `produce.py` falham.
6. **Caminho fixo que variável não resolve**: `explicavideos/engine/produce_blocks.py:7` e `check_layouts.py:10` sobrescrevem
   `HYPERFRAMES_BROWSER_PATH`. O `produce_blocks.py` é usado pelo `/explicavideo` (`bot/avatar.sh:76`): precisa de cópia ajustada
   por bind, gerada na instalação a partir do clone. O mesmo para `explicavideos/engine/heygen-studio.mjs:25` (rota `estudio`).
7. **Aviso e nota** (`avisa-v3.sh`, `revisor-nota.py`): rtex e r7ex chamam sem testar se existe, mas com saída capturada; falta
   conferir que seguem. `entrega.sh:81` usa `enviar_bot_v3.mjs` (bot privado): conferir o que acontece sem ele.
   `eventosextremospub/auto/metritds.sh:47` chama a fila sem guarda e publica em conta privada: declarar sem suporte.
8. **Gravar no `.env` do bot**: `HEYGEN_ENV_PATH` e `V3_SCRIPTS_DIR` (o padrão do código é a pasta `wifi`).
9. **Vêm de fora dos clones públicos** (a sincronização das caixas atuais copia): `radar-viral`, `biblioteca-sons`,
   `arckhe-traduz` e a skill `reel-edita-arckhe`. A instalação nova precisa dizer o que falta e o que deixa de funcionar.
10. **Guarda antes de cada commit**: nenhum nome/home de pessoa nos arquivos, e `wifi` só nesta página.

Teste: contêiner Ubuntu 24.04 com systemd como máquina limpa (só arm64 aqui; a VPS é x86). Sem token real e com horários
desligados. Incluir um render de verdade; o que depender de login fica escrito como não testado.
