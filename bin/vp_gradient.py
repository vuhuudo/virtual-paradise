#!/usr/bin/env python3
"""Virtual☆Paradise — the theme gradient, in one place.

The gradient runs cyan → green → pink → magenta (accent, green, the pink
role, the secondary role). Each pair is bridged by its OKLCH midpoint, taken
along the shorter hue arc: OKLCH is perceptually even, so the bridge keeps the
pair's lightness and chroma, while an sRGB blend of two far-apart hues (green
and pink are ~170° apart) passes through grey. Hyprland and Omarchy's shell
both space gradient stops evenly and stop at ten, so the layout is

    accent accent bridge1 green green bridge2 pink bridge3 magenta magenta

which gives the four main colours ~17-22% each and every bridge ~11%.

    vp_gradient.py mid <hex> <hex>       OKLCH midpoint of two colours
    vp_gradient.py bridges <c> <g> <p> <m>  the three bridges, space-separated
    vp_gradient.py stops [colors.toml]   the ten stops of the active theme
"""
import math
import os
import re
import sys

# The four main colours of the default palette; the bridges follow from them.
DEFAULT_MAIN = ("00ffee", "00ff44", "ff5cea", "ff00ff")


def _to_linear(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def _to_srgb(c):
    return 12.92 * c if c <= 0.0031308 else 1.055 * c ** (1 / 2.4) - 0.055


def oklch(hex_color):
    """#rrggbb or rrggbb -> (L, C, h in degrees)."""
    h = hex_color.lstrip("#")
    r, g, b = (_to_linear(int(h[i:i + 2], 16) / 255) for i in (0, 2, 4))
    l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ** (1 / 3)
    m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ** (1 / 3)
    s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ** (1 / 3)
    lightness = 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s
    a = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s
    bb = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
    return lightness, math.hypot(a, bb), math.degrees(math.atan2(bb, a)) % 360


def _linear_rgb(lightness, chroma, hue):
    a, b = chroma * math.cos(math.radians(hue)), chroma * math.sin(math.radians(hue))
    l = (lightness + 0.3963377774 * a + 0.2158037573 * b) ** 3
    m = (lightness - 0.1055613458 * a - 0.0638541728 * b) ** 3
    s = (lightness - 0.0894841775 * a - 1.2914855480 * b) ** 3
    return (4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
            -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
            -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s)


def to_hex(lightness, chroma, hue):
    """OKLCH -> rrggbb, lowering chroma (never hue or lightness) into sRGB."""
    while chroma > 0:
        if all(-1e-4 <= x <= 1 + 1e-4 for x in _linear_rgb(lightness, chroma, hue)):
            break
        chroma -= 0.002
    rgb = _linear_rgb(lightness, max(chroma, 0), hue)
    return "".join(f"{round(min(1, max(0, _to_srgb(max(0, x)))) * 255):02x}" for x in rgb)


def mid(a, b):
    """The OKLCH midpoint of two colours along the shorter hue arc."""
    l1, c1, h1 = oklch(a)
    l2, c2, h2 = oklch(b)
    # A grey has no meaningful hue: take the other colour's.
    if c1 < 0.02:
        h1 = h2
    if c2 < 0.02:
        h2 = h1
    turn = ((h2 - h1 + 180) % 360) - 180
    return to_hex((l1 + l2) / 2, (c1 + c2) / 2, (h1 + turn / 2) % 360)


def bridges(cyan, green, pink, magenta):
    return mid(cyan, green), mid(green, pink), mid(pink, magenta)


def layout(cyan, green, pink, magenta):
    b1, b2, b3 = bridges(cyan, green, pink, magenta)
    return [cyan, cyan, b1, green, green, b2, pink, b3, magenta, magenta]


def theme_colors_path():
    for path in ("~/.local/state/omarchy/current/theme/colors.toml",
                 "~/.config/omarchy/themes/virtual-paradise/colors.toml"):
        path = os.path.expanduser(path)
        if os.path.exists(path):
            return path
    return ""


def stops(colors_path=None):
    """The ten gradient stops (rrggbb) for the active theme.

    A theme that declares `gradient` (this one) is used as written; any other
    Omarchy theme gets the same layout built from its accent, green, magenta
    and red, so the Matrix rain and Cava still follow it.
    """
    colors = {}
    path = colors_path if colors_path is not None else theme_colors_path()
    try:
        with open(path, encoding="utf-8") as fh:
            for line in fh:
                m = re.match(r'^\s*([A-Za-z0-9_]+)\s*=\s*"([^"]+)"', line)
                if m:
                    colors[m.group(1)] = m.group(2)
    except OSError:
        pass
    if not colors:
        return layout(*DEFAULT_MAIN)
    declared = re.findall(r"#?([0-9a-fA-F]{6})\b", colors.get("gradient", ""))
    if len(declared) >= 2:
        return [h.lower() for h in declared[:10]]

    def role(*keys, fallback):
        for key in keys:
            value = colors.get(key, "").lstrip("#")
            if re.fullmatch(r"[0-9a-fA-F]{6}", value):
                return value.lower()
        return fallback

    cyan = role("accent", fallback=DEFAULT_MAIN[0])
    return layout(cyan, role("green", fallback=cyan),
                  role("magenta", fallback=cyan), role("red", "bright_magenta", fallback=cyan))


def sample(points, t):
    """The colour at 0 <= t <= 1 along evenly spaced stops, as (r, g, b)."""
    rgb = [tuple(int(p[i:i + 2], 16) for i in (0, 2, 4)) for p in points]
    if len(rgb) == 1:
        return rgb[0]
    pos = min(max(t, 0.0), 1.0) * (len(rgb) - 1)
    i = min(int(pos), len(rgb) - 2)
    f = pos - i
    return tuple(round(rgb[i][k] + (rgb[i + 1][k] - rgb[i][k]) * f) for k in range(3))


if __name__ == "__main__":
    args = sys.argv[1:]
    if args[:1] == ["mid"] and len(args) == 3:
        print(mid(args[1], args[2]))
    elif args[:1] == ["bridges"] and len(args) == 5:
        print(*bridges(*args[1:]))
    elif args[:1] == ["stops"]:
        print(*stops(args[1] if len(args) > 1 else None))
    else:
        print(__doc__.strip().split("\n\n")[-1], file=sys.stderr)
        sys.exit(2)
