# inemaccbot-vps — o bot e os motores de vídeo direto na VPS, sem Docker

Você manda um tema no Telegram e a sua VPS devolve o vídeo pronto. Este pacote instala o
[`inemaccbot`](https://github.com/linnoff88-dev/arckhe-ccbot) e os motores num servidor Linux comum, como serviços do
sistema (systemd), usando a **assinatura** do Codex ou do Claude Code. Não há chave de API obrigatória.

Prefere tudo dentro de um contêiner? Use o [`inemaccbot-vps-docker`](https://github.com/linnoff88-dev/arckhe-inemaccbot-vps-docker).

| | Este repo (sem Docker) | `inemaccbot-vps-docker` |
|---|---|---|
| Como roda | serviços systemd | um contêiner |
| Onde ficam as ferramentas | `/opt/inemaccbot-vps` | dentro da imagem |
| Mais de uma instalação na mesma máquina | não | sim |
| Atualizar | `sudo arckhe-vps atualizar` | `git pull` e nova imagem |
| Bom para | uma VPS só para isso | VPS dividida com outros sistemas |

📖 Guia para leigos (PT/EN/ES): https://linnoff88-dev.github.io/arckhe-inemaccbot-vps/guia/

![inemaccbot na VPS, sem Docker](capa/capa.png)

[English](README.en.md) · [Español](README.es.md)

**Estado:** testado num Ubuntu 24.04 limpo em contêiner (arm64). Ainda não testado numa VPS x86 com logins reais; ver
[`CHANGELOG.md`](CHANGELOG.md).

## O que precisa

- Ubuntu 24.04+ ou Debian 13+, com acesso `sudo`.
- Pelo menos 4 CPUs, 8 GB de memória e 30 GB livres. Não precisa de placa de vídeo.
- Assinatura do ChatGPT com Codex. Ela faz as imagens mesmo quando o texto é do Claude.
- Um bot **novo** do @BotFather. O mesmo token em duas máquinas derruba as duas.
- Para o avatar falante: assinatura do HeyGen.

## O processo, do início ao fim

Quem faz: 🧠 você · ⚙️ script.

1. 🧠 **Criar o usuário e clonar.** Os motores usam `~/projetos`, então a pasta é fixa.
   ```bash
   sudo apt-get update && sudo apt-get install -y git
   sudo useradd -m -s /bin/bash arckhe
   sudo -iu arckhe git clone https://github.com/linnoff88-dev/arckhe-inemaccbot-vps.git projetos/inemaccbot-vps
   ```
2. ⚙️ **Instalar.** Baixa ferramentas, navegador, bot e motores. Nasce com publicação, avatar, voz e horários desligados.
   ```bash
   sudo ~arckhe/projetos/arckhe-inemaccbot-vps/instalar.sh
   ```
   No fim ele cria o comando `arckhe-vps`, usado nos próximos passos. A pasta do usuário `arckhe` é fechada para os outros
   usuários, por isso tudo aqui leva `sudo`.
3. 🧠 **Entrar no Codex** (abre um endereço e um código).
   ```bash
   sudo arckhe-vps exec codex login --device-auth
   ```
4. 🧠 **Pôr o token do bot** na linha `BOT_TOKEN=` e aplicar.
   ```bash
   sudo nano ~arckhe/projetos/inemaccbot/.env
   sudo arckhe-vps aplicar
   ```
5. 🧠 **Parear.** Mande `/ping` ao bot. O primeiro chat que falar vira o dono, então faça isso logo.
6. 🧠 **Abrir o link dos vídeos nos seus aparelhos.** O servidor de vídeos só atende em `127.0.0.1`. Com o
   [Tailscale](https://tailscale.com/download) instalado no servidor e no celular:
   ```bash
   sudo tailscale up
   sudo tailscale serve --bg --tcp 8202 tcp://127.0.0.1:8202
   tailscale status --self          # o nome do servidor na sua rede
   ```
   Ponha `PUBLICO_URLS=http://<nome-do-servidor>:8202` no mesmo `.env` do bot e rode `sudo arckhe-vps aplicar`.
7. 🧠 **Ligar o resto, uma coisa por vez** (seção [Ligar cada recurso](#ligar-cada-recurso)). Depois de cada mudança,
   `sudo arckhe-vps aplicar` e `sudo arckhe-vps diagnostico`.
8. ⚙️ **Atualizar** quando quiser.
   ```bash
   sudo arckhe-vps atualizar            # pacote e bot
   sudo arckhe-vps atualizar --motores  # e os motores
   ```

`sudo ~arckhe/projetos/arckhe-inemaccbot-vps/instalar.sh` pode rodar de novo: preserva os `.env`, os logins e as filas.

## Ligar cada recurso

A configuração fica em `~arckhe/projetos/arckhe-inemaccbot-vps/.env` (`sudo nano`) e as chaves em `~arckhe/.config/arckhe/.env`.

| Recurso | O que fazer | Gasta? |
|---|---|---|
| **Avatar pela assinatura do HeyGen** | `sudo arckhe-vps exec heygen auth login --device`; no `.env`: `HEYGEN_VIA=creditos`, `HEYGEN_AVATAR_ID=` e `HEYGEN_VOICE_ID=` (no HeyGen, abra o avatar e a voz e copie o ID) | créditos do plano, a cada vídeo |
| **Imagem com narração, sem HeyGen** | ponha a imagem em `~arckhe/.config/arckhe/avatar.png`; no `.env`: `HEYGEN_VIA=imagem` e `VOZ_ATIVA=1` | não (voz Edge) |
| **Transcrição** (os comandos de vídeo precisam) | `GROQ_API_KEY=` no arquivo de chaves; no `.env`: `WHISPER_GROQ=1` | pago por uso, no Groq |
| **Produção do `/rtex` e do `/r7ex`** | `MOTORES_TIMERS=producao` | usa o avatar |
| **Fila e painel do YouTube** | `X3=1` e `X3_PAINEL_SENHA=` (16+ caracteres). Depois, o canal e o login: [abaixo](#canal-e-login-do-youtube) | com `X3_PUBLICAR=1`, publica |
| **Claude no lugar do Codex** | `sudo arckhe-vps exec claude-real setup-token`; no `.env`: `CLAUDE_CODE_OAUTH_TOKEN=` e `CAIXA_MOTOR=claude` | limite da sua assinatura |

### Canal e login do YouTube

Precisa de um projeto seu no Google Cloud com a YouTube Data API e um cliente OAuth (`CLIENT_ID` e `CLIENT_SECRET`) que
aceite o retorno em `http://localhost:8888`. Troque `meucanal` pelo nome do canal:

```bash
X=~arckhe/projetos/yt-pub-x3; C=~arckhe/.config/yt-pub-x3/meucanal
sudo -u arckhe cp $X/canais/_exemplo.yaml $X/canais/meucanal.yaml
sudo nano $X/canais/meucanal.yaml   # config_dir: /home/arckhe/.config/yt-pub-x3/meucanal  e  ativo: true
sudo -u arckhe mkdir -p -m 700 $C
sudo -u arckhe install -m 600 /dev/null $C/.env
sudo nano $C/.env                                 # CLIENT_ID=, CLIENT_SECRET= e API_KEY=
```

O login volta para a porta 8888 **do servidor**. No seu computador, abra o túnel e deixe aberto:
`ssh -L 8888:localhost:8888 <usuário>@<servidor>`. Nessa mesma janela:

```bash
sudo arckhe-vps exec env GWS_CONFIG_DIR=/home/arckhe/.config/yt-pub-x3/meucanal python3 /home/arckhe/projetos/yt-pub-x3/scripts/yt-auth
```

Três cuidados:
- Só YouTube, sem outras redes? No `meucanal.yaml`, em `rs:`, deixe `ligado: false`. O exemplo vem com redes ligadas.
- App do Google em modo "Teste" perde o login em 7 dias. Publique o app no Google Cloud.
- O botão "Autenticar" do painel usa outro retorno: cadastre também `http://localhost:8090/api/auth/callback`.

Detalhes e redes sociais: [README do yt-pub-x3](https://github.com/linnoff88-dev/arckhe-yt-pub-x3//#instalação-técnica). O
`/explicavideo` usa essa fila quando o canal pedido existe nela; senão tenta o `yt-pubx`, que tem
[login próprio](https://github.com/linnoff88-dev/arckhe-yt-pubx).

## Comandos

| Comando | O que faz |
|---|---|
| `sudo arckhe-vps diagnostico` | o que está no ar e o que falta, sem mostrar segredo |
| `sudo arckhe-vps aplicar` | regrava os serviços a partir do `.env` e religa. Recusa se houver vídeo em andamento (`--forcar` ignora) |
| `sudo arckhe-vps atualizar` | baixa a versão nova e aplica |
| `sudo arckhe-vps exec <comando>` | roda um comando no mesmo ambiente dos serviços |
| `sudo arckhe-vps log 200` | últimas linhas de todos os serviços |
| `sudo arckhe-vps parar` | para tudo (também recusa com vídeo em andamento) |

## O que entra

| Comando do bot | O que faz | Precisa de |
|---|---|---|
| `/promoavatar <frase>` | uma frase vira textos para vários públicos; a montagem do reel pede a skill `reel-edita-arckhe`, que não vem | HeyGen |
| `/explicavideo <assunto>` | vídeo explicativo com avatar | HeyGen e transcrição |
| `/rtex <tema>` | reel 9:16 em peças, com pergunta de opinião | HeyGen, transcrição e horário `producao` |
| `/r7ex <tema>` | reel 9:16 em 7 etapas | HeyGen, transcrição e horário `producao` |
| `/refazvideo <link> <assunto>` | vídeo de referência vira vídeo novo em português | HeyGen e transcrição |
| `/content2video <link>` | um link de página ou artigo vira vídeo narrado de cerca de 1 minuto, sem avatar. ⚠️ A criação pelo Codex ainda não foi testada na VPS: ele usa skills do HyperFrames e uma área isolada que podem faltar no servidor | login do Codex (mesmo com `CAIXA_MOTOR=claude`) |
| `/transcrever <link ou arquivo>` | um vídeo ou áudio de até cerca de 1h20 vira texto (arquivo enviado pelo Telegram: até 20 MB) | transcrição (`WHISPER_GROQ=1`; sem ela, o comando não aparece no bot) |

⚠️ `/rtex`, `/r7ex` e `/explicavideo` **gastam crédito do HeyGen sem pedir `/aprovar`**, e o `/explicavideo` pode
publicar no canal configurado. Enquanto `HEYGEN_VIA=desativado`, nenhum deles gera avatar.

Pelos horários (`MOTORES_TIMERS`): `clima` (pede também `X3=1`), `radar` (finanças, futebol, contabilidade, saúde e
direito) e `producao`. O clima, o radar, o `/refazvideo` e o `/transcrever` com link baixam do YouTube, que costuma barrar servidor alugado.

## O que fica de fora

Estes comandos existem no bot, mas **não aparecem nesta instalação**:

| Comando | Por que não entra |
|---|---|
| `/dublar` | usa o inemavox, que precisa de placa de vídeo |
| `/explicativo`, `/curso`, `/demo`, `/reel`, `/reelpromo`, `/reellinnoff88-dev` | dependem de skills que não vêm nos repositórios públicos clonados |
| `/historia`, `/imagem` | usam a API Agnes e skills próprias |
| `/analisevideo` | usa a API Gemini |
| `/otimizevideo` | repositório ainda não integrado a este pacote |
| `/promoavatar3`, `/musicavideo`, `/rtexjp` | dependem de imagem, voz ou música geradas em placa de vídeo |

Também não vêm: `radar-viral` (entrega dos nichos à fila), as trilhas próprias da ARCKHÉ AI (o `/explicavideo` usa a do
`cardshorts`, e os efeitos são gerados na instalação), `arckhe-traduz` (versões em
inglês e espanhol) e a skill `reel-edita-arckhe` (montagem do reel do promoavatar). O `sudo arckhe-vps diagnostico` avisa.
A cópia do clima para o TikTok (`metritds.sh`) não tem suporte.

## Como funciona

- **Motores intactos.** O que a VPS não tem (placa de vídeo, voz local, gerador de imagem local) é trocado por
  substitutos que o systemd coloca por cima dos arquivos, só dentro dos serviços (`BindReadOnlyPaths`). Os clones
  continuam limpos e o `git pull` funciona.
- **Teto de memória e CPU.** Tudo roda na mesma slice (`MOTORES_MEMORIA`, `MOTORES_CPUS`).
- **Portas fechadas.** 8202 (vídeos), 8090 (painel) e 7871 (transcrição) só em `127.0.0.1`. Para abrir de fora, use
  `tailscale serve` ou túnel SSH.
- **Entrega:** o vídeo do `/rtex`, `/r7ex` e `/explicavideo` chega na conversa do dono, pelo bot desta instalação.
- **Um render por vez** nos vídeos com avatar, pela fila `libexec/arckhe-vaga`. O `/content2video` usa só a fila do bot.
- **Segredos** em `~/.config/arckhe/.env`, no `.env` desta pasta e no do bot, todos com permissão 600 e fora do git.

Reconstruir ou adaptar: [`PLAYBOOK.md`](PLAYBOOK.md) · Decisões: [`DECISOES.md`](DECISOES.md) · Versões: [`CHANGELOG.md`](CHANGELOG.md) · Falhas: [`FALHAS.md`](FALHAS.md)

Licença MIT · [ARCKHÉ AI](https://arckhe)
