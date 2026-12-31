// Graphite keymap for the Dactyl Manuform 4x6_5.
// SPDX-License-Identifier: GPL-2.0-or-later

#include QMK_KEYBOARD_H

enum layer_names {
  _BASE,
  _QWERTY,
  _SYM,
  _NAV,
  _ADJUST,
};

// Tap SYM for one symbol. Hold SYM for a run of symbols.
#define SYM LT(_SYM, KC_NO)
// Tap NAV to keep it on until Space, Enter, Esc, Tab, or a shortcut. Hold
// NAV for momentary use.
#define NAV LT(_NAV, KC_NO)
#define QWERTY TG(_QWERTY)
#define SHIFT OS_LSFT

// Shift turns ( { [ into ) } ] on the symbols layer.
const key_override_t lprn_to_rprn =
    ko_make_with_layers(MOD_MASK_SHIFT, KC_LPRN, KC_RPRN, 1 << _SYM);
const key_override_t lcbr_to_rcbr =
    ko_make_with_layers(MOD_MASK_SHIFT, KC_LCBR, KC_RCBR, 1 << _SYM);
const key_override_t lbrc_to_rbrc =
    ko_make_with_layers(MOD_MASK_SHIFT, KC_LBRC, KC_RBRC, 1 << _SYM);

const key_override_t *key_overrides[] = {
    &lprn_to_rprn,
    &lcbr_to_rcbr,
    &lbrc_to_rbrc,
};

// Holding SYM and NAV together opens ADJUST.
layer_state_t layer_state_set_user(layer_state_t state) {
  return update_tri_layer_state(state, _SYM, _NAV, _ADJUST);
}

static bool nav_word = false;

// Keys you press several times in a row with a modifier held.
static bool nav_repeats(uint16_t keycode) {
  switch (keycode) {
  case KC_LEFT:
  case KC_DOWN:
  case KC_UP:
  case KC_RGHT:
  case KC_HOME:
  case KC_END:
  case KC_PGUP:
  case KC_PGDN:
  case KC_BSPC:
  case KC_DEL:
    return true;
  default:
    return false;
  }
}

static void nav_word_off(void) {
  nav_word = false;
  layer_off(_NAV);
}

bool process_record_user(uint16_t keycode, keyrecord_t *record) {
  if (keycode == NAV) {
    if (record->tap.count) {
      if (record->event.pressed) {
        if (nav_word) {
          nav_word_off();
        } else {
          nav_word = true;
          layer_on(_NAV);
        }
      }
      return false;
    }
    // Releasing a held NAV turns the layer off, so the tapped state is gone.
    if (!record->event.pressed) {
      nav_word = false;
    }
    return true;
  }

  if (nav_word && record->event.pressed) {
    switch (keycode) {
    case SYM:
    case KC_SPC:
    case KC_ENT:
    case KC_ESC:
    case KC_TAB:
      nav_word_off();
      break;
    }
  }
  return true;
}

// Arm SYM after the tap is handled. Doing this in process_record_user and
// returning false clears the one-shot as soon as SYM is released.
void post_process_record_user(uint16_t keycode, keyrecord_t *record) {
  if (keycode == SYM && record->tap.count) {
    if (record->event.pressed) {
      set_oneshot_layer(_SYM, ONESHOT_START);
    } else {
      clear_oneshot_layer_state(ONESHOT_PRESSED);
    }
  }

  // Super+number, Alt+number, and other shortcuts end the run after the key
  // has been sent from NAV. Movement and deletion do not, so Ctrl+Left can be
  // repeated.
  if (nav_word && record->event.pressed && !IS_MODIFIER_KEYCODE(keycode) &&
      !nav_repeats(keycode) &&
      ((get_mods() | get_oneshot_mods()) &
       (MOD_MASK_CTRL | MOD_MASK_ALT | MOD_MASK_GUI))) {
    nav_word_off();
  }
}

// The default set, plus KC_NO so that tapping SYM or NAV keeps Caps Word on.
bool caps_word_press_user(uint16_t keycode) {
  switch (keycode) {
  case KC_A ... KC_Z:
  case KC_MINS: // becomes _
    add_weak_mods(MOD_BIT(KC_LSFT));
    return true;
  case KC_1 ... KC_0:
  case KC_BSPC:
  case KC_DEL:
  case KC_UNDS:
  case KC_NO:
    return true;
  default:
    return false;
  }
}

const uint16_t PROGMEM keymaps[][MATRIX_ROWS][MATRIX_COLS] = {
    /* Base: Graphite
     * ,-----------------------------------------.
     * ,-----------------------------------------. | Tab  |  B   |  L   |  D   |
     * W   |  Z   |                             |  '   |  F   |  O   |  U   |  J
     * |  -   |
     * |------+------+------+------+------+------|
     * |------+------+------+------+------+------| | Esc  |  N   |  R   |  T   |
     * S   |  G   |                             |  Y   |  H   |  A   |  E   |  I
     * |  ;   |
     * |------+------+------+------+------+------|
     * |------+------+------+------+------+------| | QW   |  Q   |  X   |  M   |
     * C   |  V   |                             |  K   |  P   |  ,   |  .   |  /
     * |  \   |
     * `-------------+------+------+------+------|
     * |------+------+------+------+-------------' |  [   |  ]   | |  (   |  ) |
     *               `-------------' `-------------'
     * Physical thumbs, named by the caps currently on the board:
     *   left  ↘ Spc    ↖ SYM          right  1! Ctrl   Alt NAV
     *         Win Super  Fn Bspc             ↓ Ent     Ctrl Shift
     *              bottom Alt                       Alt Tab
     * LAYOUT order below is the matrix order, not the physical order.
     * Press-tested: 40 ↘, 41 Fn, 42 bottom, 43 low Alt, 44 ↓,
     * 45 high Alt, 46 ↖, 47 Win, 48 Ctrl, 49 1!.
     */
    [_BASE] =
        LAYOUT(KC_TAB, KC_B, KC_L, KC_D, KC_W, KC_Z, KC_QUOT, KC_F, KC_O, KC_U,
               KC_J, KC_MINS, KC_ESC, KC_N, KC_R, KC_T, KC_S, KC_G, KC_Y, KC_H,
               KC_A, KC_E, KC_I, KC_SCLN, QWERTY, KC_Q, KC_X, KC_M, KC_C, KC_V,
               KC_K, KC_P, KC_COMM, KC_DOT, KC_SLSH, KC_BSLS, KC_LBRC, KC_RBRC,
               KC_LPRN, KC_RPRN, KC_SPC, KC_BSPC, KC_LALT, KC_TAB, KC_ENT, NAV,
               SYM, KC_LGUI, SHIFT, KC_LCTL),

    /* QWERTY: same thumbs and curl keys. Toggle again to return to Graphite.
     * ,-----------------------------------------.
     * ,-----------------------------------------. | Tab  |  Q   |  W   |  E   |
     * R   |  T   |                             |  Y   |  U   |  I   |  O   |  P
     * |  -   |
     * |------+------+------+------+------+------|
     * |------+------+------+------+------+------| | Esc  |  A   |  S   |  D   |
     * F   |  G   |                             |  H   |  J   |  K   |  L   |  ;
     * |  '   |
     * |------+------+------+------+------+------|
     * |------+------+------+------+------+------| | QW   |  Z   |  X   |  C   |
     * V   |  B   |                             |  N   |  M   |  ,   |  .   |  /
     * |  \   |
     * `-------------+------+------+------+------|
     * |------+------+------+------+-------------' |  [   |  ]   | |  (   |  ) |
     *               `-------------' `-------------'
     */
    [_QWERTY] =
        LAYOUT(KC_TAB, KC_Q, KC_W, KC_E, KC_R, KC_T, KC_Y, KC_U, KC_I, KC_O,
               KC_P, KC_MINS, KC_ESC, KC_A, KC_S, KC_D, KC_F, KC_G, KC_H, KC_J,
               KC_K, KC_L, KC_SCLN, KC_QUOT, QWERTY, KC_Z, KC_X, KC_C, KC_V,
               KC_B, KC_N, KC_M, KC_COMM, KC_DOT, KC_SLSH, KC_BSLS, KC_LBRC,
               KC_RBRC, KC_LPRN, KC_RPRN, _______, _______, _______, _______,
               _______, _______, _______, _______, _______, _______),

    /* Symbols: tap or hold left SYM. Busy keys sit on the right hand.
     * Shift turns ( { [ into ) } ].
     * ,-----------------------------------------.
     * ,-----------------------------------------. | Tab  |  \   |  ?   |  $   |
     * @   |  |   |                             |  !   |  &   |  ;   |  #   |  `
     * |  ~   |
     * |------+------+------+------+------+------|
     * |------+------+------+------+------+------| | Esc  |  <   |  >   |  =   |
     * '   |  .   |                             |  _   |  (   |  {   |  [   |  :
     * |  "   |
     * |------+------+------+------+------+------|
     * |------+------+------+------+------+------| | QW   |  .   |  +   |  %   |
     * "   |  /   |                             |  -   |  ^   |  *   |  ,   |  ~
     * |  '   |
     * `-------------+------+------+------+------|
     * |------+------+------+------+-------------' |  ]   |  }   | |  )   |  = |
     *               `-------------' `-------------'
     */
    [_SYM] = LAYOUT(_______, KC_BSLS, KC_QUES, KC_DLR, KC_AT, KC_PIPE, KC_EXLM,
                    KC_AMPR, KC_SCLN, KC_HASH, KC_GRV, KC_TILD, _______, KC_LT,
                    KC_GT, KC_EQL, KC_QUOT, KC_DOT, KC_UNDS, KC_LPRN, KC_LCBR,
                    KC_LBRC, KC_COLN, KC_DQUO, _______, KC_DOT, KC_PLUS,
                    KC_PERC, KC_DQUO, KC_SLSH, KC_MINS, KC_CIRC, KC_ASTR,
                    KC_COMM, KC_TILD, KC_QUOT, KC_RBRC, KC_RCBR, KC_RPRN,
                    KC_EQL, _______, _______, _______, _______, _______,
                    _______, _______, _______, _______, _______),

    /* Nav: hold right NAV. Left hand moves, right hand types numbers.
     * ,-----------------------------------------.
     * ,-----------------------------------------. | Tab  | Home | PgDn | PgUp |
     * End  | Del  |                             |  1   |  2   |  3   |  4   |
     * 5   |  -   |
     * |------+------+------+------+------+------|
     * |------+------+------+------+------+------| | Esc  | Left | Down |  Up  |
     * Right| Bspc |                             |  6   |  7   |  8   |  9   |
     * 0   |  =   |
     * |------+------+------+------+------+------|
     * |------+------+------+------+------+------| | QW   | Undo | Cut  | Copy |
     * Paste|      |                             |  `   |  +   |  *   |  /   |
     * .   |  \   |
     * `-------------+------+------+------+------|
     * |------+------+------+------+-------------' |  [   |  ]   | |  (   |  ) |
     *               `-------------' `-------------'
     */
    [_NAV] =
        LAYOUT(_______, KC_HOME, KC_PGDN, KC_PGUP, KC_END, KC_DEL, KC_1, KC_2,
               KC_3, KC_4, KC_5, KC_MINS, _______, KC_LEFT, KC_DOWN, KC_UP,
               KC_RGHT, KC_BSPC, KC_6, KC_7, KC_8, KC_9, KC_0, KC_EQL, _______,
               C(KC_Z), C(KC_X), C(KC_C), C(KC_V), XXXXXXX, KC_GRV, KC_PLUS,
               KC_ASTR, KC_SLSH, KC_DOT, KC_BSLS, KC_LBRC, KC_RBRC, KC_LPRN,
               KC_RPRN, _______, _______, _______, _______, _______, _______,
               _______, _______, _______, _______),

    /* Adjust: hold SYM and NAV together.
     * ,-----------------------------------------.
     * ,-----------------------------------------. | Boot |  F1  |  F2  |  F3  |
     * F4  |  F5  |                             |  F6  |  F7  |  F8  |  F9  |
     * F10 | Boot |
     * |------+------+------+------+------+------|
     * |------+------+------+------+------+------| |      | Vol- | Mute | Vol+ |
     * |      |                             | Prev | Play | Next |  F11 |  F12 |
     * |
     * |------+------+------+------+------+------|
     * |------+------+------+------+------+------| |      | Bri- |      | Bri+ |
     * |      |                             |      |      |      |      |      |
     * |
     * `-------------+------+------+------+------|
     * |------+------+------+------+-------------' |      |      | |      | |
     *               `-------------' `-------------'
     */
    [_ADJUST] = LAYOUT(
        QK_BOOT, KC_F1, KC_F2, KC_F3, KC_F4, KC_F5, KC_F6, KC_F7, KC_F8, KC_F9,
        KC_F10, QK_BOOT, XXXXXXX, KC_VOLD, KC_MUTE, KC_VOLU, XXXXXXX, XXXXXXX,
        KC_MPRV, KC_MPLY, KC_MNXT, KC_F11, KC_F12, XXXXXXX, XXXXXXX, KC_BRID,
        XXXXXXX, KC_BRIU, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX,
        XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, _______, _______,
        _______, _______, _______, _______, _______, _______, _______, _______),
};
