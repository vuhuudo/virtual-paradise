#!/usr/bin/env python3
import os, sys

# No __pycache__ next to the scripts in ~/.local/bin.
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import vp_gradient  # noqa: E402  (the theme gradient, shared with theme-switcher.sh)

def main():
    cava_path = os.path.expanduser("~/.config/cava/config")
    if not os.path.exists(cava_path):
        return

    theme_name = sys.argv[1] if len(sys.argv) > 1 else ""
    colors_file = os.path.expanduser("~/.local/state/omarchy/current/theme/colors.toml")

    user_theme_colors = os.path.expanduser(f"~/.config/omarchy/themes/{theme_name}/colors.toml")
    system_theme_colors = f"/usr/share/omarchy/themes/{theme_name}/colors.toml"

    # Follow the active theme files, including a custom Virtual Paradise
    # palette. The old hardcoded cyberpunk branch ignored every custom color.
    target_colors = colors_file
    if os.path.exists(user_theme_colors):
        target_colors = user_theme_colors
    elif os.path.exists(system_theme_colors):
        target_colors = system_theme_colors

    # Cava takes eight evenly spaced colours, bottom to top: sample the theme
    # gradient at eight points.
    stops = vp_gradient.stops(target_colors)
    c1, c2, c3, c4, c5, c6, c7, c8 = (
        "#%02x%02x%02x" % vp_gradient.sample(stops, i / 7) for i in range(8))

    with open(cava_path, "r", encoding="utf-8", errors="ignore") as f:
        lines = f.readlines()

    palette = {
        "gradient_color_1": c1,
        "gradient_color_2": c2,
        "gradient_color_3": c3,
        "gradient_color_4": c4,
        "gradient_color_5": c5,
        "gradient_color_6": c6,
        "gradient_color_7": c7,
        "gradient_color_8": c8,
    }

    new_lines = []
    for line in lines:
        matched = False
        for k, v in palette.items():
            if line.startswith(f"{k} =") or line.startswith(f"{k}="):
                new_lines.append(f"{k} = '{v}'\n")
                matched = True
                break
        if not matched:
            new_lines.append(line)

    if new_lines == lines:
        return

    with open(cava_path, "w", encoding="utf-8") as f:
        f.writelines(new_lines)

    if os.environ.get("VP_SYNC_CAVA_NO_SIGNAL") != "1":
        os.system("pkill -USR1 cava 2>/dev/null || pkill -USR2 cava 2>/dev/null || true")

if __name__ == "__main__":
    main()
