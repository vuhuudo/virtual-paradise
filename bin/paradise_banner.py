#!/usr/bin/env python3
"""
Virtual☆Paradise — Standalone Cyberpunk ASCII Banner Display
Renders the theme gradient (cyan → green → pink → magenta, bin/vp_gradient.py)
diagonally across the art, following the active Omarchy theme.
"""

import os
import sys

# No __pycache__ next to the scripts in ~/.local/bin.
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import vp_gradient  # noqa: E402  (the theme gradient, shared with theme-switcher.sh)

def get_banner_art() -> str:
    raw_lines = [
        "██╗   ██╗██╗██████╗ ████████╗██╗   ██╗ █████╗ ██╗         ██████╗  █████╗ ██████╗  █████╗ ██████╗ ██╗███████╗███████╗",
        "██║   ██║██║██╔══██╗╚══██╔══╝██║   ██║██╔══██╗██║         ██╔══██╗██╔══██╗██╔══██╗██╔══██╗██╔══██╗██║██╔════╝██╔════╝",
        "██║   ██║██║██████╔╝   ██║   ██║   ██║███████║██║         ██████╔╝███████║██████╔╝███████║██║  ██║██║███████╗█████╗  ",
        "╚██╗ ██╔╝██║██╔══██╗   ██║   ██║   ██║██╔══██║██║         ██╔═══╝ ██╔══██║██╔══██╗██╔══██║██║  ██║██║╚════██║██╔══╝  ",
        " ╚████╔╝ ██║██║  ██║   ██║   ╚██████╔╝██║  ██║███████╗    ██║     ██║  ██║██║  ██║██║  ██║██████╔╝██║███████║███████╗",
        "  ╚═══╝  ╚═╝╚═╝  ╚═╝   ╚═╝    ╚═════╝ ╚═╝  ╚═╝╚══════╝    ╚═╝     ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚═════╝ ╚═╝╚══════╝╚══════╝"
    ]

    stops = vp_gradient.stops()

    h = len(raw_lines)
    w = max(len(l) for l in raw_lines)
    alpha = 2.0

    formatted_banner = []
    for r, line in enumerate(raw_lines):
        out = []
        for c, char in enumerate(line):
            if char == ' ':
                out.append(' ')
                continue
            t = (c + alpha * r) / (w + alpha * (h - 1))
            t = max(0.0, min(1.0, t))

            red, green, blue = vp_gradient.sample(stops, t)

            out.append(f"\033[38;2;{red};{green};{blue}m{char}\033[0m")
        formatted_banner.append("  " + "".join(out))
    return "\n".join(formatted_banner)

def main():
    # The banner is static art whose colors come from the active theme, so it
    # only has to be rendered once per theme. Rendering it took ~30 ms of
    # every interactive shell; the cached copy is printed in ~2 ms.
    stops = vp_gradient.stops()
    cache_dir = os.path.expanduser("~/.cache/virtual-paradise")
    cache_file = os.path.join(cache_dir, "banner.txt")
    key = ":".join(stops)

    try:
        os.makedirs(cache_dir, exist_ok=True)
        with open(cache_file, "r") as fh:
            cached = fh.read()
        if cached.startswith(f"# {key}"):
            sys.stdout.write(cached.split("\n", 1)[1])
            return
    except OSError:
        pass

    art = get_banner_art()
    output = f"\n{art}\n"

    try:
        with open(cache_file, "w") as fh:
            fh.write(f"# {key}\n{output}")
    except OSError:
        pass

    print(output, end="")

if __name__ == "__main__":
    main()
