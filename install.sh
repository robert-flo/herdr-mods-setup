#!/usr/bin/env bash
# herdr-mods-setup: instala y mantiene actualizados los mods de Herdr App.
#
# Idempotente: cada ejecución deja el sistema en el mismo estado deseado.
# Nunca borra configuración personal: lo que no es suyo se mueve a respaldo.
set -euo pipefail

VERSION="0.1.0"
HOME_DIR="${HOME:?HOME no está definido}"
APP_HOME="${HERDR_APP_HOME:-$HOME_DIR/.config/herdr-app}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STATE_HOME="${HERDR_MODS_STATE:-$HOME_DIR/.local/share/herdr-mods}"
SRC_DIR="${HERDR_MODS_SRC:-$STATE_HOME/src}"
BACKUP_DIR="$STATE_HOME/backups"
RUN_ID="$(date +%Y%m%d-%H%M%S)"
PLANNOTATOR_URL="https://plannotator.ai/install.sh"

DO_UPDATE=1
DO_SWITCH_LAYOUT=1
DO_PLANNOTATOR=1
FORCE_PLANNOTATOR=0
INSTALL_TIMER=0
QUIET=0
CHECK_ONLY=0

log() { [ "$QUIET" = 1 ] || printf '%s\n' "$*"; }
warn() { printf '%s\n' "$*" >&2; }
die() { warn "error: $*"; exit 1; }

usage() {
  cat <<'EOF'
Uso: ./install.sh [opciones]

Instala o actualiza Herdr Inbox, Mentions, Chats, Pilot y Plannotator en
Herdr App. Sin opciones equivale a --update.

Opciones:
  --check              Solo verifica el estado; no cambia nada.
  --no-update          No hacer git fetch/pull de los checkouts gestionados.
  --no-switch-layout   No activar el layout herdr-t3.
  --skip-plannotator   No instalar/actualizar Plannotator.
  --force-plannotator  Reinstalar Plannotator aunque ya esté al día.
  --timer              Instalar/actualizar el timer diario de systemd --user.
  --no-timer           No tocar el timer (lo usa el propio timer).
  --quiet              Solo errores.
  -h, --help           Esta ayuda.

Variables de entorno:
  HERDR_APP_HOME    Config de Herdr App (por defecto ~/.config/herdr-app)
  HERDR_MODS_SRC    Checkouts gestionados (~/.local/share/herdr-mods/src)
  HERDR_MODS_STATE  Estado y respaldos (~/.local/share/herdr-mods)
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --check) CHECK_ONLY=1 ;;
    --no-update) DO_UPDATE=0 ;;
    --no-switch-layout) DO_SWITCH_LAYOUT=0 ;;
    --skip-plannotator) DO_PLANNOTATOR=0 ;;
    --force-plannotator) FORCE_PLANNOTATOR=1 ;;
    --timer) INSTALL_TIMER=1 ;;
    --no-timer) INSTALL_TIMER=0 ;;
    --quiet) QUIET=1 ;;
    -h|--help) usage; exit 0 ;;
    *) warn "opción desconocida: $1"; usage >&2; exit 2 ;;
  esac
  shift
done

# --- utilidades -------------------------------------------------------------

require() {
  for c in "$@"; do
    command -v "$c" >/dev/null 2>&1 || die "falta el comando '$c'"
  done
}

# Respaldo único por ejecución, conservando la ruta relativa a $HOME.
backup_path() {
  [ -e "$1" ] || [ -L "$1" ] || return 0
  case "$1" in
    "$HOME_DIR"/*) rel="${1#"$HOME_DIR"/}" ;;
    *) rel="$(printf '%s' "$1" | sed 's|^/||; s|/|_|g')" ;;
  esac
  dest="$BACKUP_DIR/$RUN_ID/$rel"
  [ ! -e "$dest" ] || return 0
  mkdir -p "$(dirname "$dest")"
  cp -a "$1" "$dest"
  log "  respaldo: $1 -> $dest"
}

prune_backups() {
  [ -d "$BACKUP_DIR" ] || return 0
  # Conserva los 10 respaldos más recientes.
  find "$BACKUP_DIR" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>/dev/null |
    sort -r | tail -n +11 | while IFS= read -r old; do
      [ -n "$old" ] && rm -rf "$BACKUP_DIR/${old:?}"
    done
}

lock() {
  mkdir -p "$STATE_HOME"
  if command -v flock >/dev/null 2>&1; then
    exec 9>"$STATE_HOME/.lock"
    flock -n 9 || die "otra ejecución de herdr-mods-setup está en curso"
  else
    mkdir "$STATE_HOME/.lockdir" 2>/dev/null || die "otra ejecución en curso"
    trap 'rmdir "$STATE_HOME/.lockdir" 2>/dev/null || true' EXIT
  fi
}

# Sincroniza un checkout gestionado con origin/main.
sync_repo() {
  name="$1" url="$2"
  dir="$SRC_DIR/$name"
  if [ -d "$dir/.git" ]; then
    if [ "$DO_UPDATE" = 1 ]; then
      if git -C "$dir" fetch --depth 1 origin main --quiet &&
         git -C "$dir" reset --hard --quiet FETCH_HEAD; then
        :
      else
        warn "  no pude actualizar $name (¿sin red?); uso el checkout local"
      fi
    fi
  else
    mkdir -p "$SRC_DIR"
    [ "$QUIET" = 1 ] || printf '%s\n' "  clonando $name..." >&2
    git clone --depth 1 "$url" "$dir" --quiet
  fi
  git -C "$dir" rev-parse --short HEAD
}

# Symlink idempotente; aparta a respaldo lo que no sea el symlink esperado.
ensure_symlink() {
  target="$1" link="$2"
  want="$(readlink -f "$target")"
  if [ -L "$link" ] && [ "$(readlink -f "$link" 2>/dev/null || true)" = "$want" ]; then
    return 0
  fi
  if [ -e "$link" ] || [ -L "$link" ]; then
    backup_path "$link"
    rm -rf "$link"
  fi
  mkdir -p "$(dirname "$link")"
  ln -s "$target" "$link"
  log "  enlazado: $link -> $target"
}

# Fusiona atajos nuevos sin pisar los existentes. Solo escribe si cambia.
merge_keys() {
  file="$1" extra="$2"
  [ -f "$file" ] || { mkdir -p "$(dirname "$file")"; printf '{}\n' > "$file"; }
  jq -e 'type == "object"' "$file" >/dev/null 2>&1 || die "JSON inválido: $file"
  tmp="$(mktemp)"
  jq --slurpfile add "$extra" '
    reduce ($add[0] | to_entries[]) as $s (.;
      (.[$s.key] // {}) as $cur
      | .[$s.key] = ($cur + ($s.value | with_entries(. as $e | select($cur | has($e.key) | not))))
    )
  ' "$file" > "$tmp"
  if cmp -s <(jq -S . "$file") <(jq -S . "$tmp"); then
    rm -f "$tmp"
    return 0
  fi
  backup_path "$file"
  chmod --reference="$file" "$tmp" 2>/dev/null || true
  mv "$tmp" "$file"
  log "  atajos fusionados: $file"
}

# Bloque gestionado de PATH en los rc de los shells presentes.
# El shim de hc va primero; ~/.local/bin trae los shims de pbcopy/osascript.
PATH_DIRS=("$HOME_DIR/.local/share/herdr-chats/bin" "$HOME_DIR/.local/bin")
install_shell_path() {
  env_dir="$HOME_DIR/.config/herdr-mods-setup"
  mkdir -p "$env_dir"
  {
    echo "# Generado por herdr-mods-setup. No editar a mano."
    for d in "${PATH_DIRS[@]}"; do
      cat <<EOF
case ":\$PATH:" in
  *":$d:"*) ;;
  *) export PATH="$d:\$PATH" ;;
esac
EOF
    done
  } > "$env_dir/env.sh"
  {
    echo "# Generado por herdr-mods-setup. No editar a mano."
    for d in "${PATH_DIRS[@]}"; do
      cat <<EOF
if not contains -- "$d" \$PATH
    set -gx PATH "$d" \$PATH
end
EOF
    done
  } > "$env_dir/env.fish"

  begin="# >>> herdr-mods-setup >>>"
  end="# <<< herdr-mods-setup <<<"
  for rc in "$HOME_DIR/.bashrc" "$HOME_DIR/.zshrc"; do
    [ -f "$rc" ] || continue
    if grep -qF "$begin" "$rc"; then
      continue
    fi
    backup_path "$rc"
    {
      printf '\n%s\n' "$begin"
      printf '[ -f "%s/env.sh" ] && . "%s/env.sh"\n' "$env_dir" "$env_dir"
      printf '%s\n' "$end"
    } >> "$rc"
    log "  PATH añadido a $rc"
  done
  fishrc="$HOME_DIR/.config/fish/config.fish"
  if [ -f "$fishrc" ] && ! grep -qF "$begin" "$fishrc"; then
    backup_path "$fishrc"
    {
      printf '\n%s\n' "$begin"
      printf 'test -f "%s/env.fish"; and source "%s/env.fish"\n' "$env_dir" "$env_dir"
      printf '%s\n' "$end"
    } >> "$fishrc"
    log "  PATH añadido a $fishrc"
  fi
}

# Escribe un shim ejecutable solo si cambió (idempotente). Lee el contenido de stdin.
write_shim() {
  path="$1" mode="$2"
  tmp="$(mktemp)"
  cat > "$tmp"
  chmod "$mode" "$tmp"
  if [ -f "$path" ] && cmp -s "$tmp" "$path"; then
    rm -f "$tmp"
    return 0
  fi
  backup_path "$path"
  mkdir -p "$(dirname "$path")"
  mv "$tmp" "$path"
  log "  shim instalado: $path"
}

# En Linux, los mods llaman a binarios de macOS. Dos shims bastan para lo común:
# pbcopy (portapapeles) y osascript (solo notificaciones).
install_linux_shims() {
  [ "$(uname -s)" = "Linux" ] || return 0
  log "== Shims de Linux (pbcopy, osascript)"
  bin="$HOME_DIR/.local/bin"

  write_shim "$bin/pbcopy" 755 <<'SHIM'
#!/usr/bin/env bash
# pbcopy para Linux: stdin al portapapeles (Wayland o X11).
set -eu
if command -v wl-copy >/dev/null 2>&1; then exec wl-copy "$@"; fi
if command -v xclip  >/dev/null 2>&1; then exec xclip -selection clipboard "$@"; fi
if command -v xsel   >/dev/null 2>&1; then exec xsel --clipboard --input "$@"; fi
echo "pbcopy: no hay wl-copy, xclip ni xsel" >&2
exit 1
SHIM

  write_shim "$bin/osascript" 755 <<'SHIM'
#!/usr/bin/env bash
# osascript mínimo para Linux: "display notification" vía notify-send.
# Ignora en silencio lo que no puede hacer (p. ej. JXA para sonido).
set -u
script=""
while [ $# -gt 0 ]; do
  case "$1" in
    -e) script+="${2:-}"$'\n'; shift 2 ;;
    -l) shift 2 ;;
    *) shift ;;
  esac
done
if [[ $script =~ display[[:space:]]+notification[[:space:]]+\"(([^\"\\]|\\.)*)\"[[:space:]]+with[[:space:]]+title[[:space:]]+\"(([^\"\\]|\\.)*)\" ]]; then
  body=${BASH_REMATCH[1]}; title=${BASH_REMATCH[3]}
  body=$(printf '%s' "$body" | sed 's/\\"/"/g; s/\\\\/\\/g')
  title=$(printf '%s' "$title" | sed 's/\\"/"/g; s/\\\\/\\/g')
  command -v notify-send >/dev/null 2>&1 && notify-send --app-name=Herdr "$title" "$body"
fi
exit 0
SHIM
}

# --- instaladores -----------------------------------------------------------

REPO_NAMES=(herdr-inbox herdr-mentions herdr-chats herdr-pilot)
declare -A REPO_COMMITS=()

sync_repos() {
  log "== Sincronizando checkouts gestionados"
  for name in "${REPO_NAMES[@]}"; do
    commit="$(sync_repo "$name" "https://github.com/iurysza/$name.git")"
    REPO_COMMITS[$name]="$commit"
    log "  $name @ $commit"
  done
}

install_mentions() {
  log "== Herdr Mentions"
  ensure_symlink "$SRC_DIR/herdr-mentions/mod/mentions" "$APP_HOME/mods/mentions"
  extra="$(mktemp)"
  # Solo claves que no choquen con Inbox (cmd-2 ya lo usa Inbox para tab 2).
  cat > "$extra" <<'EOF'
{
  "mod:mentions": {
    "cmd-t": "t3-chrome.surface-menu",
    "cmd-w": "t3-tabs.panel-close-surface",
    "ctrl-tab": "t3-tabs.panel-next",
    "ctrl-shift-tab": "t3-tabs.panel-prev"
  }
}
EOF
  merge_keys "$APP_HOME/keys.json" "$extra"
  rm -f "$extra"
}

install_chats() {
  log "== Herdr Chats"
  if ! "$SRC_DIR/herdr-chats/scripts/install.sh"; then
    warn "  el instalador de Chats devolvió error (el mod pudo quedar copiado); sigo"
  fi
  install_shell_path
}

install_pilot() {
  log "== Herdr Pilot"
  ensure_symlink "$SRC_DIR/herdr-pilot/mod/pilot" "$APP_HOME/mods/pilot"
  extra="$(mktemp)"
  cat > "$extra" <<'EOF'
{
  "global": { "cmd-shift-k": "mod.open:pilot" },
  "layout:herdr-t3": { "cmd-shift-k": "mod.open:pilot" },
  "mod:pilot": {
    "escape": "pilot.back",
    "tab": "pilot.tab-next",
    "shift-tab": "pilot.tab-prev",
    "cmd-w": "overlay.close",
    "cmd-shift-w": "overlay.close"
  }
}
EOF
  merge_keys "$APP_HOME/keys.json" "$extra"
  rm -f "$extra"
}

install_plannotator() {
  log "== Plannotator"
  if [ "$FORCE_PLANNOTATOR" = 0 ] && command -v plannotator >/dev/null 2>&1; then
    current="$(plannotator --version 2>/dev/null | grep -oE 'v?[0-9]+\.[0-9]+\.[0-9]+' | head -n1 || true)"
    latest="$(gh api repos/backnotprop/plannotator/releases/latest --jq .tag_name 2>/dev/null || true)"
    current="${current#v}"; latest="${latest#v}"
    if [ -n "$current" ] && [ "$current" = "$latest" ]; then
      log "  ya está al día ($current)"
      return 0
    fi
  fi
  script="$STATE_HOME/cache/install-plannotator.sh"
  mkdir -p "$(dirname "$script")"
  if ! curl -fsSL "$PLANNOTATOR_URL" -o "$script"; then
    warn "  no pude descargar el instalador de Plannotator; sigo con el resto"
    return 0
  fi
  if ! bash "$script" --non-interactive; then
    warn "  el instalador de Plannotator falló; sigo con el resto"
  fi
}

install_inbox() {
  log "== Herdr Inbox"
  backup_path "$APP_HOME/keys.json"
  backup_path "$APP_HOME/layouts/herdr-t3.json"
  "$SRC_DIR/herdr-inbox/scripts/update.sh"
}

switch_layout() {
  [ "$DO_SWITCH_LAYOUT" = 1 ] || return 0
  [ -S "$APP_HOME/herdr-app.sock" ] || { warn "  Herdr App no está abierto; no cambio el layout."; return 0; }
  current="$(jq -r '.layout // empty' "$APP_HOME/shared.json" 2>/dev/null || true)"
  if [ "$current" = "herdr-t3" ]; then
    log "  layout herdr-t3 ya activo"
    return 0
  fi
  log "  activando layout herdr-t3 (actual: ${current:-?})"
  herdr-app "do" layout.switch --name herdr-t3
}

install_timer() {
  [ "$INSTALL_TIMER" = 1 ] || return 0
  log "== Timer de actualización diaria"
  units="$HOME_DIR/.config/systemd/user"
  mkdir -p "$units"
  cat > "$units/herdr-mods-setup.service" <<EOF
[Unit]
Description=Actualiza los mods de Herdr App (Inbox, Mentions, Chats, Pilot, Plannotator)

[Service]
Type=oneshot
WorkingDirectory=$ROOT_DIR
ExecStart=/bin/bash $ROOT_DIR/install.sh --quiet --no-timer
TimeoutStartSec=1h
EOF
  cat > "$units/herdr-mods-setup.timer" <<'EOF'
[Unit]
Description=Actualización diaria de los mods de Herdr App

[Timer]
OnCalendar=daily
Persistent=true
RandomizedDelaySec=30m

[Install]
WantedBy=timers.target
EOF
  systemctl --user daemon-reload
  systemctl --user enable --now herdr-mods-setup.timer
  log "  timer activo: $(systemctl --user is-active herdr-mods-setup.timer 2>/dev/null || echo '?')"
}

# --- verificación -----------------------------------------------------------

CHECK_FAILURES=()
check_mod() {
  name="$1"
  folder="$APP_HOME/mods/$name"
  if [ ! -f "$folder/main.js" ]; then
    CHECK_FAILURES+=("$name: no instalado")
    warn "  FALLO $name: no instalado"
    return
  fi
  out="$(mktemp)"
  if herdr-app check "$folder" >"$out" 2>&1; then
    log "  ok $name"
  else
    CHECK_FAILURES+=("$name")
    warn "  FALLO $name:"
    sed 's/^/    /' "$out" >&2
  fi
  rm -f "$out"
}

verify() {
  log "== Verificación"
  check_mod mentions
  check_mod chats
  check_mod pilot
  for m in t3-tabs t3-inbox t3-chrome; do check_mod "$m"; done
  if [ -f "$APP_HOME/keys.error" ]; then
    CHECK_FAILURES+=("keys.json")
    warn "  FALLO keys.json:"
    sed 's/^/    /' "$APP_HOME/keys.error" >&2
  fi
  if [ -f "$APP_HOME/layout.error" ]; then
    CHECK_FAILURES+=("layout")
    warn "  FALLO layout:"
    sed 's/^/    /' "$APP_HOME/layout.error" >&2
  fi
}

write_state() {
  mkdir -p "$STATE_HOME"
  jq -n \
    --arg installed_at "$(date -Is)" \
    --arg version "$VERSION" \
    --arg app_home "$APP_HOME" \
    --arg src "$SRC_DIR" \
    --arg inbox "${REPO_COMMITS[herdr-inbox]:-}" \
    --arg mentions "${REPO_COMMITS[herdr-mentions]:-}" \
    --arg chats "${REPO_COMMITS[herdr-chats]:-}" \
    --arg pilot "${REPO_COMMITS[herdr-pilot]:-}" \
    --arg layout "$(jq -r '.layout // ""' "$APP_HOME/shared.json" 2>/dev/null || true)" \
    --argjson failures "$(printf '%s\n' "${CHECK_FAILURES[@]+"${CHECK_FAILURES[@]}"}" | jq -R . | jq -s 'map(select(. != ""))')" \
    '{version:$version, updated_at:$installed_at, app_home:$app_home, src:$src,
      repos:{inbox:$inbox, mentions:$mentions, chats:$chats, pilot:$pilot},
      layout:$layout, check_failures:$failures}' > "$STATE_HOME/state.json.tmp"
  mv "$STATE_HOME/state.json.tmp" "$STATE_HOME/state.json"
}

summary() {
  log ""
  log "Resumen:"
  log "  Inbox     ${REPO_COMMITS[herdr-inbox]:-?}"
  log "  Mentions  ${REPO_COMMITS[herdr-mentions]:-?}"
  log "  Chats     ${REPO_COMMITS[herdr-chats]:-?}"
  log "  Pilot     ${REPO_COMMITS[herdr-pilot]:-?}"
  log "  Estado    $STATE_HOME/state.json"
  if [ "${#CHECK_FAILURES[@]}" -gt 0 ]; then
    warn "  Verificación con fallos: ${CHECK_FAILURES[*]}"
    return 1
  fi
  log "  Verificación ok"
}

read_local_commits() {
  for name in "${REPO_NAMES[@]}"; do
    REPO_COMMITS[$name]="$(git -C "$SRC_DIR/$name" rev-parse --short HEAD 2>/dev/null || true)"
  done
}

# --- principal --------------------------------------------------------------

main() {
  require git jq rsync curl
  lock

  if [ "$CHECK_ONLY" = 1 ]; then
    log "== Modo verificación (sin cambios)"
    read_local_commits
    verify
    summary || exit 1
    exit 0
  fi

  [ -d "$APP_HOME" ] || die "no existe la config de Herdr App en $APP_HOME"
  command -v herdr-app >/dev/null 2>&1 || die "falta herdr-app"

  # Estado previo, para el resumen cuando no se sincronizan repos.
  [ "$DO_UPDATE" = 1 ] || read_local_commits

  sync_repos
  install_mentions
  install_chats
  install_pilot
  install_linux_shims
  [ "$DO_PLANNOTATOR" = 0 ] || install_plannotator
  install_inbox
  switch_layout
  install_timer
  prune_backups

  verify
  write_state
  summary
}

main "$@"
