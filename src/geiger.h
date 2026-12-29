// SPDX-License-Identifier: GPL-3.0-or-later
// Fox-hunt Geiger: click rate from the received level. Off until the hunter turns it on.
#pragma once
#include <stdint.h>

int geiger_period_ms(int dbm);	// 0 below -115 dBm; about 1000 ms there, about 50 ms at -50 dBm
void geiger_set(int on);
int geiger_on(void);
void geiger_tick(uint32_t ms);
void geiger_stop(void);		// silence now and leave it off
