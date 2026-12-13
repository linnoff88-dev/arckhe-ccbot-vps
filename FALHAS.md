# FALHAS

| data | o que quebrou | menor correção | prompt \| infra |
|---|---|---|---|
| 12/12/2026 | revisão: `transcrever-vps.py` guardava o áudio na pasta acima da saída; dois pedidos com `mktemp -d` dividiam `/tmp/dub_work` e o segundo saía com o texto do primeiro | pasta de trabalho dentro da saída | prompt |
| 12/12/2026 | `gen-imagem-codex.py` pedia português no texto "que aparecer na instalação": a troca automática de "imagem" por "instalação" pegou o pedido ao gerador | pedido corrigido | prompt |
| 12/12/2026 | `content2video` clonado não traz o vídeo de encerramento (fica fora do git) e o render falharia no fim | `recursos/content2video`, copiado pelo `instalar.sh` | prompt |
| 12/12/2026 | `arckhe exec bash -c '$VAR …'`: o `systemd-run` trocava `$VAR` por vazio antes do comando rodar | `--expand-environment=no` | infra |
| 12/12/2026 | `clima-publicacoes` falha a cada minuto se o grupo `clima` for ligado sem a fila (`X3=0`): o banco da fila não existe | aviso no `arckhe-gerar` e no README: `clima` pede `X3=1` | infra |
| 12/12/2026 | revisão: `ia_motor.py` dos motores chama `~/.npm-global/bin/codex` e `~/.local/bin/claude`, que não existiam; toda etapa de IA falharia | atalhos criados no `instalar.sh` | prompt |
| 12/12/2026 | revisão: `/explicavideo` gerava o avatar e quebrava depois (`requests` fora do Python do sistema; sem trilha e efeitos) | pacotes `python3-*` no apt, `cardshorts` clonado, `arckhe-efeitos` | prompt |
| 12/12/2026 | revisão: `enviar_bot_v3.mjs` depende de um bot privado; `/rtex` e `/r7ex` caíam na entrega | `substitutos/enviar-bot.mjs`, pelo bot da instalação | prompt |
| 12/12/2026 | revisão: `aplicar` e `atualizar` matavam vídeo em andamento sem avisar | recusa com código 75; `--forcar` ignora | prompt |
| 12/12/2026 | conferência: vídeo aceito pela regra de nota chegava ao dono como REPROVADO | `aceito_pela_regra` tratado no `enviar-bot.mjs` | prompt |
| 12/12/2026 | revisão: `arckhe exec` não carregava o ambiente do motor (`INEMA_IA_CONFIG_*`) | carrega o `ambiente.sh` antes do comando | prompt |
