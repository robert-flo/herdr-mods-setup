# Tutorial: de cero a productivo con el ecosistema Herdr

Este tutorial está pensado para aprenderse **usando**, no leyendo. Cada caso
empieza en un punto concreto y termina mostrando algo concreto: qué pulsar, qué
debería aparecer y qué variantes tienes.

No hace falta memorizar la documentación de cada repo: los casos están
encadenados y cada uno introduce una idea nueva.

---

## Antes de empezar

### Las piezas y cómo encajan

```
Herdr App (la ventana, GPUI)
├── layout herdr-t3 ................ la interfaz Inbox/Lists
│   └── mods t3-* ................... sidebar, tabs, panel, menús
├── Mentions ....................... archivos/imágenes/URLs del agente activo
├── Chats .......................... hilos agente <-> agente
├── Pilot .......................... paleta de skills, sesiones y Plannotator
└── Plannotator .................... review/annotate + Inbox de preguntas

herdr-core (`hc`) .................. los terminales y agentes que siguen vivos
```

Dos ideas que explican casi todo:

- **Herdr App manda en la interfaz** (espacios, tabs, paneles, atajos).
- **`hc` manda en los terminales** (crear, leer, enviar texto, esperar).

### Convenciones de teclas

- Escribo cada atajo como `⌘⇧H · Super+Shift+H`: **a la izquierda lo que usa
  el mod (macOS), a la derecha lo que pulsas en Linux**.
- `⌘` es la tecla **Super** en Linux (la tecla Windows); la configuración de
  Herdr la llama `cmd`. `⌥` = Alt, `⇧` = Shift, `⌃` = Ctrl en ambos sistemas.
- Los nombres entre paréntesis como `cmd-shift-h` son los de `keys.json`: en
  Linux siguen diciendo `cmd`, pero se pulsan con **Super**.
- Muchos atajos del layout tienen **alias** con `ctrl-alt-*` pensados para
  Linux/Windows; los indico cuando existen (y están todos en el Apéndice A).
- Cuando el foco está dentro de un agente, las teclas normales van al agente.
  Para mandar un atajo a Herdr, el atajo debe estar en `keys.json` (los
  `⌘… · Super+…`, `ctrl-alt-…` son atajos de la app, no del agente).
- El prefijo `ctrl+space` es del **CLI de Herdr**, no de la app. No lo busques
  aquí.

### Cómo leer cada caso

| Sección | Significado |
|---|---|
| **Objetivo** | qué vas a conseguir |
| **Antes** | qué debe estar abierto/instalado |
| **Pasos** | la secuencia exacta |
| **Resultado** | qué ves al terminar |
| **Variantes** | las opciones de diseño que cubre ese flujo |
| **Ojo (Linux)** | el flujo existe pero esa acción puntual no está disponible en Linux: se dice por qué y cuál es el sustituto que sí funciona |
| **Ojo** | errores típicos o límites reales |

### Referencia rápida de estado

```sh
herdr-app status          # qué layout/espacio/pane se ve
herdr-app ls              # espacios, tabs y terminales
hc ls --table             # terminales vivos y sus direcciones (t1, t2…)
hc get t1                 # detalle de un terminal
herdr-app shot /tmp/a.png # captura de la ventana, útil para depurar
```

---

# Caso 1 · Tu primer agente dentro de Inbox

**Objetivo:** arrancar un agente y verlo aparecer como card en la sidebar.

**Antes:** Herdr App abierta. El layout `herdr-t3` está activo (lo está).

**Pasos**

1. Pulsa `⌘⇧H · Super+Shift+H` (`cmd-shift-h`) → vas a **Home**.
2. Pulsa `ctrl-shift-n` → crea un **espacio nuevo** con su primer tab y terminal.
   (El botón **New space** de la sidebar hace lo mismo.)
3. En ese terminal escribe tu agente y pulsa Enter:
   ```sh
   pi
   ```
   Puedes sustituirlo por `opencode`, `agy` o `cursor-agent`.
4. Mira la sidebar izquierda (**Inbox**): el agente aparece como card.
5. Escribe algo en el agente: "implementa un hola mundo en Rust" y observa el
   estado cambiar.
6. Pulsa `⌘] · Super+]` y `⌘[ · Super+[` para saltar entre cards, y `⌘⇧H · Super+Shift+H` para volver a Home.

**Resultado:** una card por agente con su marca de estado: círculo discontinuo
mientras trabaja, `!` cuando te necesita, punto cuando terminó.

**Variantes**

- `⌘T · Super+T` (`cmd-t`) con foco en el terminal abre un tab nuevo en el espacio actual.
- `⌘1…9 · Super+1…9` salta al tab n; `ctrl-1…9` (o `ctrl-alt-shift-1…9`) salta al espacio n.
- Si abres Settings (`⌘⇧, · Super+Shift+,`) y pones **Home shows → Terminal**, Home se convierte
  en un shell: empieza un agente ahí y Home pasa a ser un espacio normal.

**Ojo:** si ves que las teclas escriben en el agente en vez de moverse, es que
ese atajo no está en `keys.json` para ese contexto; dale foco al terminal o usa
el botón de la interfaz.

---

# Caso 2 · Triaje: Settle, Snooze, Pin, Undo y Mark unread

**Objetivo:** dejar la Inbox limpia sin perder trabajo: lo hecho se archiva, lo
que no te toca ahora se pospone, lo importante queda arriba.

**Antes:** dos o tres agentes con trabajo distinto (repite el caso 1). Uno
terminando, uno esperando respuesta y uno trabajando.

**Pasos**

1. Abre el agente terminado (`⌘] · Super+]` hasta su card, Enter o click).
2. Pulsa `⌘⇧S · Super+Shift+S` (`cmd-shift-s`) → **Settle**. El agente se archiva y aterrizas en
   Home (por defecto). Nuevo trabajo del agente lo devuelve.
3. Pulsa `⌘⇧Z · Super+Shift+Z` (`cmd-shift-z`) antes de 5 s → **Undo** lo trae de vuelta.
4. Haz hover sobre otra card y pulsa el reloj → elige un tiempo de **Snooze**.
   La card se va a la repisa *Snoozed*; al despertar vuelve marcada `Woke`
   hasta que la mires.
5. Haz hover y pulsa el pin de la esquina → **Pin**. Las pinned mantienen tu
   orden (las nuevas van arriba).
6. Click derecho sobre un agente terminado → **Mark unread**: vuelve a Done.
7. Arrastra una card 6 px: se “levanta”. Los badges dicen qué pasará si sueltas
   (**Pin**, **Unpin**, **Settle**, **Un-settle**) y la lista abre el hueco.
   Suelta sobre otra sección. `Esc` cancela.

**Resultado:** Inbox ordenada: arriba lo que te necesita, luego Pinned, Active y
las repisas **Settled**/**Snoozed**/**Working** plegadas.

**Variantes**

- Click en `✓ Settle` y luego moverte por varias filas → settle en cadena (sweep).
- `⌘⇧, · Super+Shift+,` → **After putting away → Next card**: en vez de Home, tras cada settle
  se abre la siguiente card.
- `⌘⇧L · Super+Shift+L` cambia a **Lists**: allí Settle no hace nada (Settle/Snooze es de Inbox).
- Click derecho en la card ofrece además Rename, Copy address, Send back al
  padre y Close pane.

**Ojo:** un agente ocupado no se deja “levantar”; una pinned que settles pierde
el pin. Un agente que necesita input no se puede snoozear.

---

# Caso 3 · Filtros, agrupación y orden

**Objetivo:** encontrar “ese agente” entre veinte sin mirar uno por uno.

**Antes:** varios agentes de distintos proyectos/máquinas.

**Pasos**

1. Pulsa `⌘K · Super+K` (`cmd-k`) → abre el popover **Filter**.
2. Arriba elige **Grouping → Status**. Las cards se agrupan por estado.
3. Elige **Ordering → Updated**.
4. En **Filters** activa **Not seen** y escribe algo en **Title…** (o pulsa `/`
   para saltar al input).
5. Toca otra faceta sin cerrar el popover: se combinan (por ejemplo
   **Agent → pi** + **Machine → esta máquina**).
6. Navega con flechas o `h/j/k/l`, `Enter` activa/desactiva, `Esc` cierra.
7. Abre el footer **Clear filters**: limpia filtros pero conserva Grouping y
   Ordering.
8. Alternativa rápida: escribe directamente en el campo **Search** de la
   sidebar, usa `↑/↓`, `Enter` para abrir y `Esc` para limpiar.

**Resultado:** solo ves lo que cumple todos los filtros, agrupado y ordenado por
lo que elegiste.

**Variantes**

- Click en la opción activa de Grouping → quita el agrupado (`None`).
- **Updated** incluye buckets por día (hoy, ayer, 3 días) y **Custom range…**.
- El estado de filtros/agrupación/orden es **compartido** entre Inbox y Lists:
  cambia de vista con `⌘⇧L · Super+Shift+L` y sigue igual.
- `⌘] · Super+]`/`⌘[ · Super+[` recorren solo las filas visibles (respetan filtros y secciones
  plegadas).

**Ojo:** `Mark unread` no aparece en agentes ocupados; solo en idle que
terminaron un turno.

---

# Caso 4 · Lists, espacios, worktrees y máquinas

**Objetivo:** usar la otra mitad de la sidebar para navegar por espacios y
ramas, no por atención.

**Antes:** al menos dos espacios (uno con un repo git).

**Pasos**

1. `⌘⇧L · Super+Shift+L` (`cmd-shift-l`) → cambia **Inbox ↔ Lists**.
2. En **Spaces** verás cada espacio con su repo, rama y ahead/behind cuando no
   es lo normal; los worktrees aparecen plegados bajo su repo.
3. `⌘] · Super+]` / `⌘[ · Super+[` recorren la lista visible; `ctrl-1…9` salta al espacio n.
4. Click derecho en una fila de espacio → **New tab**, **Rename**, **Copy path**,
   **New worktree**, **Open worktree**, **Remove worktree**, **Close**.
5. Haz hover sobre el icono de worktree junto a la rama → muestra directorio y
   rama del checkout.
6. Abre el menú **New tab in…** de la sidebar: lista primero los espacios
   vivos y debajo **Projects** recordados. Un proyecto recordado se puede
   reabrir en su carpeta/máquina original.
7. Con más de una máquina conectada, los grupos aparecen por máquina. Las
   cards remotas llevan su marca; hover muestra el nombre de la máquina.

**Resultado:** navegas por estructura (espacios/repos/worktrees) en vez de por
urgencia, con los mismos `⌘] · Super+]`/`⌘[ · Super+[`.

**Variantes**

- Marcas de espacio: favicon del repo o monograma con un color de T3.
- Un proyecto recordado cuyo folder ya no existe muestra `· Folder not found`.
- `ctrl-shift-pagedown` / `ctrl-shift-pageup` son los atajos nativos de
  espacio siguiente/anterior.

**Ojo:** cerrar un espacio no borra el proyecto de “New”: sigue recordado.

---

# Caso 5 · Files: leer, buscar, insertar y arrastrar

**Objetivo:** usar el panel derecho como explorador del proyecto sin salir del
terminal.

**Antes:** un espacio abierto en una carpeta de proyecto.

**Pasos**

1. Con foco en el terminal del proyecto: `⌘⇧E · Super+Shift+E` (`cmd-shift-e`) abre el panel en
   **Files** (o ciérralo si ya está en Files). `⌘⌥B · Super+Alt+B` muestra/oculta el panel en
   la última superficie.
2. En el árbol: flechas/`Home`/`End` mueven, `Enter`/`Space` abre/cierra. Click
   en una carpeta la despliega; un archivo abre su contenido a la izquierda y
   el árbol a la derecha.
3. Usa **Search files** (busca rutas, no contenido) y prueba a abrir un
   resultado: la búsqueda se queda; al seleccionar otro archivo se limpia.
4. Click derecho en un archivo → **Copy path** (relativo) o **Insert into this
   tab's last active terminal**. Insert escribe la ruta sin pulsar Enter.
5. Arrastra una fila del árbol al terminal: pega la ruta entre comillas, sin
   Enter. Puedes arrastrar un archivo local a un terminal remoto; una carpeta no
   se puede subir.
6. Redimensiona el árbol arrastrando su borde izquierdo.
7. `⌘W · Super+W` en el panel cierra el tab activo del panel, no el terminal.

**Resultado:** panel y terminal trabajando juntos: abres el archivo, copias o
pegas la ruta, y sigues en el mismo espacio.

**Variantes**

- Los breadcrumbs abren un menú por carpeta (con **Back**/`←`), y una ruta en el menú abre el archivo.
- **Preview/Code**, **Word wrap** y el toggle del árbol mantienen su estado
  entre modos.
- Los archivos ignorados por git se ven atenuados.
- Si el terminal hace `cd` fuera de la carpeta del espacio, Files sigue esa
  carpeta viva y se ancla a ella.

**Ojo (Linux):** las acciones **Open**, **Reveal** y **Open with** del menú
contextual son de macOS. En Linux funcionan **Copy path** e **Insert into
terminal**.

---

# Caso 6 · Mentions: qué tocó tu agente

**Objetivo:** ver de un vistazo todos los archivos, imágenes y URLs que el
agente activo mencionó o modificó, y saltar a ellos.

**Antes:** un agente activo en un proyecto.

**Pasos**

1. Con el agente enfocado, abre el panel derecho y desde `⌘T · Super+T` en el panel elige
   **Mentions** (`M`). También puedes abrirlo como overlay con
   `herdr-app do mod.open --name mentions`.
2. Observa la lista: se refresca cada 4 s leyendo hasta 30 turnos de la sesión
   (los últimos 2 MB).
3. Teclas dentro de Mentions:
   - `t` → vista **Turns** (cronológica), `f` o `r` → vista **Files** (árbol por carpetas).
   - `j/k` o `↓/↑` mueven; `]/[` saltan de grupo; `h/l` pliegan/despliegan.
   - `/` enfoca el filtro en vivo.
   - `Enter` abre el archivo en Herdr Files.
   - `e` abre el archivo en Neovim en un split derecho, en la línea capturada.
   - `y` copia la ruta absoluta o la URL.
4. Fíjate en las marcas de prioridad: `M` (escrito), `R` (leído), `$` (comando),
   `"` (texto), con `×N` cuando se repite.

**Resultado:** un rail que responde “¿qué tocó el agente?” sin escarbar en el
scrollback.

**Variantes**

- Las rutas escaneadas del texto se verifican contra disco y desaparecen si no
  existen; las que vienen de tool-calls se mantienen.
- Los enlaces Markdown conservan su línea (`:12` / `#L12`) y `e` abre ahí.
- Agentes soportados: Pi, Antigravity, Claude Code, Codex, Cursor y OpenCode.

**Ojo (Linux):** `o` (abrir con la app por defecto) y abrir URLs llaman a
`/usr/bin/open`; en Linux fallan con un aviso. `e` (Neovim), `y` (copiar) y
`Enter` sobre archivos (Files) sí funcionan. Las miniaturas de imágenes usan
`sips`: si falta, se muestra la imagen completa sin recorte.

---

# Caso 7 · Chats: conversación entre dos agentes

**Objetivo:** ver y navegar el hilo de mensajes entre un agente “lead” y un
“helper”, incluyendo adjuntos.

**Antes:** dos tabs con agentes (por ejemplo `pi` en cada una) y el shim de
Chats primero en el `PATH` (`which hc` debe apuntar a
`~/.local/share/herdr-chats/bin/hc`; en shells nuevas ya está).

**Pasos**

1. Abre un tab extra con un shell y lista los terminales:
   ```sh
   hc ls --table
   ```
   Anota las direcciones (por ejemplo `t1` = lead, `t2` = helper).
2. En el prompt del **lead** pide:
   > Ejecuta `hc send t2 "Revisa README.md y dime si falta algo"` y espera su respuesta.
3. En el **helper** pide que conteste:
   > Responde al lead con `hc send t1 "Falta la sección de instalación"`.
4. Adjunta un archivo desde el lead:
   > Ejecuta `hc put t2 ./informe.md`.
   El siguiente mensaje del lead lo llevará adjunto (ventana de 15 s).
5. Abre el panel **Chats** (`⌘T · Super+T` en el panel → `C`) o el overlay:
   `herdr-app do mod.open --name chats`.
6. Dentro del hilo:
   - `p` → peek del peer en un overlay flotante.
   - `f` → enfoca el terminal del peer.
   - `a` → vista “All peers” cuando hay más de uno.
   - `Esc` → vuelve al terminal (o cierra el overlay).
   - `ctrl-tab` / `ctrl-shift-tab` → cambia de tab del panel derecho.

**Resultado:** un hilo 1:1 legible con ambos lados, badges de no leído y salto al
terminal del peer.

**Variantes**

- La card de Inbox muestra un badge de chat cuando hay no leídos; al pulsarlo
  enfoca el agente y abre su hilo.
- `hc put` con una imagen local la muestra como miniatura clickable.
- El overlay independiente (460x720) se abre/cierra con
  `herdr-app do mod.open --name chats`.
- Los deep links `herdr-chat://<from>/<to>` y los `.jsonl` del store abren el
  hilo correspondiente.
- Conversaciones con bots externos (Grok Bot, HAL…):
  ```sh
  node ~/.local/share/herdr-mods/src/herdr-chats/bin/log-grokbot.mjs out '{"task_id":"t42","status":"done","agent":"lead","summary":"Todo verde"}'
  node ~/.local/share/herdr-mods/src/herdr-chats/bin/log-grokbot.mjs in t42 'gracias, adelante'
  ```
- El store queda en `~/.local/state/herdr-chats/index.json` y
  `threads/*.jsonl`, consultable con `jq`. Solo se guardan cuerpos de mensajes
  (nunca webhooks, claves ni headers), truncados a 4000 caracteres.
- Overrides: `HERDR_CHATS_DISABLE=1`, `HERDR_CHATS_DIR=…`,
  `HERDR_CHATS_REAL_HC=…`, `HERDR_CHATS_ASYNC=1`, `HERDR_CHATS_SYNC=1`.

**Ojo:** los participantes se separan por `address@pid` del proceso agente en
primer plano: reiniciar el agente no hereda el hilo viejo. Los comandos `hc` que
no son `send`/`put` pasan directo al binario real.

---

# Caso 8 · Pilot: paleta de skills

**Objetivo:** invocar una skill sin recordar su sintaxis ni su carpeta.

**Antes:** un agente enfocado con al menos una skill disponible.

**Pasos**

1. `⌘⇧K · Super+Shift+K` (`cmd-shift-k`) → abre **Pilot** sobre el terminal enfocado.
2. Pulsa `k` → skills.
3. Escribe para filtrar (fuzzy). `Tab` / `⇧Tab` cambian de categoría.
4. `Enter` abre la vista de detalle; `j/k` hace scroll; `Esc` vuelve.
5. Con una skill seleccionada:
   - `⇧Enter` → inserta el trigger de la skill al inicio del input del
     terminal, **sin borrar tu borrador** y sin enviar.
   - `⌘Enter · Super+Enter` → inserta el trigger y lo envía junto con el borrador.
   - `⌃E` → abre `$EDITOR` (editor de terminal en overlay o GUI directa).
   - `⌃O` → abre en Herdr Files.
6. `Esc` retrocede una pantalla; desde el menú inicial cierra Pilot.

**Resultado:** el agente recibe `/skill:lo-que-elegiste` (o la sintaxis de su
harness) sin que tengas que recordarla.

**Variantes**

- Crea una skill global para todos tus agentes:
  ```sh
  mkdir -p ~/.agents/skills/resumen
  cat > ~/.agents/skills/resumen/SKILL.md <<'EOF'
  ---
  name: resumen
  description: Resume el último cambio del repo en 5 líneas
  ---
  Mira `git diff` y resume el cambio en 5 líneas.
  EOF
  ```
  Pilot escanea `~/.agents/skills` y las carpetas de skills de cada harness
  (`.pi/skills`, `.claude/skills`, `.opencode/skills`, `.cursor/skills`, etc.);
  las de proyecto ganan a las globales con el mismo nombre.

**Ojo:** si no aparece ninguna skill, revisa que exista un `SKILL.md` legible y
que estés en la carpeta del proyecto correcta.

---

# Caso 9 · Pilot: buscar sesiones y retomarlas

**Objetivo:** encontrar una conversación vieja entre miles y continuarla.

**Antes:** haber usado algún agente (Pi, Claude, Codex, Cursor, OpenCode…).

**Pasos**

1. `⌘⇧K · Super+Shift+K` → `c` (**Chats**).
2. Escribe una palabra que recuerdes. La búsqueda es BM25 con snippets
   resaltados.
3. `Tab` / `⇧Tab` cambia el alcance: carpeta actual → harness → todas.
4. `Enter` retoma la sesión en un tab nuevo; `⇧Enter` la abre en un split a la
   derecha.
5. Vuelve a `⌘⇧K · Super+Shift+K` y pulsa `s` (submenú de sesión):
   - `s` resume, `n` nueva, `c` compacta, `q` sale del agente.
6. Prueba también el CLI:
   ```sh
   ~/.local/share/herdr-mods/src/herdr-pilot/bin/pilot-sessions sync
   ~/.local/share/herdr-mods/src/herdr-pilot/bin/pilot-sessions search "herdr"
   ~/.local/share/herdr-mods/src/herdr-pilot/bin/pilot-sessions stats
   ```

**Resultado:** un índice SQLite FTS5 en `~/.cache/pilot/sessions.sqlite` que
responde en milisegundos y te devuelve a la sesión correcta.

**Variantes**

- `y` copia la última respuesta y `w` la guarda en
  `ai-artifacts/chat/<timestamp>-<agente>.md` y la abre en Files.
- `--agent <harness>`, `--cwd`, `--limit` y `--no-sync` en el CLI.

**Ojo (Linux):** `y` usa `pbcopy`; el setup instala un shim en
`~/.local/bin/pbcopy` que copia con `wl-copy` (o `xclip`/`xsel`). Las
notificaciones del bridge usan `osascript`; el shim las convierte en
`notify-send`. `w` funciona igual.

---

# Caso 10 · Pilot + Plannotator: revisar y anotar

**Objetivo:** revisar un diff y devolver el feedback al agente sin copiar y pegar.

**Antes:** `plannotator` en el `PATH` (instalado) y un repo con cambios.

**Pasos**

1. Prepara un repo de juguete:
   ```sh
   mkdir -p ~/tutorial/demo && cd ~/tutorial/demo
   git init -q && printf 'hola\n' > hola.txt
   git add . && git commit -qm init
   printf 'hola\nmundo\n' > hola.txt
   ```
2. Abre un terminal en esa carpeta dentro de Herdr.
3. `⌘⇧K · Super+Shift+K` → `r` (**Review**). Se lanza `plannotator review --json` y se abre la
   revisión en el navegador.
4. Anota el diff (comentarios por línea, sugerencias), decide y envía.
5. El bridge (en segundo plano) devuelve el feedback al terminal enfocado con
   `hc send`: lo verás escrito ahí, como si lo hubieras tecleado.
6. `⌘⇧K · Super+Shift+K` → `a` (**Annotate last**) anota la última respuesta del agente.
7. `⌘⇧K · Super+Shift+K` → `p` abre el submenú de Plannotator: modos de diff (`r` cambios
   actuales, `u` uncommitted, `c` último commit, `b` rama, `m` merge-base) y
   `i` Inbox / `a` Archive.

**Resultado:** el navegador hace de superficie de revisión y el agente recibe
exactamente tus anotaciones estructuradas.

**Variantes**

- El bridge es detached: cerrar el overlay de Pilot no interrumpe la revisión.
- `⌘⇧K · Super+Shift+K` → `r` en un espacio remoto manda el patch por `hc` a esa máquina.

**Ojo:** `annotate-last` necesita una sesión de agente con una última respuesta;
en un shell pelado no hay nada que anotar. En Linux `plannotator` abre el
navegador por sí mismo (soporta Linux).

---

# Caso 11 · Plannotator Inbox: preguntas que esperan

**Objetivo:** que un agente te deje una pregunta o un plan y seguir cuando
vuelvas, sin bloquear el chat.

**Antes:** Plannotator instalado y el Inbox activado al menos una vez.

**Pasos**

1. Abre la ventana del Inbox:
   ```sh
   plannotator inbox --open
   ```
   (o `plannotator inbox` en segundo plano; `plannotator inbox status --json`).
2. Pídele a un agente que use el Inbox. Si tiene la herramienta
   `plannotator_inbox`, que llame a `send_message` con un `body`, por ejemplo:
   > Deja en Plannotator Inbox una pregunta: ¿prefiero Postgres o SQLite para el demo? Con las dos opciones.
3. El agente termina su turno; la pregunta queda esperando, no bloquea.
4. En Herdr Inbox, la card del agente (Pi/Antigravity) muestra el enlace del
   Inbox. Púlsalo: en Linux abre con `xdg-open`.
5. Responde en la ventana de Plannotator.
6. El agente la lee cuando vuelve a arrancar con `read_thread` (o recibe la
   respuesta como mensaje).
7. Alternativas por CLI:
   ```sh
   plannotator inbox --help      # guía completa de herramientas y hilos
   plannotator inbox mcp         # servidor MCP stdio
   plannotator archive           # archivo
   ```

**Resultado:** un canal asíncrono persona↔agente con hilos, adjuntos, preguntas
y “action items”, separado del chat síncrono.

**Variantes**

- También se usa para: una pregunta que no puedes resolver del código, un
  bloqueo que solo la persona puede desbloquear, un resumen con imágenes o un
  plan/HTML para anotar.
- `send_message` acepta `attachments`, `pulls`, `priority`, `thread` y
  `reply_to`.
- `search` y `read_thread` son de solo lectura.

**Ojo:** no es para un sign-off de un plan antes de ejecutarlo (para eso está
`plannotator annotate`/review). Si tienes el plugin correcto de tu harness, la
herramienta aparece como `plannotator_inbox` (con prefijos MCP en algunos).

---

# Caso 12 · Go to, sub-agentes, peek y zoom

**Objetivo:** moverte por muchos panes y asomarte a los sub-agentes sin perder
el sitio.

**Antes:** un espacio con varios tabs/panes; un agente que haya lanzado
sub-agentes.

**Pasos**

1. `⌘P · Super+P` (`cmd-p`) → **Go to**. Verás una fila por pane (agentes, programas,
   shells), nombrada como su header. Los panes usados hace poco van primero;
   el actual va al final.
2. Escribe `lazygit` o el nombre de un agente y `Enter`.
3. En un tab dividido, pulsa el botón de zoom del header (o `ctrl-shift-z`, que
   es el atajo nativo de zoom). Con zoom, la tab bar muestra un segmento por pane.
4. Pulsa el botón del contador de sub-agentes en el header de un agente con
   hijos vivos: se abre el árbol con su marca de estado. `↑/↓` ilumina y
   `Enter` hace peek del sub-agente. Click derecho → **Send back** o
   **Copy address**. `Esc` cierra.
5. `alt-h/j/k/l` mueve el foco entre panes (atajo nativo de Herdr).

**Resultado:** llegas a cualquier pane por nombre y ves los sub-agentes en el
mismo sitio donde estás.

**Variantes**

- El contador se tiñe cuando algún sub-agente te necesita y muestra un icono de
  trabajo mientras alguno trabaja; el tooltip dice cuántos te necesitan y
  cuántos trabajan.
- `⌘W · Super+W` cierra tab (con confirmación si hay programa corriendo) y `⌘⇧W · Super+Shift+W` cierra
  pane; los alias `ctrl-alt-shift-x` / `ctrl-alt-x` existen en Linux.

**Ojo:** con un diálogo/menú abierto, esas teclas cierran el diálogo primero.

---

# Caso 13 · Details y Actions

**Objetivo:** ver la ficha del agente y lanzar acciones globales sobre él.

**Antes:** un agente enfocado.

**Pasos**

1. Pulsa el botón de menú cuadrado del header o `⌘⇧B · Super+Shift+B` (`cmd-shift-b`) →
   **Details**.
2. Recorre las filas con `↑/↓`, dentro de una fila con `←/→`, `Enter` pulsa,
   `Esc` cierra y devuelve el foco al terminal.
3. Filas:
   - **Máquina/carpeta**: hover en el icono para la ruta; click derecho copia.
   - **Open in** (macOS): Finder o el editor T3 instalado.
   - **Actions**: la última acción, o menú; **Add action** si no hay;
     **Edit** al hover abre el editor.
   - **Review**: la mitad principal abre Review; la flecha lista rangos con
     conteo y **Commits** trae búsqueda (requiere el extra Review).
4. Click derecho en la card → muestra/oculta filas o **Reset**.

**Resultado:** un popup que no redimensiona terminales y te da el contexto del
agente en un sitio.

**Variantes**

- Cambiar de espacio/tab/terminal cierra Details con una nota.
- Con el panel maximizado, el atajo primero devuelve los terminales.
- Home no tiene Actions.

**Ojo (Linux):** **Open in** solo está disponible en macOS; en Details verás la
razón. Actions y Review (si está el extra) sí funcionan.

---

# Caso 14 · Clean up: cerrar sin miedo

**Objetivo:** recuperar recursos terminando procesos que ya no hacen falta.

**Antes:** varios agentes settled y algún shell idle.

**Pasos**

1. Settle dos agentes (caso 2).
2. `⌘⇧R · Super+Shift+R` (`cmd-shift-r`) o `ctrl-alt-r` → **Clean up**.
3. Verás bloques separados:
   - **Settled**: agentes top-level archivados.
   - **Idle shells**: shells esperando fuera del tab actual.
   - **Left behind**: programas corriendo en espacios sin agente trabajando
     (por ejemplo el `bun dev` de un proyecto terminado).
4. Abre un bloque: cada fila tiene su botón **Close** (`ctrl-d`). El footer
   ofrece **Close all** cuando están los dos bloques.
5. En **Left behind**, pulsa **Stop** en una card (o `ctrl-d`) para parar el
   programa sin segunda pregunta.
6. Reabre Clean up: si no queda nada, lo dice.

**Resultado:** memoria/CPU liberados sin cerrar el proyecto entero.

**Variantes**

- Click en una card de Left behind te lleva al espacio antes de pararlo.
- Los programas en un espacio con agente trabajando (o en el espacio actual)
  no aparecen: están en uso.
- El footer de la sidebar tiene también el icono de papelera.

**Ojo:** cerrar un espacio no lo borra de **New**; y Clean up rechequea cada terminal antes de cerrarlo.

---

# Caso 15 · New, proyectos, worktrees y máquinas

**Objetivo:** montar varios frentes de trabajo sin perderte.

**Antes:** Herdr App con la sidebar visible.

**Pasos**

1. Pulsa **New tab in…** en la sidebar (o `ctrl-shift-n` para un espacio nuevo).
2. En el menú **New** verás primero tus espacios vivos y debajo los
   **Projects** recordados. Elige uno recordado: reabre su carpeta y máquina
   originales.
3. Quita un proyecto recordado con su `×` o `ctrl-d` (el menú no se cierra).
4. En un espacio git: click derecho en su fila → **New worktree**. Nombra la
   rama/worktree y abre un espacio nuevo sobre el checkout.
5. Vuelve a Lists (`⌘⇧L · Super+Shift+L`): el worktree aparece plegado bajo su repo. `Remove
   worktree` lo elimina.
6. Conecta otra máquina desde Settings de Herdr. En Lists los espacios se
   agrupan por máquina; en New, el botón **New space** pregunta dónde.

**Resultado:** un menú “New” que es tu historial de proyectos, más worktrees y máquinas en el mismo flujo.

**Variantes**

- `ctrl-shift-n` crea un espacio directo en la máquina actual; en macOS la app
  también ofrece `⌘N · Super+N` para lo mismo sin diálogo.
- `⌘T · Super+T` con foco en terminal crea un tab en el espacio actual; en Home abre New.
- Un proyecto offline avisa que su máquina no está disponible.

**Ojo:** las rutas de worktree remotas deben ser absolutas, `~` o empezar por `~/`.

---

# Caso 16 · Settings, temas y Home personalizado

**Objetivo:** adaptar Inbox a tu forma de trabajar.

**Antes:** cualquier agente abierto.

**Pasos**

1. `⌘⇧, · Super+Shift+,` (`cmd-shift-,`) → Settings del layout.
2. Prueba:
   - **After putting away**: `Home` vs `Next card`.
   - **Home shows**: `Default` (página), `Terminal` (shell en tu home) o un mod
     propio con `"home": true` en su `mod.json`.
   - **Sidebar shows**: Inbox vs Lists (lo mismo que `⌘⇧L · Super+Shift+L`).
3. Cambia el tema desde Settings o en `settings.json`:
   ```json
   { "theme": { "light": "catppuccin-latte", "dark": "catppuccin-mocha" } }
   ```
   Los temas extra están en `herdr-inbox/extras/themes/`; cópialos a
   `~/.config/herdr-app/themes/`.
4. Focus ring (apagado por defecto): en `layouts/herdr-t3.json`, cambia el
   `focus.color` del pane de `"background"` a `"accent"`. Se aplica al guardar.
5. Ajusta tipografía/zoom en `settings.json` (`font`, `ui_font`, `font_size`,
   `zoom`, `minimum_contrast`).

**Resultado:** Inbox se comporta como tú trabajas, y los cambios sobreviven a
las actualizaciones.

**Variantes**

- Un mod puede ser Home: pon `"home": true` en su `mod.json`.
- Panel derecho: `⌘⌥B · Super+Alt+B` lo muestra/oculta; cada espacio recuerda sus tabs.
- `⌘- · Super+-` / `⌘+ · Super++` / `⌘0 · Super+0` ajustan el zoom de la ventana (en `keys.json` global:
  `ctrl--`, `ctrl-+`, `ctrl-0`).

**Ojo:** el updater del Inbox conserva tema, pins, settled, settings y proyectos; pierde tus ediciones a mano de los archivos que sobrescribe.

---

# Caso 17 · Cerrar, actualizar y recuperarte

**Objetivo:** hacer cambios sin miedo y saber cómo volver atrás.

**Antes:** todo funcionando.

**Pasos**

1. Cierra un tab con un agente corriendo: `⌘W · Super+W` (`ctrl-alt-shift-x`) → pide
   confirmación. Un tab vacío se cierra directo.
2. Cierra un pane: `⌘⇧W · Super+Shift+W` (`ctrl-alt-x`).
3. Actualiza todo el ecosistema:
   ```sh
   cd ~/Projects/herdr-mods-setup
   ./install.sh
   ```
   y consulta el estado:
   ```sh
   ./install.sh --check
   cat ~/.local/share/herdr-mods/state.json
   ```
4. Si algo de la interfaz se rompe, usa el **escape hatch**:
   `ctrl-alt-shift-escape` deja a un lado el layout y `keys.json` actuales
   (`*.reset-<hora>`) y vuelve al layout `main` por defecto. Nada puede
   rebindearlo.
5. Recupera un respaldo de `~/.local/share/herdr-mods/backups/<fecha>/`.

**Resultado:** puedes experimentar con la certeza de que hay vuelta atrás.

**Variantes**

- Los mods recargan en caliente al guardar; no hace falta reiniciar Herdr.
- El timer diario (`systemctl --user list-timers herdr-mods-setup.timer`) hace
  lo mismo cada día.
- `./install.sh --no-update` reinstala desde los checkouts locales sin red.

**Ojo:** cerrar un espacio cierra sus terminales; los hijos con
`--outlive-parent` sobreviven. Lo que edites a mano en archivos sobrescritos por
los updaters se pierde.

---

# Caso 18 · Extras opcionales (y qué necesitan)

Los extras **no forman parte del layout** y no se instalan solos. Si quieres
cubrir el diseño completo del autor, estos son los tres:

1. **Review** (`extras/mods/review` + `extras/mods/pulls-review`)
   - Añade la pestaña Review al panel del espacio.
   - Requiere instalar ambos mods y `jin.review` (el fork de pulls.review).
   - Luego `herdr-inbox/scripts/update.sh` añade su slot al layout.
2. **Theme export para Pi** (`extras/mods/t3-theme-export`)
   - Escribe `~/.cache/herdr-app-theme.json` cuando cambian los colores de
     Herdr; la extensión de Pi lo convierte en su tema.
   - Requiere el mod en el layout (`work` column) y la extensión de Pi.
3. **asciicn wallpaper** (`extras/mods/asciicn-wallpaper`)
   - Un Home con una imagen dibujada en ASCII, con marcos y zoom.
   - En Linux, elegir imagen necesita `zenity` e ImageMagick; también puedes
     arrastrar la imagen a Home.

Instalación genérica de un extra:

```sh
cp -a ~/.local/share/herdr-mods/src/herdr-inbox/extras/mods/<extra> \
      ~/.config/herdr-app/mods/
cd ~/Projects/herdr-mods-setup && ./install.sh --no-update
```

**Ojo:** instalar un extra sin su dependencia deja la UI a medias (por ejemplo,
Review sin `jin.review`). El tutorial principal (casos 1–17) no los necesita.

---

# Apéndice A · Chuleta de atajos

| Acción | macOS | Linux |
|---|---|---|
| Home | `⌘⇧H` | `Super+Shift+H` |
| Nuevo tab (o New en Home) | `⌘T` | `Super+T` (o `ctrl-alt-c`) |
| Tab n | `⌘1…9` | `Super+1…9` (o `ctrl-alt-1…9`) |
| Siguiente agente o tab | `⌘]` | `Super+]` (o `ctrl-shift-]`) |
| Anterior agente o tab | `⌘[` | `Super+[` (o `ctrl-shift-[`) |
| Inbox ↔ Lists | `⌘⇧L` | `Super+Shift+L` |
| Filtros / agrupación / orden | `⌘K` | `Super+K` |
| Go to pane | `⌘P` | `Super+P` |
| Settle | `⌘⇧S` | `Super+Shift+S` |
| Undo | `⌘⇧Z` | `Super+Shift+Z` |
| Panel Files | `⌘⇧E` | `Super+Shift+E` |
| Panel Review | `⌘⇧G` | `Super+Shift+G` |
| Mostrar/ocultar panel | `⌘⌥B` | `Super+Alt+B` |
| Clean up | `⌘⇧R` | `Super+Shift+R` (o `ctrl-alt-r`) |
| Details | `⌘⇧B` | `Super+Shift+B` |
| Settings del layout | `⌘⇧,` | `Super+Shift+,` |
| Cerrar tab | `⌘W` | `Super+W` (o `ctrl-alt-shift-x`) |
| Cerrar pane | `⌘⇧W` | `Super+Shift+W` (o `ctrl-alt-x`) |
| Pilot | `⌘⇧K` | `Super+Shift+K` |
| Siguiente superficie del panel | `⌃Tab` | `Ctrl+Tab` |
| Anterior superficie del panel | `⌃⇧Tab` | `Ctrl+Shift+Tab` |
| Espacio n | `ctrl-1…9` | `Ctrl+1…9` (o `ctrl-alt-shift-1…9`) |
| Espacio siguiente / anterior | `ctrl-shift-pagedown/up` | `Ctrl+Shift+PageDown/PageUp` (o `ctrl-alt-shift-]/[`) |
| Nuevo espacio (nativo) | `ctrl-shift-n` | `Ctrl+Shift+N` |
| Nuevo tab (nativo) | `ctrl-shift-t` | `Ctrl+Shift+T` |
| Foco entre panes | `alt-h/j/k/l` | `Alt+H/J/K/L` |
| Zoom de pane (nativo) | `ctrl-shift-z` | `Ctrl+Shift+Z` |

# Apéndice B · Qué funciona en Linux

| Función | Estado |
|---|---|
| Cargar y dibujar todos los mods | Sí (`herdr-app check` verificado) |
| Inbox, Lists, filtros, settle/snooze/pin | Sí |
| Files: leer, buscar, copiar ruta, insertar, arrastrar | Sí |
| Files/Details: Open in, Reveal, Open with | No (macOS) |
| Mentions: listar, Neovim, copiar | Sí |
| Mentions: abrir con app por defecto, previews con `sips`, sonido | No |
| Chats: shim y hilos | Sí |
| Pilot: skills, sesiones, Plannotator, editor de terminal | Sí |
| Pilot: copiar última respuesta (`pbcopy`) | Sí, con el shim del setup |
| Pilot/Plannotator: notificaciones | Sí, con el shim `osascript` → `notify-send` |
| Mentions: sonido | No (JXA no se emula) |
| Plannotator: review/annotate/Inbox | Sí |
| Atajos `cmd-*` | Super en Linux; usa alias `ctrl-alt-*` cuando existan |

# Apéndice C · Si algo no responde

1. **¿Estoy en el layout correcto?** `⌘⇧L · Super+Shift+L` y `herdr-app status` (debe decir
   `herdr-t3`).
2. **¿La tecla llega a la app o al agente?** Haz click fuera del terminal o
   usa el botón equivalente de la UI.
3. **¿El mod cargó?** `herdr-app check ~/.config/herdr-app/mods/<mod>`.
4. **¿Hay errores de config?**
   ```sh
   ls ~/.config/herdr-app/*.error
   cat ~/.config/herdr-app/keys.error ~/.config/herdr-app/layout.error
   ```
5. **¿El shim de Chats está primero?** `which hc` debe dar
   `~/.local/share/herdr-chats/bin/hc`; si no, abre un shell nuevo o revisa el
   bloque `herdr-mods-setup` de tu `~/.bashrc`.
6. **¿Plannotator está en el PATH?** `plannotator --version`.
7. **¿Node viejo?** Pilot necesita Node 22.5+ (`node --version`).
8. **¿La ventana se rompió?** `ctrl-alt-shift-escape` y a recuperar.
9. **¿Actualizar todo?** `cd ~/Projects/herdr-mods-setup && ./install.sh`.
