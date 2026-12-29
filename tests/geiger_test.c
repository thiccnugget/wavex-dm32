// SPDX-License-Identifier: GPL-3.0-or-later
// Geiger cadence: silent below the threshold, faster as the signal rises.
#include <stdio.h>
#include "../src/geiger.h"
#include "../src/rf.h"
#include "../src/ui.h"

rf_status_t rf;
radio_view_t rv;
void rf_mute(int m) { (void)m; }
int radio_digital(void) { return 0; }
int blackout_on(void) { return 0; }
void voice_out(const int16_t *p) { (void)p; }
int voice_room(void) { return 1; }
void voice_idle_check(void) {}
void voice_stop(void) {}

static int checks, fails;
#define CHECK(c, what) do { checks++; if (!(c)) { fails++; printf("FAIL %s\n", what); } } while (0)

int main(void)
{
	CHECK(geiger_period_ms(-130) == 0, "silent in the noise");
	CHECK(geiger_period_ms(-116) == 0, "silent just below the threshold");
	CHECK(geiger_period_ms(-115) == 1000, "about one click a second at the threshold");
	CHECK(geiger_period_ms(-50) == 50, "nearly continuous toward -50 dBm");
	CHECK(geiger_period_ms(-40) == 50, "stronger than -50 stays at the fast end");
	int prev = geiger_period_ms(-115);
	for (int d = -114; d <= -50; d++) {
		int p = geiger_period_ms(d);
		CHECK(p > 0 && p <= prev, "period falls as the signal rises");
		prev = p;
	}
	printf("%d checks, %d failed\n", checks, fails);
	return fails ? 1 : 0;
}
