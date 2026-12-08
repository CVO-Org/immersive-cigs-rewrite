#!/usr/bin/env python3
"""
Renders the inventory icons of what field-stripping leaves (#456), with the cigarette drawing of gear_icons.py:

- addons/litter/data/ui/gear_stripped_filter_x_ca.paa: the bare filter, from the base texture's filter strip.
- addons/litter/data/ui/gear_stripped_tube_x_ca.paa: a papirosa's empty cardboard tube, pinched at the mouth,
  from Belomorkanal's texture (only its plain tube part shows).

Both 128 x 128, the object centred and rising to the right at 45 degrees, larger than the cigarette icons since
they are small. Run from the repository root:

    python tools/gear_icons/leftover_icons.py
"""

import math
import os
import tempfile

from PIL import Image, ImageFilter

import gear_icons as gi

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
UI = os.path.join(ROOT, "addons", "litter", "data", "ui")

ICONS = {
    # name: (texture, length mm, kind)
    "gear_stripped_filter_x_ca": ("addons/base/data/texture.paa", 23.5,
                                  dict(filter_mm=23.5, diam_mm=gi.DIAM_MM, paper_px_mm=gi.STRIP_PX_MM, px_mm=gi.PX_MM * 2.6)),
    "gear_stripped_tube_x_ca": ("addons/belomorkanal/data/texture.paa", 60.0,
                                dict(filter_mm=60.0, diam_mm=gi.DIAM_MM, paper_px_mm=gi.STRIP_PX_MM, px_mm=gi.PX_MM * 1.25,
                                     pinch=0.5)),
}


def centred_icon(cig):
    """gear_icons.cig_icon's dark rim and 45 degree turn, but centred in the icon."""
    ss = gi.SS
    pad = 4 * ss
    rim = Image.new("RGBA", (cig.width + 2 * pad, cig.height + 2 * pad), (0, 0, 0, 0))
    halo = Image.new("L", rim.size, 0)
    halo.paste(cig.getchannel("A"), (pad, pad))
    rim.putalpha(halo.filter(ImageFilter.MaxFilter(2 * (ss // 2) + 1)).point(lambda v: v * 0.55))
    rim.alpha_composite(cig, (pad, pad))
    rot = rim.rotate(gi.ANGLE, expand=True, resample=Image.BICUBIC)
    canvas = Image.new("RGBA", (128 * ss, 128 * ss), (0, 0, 0, 0))
    canvas.alpha_composite(rot, ((canvas.width - rot.width) // 2, (canvas.height - rot.height) // 2))
    return canvas.resize((128, 128), Image.LANCZOS)


def main():
    os.makedirs(UI, exist_ok=True)
    tmp = tempfile.mkdtemp()
    for name, (tex_path, length, kind) in ICONS.items():
        png = os.path.join(tmp, os.path.basename(os.path.dirname(os.path.dirname(tex_path))) + ".png")
        if not os.path.exists(png):
            gi.hemtt_convert(os.path.join(ROOT, tex_path), png)
        tex = Image.open(png).convert("RGB")
        v_centre, _ = gi.find_logo_v(tex)
        # the bare filter: only the orange part, like the model (u 0.571 -> 0.419), not the printed band next to it
        saved = gi.FILTER_U
        if name == "gear_stripped_filter_x_ca":
            gi.FILTER_U = (429, saved[1])
        cig = gi.cigarette(tex, length, False, v_centre or 140, kind)
        gi.FILTER_U = saved
        icon = centred_icon(cig)
        out_png = os.path.join(ROOT, ".hemttout", "icons", name + ".png")
        os.makedirs(os.path.dirname(out_png), exist_ok=True)
        icon.save(out_png)
        gi.hemtt_convert(out_png, os.path.join(UI, name + ".paa"))
        print(f"{name}: {out_png} -> addons/litter/data/ui/{name}.paa")


if __name__ == "__main__":
    main()
