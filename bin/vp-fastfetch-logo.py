#!/usr/bin/env python3
"""Virtual☆Paradise — colour the fastfetch logo with the theme gradient.

fastfetch/logo.mask is the logo's shape (█ and spaces). Every cell gets its own
colour along the diagonal, sampled from the active theme's gradient
(bin/vp_gradient.py), the same way the shell banner is drawn - so the logo
follows the theme and every palette instead of shipping baked-in colour bands.

    vp-fastfetch-logo.py [mask] [output]
    defaults: ~/.config/fastfetch/logo.mask  ~/.config/fastfetch/logo.txt
"""
import os
import sys

# No __pycache__ next to the scripts in ~/.local/bin.
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import vp_gradient  # noqa: E402

# A terminal cell is about twice as tall as it is wide: weigh rows double so
# the gradient runs at a visual 45 degrees, like the banner's.
ROW_WEIGHT = 2.0


def render(mask_lines, stops):
    height = len(mask_lines)
    width = max((len(line) for line in mask_lines), default=0)
    span = max(1.0, (width - 1) + ROW_WEIGHT * (height - 1))
    out = []
    for y, line in enumerate(mask_lines):
        cells = []
        for x, char in enumerate(line):
            if char == " ":
                cells.append(" ")
                continue
            r, g, b = vp_gradient.sample(stops, (x + ROW_WEIGHT * y) / span)
            cells.append(f"\033[38;2;{r};{g};{b}m{char}")
        out.append("".join(cells) + "\033[0m")
    return "\n".join(out) + "\n"


def main():
    config = os.path.expanduser("~/.config/fastfetch")
    mask = sys.argv[1] if len(sys.argv) > 1 else os.path.join(config, "logo.mask")
    output = sys.argv[2] if len(sys.argv) > 2 else os.path.join(config, "logo.txt")
    with open(mask, encoding="utf-8") as fh:
        lines = fh.read().rstrip("\n").split("\n")
    text = render(lines, vp_gradient.stops())
    tmp = output + ".tmp"
    with open(tmp, "w", encoding="utf-8") as fh:
        fh.write(text)
    os.replace(tmp, output)


if __name__ == "__main__":
    main()
