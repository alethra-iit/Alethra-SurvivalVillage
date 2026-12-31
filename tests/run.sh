#!/usr/bin/env bash
# Pakai: tests/run.sh /path/ke/godot
set -uo pipefail
G="${1:-godot}"
LOG=$(mktemp)
fail=0
# Di checkout baru (tanpa .godot/) autoload di-parse sebelum gambar selesai di-import,
# jadi import pertama selalu memunculkan SCRIPT ERROR palsu. Log yang diperiksa mulai
# dari import kedua; error sungguhan tetap muncul di situ.
"$G" --headless --path . --import
"$G" --headless --path . --import 2>&1 | tee "$LOG"
for t in smoke smoke_menu smoke_inventory smoke_character smoke_combat smoke_craft smoke_farming smoke_buildings smoke_village smoke_defense smoke_quest smoke_skill smoke_time smoke_world smoke_diplo smoke_story smoke_media smoke_stage18 smoke_depth smoke_path smoke_trees smoke_monster smoke_action smoke_house smoke_move smoke_workshop smoke_pens smoke_towers smoke_stations smoke_placement smoke_palisade smoke_gate smoke_market smoke_chest; do
	timeout 120 "$G" --headless --path . res://tests/$t.tscn 2>&1 | tee -a "$LOG" || fail=1
done
[ $fail -eq 0 ] && grep -q "SMOKE OK" "$LOG" && grep -q "SMOKE MENU OK" "$LOG" && grep -q "SMOKE INVENTORY OK" "$LOG" && grep -q "SMOKE CHARACTER OK" "$LOG" && grep -q "SMOKE COMBAT OK" "$LOG" && grep -q "SMOKE CRAFT OK" "$LOG" && grep -q "SMOKE FARMING OK" "$LOG" && grep -q "SMOKE BUILDINGS OK" "$LOG" && grep -q "SMOKE VILLAGE OK" "$LOG" && grep -q "SMOKE DEFENSE OK" "$LOG" && grep -q "SMOKE QUEST OK" "$LOG" && grep -q "SMOKE SKILL OK" "$LOG" && grep -q "SMOKE TIME OK" "$LOG" && grep -q "SMOKE WORLD OK" "$LOG" && grep -q "SMOKE DIPLO OK" "$LOG" && grep -q "SMOKE STORY OK" "$LOG" && grep -q "SMOKE MEDIA OK" "$LOG" && grep -q "SMOKE STAGE18 OK" "$LOG" && grep -q "SMOKE DEPTH OK" "$LOG" && grep -q "SMOKE PATH OK" "$LOG" && grep -q "SMOKE TREES OK" "$LOG" && grep -q "SMOKE MONSTER OK" "$LOG" && grep -q "SMOKE ACTION OK" "$LOG" && grep -q "SMOKE HOUSE OK" "$LOG" && grep -q "SMOKE MOVE OK" "$LOG" && grep -q "SMOKE WORKSHOP OK" "$LOG" && grep -q "SMOKE PENS OK" "$LOG" && grep -q "SMOKE TOWERS OK" "$LOG" && grep -q "SMOKE STATIONS OK" "$LOG" && grep -q "SMOKE PLACEMENT OK" "$LOG" && grep -q "SMOKE PALISADE OK" "$LOG" && grep -q "SMOKE GATE OK" "$LOG" && grep -q "SMOKE MARKET OK" "$LOG" && grep -q "SMOKE CHEST OK" "$LOG" && ! grep -qE "SCRIPT ERROR|Parse Error|^ERROR:" "$LOG"
