// SPDX-License-Identifier: GPL-3.0-or-later
#include "geiger.h"
#include "blackout.h"
#include "radio.h"
#include "rf.h"
#include "ui.h"
#include "voice.h"

static uint8_t geiger_want;
static uint8_t geiger_muted;
static int16_t geiger_avg = -130;
static uint32_t geiger_wait;

int geiger_period_ms(int dbm)
{
	if (dbm < -115) return 0;
	if (dbm > -50) dbm = -50;
	return 1000 - (dbm + 115) * 950 / 65;
}

int geiger_on(void) { return geiger_want; }

static void geiger_unmute(void)
{
	if (!geiger_muted) return;
	geiger_muted = 0;
	rf_mute(0);
	voice_stop();
}

void geiger_stop(void)
{
	geiger_want = 0;
	geiger_wait = 0;
	geiger_unmute();
}

void geiger_set(int on)
{
	if (!on) { geiger_stop(); return; }
	geiger_want = 1;
	geiger_avg = -130;
	geiger_wait = 0;
}

static void geiger_click(void)
{
	int16_t f[160];
	int a = 9000;
	for (int i = 0; i < 160; i++) f[i] = (int16_t)(i < 32 ? ((i & 1) ? a : -a) : 0);
	if (!voice_room()) return;
	voice_out(f);
	if (voice_room()) voice_out(f);	// playback starts once two frames are queued
}

void geiger_tick(uint32_t ms)
{
	if (!geiger_want) return;
	if (blackout_on() || rv.tx || (radio_digital() && rv.rx)) {
		if (blackout_on()) { geiger_stop(); return; }
		geiger_unmute();
		return;
	}
	if (!geiger_muted) { rf_mute(1); geiger_muted = 1; }
	geiger_avg = (int16_t)((geiger_avg * 3 + rf.dbm) / 4);
	int period = geiger_period_ms(geiger_avg);
	if (!period) { geiger_wait = 0; voice_idle_check(); return; }
	geiger_wait += ms;
	if (geiger_wait >= (uint32_t)period) {
		geiger_wait = 0;
		geiger_click();
	}
	voice_idle_check();
}
