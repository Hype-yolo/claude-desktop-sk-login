#!/usr/bin/env bash
set -euo pipefail

ACTION="${1:-status}"
case "$ACTION" in
  on|off|status) ;;
  *)
    echo "Usage: $0 [on|off|status]" >&2
    exit 2
    ;;
esac

if [[ -n "${CLAUDE_CONFIG_DIR:-}" ]]; then
  CFG_DIR="$CLAUDE_CONFIG_DIR"
elif [[ "$(uname -s)" == "Darwin" ]]; then
  CFG_DIR="$HOME/Library/Application Support/Claude"
else
  CFG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/Claude"
fi

CFG_FILE="$CFG_DIR/developer_settings.json"

if [[ "$ACTION" == "status" ]]; then
  echo "Config path: $CFG_FILE"
  if [[ -f "$CFG_FILE" ]]; then
    cat "$CFG_FILE"
  else
    echo "(not created yet; allowDevTools is disabled by default)"
  fi
  exit 0
fi

mkdir -p "$CFG_DIR"
if [[ -f "$CFG_FILE" ]]; then
  cp -p "$CFG_FILE" "$CFG_FILE.bak"
fi

python3 - "$CFG_FILE" "$ACTION" <<'PY'
import json, os, sys

cfg_file, action = sys.argv[1], sys.argv[2]
data = {}
if os.path.exists(cfg_file):
    with open(cfg_file, "r", encoding="utf-8") as f:
        raw = f.read().strip()
        if raw:
            loaded = json.loads(raw)
            if not isinstance(loaded, dict):
                raise SystemExit(f"Error: {cfg_file} must contain a JSON object")
            data = loaded

data["allowDevTools"] = (action == "on")
tmp = cfg_file + ".tmp"
with open(tmp, "w", encoding="utf-8") as f:
    json.dump(data, f, ensure_ascii=False, indent=2)
    f.write("\n")
os.replace(tmp, cfg_file)
print(f"Updated {cfg_file}: allowDevTools = {data['allowDevTools']}")
PY

if [[ "$ACTION" == "on" ]]; then
  echo "Done. Quit Claude Desktop completely (Cmd+Q) and relaunch, then press Option+Cmd+Shift+I."
else
  echo "Done. Quit and relaunch Claude Desktop to hide DevTools (your login session is preserved)."
fi
