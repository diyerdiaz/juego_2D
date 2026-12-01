#!/usr/bin/env bash
# Abre LULO VALLEY. Primero actualiza los recursos importados (evita la pantalla negra).
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/lulo-valley"
godot --headless --path . --import >/dev/null 2>&1 || true
exec godot --path .
