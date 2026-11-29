#!/usr/bin/env bash
# Builds the web version into build/web. Pass --serve to also open it on
# http://localhost:8790 (a gamepad wakes up on its first button press).
set -euo pipefail
cd "$(dirname "$0")"

GODOT="${GODOT:-godot}"
mkdir -p build/web
"$GODOT" --headless --path . --import
"$GODOT" --headless --path . --export-release Web build/web/index.html
echo "Built build/web"

if [[ "${1:-}" == "--serve" ]]; then
	python -m http.server 8790 --directory build/web
fi
