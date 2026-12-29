#!/bin/sh
# Flashlight: P2 next colour, P1 previous (white, red, green); the colour stays until power off;
# APRS+ red does not recolour red or green; any other key ends the light. Needs build/sim.
sim=${SIM:-build/sim}; fails=0; n=0
tmp=${TMPDIR:-/tmp}/light_test.$$
mkdir -p "$tmp"
trap 'rm -rf "$tmp"' EXIT
px() {	# centre pixel of the 240x320 RGB565 dump, as 4 hex digits
	python3 - "$1" <<'PY'
import sys
b = open(sys.argv[1], "rb").read()
i = (160 * 240 + 120) * 2
print("%04x" % (b[i] | b[i + 1] << 8))
PY
}
shot() { SIM_FLASH=/nonexistent $sim "$1" "$tmp/s.rgb565" >/dev/null; px "$tmp/s.rgb565"; }
check() { n=$((n+1)); if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got $2, want $3"; fails=$((fails+1)); fi; }
W=ffff; R=f800; G=07e0
check "opens white" "$(shot 'open:228')" "$W"
check "P2: red" "$(shot 'open:228 p2')" "$R"
check "P2 again: green" "$(shot 'open:228 p2 p2')" "$G"
check "P2 again: white" "$(shot 'open:228 p2 p2 p2')" "$W"
check "P1 from white: green" "$(shot 'open:228 p1')" "$G"
check "P1 from green: red" "$(shot 'open:228 p1 p1')" "$R"
check "P1 from red: white" "$(shot 'open:228 p1 p1 p1')" "$W"
check "colour kept after close" "$(shot 'open:228 p2 back open:228')" "$R"
got=$(shot 'open:228 p2 back')
n=$((n+1)); if [ "$got" != "$R" ] && [ "$got" != "$W" ] && [ "$got" != "$G" ]; then echo "ok   Back leaves the torch"; else echo "FAIL Back leaves the torch: centre still $got"; fails=$((fails+1)); fi
check "OK ends the light" "$(shot 'open:228 p2 ok')" "$(shot 'open:18')"
got=$(shot 'open:228 p2 up')
n=$((n+1)); if [ "$got" != "$R" ] && [ "$got" != "$W" ] && [ "$got" != "$G" ]; then echo "ok   Up ends the light"; else echo "FAIL Up ends the light: centre still $got"; fails=$((fails+1)); fi
check "APRS+ red: red stays red" "$(shot 'theme:14 open:228 p2')" "$R"
check "APRS+ red: green stays green" "$(shot 'theme:14 open:228 p2 p2')" "$G"
echo "$n checks, $fails failed"
[ "$fails" -eq 0 ]
