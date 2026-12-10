# herdr-mods-setup

Instalador idempotente y actualizador automático de los mods de [Herdr App](https://herdr.dev)
para este equipo.

Una sola orden deja el entorno configurado y se puede repetir sin miedo: no
duplica symlinks, no pisa atajos existentes y respalda lo que reemplaza.

## Qué instala

| Componente | Origen | Cómo queda instalado |
|---|---|---|
| Herdr Inbox | [iurysza/herdr-inbox](https://github.com/iurysza/herdr-inbox) | layout `herdr-t3` + mods `t3-*` en `~/.config/herdr-app` |
| Herdr Mentions | [iurysza/herdr-mentions](https://github.com/iurysza/herdr-mentions) | `mods/mentions` (symlink al checkout gestionado) |
| Herdr Chats | [iurysza/herdr-chats](https://github.com/iurysza/herdr-chats) | `mods/chats` + shim `hc` en el `PATH` |
| Herdr Pilot | [iurysza/herdr-pilot](https://github.com/iurysza/herdr-pilot) | `mods/pilot` (symlink) + atajos |
| Plannotator | [plannotator.ai](https://plannotator.ai/) | binario `plannotator` en `~/.local/bin` |

Los checkouts fuente viven en `~/.local/share/herdr-mods/src` (configurable con
`HERDR_MODS_SRC`). El estado y los respaldos, en `~/.local/share/herdr-mods`.

## Requisitos

- `herdr-app` instalado y, para cambiar el layout, la app abierta.
- `git`, `jq`, `rsync`, `curl`.
- Node.js 22.5 o superior (Pilot usa `node:sqlite`).
- Opcional: `gh` para consultar la última versión de Plannotator y evitar
  reinstalarlo cuando ya está al día.

## Uso

```sh
./install.sh              # instala o actualiza todo (idempotente)
./install.sh --check      # solo verifica el estado, no cambia nada
./install.sh --no-update  # reinstala desde los checkouts locales, sin git pull
./install.sh --timer      # instala/actualiza el timer diario de systemd --user
./install.sh --quiet      # solo errores (lo usa el timer)
```

Opciones útiles: `--no-switch-layout`, `--skip-plannotator`,
`--force-plannotator`, `--no-timer`.

Cada ejecución:

1. Sincroniza los checkouts gestionados con `origin/main` (`git fetch` +
   `reset --hard`).
2. Instala Mentions y Pilot como symlinks; Inbox y Chats con sus propios
   instaladores.
3. Fusiona atajos nuevos sin pisar los que ya existan.
4. Añade los directorios del shim `hc` y de `~/.local/bin` al `PATH` en
   `~/.bashrc`, `~/.zshrc` y/o `~/.config/fish/config.fish` (bloque gestionado).
5. En Linux instala dos shims en `~/.local/bin`:
   - `pbcopy` → `wl-copy` (o `xclip`/`xsel`) para el portapapeles.
   - `osascript` → `notify-send` para las notificaciones (ignora en silencio
     lo que no sabe hacer, como el sonido JXA).
6. Instala o actualiza Plannotator si hay una versión nueva.
7. Activa el layout `herdr-t3` si no lo está.
8. Verifica cada mod con `herdr-app check` y escribe el resultado en
   `~/.local/share/herdr-mods/state.json`.

Los shims solo se crean en Linux y solo si no existen o cambiaron; en macOS no
tocan nada. `pbcopy` necesita `wl-copy`, `xclip` o `xsel`, y las notificaciones
necesitan `notify-send`.

## Actualizaciones automáticas

`--timer` crea `herdr-mods-setup.timer`, que ejecuta el instalador a diario:

```sh
systemctl --user list-timers herdr-mods-setup.timer
systemctl --user start herdr-mods-setup.service   # forzar una actualización
journalctl --user -u herdr-mods-setup.service -n 50
systemctl --user disable --now herdr-mods-setup.timer  # desactivar
```

El timer ejecuta el script desde la ruta actual del repositorio: si mueves el
repo, vuelve a ejecutar `./install.sh --timer`. Corre mientras tu sesión de
usuario esté activa (no hace falta `loginctl enable-linger` en un escritorio).

Como los checkouts se enlazan por symlink, los cambios de Mentions/Pilot se ven
en caliente; Inbox/Chats se recopian en cada pasada.

## Idempotencia, respaldos y recuperación

- Repetir el script no cambia nada si todo está al día (mismos hashes en
  `keys.json` y en el layout).
- Antes de reemplazar algo que no es suyo, se copia a
  `~/.local/share/herdr-mods/backups/<fecha>/` (se conservan los 10 últimos).
- Un lock (`flock`) impide dos ejecuciones simultáneas.
- Para deshacer: desactiva el timer, borra los symlinks `mods/mentions` y
  `mods/pilot`, desinstala los mods `t3-*`/`chats` y restaura el respaldo de
  `keys.json`/`layouts/` que corresponda.

## Estructura

```text
install.sh   instalador/actualizador idempotente
tutorial.md  tutorial de uso: 17 flujos completos + extras, chuleta y diagnóstico
README.md    este documento
```

Empieza por [tutorial.md](tutorial.md) si quieres aprender el ecosistema a base
de ejemplos de 0 a 1.

## Notas

- Los mods están pensados originalmente para macOS: algunas acciones concretas
  usan `open`/`sips`. En Linux el resto (paneles, navegación, atajos y
  verificación `herdr-app check`) funciona, y los shims cubren portapapeles y
  notificaciones. El Apéndice B del tutorial resume qué sí y qué no.
- Ojo: un shim `osascript`/`pbcopy` en el `PATH` puede confundir a programas que
  detectan macOS por la presencia de esos binarios. Aquí solo se crean en
  Linux, donde no existen de forma nativa.
- Plannotator se instala desde el instalador oficial de
  `https://plannotator.ai/install.sh`, nunca desde una copia propia.
