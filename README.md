# herdr-mods-setup

Instalador idempotente y actualizador automático de los mods de [Herdr App](https://herdr.dev)
para este equipo.

## Qué instala

| Componente | Origen | Cómo queda instalado |
|---|---|---|
| Herdr Inbox | [iurysza/herdr-inbox](https://github.com/iurysza/herdr-inbox) | layout `herdr-t3` + mods `t3-*` |
| Herdr Mentions | [iurysza/herdr-mentions](https://github.com/iurysza/herdr-mentions) | `mods/mentions` (symlink al checkout gestionado) |
| Herdr Chats | [iurysza/herdr-chats](https://github.com/iurysza/herdr-chats) | `mods/chats` + shim `hc` en el `PATH` |
| Herdr Pilot | [iurysza/herdr-pilot](https://github.com/iurysza/herdr-pilot) | `mods/pilot` (symlink) + atajos |
| Plannotator | [plannotator.ai](https://plannotator.ai/) | binario `plannotator` en `~/.local/bin` |

## Uso

```sh
./install.sh              # instala o actualiza todo (idempotente)
./install.sh --check      # solo verifica el estado
./install.sh --no-update  # reinstala desde los checkouts locales sin hacer git pull
./install.sh --timer      # instala un timer de systemd para actualizar a diario
```

Cada ejecución:

1. Sincroniza los checkouts gestionados en `~/.local/share/herdr-mods/src`.
2. Reinstala los mods sin duplicar symlinks ni entradas de configuración.
3. Fusiona los atajos nuevos sin pisar los que ya existan.
4. Respalda `keys.json` / layouts antes de tocarlos.
5. Verifica cada mod con `herdr-app check` y escribe un estado en
   `~/.local/share/herdr-mods/state.json`.

Los checkouts y respaldos viven fuera de este repo. Nada del script borra
configuración personal: si un destino no es suyo, lo mueve a respaldo antes de
reemplazarlo.
