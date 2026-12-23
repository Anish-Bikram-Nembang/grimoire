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

#define SYM MO(_SYM)
#define NAV MO(_NAV)
#define QWERTY TG(_QWERTY)

// Shift turns ( { [ into ) } ] on the symbols layer.
const key_override_t lprn_to_rprn = ko_make_with_layers(MOD_MASK_SHIFT, KC_LPRN, KC_RPRN, 1 << _SYM);
const key_override_t lcbr_to_rcbr = ko_make_with_layers(MOD_MASK_SHIFT, KC_LCBR, KC_RCBR, 1 << _SYM);
const key_override_t lbrc_to_rbrc = ko_make_with_layers(MOD_MASK_SHIFT, KC_LBRC, KC_RBRC, 1 << _SYM);

const key_override_t *key_overrides[] = {
    &lprn_to_rprn,
    &lcbr_to_rcbr,
    &lbrc_to_rbrc,
};

// Holding SYM and NAV together opens ADJUST.
layer_state_t layer_state_set_user(layer_state_t state) {
    return update_tri_layer_state(state, _SYM, _NAV, _ADJUST);
}

const uint16_t PROGMEM keymaps[][MATRIX_ROWS][MATRIX_COLS] = {
    /* Base: Graphite
     * ,-----------------------------------------.                             ,-----------------------------------------.
     * | Tab  |  B   |  L   |  D   |  W   |  Z   |                             |  '   |  F   |  O   |  U   |  J   |  -   |
     * |------+------+------+------+------+------|                             |------+------+------+------+------+------|
     * | Esc  |  N   |  R   |  T   |  S   |  G   |                             |  Y   |  H   |  A   |  E   |  I   |  ;   |
     * |------+------+------+------+------+------|                             |------+------+------+------+------+------|
     * | QW   |  Q   |  X   |  M   |  C   |  V   |                             |  K   |  P   |  ,   |  .   |  /   |  \   |
     * `-------------+------+------+------+------|                             |------+------+------+------+-------------'
     *               |  [   |  ]   |                                                  |  (   |  )   |
     *               `-------------'                                                  `-------------'
     *                      ,--------------------.                          ,--------------------.
     *                      | Spc  | SYM  | Bspc |                          |Shift | NAV  | Ent  |
     *                      `------+------+------|                          |------+------+------|
     *                             | Del  | Super|                          | Alt  | Ctrl |
     *                             `-------------'                          `-------------'
     */
    [_BASE] = LAYOUT(
        KC_TAB,  KC_B,    KC_L,    KC_D,    KC_W,    KC_Z,               KC_QUOT, KC_F,    KC_O,    KC_U,    KC_J,    KC_MINS,
        KC_ESC,  KC_N,    KC_R,    KC_T,    KC_S,    KC_G,               KC_Y,    KC_H,    KC_A,    KC_E,    KC_I,    KC_SCLN,
        QWERTY,  KC_Q,    KC_X,    KC_M,    KC_C,    KC_V,               KC_K,    KC_P,    KC_COMM, KC_DOT,  KC_SLSH, KC_BSLS,
                                   KC_LBRC, KC_RBRC,                                               KC_LPRN, KC_RPRN,
                                            KC_SPC,  SYM,     KC_BSPC,   KC_LSFT, NAV,     KC_ENT,
                                                     KC_DEL,  KC_LGUI,   KC_LALT, KC_LCTL
    ),

    /* QWERTY: same thumbs and curl keys. Toggle again to return to Graphite.
     * ,-----------------------------------------.                             ,-----------------------------------------.
     * | Tab  |  Q   |  W   |  E   |  R   |  T   |                             |  Y   |  U   |  I   |  O   |  P   |  -   |
     * |------+------+------+------+------+------|                             |------+------+------+------+------+------|
     * | Esc  |  A   |  S   |  D   |  F   |  G   |                             |  H   |  J   |  K   |  L   |  ;   |  '   |
     * |------+------+------+------+------+------|                             |------+------+------+------+------+------|
     * | QW   |  Z   |  X   |  C   |  V   |  B   |                             |  N   |  M   |  ,   |  .   |  /   |  \   |
     * `-------------+------+------+------+------|                             |------+------+------+------+-------------'
     *               |  [   |  ]   |                                                  |  (   |  )   |
     *               `-------------'                                                  `-------------'
     */
    [_QWERTY] = LAYOUT(
        KC_TAB,  KC_Q,    KC_W,    KC_E,    KC_R,    KC_T,               KC_Y,    KC_U,    KC_I,    KC_O,    KC_P,    KC_MINS,
        KC_ESC,  KC_A,    KC_S,    KC_D,    KC_F,    KC_G,               KC_H,    KC_J,    KC_K,    KC_L,    KC_SCLN, KC_QUOT,
        QWERTY,  KC_Z,    KC_X,    KC_C,    KC_V,    KC_B,               KC_N,    KC_M,    KC_COMM, KC_DOT,  KC_SLSH, KC_BSLS,
                                   KC_LBRC, KC_RBRC,                                               KC_LPRN, KC_RPRN,
                                            _______, _______, _______,   _______, _______, _______,
                                                     _______, _______,   _______, _______
    ),

    /* Symbols: hold left SYM. Busy keys sit on the right hand.
     * Shift turns ( { [ into ) } ].
     * ,-----------------------------------------.                             ,-----------------------------------------.
     * | Tab  |  \   |  ?   |  $   |  @   |  |   |                             |  !   |  &   |  ;   |  #   |  `   |  ~   |
     * |------+------+------+------+------+------|                             |------+------+------+------+------+------|
     * | Esc  |  <   |  >   |  =   |  '   |  .   |                             |  _   |  (   |  {   |  [   |  :   |  "   |
     * |------+------+------+------+------+------|                             |------+------+------+------+------+------|
     * | QW   |  .   |  +   |  %   |  "   |  /   |                             |  -   |  ^   |  *   |  ,   |  ~   |  '   |
     * `-------------+------+------+------+------|                             |------+------+------+------+-------------'
     *               |  ]   |  }   |                                                  |  )   |  =   |
     *               `-------------'                                                  `-------------'
     */
    [_SYM] = LAYOUT(
        _______, KC_BSLS, KC_QUES, KC_DLR,  KC_AT,   KC_PIPE,            KC_EXLM, KC_AMPR, KC_SCLN, KC_HASH, KC_GRV,  KC_TILD,
        _______, KC_LT,   KC_GT,   KC_EQL,  KC_QUOT, KC_DOT,             KC_UNDS, KC_LPRN, KC_LCBR, KC_LBRC, KC_COLN, KC_DQUO,
        _______, KC_DOT,  KC_PLUS, KC_PERC, KC_DQUO, KC_SLSH,            KC_MINS, KC_CIRC, KC_ASTR, KC_COMM, KC_TILD, KC_QUOT,
                                   KC_RBRC, KC_RCBR,                                               KC_RPRN, KC_EQL,
                                            _______, _______, _______,   _______, _______, _______,
                                                     _______, _______,   _______, _______
    ),

    /* Nav: hold right NAV. Left hand moves, right hand types numbers.
     * ,-----------------------------------------.                             ,-----------------------------------------.
     * | Tab  | Home | PgDn | PgUp | End  | Del  |                             |  1   |  2   |  3   |  4   |  5   |  -   |
     * |------+------+------+------+------+------|                             |------+------+------+------+------+------|
     * | Esc  | Left | Down |  Up  | Right| Bspc |                             |  6   |  7   |  8   |  9   |  0   |  =   |
     * |------+------+------+------+------+------|                             |------+------+------+------+------+------|
     * | QW   | Undo | Cut  | Copy | Paste|      |                             |  `   |  +   |  *   |  /   |  .   |  \   |
     * `-------------+------+------+------+------|                             |------+------+------+------+-------------'
     *               |  [   |  ]   |                                                  |  (   |  )   |
     *               `-------------'                                                  `-------------'
     */
    [_NAV] = LAYOUT(
        _______, KC_HOME, KC_PGDN, KC_PGUP, KC_END,  KC_DEL,             KC_1,    KC_2,    KC_3,    KC_4,    KC_5,    KC_MINS,
        _______, KC_LEFT, KC_DOWN, KC_UP,   KC_RGHT, KC_BSPC,            KC_6,    KC_7,    KC_8,    KC_9,    KC_0,    KC_EQL,
        _______, C(KC_Z), C(KC_X), C(KC_C), C(KC_V), XXXXXXX,            KC_GRV,  KC_PLUS, KC_ASTR, KC_SLSH, KC_DOT,  KC_BSLS,
                                   KC_LBRC, KC_RBRC,                                               KC_LPRN, KC_RPRN,
                                            _______, _______, _______,   _______, _______, _______,
                                                     _______, _______,   _______, _______
    ),

    /* Adjust: hold SYM and NAV together.
     * ,-----------------------------------------.                             ,-----------------------------------------.
     * | Boot |  F1  |  F2  |  F3  |  F4  |  F5  |                             |  F6  |  F7  |  F8  |  F9  |  F10 |  F11 |
     * |------+------+------+------+------+------|                             |------+------+------+------+------+------|
     * |      | Vol- | Mute | Vol+ |      |      |                             | Prev | Play | Next |  F11 |  F12 |      |
     * |------+------+------+------+------+------|                             |------+------+------+------+------+------|
     * |      | Bri- |      | Bri+ |      |      |                             |      |      |      |      |      |      |
     * `-------------+------+------+------+------|                             |------+------+------+------+-------------'
     *               |      |      |                                                  |      |      |
     *               `-------------'                                                  `-------------'
     */
    [_ADJUST] = LAYOUT(
        QK_BOOT, KC_F1,   KC_F2,   KC_F3,   KC_F4,   KC_F5,              KC_F6,   KC_F7,   KC_F8,   KC_F9,   KC_F10,  XXXXXXX,
        XXXXXXX, KC_VOLD, KC_MUTE, KC_VOLU, XXXXXXX, XXXXXXX,            KC_MPRV, KC_MPLY, KC_MNXT, KC_F11,  KC_F12,  XXXXXXX,
        XXXXXXX, KC_BRID, XXXXXXX, KC_BRIU, XXXXXXX, XXXXXXX,            XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX,
                                   XXXXXXX, XXXXXXX,                                               XXXXXXX, XXXXXXX,
                                            _______, _______, _______,   _______, _______, _______,
                                                     _______, _______,   _______, _______
    ),
};
