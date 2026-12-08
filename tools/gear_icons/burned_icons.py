#!/usr/bin/env python3
"""
Renders the inventory icons of the burned-up cigarette and cigar (#456): the base stage-4 cigarette and the cigar's
stage-4 icon, charred - nearly black, with a little of the shape's shading left - into addons/litter/data/ui:

- gear_burned_cig_x_ca.paa from addons/base/data/ui/gear_cig4_x_ca.paa
- gear_burned_cigar_x_ca.paa from addons/cigars/data/ui/gear_cigar4_x_ca.paa

Run from the repository root:

    python tools/gear_icons/burned_icons.py
"""

import os
import tempfile

from PIL import Image, ImageOps

import gear_icons as gi

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
UI = os.path.join(ROOT, "addons", "litter", "data", "ui")

ICONS = {
    "gear_burned_cig_x_ca": "addons/base/data/ui/gear_cig4_x_ca.paa",
    "gear_burned_cigar_x_ca": "addons/cigars/data/ui/gear_cigar4_x_ca.paa",
}


def char(icon):
    """Grey shading of the icon, squeezed into dark soot tones; the alpha stays."""
    alpha = icon.getchannel("A")
    grey = ImageOps.grayscale(icon.convert("RGB"))
    soot = ImageOps.colorize(grey, black=(14, 12, 10), white=(78, 70, 62))
    out = soot.convert("RGBA")
    out.putalpha(alpha)
    return out


def main():
    os.makedirs(UI, exist_ok=True)
    tmp = tempfile.mkdtemp()
    for name, src in ICONS.items():
        png = os.path.join(tmp, name + "_src.png")
        gi.hemtt_convert(os.path.join(ROOT, src), png)
        icon = char(Image.open(png).convert("RGBA"))
        out_png = os.path.join(ROOT, ".hemttout", "icons", name + ".png")
        os.makedirs(os.path.dirname(out_png), exist_ok=True)
        icon.save(out_png)
        gi.hemtt_convert(out_png, os.path.join(UI, name + ".paa"))
        print(f"{name}: {src} -> addons/litter/data/ui/{name}.paa")


if __name__ == "__main__":
    main()
