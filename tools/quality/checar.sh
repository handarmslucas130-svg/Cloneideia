#!/usr/bin/env bash
set -e
GODOT="${GODOT:-/tmp/godot/Godot_v4.4.1-stable_linux.x86_64}"
"$GODOT" --headless --path . --import >/tmp/checar_import.log 2>&1
if grep -qi "error" /tmp/checar_import.log | grep -v fontconfig; then
  cat /tmp/checar_import.log
  exit 1
fi
timeout 30 "$GODOT" --headless --path . --quit-after 6 >/tmp/checar_run.log 2>&1
echo "checagem ok"
