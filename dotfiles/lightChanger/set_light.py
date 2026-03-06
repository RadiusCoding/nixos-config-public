#!/usr/bin/env python3
"""
Reads pywal's colour palette from ~/.cache/wal/colors.json,
picks the most "light-friendly" colour (vibrant + visible on a bulb),
and sends it to the light API.
"""

import json
import colorsys
import os
import urllib.request

COLORS_JSON = os.path.expanduser("~/.cache/wal/colors.json")
API_URL = "http://192.168.0.125:5555/colour"


def hex_to_rgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i : i + 2], 16) for i in (0, 2, 4))


def light_friendliness(r, g, b):
    """Score a colour on how good it would look on a smart bulb.

    We want:
      - High saturation (vivid colours look best on bulbs, greys look washed out)
      - Medium-high brightness (too dark = bulb basically off, too bright/white = boring)
      - Penalise very dark and very light colours
    """
    h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)

    # Saturation is king — a pure grey is useless on a bulb
    sat_score = s

    # Brightness sweet spot: ideal around 0.5-0.8
    # Penalise very dark (<0.15) and very light/white (>0.9)
    if v < 0.15:
        bright_score = v * 2  # heavily penalised
    elif v > 0.9:
        bright_score = 1.0 - (v - 0.9) * 5  # penalise near-white
    else:
        bright_score = 0.7 + 0.3 * v  # gentle reward for brightness

    return sat_score * 2 + bright_score


def pick_best_colour(colors):
    """Pick the most light-friendly colour from the palette."""
    best = None
    best_score = -1

    for name, hex_val in colors.items():
        r, g, b = hex_to_rgb(hex_val)
        score = light_friendliness(r, g, b)
        if score > best_score:
            best_score = score
            best = (name, hex_val, r, g, b)

    return best


def main():
    try:
        with open(COLORS_JSON) as f:
            data = json.load(f)
    except (FileNotFoundError, json.JSONDecodeError) as e:
        print(f"Error reading colors file: {e}")
        return

    # Gather all colours (special + numbered)
    all_colours = {}
    all_colours.update(data.get("special", {}))
    all_colours.update(data.get("colors", {}))

    if not all_colours:
        print("No colors found in palette")
        return

    name, hex_val, r, g, b = pick_best_colour(all_colours)
    print(f"Picked {name} = {hex_val} (r={r}, g={g}, b={b})")

    payload = json.dumps({"r": r, "g": g, "b": b}).encode()
    req = urllib.request.Request(
        API_URL, data=payload, headers={"Content-Type": "application/json"}
    )
    try:
        with urllib.request.urlopen(req, timeout=5) as resp:
            print(f"API response: {resp.status} {resp.read().decode()}")
    except Exception as e:
        print(f"Error calling light API: {e}")


if __name__ == "__main__":
    main()
