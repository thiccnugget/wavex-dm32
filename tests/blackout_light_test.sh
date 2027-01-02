#!/bin/sh
# The flashlight in Blackout: dim red whatever colour was chosen, never white. Needs build/sim.
sim=${SIM:-build/sim}; fails=0; n=0
tmp=${TMPDIR:-/tmp}/blackout_light.$$
mkdir -p "$tmp"
trap 'rm -rf "$tmp"' EXIT
px() {	# centre pixel of the 240x320 RGB565 dump, as red green blue
	python3 - "$1" <<'PY'
import sys
b = open(sys.argv[1], "rb").read()
i = (160 * 240 + 120) * 2
c = b[i] | b[i + 1] << 8
print(c >> 11, c >> 5 & 63, c & 31)
PY
}
shot() { SIM_FLASH=/nonexistent SIM_POKE="v0=0,x254=3,x221=18" $sim "$1" "$tmp/s.rgb565" >/dev/null; px "$tmp/s.rgb565"; }	# SK2 hold: Blackout
check() { n=$((n+1)); if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got $2, want $3"; fails=$((fails+1)); fi; }
H="hold:sk2 t:300"; D="$H holdback"		# Blackout on; the keys unlocked, Blackout stays
dim=$(shot "$D open:228")
n=$((n+1)); set -- $dim; if [ "$1" -ge 10 ] && [ "$1" -le 20 ] && [ "$2$3" = 00 ]; then echo "ok   Blackout: dim red ($dim)"; else echo "FAIL Blackout: dim red: got $dim"; fails=$((fails+1)); fi
check "P2 and P1 leave it so" "$(shot "$D open:228 p2 p2") $(shot "$D open:228 p1")" "$dim $dim"
check "green chosen before: dim red too" "$(shot "open:228 p2 p2 back $D open:228")" "$dim"
check "Blackout over: white again" "$(shot "$D open:228 back $H open:228")" "31 63 31"
check "Blackout over: the colour chosen before it" "$(shot "open:228 p2 p2 back $D open:228 p2 back $H open:228")" "0 63 0"
echo "$n checks, $fails failed"
[ "$fails" -eq 0 ]
