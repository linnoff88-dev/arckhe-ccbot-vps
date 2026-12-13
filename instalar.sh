#!/usr/bin/env bash
# Instala o inemaccbot e os motores direto na VPS, sem Docker. Pode rodar de novo: preserva .env, logins e filas.
#   sudo ~arckhe/projetos/arckhe-inemaccbot-vps/instalar.sh [--sem-iniciar]
# Ferramentas ficam em /opt/inemaccbot-vps; em /usr/local/bin só entra o comando arckhe-vps; o Node do sistema não muda.
set -euo pipefail
NODE=22.21.1 CODEX=0.172.0 CLAUDE=2.1.337 HEYGEN=v0.13.0 PW="1.57.0 1.64.0"
REPOS=(inemaccbot promoavatar explicavideos refazvideo rtex r7ex eventosextremospub finviral saudeviral
       advviral futviral contaviral arckhe-design yt-pubx yt-pub-x3 cardshorts content2video)
erro() { echo "ERRO: $*" >&2; exit 1; }
etapa() { printf '\n== %s\n' "$*"; }
[ "$(id -u)" = 0 ] || erro 'rode com sudo.'
INICIAR=1; [[ " $* " == *" --sem-iniciar "* ]] && INICIAR=0
R="$(cd "$(dirname "$(readlink -f "$0")")" && pwd -P)"; P="$(dirname "$R")"
DONO="$(stat -c %U "$R")"; H="$(getent passwd "$DONO" | cut -d: -f6)"
[ "$DONO" != root ] || erro 'a pasta é do root. Crie um usuário comum (README, passo 1) e clone com ele.'
[ "$R" = "$H/projetos/inemaccbot-vps" ] || erro "o clone precisa estar em $H/projetos/inemaccbot-vps (os motores usam ~/projetos)."
[ -d /run/systemd/system ] || erro 'esta máquina não usa systemd.'
command -v apt-get >/dev/null || erro 'só Ubuntu 24.04+ ou Debian 13+.'
dpkg --compare-versions "$(dpkg-query -W -f '${Version}' coreutils)" ge 9.3 || erro 'sistema antigo (coreutils < 9.3): use Ubuntu 24.04+ ou Debian 13+.'
if ! "$R/arckhe" ocupado && [[ " $* " != *" --forcar "* ]]; then erro 'há trabalho em andamento. Espere terminar ou repita com --forcar.'; fi
F=/opt/inemaccbot-vps; mkdir -p "$F"
como() { runuser -u "$DONO" -- env -i HOME="$H" USER="$DONO" LANG=C.UTF-8 PATH="$F/venv/bin:$F/node/bin:/usr/bin:/bin" "$@"; }

etapa '1/7 pacotes do sistema'
export DEBIAN_FRONTEND=noninteractive
apt-get update -q
# python3-requests e afins: alguns motores chamam /usr/bin/python3 direto, fora do ambiente próprio
apt-get install -y -q --no-install-recommends python3 python3-venv python3-requests python3-yaml python3-pil python3-numpy \
  python3-bs4 python3-lxml python3-cryptography ffmpeg xvfb xauth fonts-dejavu fonts-liberation \
  fonts-noto-color-emoji git curl jq rsync sqlite3 ca-certificates procps util-linux file unzip xz-utils tzdata

etapa '2/7 Node, Codex e Claude Code (em /opt/inemaccbot-vps)'
case "$(dpkg --print-architecture)" in
  amd64) A=x64; HA=amd64; HS=38b8e74f514dca2633f5c45cc180e42483a6105216d7abbe4cdf3e15a76b1016 ;;
  arm64) A=arm64; HA=arm64; HS=9388d9ea28e1257935ae472a5914e16502145f84c1a70776b223af76bd5e5799 ;;
  *) erro 'processador sem suporte (só x86-64 e arm64).' ;;
esac
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
if [ "$("$F/node/bin/node" -v 2>/dev/null || true)" != "v$NODE" ]; then
  arq="node-v$NODE-linux-$A.tar.xz"
  curl -fsSL --retry 3 "https://nodejs.org/dist/v$NODE/$arq" -o "$T/$arq"
  curl -fsSL --retry 3 "https://nodejs.org/dist/v$NODE/SHASUMS256.txt" -o "$T/somas"
  (cd "$T" && grep " $arq\$" somas | sha256sum -c -)
  rm -rf "$F/node"; mkdir "$F/node"; tar -xJf "$T/$arq" -C "$F/node" --strip-components=1
fi
export PATH="$F/node/bin:$PATH"
rm -f "$F/node/bin/claude-real"
npm install -g --no-fund --no-audit --force "@openai/codex@$CODEX" "@anthropic-ai/claude-code@$CLAUDE"
# `claude` é o porteiro em libexec/; o programa de verdade vira claude-real
mv "$F/node/bin/claude" "$F/node/bin/claude-real"

etapa '3/7 Python e HeyGen'
[ -x "$F/venv/bin/python3" ] || python3 -m venv "$F/venv"
"$F/venv/bin/pip" install -q --upgrade yt-dlp pyyaml pillow numpy scipy requests beautifulsoup4 lxml cryptography edge-tts kokoro-onnx soundfile
curl -fsSL --retry 3 "https://github.com/heygen-com/heygen-cli/releases/download/$HEYGEN/heygen_${HEYGEN}_linux_$HA.tar.gz" -o "$T/heygen.tgz"
echo "$HS  $T/heygen.tgz" | sha256sum -c -
tar -xzf "$T/heygen.tgz" -C "$F/venv/bin" heygen

etapa '4/7 navegador'
for v in $PW; do
  npx -y "playwright@$v" install-deps chromium
  (cd "$H" && como npx -y "playwright@$v" install chromium)
done

etapa '5/7 bot e motores'
for r in "${REPOS[@]}"; do
  if [ -d "$P/$r" ]; then echo "preservado: $r"; continue; fi
  como git clone -q --depth 1 "https://github.com/linnoff88-dev/$r.git" "$P/$r"; echo "clonado: $r"
done

etapa '6/7 configuração'
como mkdir -p "$H"/{.codex,.claude/skills,.heygen,.cache/inemaccbot,.config/arckhe,.config/yt-pubx,.config/yt-pub-x3,.local/state/arckhe-motores,.local/bin}
novo() { [ -e "$2" ] || { como cp "$1" "$2"; chmod 600 "$2"; echo "criado: $2"; }; }
novo "$R/exemplos/caixa.env" "$R/.env"
novo "$R/exemplos/modelos.env" "$H/.config/arckhe/modelos.env"
[ -e "$H/.config/arckhe/.env" ] || { como touch "$H/.config/arckhe/.env"; chmod 600 "$H/.config/arckhe/.env"; }
if [ ! -e "$P/inemaccbot/.env" ]; then
  novo "$R/exemplos/bot.env" "$P/inemaccbot/.env"
  sed -i "s|@HOME@|$H|g" "$P/inemaccbot/.env"; chown "$DONO:" "$P/inemaccbot/.env"
fi

# caminhos absolutos que os motores usam para achar as IAs
como mkdir -p "$H/.npm-global/bin"
# programa que já existia ali (não atalho) fica guardado com final .antes
for a in "$H/.npm-global/bin/codex" "$H/.npm-global/bin/claude" "$H/.local/bin/claude"; do
  if [ -e "$a" ] && [ ! -L "$a" ]; then mv "$a" "$a.antes"; echo "guardado: $a.antes"; fi
done
como ln -sfn "$F/node/bin/codex" "$H/.npm-global/bin/codex"
como ln -sfn "$R/libexec/claude" "$H/.npm-global/bin/claude"
como ln -sfn "$R/libexec/claude" "$H/.local/bin/claude"
# efeitos sonoros do explicavideo, sintetizados aqui; a trilha é a do cardshorts
if ! ls "$P"/biblioteca-sons/sfx/*.wav >/dev/null 2>&1; then
  como mkdir -p "$P/biblioteca-sons/sfx"; como "$F/venv/bin/python3" "$R/libexec/arckhe-efeitos" "$P/biblioteca-sons/sfx"
fi
# content2video: o vídeo de encerramento fica fora do git dele; sem o arquivo, o render falha no fim, com o roteiro já feito
C="$P/content2video/output/content2video/arckhe-club-cta/renders"; como mkdir -p "$C"
for a in arckhe-club-cta.mp4 arckhe-club-cta-16x9.mp4; do [ -s "$C/$a" ] || como cp "$R/recursos/content2video/$a" "$C/$a"; done
ln -sfn "$R/arckhe" /usr/local/bin/arckhe-vps

etapa '7/7 serviços'
# a instalação leva minutos: confere de novo antes de religar
if ! "$R/arckhe" ocupado && [[ " $* " != *" --forcar "* ]]; then erro 'entrou trabalho durante a instalação. Quando terminar, rode: sudo arckhe-vps aplicar'; fi
if [ "$INICIAR" = 1 ]; then "$R/arckhe" aplicar --forcar; else "$R/arckhe" aplicar --forcar --sem-iniciar; fi
"$R/arckhe" diagnostico
