# inemaccbot-vps — el bot y los motores de video directamente en la VPS, sin Docker

Tú mandas un tema por Telegram y tu VPS te devuelve el video listo. Este paquete instala
[`inemaccbot`](https://github.com/linnoff88-dev/arckhe-ccbot) y los motores en un servidor Linux común, como servicios del
sistema (systemd), con la **suscripción** de Codex o Claude Code. No hay ninguna clave de API obligatoria.

¿Prefieres tener todo en un contenedor? Usa [`inemaccbot-vps-docker`](https://github.com/linnoff88-dev/arckhe-inemaccbot-vps-docker).

| | Este repositorio (sin Docker) | `inemaccbot-vps-docker` |
|---|---|---|
| Cómo funciona | servicios de systemd | un contenedor |
| Dónde están las herramientas | `/opt/inemaccbot-vps` | dentro de la imagen |
| Más de una instalación en la misma máquina | no | sí |
| Cómo actualizar | `sudo arckhe-vps atualizar` | `git pull` y una imagen nueva |
| Ideal para | una VPS dedicada a esto | una VPS compartida con otros sistemas |

📖 Guía para principiantes (PT/EN/ES): https://linnoff88-dev.github.io/arckhe-inemaccbot-vps/guia/es/

![inemaccbot en la VPS, sin Docker](capa/capa.png)

[Português](README.md) · [English](README.en.md)

**Estado:** probado en una instalación limpia de Ubuntu 24.04 en un contenedor (arm64). Aún no se ha probado en una VPS x86 con inicios de sesión reales. Consulta
[`CHANGELOG.md`](CHANGELOG.md).

## Qué necesitas

- Ubuntu 24.04+ o Debian 13+, con acceso a `sudo`.
- Al menos 4 CPU, 8 GB de memoria y 30 GB libres. No necesitas tarjeta gráfica.
- Una suscripción de ChatGPT con Codex. Esta genera las imágenes aunque el texto sea de Claude.
- Un bot **nuevo** de @BotFather. Si usas el mismo token en dos máquinas, se caen las dos.
- Para el avatar parlante, una suscripción de HeyGen.

## El proceso, de principio a fin

Quién hace cada paso: 🧠 tú · ⚙️ script.

1. 🧠 **Crea el usuario y clona el repositorio.** Los motores usan `~/projetos`, así que la carpeta es fija.
   ```bash
   sudo apt-get update && sudo apt-get install -y git
   sudo useradd -m -s /bin/bash arckhe
   sudo -iu arckhe git clone https://github.com/linnoff88-dev/arckhe-inemaccbot-vps.git projetos/inemaccbot-vps
   ```
2. ⚙️ **Instala.** El script descarga las herramientas, el navegador, el bot y los motores. La publicación, el avatar, la voz y las tareas programadas quedan desactivados al inicio.
   ```bash
   sudo ~arckhe/projetos/arckhe-inemaccbot-vps/instalar.sh
   ```
   Al terminar, crea el comando `arckhe-vps`, que se usa en los pasos siguientes. Los demás usuarios no tienen acceso a la carpeta del usuario `arckhe`,
   por eso aquí todo se ejecuta con `sudo`.
3. 🧠 **Inicia sesión en Codex** (se abre una dirección y aparece un código).
   ```bash
   sudo arckhe-vps exec codex login --device-auth
   ```
4. 🧠 **Pon el token del bot** en la línea `BOT_TOKEN=` y aplica el cambio.
   ```bash
   sudo nano ~arckhe/projetos/inemaccbot/.env
   sudo arckhe-vps aplicar
   ```
5. 🧠 **Vincula el bot.** Mándale `/ping`. El primer chat que le escriba queda como propietario, así que hazlo enseguida.
6. 🧠 **Abre el enlace de los videos en tus dispositivos.** El servidor de videos solo escucha en `127.0.0.1`. Con
   [Tailscale](https://tailscale.com/download) instalado en el servidor y en el celular:
   ```bash
   sudo tailscale up
   sudo tailscale serve --bg --tcp 8202 tcp://127.0.0.1:8202
   tailscale status --self          # el nombre del servidor en tu red
   ```
   Pon `PUBLICO_URLS=http://<nombre-del-servidor>:8202` en el mismo `.env` del bot y ejecuta `sudo arckhe-vps aplicar`.
7. 🧠 **Activa lo demás, una función a la vez** (sección [Activa cada función](#activa-cada-función)). Después de cada cambio,
   ejecuta `sudo arckhe-vps aplicar` y `sudo arckhe-vps diagnostico`.
8. ⚙️ **Actualiza** cuando quieras.
   ```bash
   sudo arckhe-vps atualizar            # paquete y bot
   sudo arckhe-vps atualizar --motores  # y los motores
   ```

Puedes volver a ejecutar `sudo ~arckhe/projetos/arckhe-inemaccbot-vps/instalar.sh`. Conserva los archivos `.env`, las sesiones y las colas.

## Activa cada función

La configuración está en `~arckhe/projetos/arckhe-inemaccbot-vps/.env` (`sudo nano`) y las claves están en `~arckhe/.config/arckhe/.env`.

| Función | Qué hacer | ¿Tiene costo? |
|---|---|---|
| **Avatar con la suscripción de HeyGen** | `sudo arckhe-vps exec heygen auth login --device`. En el `.env`, configura `HEYGEN_VIA=creditos`, `HEYGEN_AVATAR_ID=` y `HEYGEN_VOICE_ID=` (en HeyGen, abre el avatar y la voz y copia sus ID) | consume créditos del plan por cada video |
| **Imagen con narración, sin HeyGen** | pon la imagen en `~arckhe/.config/arckhe/avatar.png`. En el `.env`, configura `HEYGEN_VIA=imagem` y `VOZ_ATIVA=1` | no (voz de Edge) |
| **Transcripción** (los comandos de video la necesitan) | `GROQ_API_KEY=` en el archivo de claves y `WHISPER_GROQ=1` en el `.env` | Groq cobra por uso |
| **Producción de `/rtex` y `/r7ex`** | `MOTORES_TIMERS=producao` | usa el avatar |
| **Cola y panel de YouTube** | `X3=1` y `X3_PAINEL_SENHA=` (16 caracteres o más). Luego configura el canal e inicia sesión como se indica [abajo](#canal-e-inicio-de-sesión-de-youtube) | con `X3_PUBLICAR=1`, publica |
| **Claude en lugar de Codex** | `sudo arckhe-vps exec claude-real setup-token`. En el `.env`, configura `CLAUDE_CODE_OAUTH_TOKEN=` y `CAIXA_MOTOR=claude` | sujeto al límite de tu suscripción |

### Canal e inicio de sesión de YouTube

Necesitas un proyecto propio en Google Cloud con la YouTube Data API y un cliente OAuth (`CLIENT_ID` y `CLIENT_SECRET`) que
acepte la redirección a `http://localhost:8888`. Cambia `meucanal` por el nombre del canal:

```bash
X=~arckhe/projetos/yt-pub-x3; C=~arckhe/.config/yt-pub-x3/meucanal
sudo -u arckhe cp $X/canais/_exemplo.yaml $X/canais/meucanal.yaml
sudo nano $X/canais/meucanal.yaml   # config_dir: /home/arckhe/.config/yt-pub-x3/meucanal  y  ativo: true
sudo -u arckhe mkdir -p -m 700 $C
sudo -u arckhe install -m 600 /dev/null $C/.env
sudo nano $C/.env                                 # CLIENT_ID=, CLIENT_SECRET= y API_KEY=
```

El inicio de sesión redirige al puerto 8888 **del servidor**. En tu computadora, abre el túnel y déjalo abierto:
`ssh -L 8888:localhost:8888 <usuario>@<servidor>`. En esa misma ventana:

```bash
sudo arckhe-vps exec env GWS_CONFIG_DIR=/home/arckhe/.config/yt-pub-x3/meucanal python3 /home/arckhe/projetos/yt-pub-x3/scripts/yt-auth
```

Ten en cuenta tres cosas:

- ¿Solo YouTube, sin otras redes? En `meucanal.yaml`, dentro de `rs:`, deja `ligado: false`. El ejemplo viene con las redes activadas.
- Si la app de Google está en modo «Prueba», la sesión caduca a los 7 días. Publica la app en Google Cloud.
- El botón «Autenticar» del panel usa otra dirección de redirección. Registra también `http://localhost:8090/api/auth/callback`.

Consulta los detalles y las redes sociales en el [README de yt-pub-x3](https://github.com/linnoff88-dev/arckhe-yt-pub-x3//#instalação-técnica).
`/explicavideo` usa esa cola si el canal solicitado existe en ella. Si no, intenta usar `yt-pubx`, que tiene su propio
[inicio de sesión](https://github.com/linnoff88-dev/arckhe-yt-pubx).

## Comandos

| Comando | Qué hace |
|---|---|
| `sudo arckhe-vps diagnostico` | muestra qué está funcionando y qué falta, sin revelar secretos |
| `sudo arckhe-vps aplicar` | vuelve a generar los servicios a partir del `.env` y los reinicia. Se niega a ejecutar si hay un video en proceso (`--forcar` omite esa comprobación) |
| `sudo arckhe-vps atualizar` | descarga la versión nueva y la aplica |
| `sudo arckhe-vps exec <comando>` | ejecuta un comando en el mismo entorno que los servicios |
| `sudo arckhe-vps log 200` | muestra las últimas líneas de todos los servicios |
| `sudo arckhe-vps parar` | detiene todo (también se niega a ejecutar si hay un video en proceso) |

## Qué incluye

| Comando del bot | Qué hace | Qué necesita |
|---|---|---|
| `/promoavatar <frase>` | convierte una frase en textos para varios públicos. Para editar el reel, requiere la skill `reel-edita-arckhe`, que no viene incluida | HeyGen |
| `/explicavideo <assunto>` | crea un video explicativo con avatar | HeyGen y transcripción |
| `/rtex <tema>` | crea un reel 9:16 por partes, con una pregunta para pedir opinión | HeyGen, transcripción y horario `producao` |
| `/r7ex <tema>` | crea un reel 9:16 en 7 etapas | HeyGen, transcripción y horario `producao` |
| `/refazvideo <link> <assunto>` | crea un video nuevo en portugués a partir de un video de referencia | HeyGen y transcripción |
| `/content2video <link>` | convierte el enlace de una página o un artículo en un video narrado de alrededor de un minuto, sin avatar. ⚠️ La creación con Codex aún no se ha probado en una VPS: usa skills de HyperFrames y un entorno aislado que pueden faltar en el servidor | sesión iniciada en Codex (incluso con `CAIXA_MOTOR=claude`) |
| `/transcrever <link o archivo>` | convierte en texto un video o audio de hasta 1 hora y 20 minutos, aproximadamente (archivos enviados por Telegram: hasta 20 MB) | transcripción (`WHISPER_GROQ=1`; el comando solo aparece en el bot cuando la activas) |

⚠️ `/rtex`, `/r7ex` y `/explicavideo` **consumen créditos de HeyGen sin pedir `/aprovar`**, y `/explicavideo` puede
publicar en el canal configurado. Mientras `HEYGEN_VIA=desativado`, ninguno genera un avatar.

Puedes programar estas tareas con `MOTORES_TIMERS`: `clima` (también requiere `X3=1`), `radar` (finanzas, fútbol, contabilidad, salud y
derecho) y `producao`. `clima`, `radar`, `/refazvideo` y `/transcrever` con enlace descargan videos de YouTube, que suele bloquear los servidores alquilados.

## Qué queda fuera

Estos comandos existen en el bot, pero **no aparecen en esta instalación**:

| Comando | Por qué no se incluye |
|---|---|
| `/dublar` | usa inemavox, que necesita una tarjeta gráfica |
| `/explicativo`, `/curso`, `/demo`, `/reel`, `/reelpromo`, `/reellinnoff88-dev` | dependen de skills que no vienen en los repositorios públicos clonados |
| `/historia`, `/imagem` | usan la API de Agnes y sus propias skills |
| `/analisevideo` | usa la API de Gemini |
| `/otimizevideo` | su repositorio aún no se ha integrado a este paquete |
| `/promoavatar3`, `/musicavideo`, `/rtexjp` | dependen de imágenes, voz o música generadas con una tarjeta gráfica |

Tampoco se incluyen `radar-viral` (envío de nichos a la cola), las pistas propias de ARCKHÉ AI (`/explicavideo` usa la de
`cardshorts` y los efectos se generan durante la instalación), `arckhe-traduz` (versiones en
inglés y español) ni la skill `reel-edita-arckhe` (edición del reel de promoavatar). `sudo arckhe-vps diagnostico` te avisa.
No se admite el envío de una copia del video del clima a TikTok (`metritds.sh`).

## Cómo funciona

- **Motores intactos.** Lo que la VPS no tiene (tarjeta gráfica, voz local y generador local de imágenes) se reemplaza con
  alternativas que systemd monta sobre los archivos solo dentro de los servicios (`BindReadOnlyPaths`). Los repositorios clonados
  quedan limpios y `git pull` funciona.
- **Límite de memoria y CPU.** Todo se ejecuta en la misma slice (`MOTORES_MEMORIA`, `MOTORES_CPUS`).
- **Puertos cerrados.** Los puertos 8202 (videos), 8090 (panel) y 7871 (transcripción) solo escuchan en `127.0.0.1`. Para acceder desde fuera, usa
  `tailscale serve` o un túnel SSH.
- **Entrega.** El video de `/rtex`, `/r7ex` y `/explicavideo` llega al chat del propietario a través del bot de esta instalación.
- **Un renderizado a la vez** en los videos con avatar, mediante la cola `libexec/arckhe-vaga`. `/content2video` solo usa la cola del bot.
- **Secretos.** Se guardan en `~/.config/arckhe/.env`, en el `.env` de esta carpeta y en el del bot, todos con permisos 600 y fuera de git.

Reconstruir o adaptar: [`PLAYBOOK.md`](PLAYBOOK.md) · Decisiones: [`DECISOES.md`](DECISOES.md) · Versiones: [`CHANGELOG.md`](CHANGELOG.md) · Fallas: [`FALHAS.md`](FALHAS.md)

Licencia MIT · [ARCKHÉ AI](https://arckhe)
