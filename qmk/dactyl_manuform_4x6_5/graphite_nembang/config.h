/*
This is the c configuration file for the keymap

Copyright 2012 Jun Wako <wakojun@gmail.com>
Copyright 2015 Jack Humbert

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 2 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with this program.  If not, see <http://www.gnu.org/licenses/>.
*/

#pragma once


#define EE_HANDS
#define SPLIT_USB_DETECT

// SYM and NAV do nothing visible on their own, so pressing any other key while
// one is down makes it a hold. A fast roll can no longer leave NAV stuck on.
#define HOLD_ON_OTHER_KEY_PRESS
// Tap then immediately hold is a hold, not a second tap.
#define QUICK_TAP_TERM 0

// A tapped Shift or SYM that is never used lets go after 2 seconds.
#define ONESHOT_TIMEOUT 2000

// Double-tap Shift for Caps Word: capitals until a space or other punctuation.
#define DOUBLE_TAP_SHIFT_TURNS_ON_CAPS_WORD
