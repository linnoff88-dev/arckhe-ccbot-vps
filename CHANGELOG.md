# CHANGELOG

Versão em `VERSION`, formato `X.XX.YY`.

## 0.2.0 — 12/12/2026
- **`/content2video`**: entra nos clones; o vídeo de encerramento vem em `recursos/content2video` e o `instalar.sh` põe no lugar.
- **`/transcrever`**: vídeo ou áudio vira texto pelo Groq. Só aparece no bot com `WHISPER_GROQ=1`. Limite: cerca de 1h20 por arquivo.
- Corrigido o pedido ao gerador de imagem, que trazia uma palavra trocada.
- **Testado** num Ubuntu 24.04 limpo (contêiner, arm64): instalação do zero e por cima, com saída 0 e `.env` iguais; catálogo com e sem
  transcrição; `transcrever_v1.py` com a linha de comando do bot e um servidor falso no lugar do Groq; render completo de um projeto
  pronto do `content2video`, com encerramento (1080×1920, 63,7 s de vídeo em cerca de 3 min).
- **Não testado:** o Codex criando o vídeo do `/content2video` (precisa de login; ele usa skills do HyperFrames, que a instalação não
  traz), a transcrição real no Groq, VPS x86-64 e o pedido completo pelo Telegram.

## 0.1.0 — 12/12/2026
- Primeira versão: `instalar.sh`, comando `arckhe`, gerador de unidades systemd (`libexec/arckhe-gerar`) e substitutos
  para o que a VPS não tem. Base: `inemaccbot-vps-docker` 1.2.4.
- **Testado** num Ubuntu 24.04 limpo (contêiner com systemd, arm64, teto de 8 GB):
  - `instalar.sh` do zero: saída 0 na primeira tentativa, 15 projetos clonados, 20 substituições, nenhum clone alterado;
  - substitutos valem só dentro dos serviços; `systemd-run` dos motores mantém o filho no mesmo ambiente e na mesma slice;
  - 31 linhas de horário viraram 31 timers, com dia e hora conferidos na lista gerada; `rtex-producao` e `clima-publicacoes` executados (o segundo exige `X3=1`);
  - com vídeos, transcrição, fila e painel ligados, as portas 8202, 8090 e 7871 só em `127.0.0.1`;
  - bot com token inválido: sobe, recupera a fila, recebe 401 do Telegram e tenta de novo a cada 30 s;
  - render HyperFrames 0.8.77 de 2 s, 1280×720, 50 quadros, dentro do serviço;
  - reinício da máquina: todos os serviços voltaram.
- **Corrigido depois da revisão e testado de novo** (2ª instalação por cima da 1ª, `.env` e logins preservados): atalhos das
  IAs, pacotes do Python do sistema, `cardshorts`, efeitos sonoros (mixagem do `som_viral.py` gerou o vídeo com som),
  envio pelo bot da instalação (ensaio), `exec` com o ambiente do motor, recusa com trabalho em andamento.
- **Não testado:** VPS x86-64, logins reais (Codex, Claude, HeyGen, Groq), token válido do Telegram, avatar e vídeo completo.
