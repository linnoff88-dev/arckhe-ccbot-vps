# PLAYBOOK — da VPS vazia ao bot no ar, sem Docker

Para quem quer reconstruir ou adaptar este pacote. Para só instalar, siga o [README](README.md).

## 1. O desenho

```
Telegram ──► inemaccbot.service ──► motores (rtex, r7ex, explicavideos…) ──► vídeo em state/publico
                   ▲                        │
   arckhe-horario-*.timer                    ├─ imagem: Codex (assinatura)
   arckhe-x3 / arckhe-painel (fila)           ├─ avatar: HeyGen (substituto)
                                            └─ fala → texto: arckhe-whisper (Groq, 127.0.0.1:7871)
tudo dentro de inemavps.slice (teto de memória e CPU)
```

## 2. A árvore

```
~arckhe/projetos/
├── inemaccbot/              o bot, clonado, sem alteração
├── rtex/ r7ex/ …            os motores, clonados, sem alteração
└── inemaccbot-vps/
    ├── instalar.sh          7 etapas, pode repetir
    ├── arckhe                aplicar, atualizar, exec, log, parar, diagnostico
    ├── exemplos/            caixa.env, bot.env, modelos.env, horarios
    ├── substitutos/         entram por cima dos motores, só dentro dos serviços
    ├── libexec/             programas que só os serviços enxergam
    ├── .env                 configuração (fora do git)
    └── gerado/              unidades e cópias ajustadas (refeito a cada aplicar)
/opt/arckhe-inemaccbot-vps/         Node, Codex, Claude Code, Python e HeyGen
```

## 3. As cinco ideias que fazem funcionar

1. **Substituir sem alterar.** `BindReadOnlyPaths=origem:destino` na unidade põe um arquivo por cima de outro só para
   aquele serviço. O clone continua limpo e o `git pull --ff-only` nunca briga. O destino precisa existir: o gerador cria
   o arquivo vazio e o põe no `.git/info/exclude`.
2. **Um ambiente só.** Bot, horários e `arckhe-vps exec` usam a mesma lista (`gerado/propriedades`). Timer é outra unidade:
   sem a lista, roda o arquivo original e falha.
3. **`claude` e `systemd-run` próprios, fora do sistema.** Ficam em `libexec/`, que só entra no PATH dos serviços.
4. **Cópia ajustada quando a variável não basta.** Arquivo que grava um caminho fixo por cima do ambiente é copiado para
   `gerado/`, corrigido e colocado no lugar pelo mesmo mecanismo.
5. **Nascer desligado.** Sem token o bot é pulado (`ExecCondition`), sem grupo não há timer, sem opção não há serviço.

## 4. Reconstruir com a sua IA

Cole no Claude Code ou no Codex, uma etapa por vez, e só passe adiante com a conferência certa:

| Etapa | Pedido | Conferência |
|---|---|---|
| 1 | "Escreva um instalador que ponha Node, Codex, Claude Code e Python em /opt/&lt;nome&gt;, conferindo a soma dos downloads." | `/opt/<nome>/node/bin/node -v` |
| 2 | "Clone os projetos em ~/projetos sem alterar nada." | `git status --short` vazio em todos |
| 3 | "Gere unidades systemd com User, Slice e BindReadOnlyPaths a partir de uma lista única." | o mesmo arquivo lido dentro e fora do serviço é diferente |
| 4 | "Transforme esta lista de cron em timers com fuso horário." | número de linhas = número de timers; `systemd-analyze verify` |
| 5 | "Crie um comando que rode qualquer coisa com o ambiente dos serviços." | `sudo arckhe-vps exec id -un` devolve o usuário da instalação |

## 5. Testar antes da VPS

Um contêiner Ubuntu 24.04 com systemd serve de máquina limpa. Ele precisa de `SYS_ADMIN`, AppArmor e seccomp
liberados e do cgroup remontado para escrita. Use só para teste e apague no fim. Depois rode, nesta ordem:
`instalar.sh`, `arckhe-vps diagnostico`, `arckhe-vps exec codex --version`, um render curto e um reinício.

## 6. Acrescentar um motor

1. Ponha o nome em `REPOS` no `instalar.sh`.
2. Se ele pede placa de vídeo ou tem caminho fixo, crie o substituto e o `bind(...)` em `libexec/arckhe-gerar`.
3. Se tem horário, acrescente a linha em `exemplos/horarios` com o grupo.
4. o `instalar.sh` de novo, um teste pequeno e uma linha no `CHANGELOG.md`.
