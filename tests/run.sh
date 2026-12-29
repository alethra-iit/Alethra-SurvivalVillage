#!/usr/bin/env bash
set -uo pipefail
G="${1:-godot}"
LOG=$(mktemp)
fail=0
"$G" --headless --path . --import 2>&1 | tee "$LOG"
for t in smoke smoke_menu smoke_inv smoke_character smoke_combat smoke_stage6 smoke_stage7 smoke_stage8; do
	timeout 120 "$G" --headless --path . res://tests/$t.tscn 2>&1 | tee -a "$LOG" || fail=1
done
[ $fail -eq 0 ] && grep -q "SMOKE OK" "$LOG" && grep -q "SMOKE MENU OK" "$LOG" && grep -q "SMOKE INV OK" "$LOG" && grep -q "SMOKE CHARACTER OK" "$LOG" && grep -q "SMOKE COMBAT OK" "$LOG" && grep -q "SMOKE STAGE6 OK" "$LOG" && grep -q "SMOKE STAGE7 OK" "$LOG" && grep -q "SMOKE STAGE8 OK" "$LOG" && ! grep -qE "SCRIPT ERROR|Parse Error|^ERROR:" "$LOG"
