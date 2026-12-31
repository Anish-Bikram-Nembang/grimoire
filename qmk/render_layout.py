#!/usr/bin/env python3
"""Render the graphite_nembang QMK layers to a wallpaper PNG."""

from __future__ import annotations

import re
import subprocess
from pathlib import Path
from xml.sax.saxutils import escape

ROOT = Path(__file__).resolve().parent
KEYMAP = ROOT / "dactyl_manuform_4x6_5" / "graphite_nembang" / "keymap.c"
SVG_OUT = ROOT / "graphite-layout.svg"
PNG_OUT = ROOT / "graphite-layout.png"

WIDTH = 2560
HEIGHT = 1600

# Tokyo Night
BG = "#16161e"
PANEL = "#1a1b26"
PANEL_EDGE = "#292e42"
KEY = "#24283b"
KEY_EDGE = "#3b4261"
KEY_HOME = "#2a2f45"
TEXT = "#c0caf5"
MUTED = "#565f89"
DIM = "#737aa2"
TITLE = "#c0caf5"
SUB = "#a9b1d6"

LAYER_META = {
    "_BASE": ("BASE", "Graphite", "#7aa2f7"),
    "_QWERTY": ("QWERTY", "toggle QW on ADJUST", "#9ece6a"),
    "_SYM": ("SYM", "tap or hold left ↖ thumb", "#bb9af7"),
    "_NAV": ("NAV", "tap or hold right high thumb", "#7dcfff"),
    "_ADJUST": ("ADJUST", "hold SYM and NAV", "#e0af68"),
}

LABELS = {
    "KC_TAB": "Tab",
    "KC_ESC": "Esc",
    "KC_BSPC": "Bspc",
    "KC_SPC": "Spc",
    "KC_ENT": "Ent",
    "KC_LSFT": "Shift",
    "SHIFT": "Shift",
    "OS_LSFT": "Shift",
    "KC_LCTL": "Ctrl",
    "KC_LALT": "Alt",
    "KC_LGUI": "Super",
    "KC_DEL": "Del",
    "KC_MINS": "-",
    "KC_QUOT": "'",
    "KC_SCLN": ";",
    "KC_COMM": ",",
    "KC_DOT": ".",
    "KC_SLSH": "/",
    "KC_BSLS": "\\",
    "KC_LBRC": "[",
    "KC_RBRC": "]",
    "KC_LPRN": "(",
    "KC_RPRN": ")",
    "KC_LCBR": "{",
    "KC_RCBR": "}",
    "KC_QUES": "?",
    "KC_DLR": "$",
    "KC_AT": "@",
    "KC_PIPE": "|",
    "KC_EXLM": "!",
    "KC_AMPR": "&",
    "KC_HASH": "#",
    "KC_GRV": "`",
    "KC_TILD": "~",
    "KC_LT": "<",
    "KC_GT": ">",
    "KC_EQL": "=",
    "KC_UNDS": "_",
    "KC_COLN": ":",
    "KC_DQUO": '"',
    "KC_PLUS": "+",
    "KC_PERC": "%",
    "KC_CIRC": "^",
    "KC_ASTR": "*",
    "KC_HOME": "Home",
    "KC_PGDN": "PgDn",
    "KC_PGUP": "PgUp",
    "KC_END": "End",
    "KC_LEFT": "←",
    "KC_DOWN": "↓",
    "KC_UP": "↑",
    "KC_RGHT": "→",
    "C(KC_Z)": "Undo",
    "C(KC_X)": "Cut",
    "C(KC_C)": "Copy",
    "C(KC_V)": "Paste",
    "QK_BOOT": "Boot",
    "QWERTY": "QW",
    "SYM": "SYM",
    "NAV": "NAV",
    "KC_VOLD": "Vol-",
    "KC_VOLU": "Vol+",
    "KC_MUTE": "Mute",
    "KC_MPRV": "Prev",
    "KC_MPLY": "Play",
    "KC_MNXT": "Next",
    "KC_BRID": "Bri-",
    "KC_BRIU": "Bri+",
    "PWR_LO": "Eco",
    "PWR_MD": "Bal",
    "PWR_HI": "Perf",
    "XXXXXXX": "",
    "KC_NO": "",
}

# Ortholinear rows stay readable on a lookup wallpaper.
# A light Dactyl stagger is kept, small enough that rows never collide.
LEFT_DY = (0.16, 0.08, 0.00, -0.06, -0.10, -0.04)
RIGHT_DY = (-0.04, -0.10, -0.06, 0.00, 0.08, 0.16)
HALF_GAP = 1.05

# Shift on SYM turns these into the closer.
SYM_SHIFT = {"(": ")", "{": "}", "[": "]"}

HOME_NUBS = {
    "_BASE": {16, 20},  # S and A
    "_QWERTY": {16, 19},  # F and J
}


def parse_layers(text: str) -> dict[str, list[str]]:
    layers: dict[str, list[str]] = {}
    for match in re.finditer(r"\[(_[A-Z]+)\]\s*=\s*LAYOUT\(", text):
        name = match.group(1)
        start = match.end()
        depth = 1
        i = start
        while i < len(text) and depth:
            if text[i] == "(":
                depth += 1
            elif text[i] == ")":
                depth -= 1
            i += 1
        body = text[start : i - 1]
        keys = [tok.strip() for tok in body.split(",") if tok.strip()]
        if len(keys) != 50:
            raise SystemExit(f"{name} has {len(keys)} keys, expected 50")
        layers[name] = keys
    expected = ["_BASE", "_QWERTY", "_SYM", "_NAV", "_ADJUST"]
    missing = [name for name in expected if name not in layers]
    if missing:
        raise SystemExit(f"missing layers: {', '.join(missing)}")
    return layers


def label_for(code: str) -> str:
    if code in LABELS:
        return LABELS[code]
    if code.startswith("KC_") and len(code) == 4:
        return code[3]
    if code.startswith("KC_F") and code[4:].isdigit():
        return code[3:]
    if code.startswith("KC_") and code[3:].isdigit():
        return code[3:]
    return code


def key_positions() -> list[tuple[float, float]]:
    pos: list[tuple[float, float]] = []
    right_x = 6 + HALF_GAP

    # LAYOUT order is left row, then right row, for each of the three finger rows.
    for row in range(3):
        for col in range(6):
            pos.append((col, row + LEFT_DY[col]))
        for col in range(6):
            pos.append((right_x + col, row + RIGHT_DY[col]))

    # Curl keys sit under the inner two finger columns.
    pos.append((2, 3.12 + LEFT_DY[2]))
    pos.append((3, 3.12 + LEFT_DY[3]))
    pos.append((right_x + 2, 3.12 + RIGHT_DY[2]))
    pos.append((right_x + 3, 3.12 + RIGHT_DY[3]))

    # Photo order: two high keys, a lower pair, then the key nearest the user.
    # LAYOUT order is matrix order, which is not left-to-right on the board.
    pos.append((3.35, 4.15))  # 40 left ↘: Spc
    pos.append((4.55, 5.15))  # 41 left Fn: Bspc
    pos.append((3.95, 6.25))  # 42 left bottom: Alt
    pos.append((right_x + 0.72, 7.30))  # 43 right low Alt: Tab
    pos.append((right_x + 0.15, 6.25))  # 44 right ↓: Ent
    pos.append((right_x + 1.30, 4.05))  # 45 right high Alt: NAV
    pos.append((4.55, 4.05))  # 46 left ↖: SYM
    pos.append((3.35, 5.15))  # 47 left Win: Super
    pos.append((right_x + 1.30, 5.15))  # 48 right Ctrl: Shift
    pos.append((right_x + 0.15, 5.15))  # 49 right 1!: Ctrl
    return pos


POSITIONS = key_positions()
BOARD_W = 6 + HALF_GAP + 6
BOARD_H = 8.45


def font_size(label: str, key: float) -> float:
    n = len(label)
    if n <= 1:
        return key * 0.42
    if n <= 2:
        return key * 0.32
    if n <= 4:
        return key * 0.25
    return key * 0.20


def key_kind(layer: str, code: str, inherited: bool) -> str:
    if code in {"XXXXXXX", "KC_NO", ""}:
        return "empty"
    if inherited:
        return "inherited"
    if code == "QK_BOOT":
        return "boot"
    if code in {"SYM", "NAV", "QWERTY"}:
        return "layer"
    if code in {
        "KC_LSFT",
        "SHIFT",
        "OS_LSFT",
        "KC_LCTL",
        "KC_LALT",
        "KC_LGUI",
        "KC_TAB",
        "KC_ESC",
        "KC_BSPC",
        "KC_DEL",
        "KC_ENT",
        "KC_SPC",
    }:
        return "mod"
    if layer == "_SYM":
        return "sym"
    if layer == "_NAV":
        return "nav"
    if layer == "_ADJUST":
        return "adjust"
    return "normal"


FILLS = {
    "normal": (KEY, KEY_EDGE, TEXT),
    "mod": ("#1f2a3d", "#3d4f73", "#7dcfff"),
    "layer": ("#2a243f", "#6b5b95", "#bb9af7"),
    "sym": ("#262033", "#5a4d78", "#e0d4ff"),
    "nav": ("#1d2c36", "#3d6a78", "#b6f0ff"),
    "adjust": ("#2c281c", "#7a6840", "#f0d9a0"),
    "boot": ("#3a1f28", "#a14b5d", "#ffb3c1"),
    "inherited": ("#1c1f2e", "#2c3146", DIM),
    "empty": ("#171924", "#232636", MUTED),
}


def draw_key(
    parts: list[str],
    x: float,
    y: float,
    size: float,
    label: str,
    kind: str,
    *,
    home: bool = False,
    shift: str | None = None,
) -> None:
    fill, edge, color = FILLS[kind]
    if home and kind == "normal":
        fill = KEY_HOME
    r = size * 0.16
    inset = size * 0.06
    parts.append(
        f'<rect x="{x + inset:.2f}" y="{y + inset:.2f}" '
        f'width="{size - 2 * inset:.2f}" height="{size - 2 * inset:.2f}" '
        f'rx="{r:.2f}" fill="{fill}" stroke="{edge}" stroke-width="1.6"/>'
    )
    if not label:
        return
    fs = font_size(label, size)
    cy = y + size * (0.56 if shift else 0.54)
    parts.append(
        f'<text x="{x + size / 2:.2f}" y="{cy:.2f}" text-anchor="middle" '
        f'dominant-baseline="middle" fill="{color}" font-size="{fs:.2f}" '
        f'font-family="JetBrainsMono Nerd Font" font-weight="600">{escape(label)}</text>'
    )
    if shift:
        parts.append(
            f'<text x="{x + size / 2:.2f}" y="{y + size * 0.78:.2f}" text-anchor="middle" '
            f'dominant-baseline="middle" fill="{MUTED}" font-size="{size * 0.16:.2f}" '
            f'font-family="JetBrainsMono Nerd Font">Shift {escape(shift)}</text>'
        )
    if home:
        parts.append(
            f'<rect x="{x + size * 0.38:.2f}" y="{y + size * 0.80:.2f}" '
            f'width="{size * 0.24:.2f}" height="{size * 0.045:.2f}" rx="1.2" fill="{MUTED}"/>'
        )


def draw_board(
    parts: list[str],
    origin_x: float,
    origin_y: float,
    key: float,
    layer: str,
    keys: list[str],
    base: list[str],
) -> None:
    nubs = HOME_NUBS.get(layer, set())
    for i, (ux, uy) in enumerate(POSITIONS):
        code = keys[i]
        inherited = False
        if code in {"_______", "KC_TRNS"}:
            code = base[i]
            inherited = True
        label = label_for(code) if code not in {"XXXXXXX", "KC_NO"} else ""
        kind = key_kind(layer, code if label or code in {"XXXXXXX", "KC_NO"} else code, inherited)
        if inherited and not label:
            kind = "empty"
        shift = SYM_SHIFT.get(label) if layer == "_SYM" and not inherited else None
        draw_key(
            parts,
            origin_x + ux * key,
            origin_y + uy * key,
            key,
            label,
            kind,
            home=i in nubs,
            shift=shift,
        )


def panel(
    parts: list[str],
    x: float,
    y: float,
    w: float,
    h: float,
    layer: str,
    keys: list[str],
    base: list[str],
) -> None:
    title, subtitle, accent = LAYER_META[layer]
    parts.append(
        f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" '
        f'rx="22" fill="{PANEL}" stroke="{PANEL_EDGE}" stroke-width="2"/>'
    )
    parts.append(
        f'<rect x="{x:.1f}" y="{y:.1f}" width="8" height="{h:.1f}" rx="4" fill="{accent}"/>'
    )
    parts.append(
        f'<text x="{x + 28:.1f}" y="{y + 40:.1f}" fill="{accent}" font-size="28" '
        f'font-family="Inter" font-weight="700">{escape(title)}</text>'
    )
    parts.append(
        f'<text x="{x + w - 24:.1f}" y="{y + 40:.1f}" text-anchor="end" fill="{SUB}" '
        f'font-size="16" font-family="Inter">{escape(subtitle)}</text>'
    )

    pad_top = 56
    pad = 14
    key = min((w - 2 * pad) / BOARD_W, (h - pad_top - pad) / BOARD_H)
    board_px_w = BOARD_W * key
    board_px_h = BOARD_H * key
    ox = x + (w - board_px_w) / 2
    oy = y + pad_top + (h - pad_top - pad - board_px_h) / 2
    draw_board(parts, ox, oy, key, layer, keys, base)


def legend_panel(parts: list[str], x: float, y: float, w: float, h: float) -> None:
    parts.append(
        f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" '
        f'rx="22" fill="{PANEL}" stroke="{PANEL_EDGE}" stroke-width="2"/>'
    )
    parts.append(
        f'<rect x="{x:.1f}" y="{y:.1f}" width="8" height="{h:.1f}" rx="4" fill="#9aa5ce"/>'
    )
    parts.append(
        f'<text x="{x + 28:.1f}" y="{y + 38:.1f}" fill="#9aa5ce" font-size="28" '
        f'font-family="Inter" font-weight="700">HOW TO REACH</text>'
    )
    lines = [
        ("SYM", "Tap the left ↖ thumb for one symbol, or hold it for a run."),
        ("Shift", "Tap the right Ctrl-cap thumb for one shifted key, or hold it. Double-tap for Caps Word."),
        ("NAV", "Tap the right high thumb; Space, Enter, Esc, Tab, or a shortcut ends it. Or hold."),
        ("ADJUST", "Hold SYM and NAV together. F-keys, media, brightness, power, QWERTY, boot."),
        ("QWERTY", "Hold SYM and NAV, tap QW. Same again for Graphite."),
        ("Power", "Hold SYM and NAV, then Eco, Bal or Perf."),
        ("Boot", "Plug USB into that half, open ADJUST, press that half’s outer top key."),
        ("SYM Shift", "(  {  [  become  )  }  ]"),
        ("Dim keys", "Transparent: they keep the BASE action."),
        ("Blank keys", "Unused on that layer."),
    ]
    yy = y + 84
    for name, desc in lines:
        parts.append(
            f'<text x="{x + 32:.1f}" y="{yy:.1f}" fill="{TEXT}" font-size="20" '
            f'font-family="Inter" font-weight="700">{escape(name)}</text>'
        )
        parts.append(
            f'<text x="{x + 150:.1f}" y="{yy:.1f}" fill="{SUB}" font-size="16" '
            f'font-family="Inter">{escape(desc)}</text>'
        )
        yy += 44


def build_svg(layers: dict[str, list[str]]) -> str:
    parts = [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{WIDTH}" height="{HEIGHT}" '
        f'viewBox="0 0 {WIDTH} {HEIGHT}">',
        f'<rect width="{WIDTH}" height="{HEIGHT}" fill="{BG}"/>',
        f'<text x="48" y="52" fill="{TITLE}" font-size="32" font-family="Inter" '
        f'font-weight="700">Dactyl Manuform  ·  Graphite</text>',
        f'<text x="48" y="82" fill="{SUB}" font-size="18" font-family="Inter">'
        f"graphite_nembang  ·  50 keys  ·  lookup wallpaper</text>",
    ]

    margin_x = 36
    margin_top = 104
    margin_bottom = 28
    gap = 18
    cols, rows = 3, 2
    cell_w = (WIDTH - 2 * margin_x - (cols - 1) * gap) / cols
    cell_h = (HEIGHT - margin_top - margin_bottom - (rows - 1) * gap) / rows

    order = ["_BASE", "_SYM", "_NAV", "_QWERTY", "_ADJUST"]
    base = layers["_BASE"]
    for idx, layer in enumerate(order):
        col = idx % cols
        row = idx // cols
        x = margin_x + col * (cell_w + gap)
        y = margin_top + row * (cell_h + gap)
        panel(parts, x, y, cell_w, cell_h, layer, layers[layer], base)

    legend_panel(
        parts,
        margin_x + 2 * (cell_w + gap),
        margin_top + 1 * (cell_h + gap),
        cell_w,
        cell_h,
    )
    parts.append("</svg>")
    return "\n".join(parts)


def main() -> None:
    layers = parse_layers(KEYMAP.read_text())
    SVG_OUT.write_text(build_svg(layers))
    subprocess.run(
        [
            "rsvg-convert",
            "-w",
            str(WIDTH),
            "-h",
            str(HEIGHT),
            "-o",
            str(PNG_OUT),
            str(SVG_OUT),
        ],
        check=True,
    )
    SVG_OUT.unlink(missing_ok=True)
    print(PNG_OUT)


if __name__ == "__main__":
    main()
