# inemaccbot-vps — run the bot and video engines directly on your VPS without Docker

You send a topic on Telegram and your VPS sends back the finished video. This package installs
[`inemaccbot`](https://github.com/linnoff88-dev/arckhe-ccbot) and the engines on a standard Linux server. They run as
system services (systemd) and use your Codex or Claude Code **subscription**. No API key is required to get started.

Prefer to run everything in a container? Use [`inemaccbot-vps-docker`](https://github.com/linnoff88-dev/arckhe-inemaccbot-vps-docker).

| | This repo (without Docker) | `inemaccbot-vps-docker` |
|---|---|---|
| How it runs | systemd services | one container |
| Where the tools are | `/opt/inemaccbot-vps` | inside the image |
| Multiple installations on the same machine | no | yes |
| How to update | `sudo arckhe-vps atualizar` | `git pull` and a new image |
| Good for | a dedicated VPS | a VPS shared with other systems |

📖 Beginner's guide (PT/EN/ES): https://linnoff88-dev.github.io/arckhe-inemaccbot-vps/guia/en/

![inemaccbot on a VPS without Docker](capa/capa.png)

[English](README.en.md) · [Español](README.es.md)

**Status:** tested in a clean Ubuntu 24.04 container (arm64). Testing on an x86 VPS with real logins is still pending. See
[`CHANGELOG.md`](CHANGELOG.md).

## What you need

- Ubuntu 24.04+ or Debian 13+, with `sudo` access.
- At least 4 CPUs, 8 GB of memory, and 30 GB of free disk space. You don't need a graphics card.
- A ChatGPT subscription with Codex. It generates the images even when Claude writes the text.
- A **new** bot from @BotFather. Using the same token on two machines makes both installations stop working.
- For a talking avatar, a HeyGen subscription.

## The process from start to finish

Who does each step: 🧠 you · ⚙️ script.

1. 🧠 **Create the user and clone the repo.** The engines use `~/projetos`, so you need to use that folder.
   ```bash
   sudo apt-get update && sudo apt-get install -y git
   sudo useradd -m -s /bin/bash arckhe
   sudo -iu arckhe git clone https://github.com/linnoff88-dev/arckhe-inemaccbot-vps.git projetos/inemaccbot-vps
   ```
2. ⚙️ **Install.** The script downloads the tools, browser, bot, and engines. Publishing, avatars, voice, and schedules start out disabled.
   ```bash
   sudo ~arckhe/projetos/arckhe-inemaccbot-vps/instalar.sh
   ```
   The script creates the `arckhe-vps` command for the next steps. Other users can't access the `arckhe` user's folder,
   so you need `sudo` for everything here.
3. 🧠 **Sign in to Codex.** You'll get a web address and a code.
   ```bash
   sudo arckhe-vps exec codex login --device-auth
   ```
4. 🧠 **Add the bot token** on the `BOT_TOKEN=` line and apply the change.
   ```bash
   sudo nano ~arckhe/projetos/inemaccbot/.env
   sudo arckhe-vps aplicar
   ```
5. 🧠 **Pair the bot.** Send `/ping` to the bot. The first chat to message it becomes the owner, so do this right away.
6. 🧠 **Open the video link on your devices.** The video server only listens on `127.0.0.1`. With
   [Tailscale](https://tailscale.com/download) installed on the server and your phone, run these commands:
   ```bash
   sudo tailscale up
   sudo tailscale serve --bg --tcp 8202 tcp://127.0.0.1:8202
   tailscale status --self          # the server name on your network
   ```
   Add `PUBLICO_URLS=http://<server-name>:8202` to the same bot `.env` file and run `sudo arckhe-vps aplicar`.
7. 🧠 **Turn on the remaining features one at a time** (see [Turn on each feature](#turn-on-each-feature)). After each change,
   run `sudo arckhe-vps aplicar` and `sudo arckhe-vps diagnostico`.
8. ⚙️ **Update** whenever you want.
   ```bash
   sudo arckhe-vps atualizar            # package and bot
   sudo arckhe-vps atualizar --motores  # and the engines
   ```

You can run `sudo ~arckhe/projetos/arckhe-inemaccbot-vps/instalar.sh` again. It keeps your `.env` files, logins, and queues.

## Turn on each feature

Settings are in `~arckhe/projetos/arckhe-inemaccbot-vps/.env` (edit with `sudo nano`). Keys are in `~arckhe/.config/arckhe/.env`.

| Feature | What to do | Cost? |
|---|---|---|
| **Avatar with a HeyGen subscription** | Run `sudo arckhe-vps exec heygen auth login --device`. In `.env`, set `HEYGEN_VIA=creditos`, `HEYGEN_AVATAR_ID=`, and `HEYGEN_VOICE_ID=` (open the avatar and voice in HeyGen and copy their IDs). | Uses plan credits for each video |
| **Image with narration, without HeyGen** | Put the image at `~arckhe/.config/arckhe/avatar.png`. In `.env`, set `HEYGEN_VIA=imagem` and `VOZ_ATIVA=1`. | Free (Edge voice) |
| **Transcription** (required by the video commands) | Set `GROQ_API_KEY=` in the keys file. In `.env`, set `WHISPER_GROQ=1`. | Groq charges per use |
| **Production for `/rtex` and `/r7ex`** | `MOTORES_TIMERS=producao` | Uses the avatar |
| **YouTube queue and dashboard** | Set `X3=1` and `X3_PAINEL_SENHA=` (16+ characters). Then set up the [channel and login](#youtube-channel-and-login). | Publishes when `X3_PUBLICAR=1` |
| **Claude instead of Codex** | Run `sudo arckhe-vps exec claude-real setup-token`. In `.env`, set `CLAUDE_CODE_OAUTH_TOKEN=` and `CAIXA_MOTOR=claude`. | Uses your subscription allowance |

### YouTube channel and login

You need your own Google Cloud project with the YouTube Data API and an OAuth client (`CLIENT_ID` and `CLIENT_SECRET`)
that allows redirects to `http://localhost:8888`. Replace `meucanal` with the channel name:

```bash
X=~arckhe/projetos/yt-pub-x3; C=~arckhe/.config/yt-pub-x3/meucanal
sudo -u arckhe cp $X/canais/_exemplo.yaml $X/canais/meucanal.yaml
sudo nano $X/canais/meucanal.yaml   # config_dir: /home/arckhe/.config/yt-pub-x3/meucanal  and  ativo: true
sudo -u arckhe mkdir -p -m 700 $C
sudo -u arckhe install -m 600 /dev/null $C/.env
sudo nano $C/.env                                 # CLIENT_ID=, CLIENT_SECRET= and API_KEY=
```

The login redirects to port 8888 **on the server**. Open the tunnel on your computer and leave it open:
`ssh -L 8888:localhost:8888 <user>@<server>`. In that same window, run:

```bash
sudo arckhe-vps exec env GWS_CONFIG_DIR=/home/arckhe/.config/yt-pub-x3/meucanal python3 /home/arckhe/projetos/yt-pub-x3/scripts/yt-auth
```

Three things to check:

- Only using YouTube? In `meucanal.yaml`, set `ligado: false` under `rs:`. The example has other social networks enabled.
- If your Google app is in Testing mode, your login expires after 7 days. Publish the app in Google Cloud.
- The dashboard's “Authenticate” button uses a different redirect. Register `http://localhost:8090/api/auth/callback` as well.

For more details and social network setup, see the [yt-pub-x3 README](https://github.com/linnoff88-dev/arckhe-yt-pub-x3//#instalação-técnica).
`/explicavideo` uses this queue if the requested channel is set up there. Otherwise, it tries `yt-pubx`, which has
[its own login](https://github.com/linnoff88-dev/arckhe-yt-pubx).

## Commands

| Command | What it does |
|---|---|
| `sudo arckhe-vps diagnostico` | Shows what's running and what's missing without revealing secrets |
| `sudo arckhe-vps aplicar` | Regenerates the services from `.env` and restarts them. Refuses to run while a video is in progress (`--forcar` bypasses this check). |
| `sudo arckhe-vps atualizar` | Downloads the new version and applies it |
| `sudo arckhe-vps exec <command>` | Runs a command in the same environment as the services |
| `sudo arckhe-vps log 200` | Shows the latest log lines from all services |
| `sudo arckhe-vps parar` | Stops everything. Also refuses to run while a video is in progress. |

## What's included

| Bot command | What it does | Requirements |
|---|---|---|
| `/promoavatar <phrase>` | Turns one phrase into copy for several audiences. Putting the reel together requires the `reel-edita-arckhe` skill, which isn't included. | HeyGen |
| `/explicavideo <subject>` | Creates an explainer video with an avatar | HeyGen and transcription |
| `/rtex <topic>` | Creates a 9:16 reel in segments with a question that asks for the viewer's opinion | HeyGen, transcription, and the `producao` schedule |
| `/r7ex <topic>` | Creates a 9:16 reel in 7 steps | HeyGen, transcription, and the `producao` schedule |
| `/refazvideo <link> <subject>` | Turns a reference video into a new video in Portuguese | HeyGen and transcription |
| `/content2video <link>` | Turns a link to a page or article into a narrated video about a minute long, with no avatar. ⚠️ Creating the video with Codex hasn't been tested on a VPS yet: it uses HyperFrames skills and a sandbox that your server may not have | Codex login (even with `CAIXA_MOTOR=claude`) |
| `/transcrever <link or file>` | Turns a video or audio file of up to about 1 hour 20 minutes into text (files sent through Telegram: up to 20 MB) | transcription (`WHISPER_GROQ=1`; the command only appears in the bot once it's enabled) |

⚠️ `/rtex`, `/r7ex`, and `/explicavideo` **use HeyGen credits without asking you to run `/aprovar`**, and `/explicavideo`
can publish to the configured channel. With `HEYGEN_VIA=desativado`, none of these commands generate an avatar.

Schedules (`MOTORES_TIMERS`) include `clima` (also requires `X3=1`), `radar` (finance, soccer, accounting, health, and
law), and `producao`. The weather and radar jobs, `/refazvideo`, and `/transcrever` with a link download from YouTube, which often blocks rented servers.

## What's left out

These commands exist in the bot but **don't appear in this installation**:

| Command | Why it's left out |
|---|---|
| `/dublar` | Uses inemavox, which needs a graphics card |
| `/explicativo`, `/curso`, `/demo`, `/reel`, `/reelpromo`, `/reellinnoff88-dev` | Require skills that aren't in the public repositories cloned during installation |
| `/historia`, `/imagem` | Use the Agnes API and their own skills |
| `/analisevideo` | Uses the Gemini API |
| `/otimizevideo` | Its repository hasn't been integrated into this package yet |
| `/promoavatar3`, `/musicavideo`, `/rtexjp` | Require images, voices, or music generated on a graphics card |

Also left out are `radar-viral` (sends niche content to the queue), ARCKHÉ AI's own soundtracks (`/explicavideo` uses the
`cardshorts` soundtrack, and sound effects are generated during installation), `arckhe-traduz` (English and Spanish
versions), and the `reel-edita-arckhe` skill (puts together the promoavatar reel). `sudo arckhe-vps diagnostico` reports these
omissions. Copying the weather video to TikTok (`metritds.sh`) is unsupported.

## How it works

- **The engines stay intact.** systemd overlays files with substitutes for what the VPS lacks (a graphics card, local
  voice, and a local image generator). These overlays only apply inside the services (`BindReadOnlyPaths`). The cloned
  repos stay clean and `git pull` works.
- **Memory and CPU limits.** Everything runs in the same slice (`MOTORES_MEMORIA`, `MOTORES_CPUS`).
- **Closed ports.** Ports 8202 (videos), 8090 (dashboard), and 7871 (transcription) listen only on `127.0.0.1`.
  To access them from outside the server, use `tailscale serve` or an SSH tunnel.
- **Video delivery.** The bot from this installation sends videos from `/rtex`, `/r7ex`, and `/explicavideo` to the owner's chat.
- **One render at a time** for avatar videos, through the `libexec/arckhe-vaga` queue. `/content2video` only uses the bot queue.
- **Secrets** are stored in `~/.config/arckhe/.env`, this folder's `.env`, and the bot's `.env`. All three files have mode 600 and stay out of Git.

Rebuild or adapt: [`PLAYBOOK.md`](PLAYBOOK.md) · Decisions: [`DECISOES.md`](DECISOES.md) · Versions: [`CHANGELOG.md`](CHANGELOG.md) · Failures: [`FALHAS.md`](FALHAS.md)

MIT License · [ARCKHÉ AI](https://arckhe)
