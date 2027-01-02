#!/bin/sh
# HUNT, fox mode, key 1: the Geiger holds the analog sound off while it clicks, and every way out of it gives the sound
# back. Needs build/sim. "mute" prints 1 while the sound is held off. The click rate: tests/geiger_test.c.
sim=${SIM:-build/sim}; fails=0; n=0
tmp=${TMPDIR:-/tmp}/geiger_page.$$
mkdir -p "$tmp"
trap 'rm -rf "$tmp"' EXIT
say() { SIM_FLASH=/nonexistent SIM_POKE="v0=0,x254=3,$2" $sim "$1" "$tmp/s.rgb565" | tr -d '\n'; }
check() { n=$((n+1)); if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got $2, want $3"; fails=$((fails+1)); fi; }
F="open:221 t:300 # t:300"; G="$F 1 t:300"	# HUNT, fox mode; the Geiger on
check "fox mode starts with the sound" "$(say "$F mute")" "0|"
check "1: the Geiger, 1 again: the sound" "$(say "$G mute 1 t:300 mute")" "1|0|"
check "# back to find mode" "$(say "$G # t:300 # t:300 mute")" "0|"
check "Back" "$(say "$G back t:300 mute")" "0|"
check "SK2's job opens another app" "$(say "$G mute sk2 t:300 mute" x206=1)" "1|0|"
check "Blackout (SK2 held)" "$(say "$G mute hold:sk2 t:300 mute" x221=18)" "1|0|"
check "while you transmit, and after" "$(say "$G PTT t:300 mute PTTUP t:300 mute")" "0|1|"
check "HUNT opened again: off" "$(say "$G back open:221 t:300 mute")" "0|"
echo "$n checks, $fails failed"
[ "$fails" -eq 0 ]
