#!/bin/sh
# Blackout and Mark here from a key, and saved key values that must stay put. Needs build/sim.
sim=${SIM:-build/sim}; fails=0; n=0
tmp=${TMPDIR:-/tmp}/blackout_keys.$$
mkdir -p "$tmp"
trap 'rm -rf "$tmp"' EXIT
px() {
	python3 - "$1" <<'PY'
import sys
b = open(sys.argv[1], "rb").read()
i = (40 * 240 + 20) * 2
print("%04x" % (b[i] | b[i + 1] << 8))
PY
}
shot() { SIM_FLASH=/nonexistent SIM_POKE="${2:-}" $sim "$1" "$tmp/s.rgb565" >/dev/null; px "$tmp/s.rgb565"; }
say() { SIM_FLASH=/nonexistent SIM_POKE="${2:-}" $sim "$1" "$tmp/s.rgb565" | tr -d '\n'; }
dump() { export SIM_DUMP="$2"; SIM_FLASH=/nonexistent SIM_POKE="$3" $sim "$1" "$tmp/s.rgb565" | tr '\n' ' ' | sed 's/ $//'; unset SIM_DUMP; }
check() { n=$((n+1)); if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got $2, want $3"; fails=$((fails+1)); fi; }
light=$(shot 'theme:3')
dark=$(shot 'theme:3 blackout')
n=$((n+1)); if [ "$light" != "$dark" ]; then echo "ok   Blackout changes the Light theme"; else echo "FAIL Blackout changes the Light theme: still $light"; fails=$((fails+1)); fi
check "Blackout leaves the saved theme" "$(dump 'theme:3 blackout' x188 'x254=3')" "x188=3"
check "Blackout again restores the Light theme" "$(shot 'theme:3 blackout blackout')" "$light"
P="v0=0,x254=3"
check "SK1 press Blackout" "$(shot 'theme:3 sk1' "$P,x219=17")" "$dark"
check "SK1 hold Blackout" "$(shot 'theme:3 hold:sk1' "$P,x220=18")" "$dark"
check "SK2 hold Blackout" "$(shot 'theme:3 hold:sk2' "$P,x221=18")" "$dark"
check "P1 hold Blackout" "$(shot 'theme:3 hold:p1' "$P,x222=17")" "$dark"
check "P2 hold Blackout" "$(shot 'theme:3 hold:p2' "$P,x223=17")" "$dark"
check "PTT B stays 17 on SK1 hold" "$(dump 't:20' x220 "$P,x220=17")" "x220=17"
check "SK2 press list is unchanged" "$(dump 't:20' x206 "$P,x206=6")" "x206=6"
check "Mark here with no fix saves nothing" "$(say 'sk1 wpn' "$P,x219=18")" "0|"
check "Mark here saves the GPS position" "$(say 'gps sk1 wpn' "$P,x219=18")" "1|Mark 1|"
check "SK1 hold Mark here" "$(say 'gps hold:sk1 wpn' "$P,x220=19")" "1|Mark 1|"
check "P2 hold Mark here" "$(say 'gps hold:p2 wpn' "$P,x223=18")" "1|Mark 1|"
echo "$n checks, $fails failed"
[ "$fails" -eq 0 ]
