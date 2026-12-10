#!/usr/bin/env python3
"""
Builds the CVO Raven Zippo of addons/propaganda: the refillable lighter of addons/core in copper, with the CVO raven
etched into its front.

    python tools/models/raven_zippo.py            # model, textures (PNG -> PAA with ImageToPAA), rvmat, gear icon
    python tools/models/raven_zippo.py --no-paa   # PNGs only (in .hemttout/raven_zippo/)

Reads:
    addons/core/data/lighter/lighter.p3d, lighter.paa, lighter_nohq.paa, lighter_smdi.paa   the plain Zippo
    addons/propaganda/data/cvo_stencil_black_ca.paa                                         the CVO raven (owner's art)
Writes:
    addons/propaganda/data/zippo_raven/
        zippo_raven.p3d         the Zippo's model, its faces pointing at the textures below (a magazine's model
                                can't be retextured, so the look needs its own model)
        zippo_raven_co.paa      the Zippo's brushing at 1024 px in copper, the old print gone, the raven etched in:
                                darker, matte, the brushing blurred in the recess
        zippo_raven_nohq.paa    the Zippo's normal map with the raven as a shallow groove
        zippo_raven_smdi.paa    less specular and less glossy in the recess
        zippo_raven.rvmat       the Zippo's material, highlights tinted copper
        model.cfg
    addons/propaganda/data/ui/gear_zippo_raven_x_ca.paa   the gear icon, rendered from the model
    .hemttout/raven_zippo/preview.png                     renders and the three textures' front face (not committed)

The raven goes on the top face of the body (the face below the lid seam), upright with its head towards the lid,
where the plain Zippo has its print. The print is filled in first, row by row from the steel beside it.
"""

import argparse
import os
import subprocess
import sys

import numpy as np
from PIL import Image, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, "tools", "gear_icons"))
sys.path.insert(0, HERE)
import mlod  # noqa: E402

CORE = os.path.join(ROOT, "addons", "core", "data", "lighter")
PROP = os.path.join(ROOT, "addons", "propaganda", "data")
OUT = os.path.join(PROP, "zippo_raven")
PNG_DIR = os.path.join(ROOT, ".hemttout", "raven_zippo")
PAA_TOOL = r"D:\SteamLibrary\steamapps\common\Arma 3 Tools\ImageToPAA\ImageToPAA.exe"
OLD_PATH = "zrn\\cigs\\addons\\core\\data\\lighter\\lighter"
NEW_PATH = "zrn\\cigs\\addons\\propaganda\\data\\zippo_raven\\zippo_raven"

S = 1024                     # texture size (the plain Zippo's are 512)
K = S / 512                  # scale from the plain Zippo's pixel UVs (tools/gear_icons/mlod.py --faces --size 512)
FRONT = (1, 329, 212, 511)   # the top face of the body (face 3): u0, v0, u1, v1, lid seam at v0
PRINT_V = (355, 470)         # the rows of the plain Zippo's print on the front face (512 px)
INSET = 10                   # keeps the faces' bevels (512 px)
RAVEN_W = 168                # width of the raven (512 px): about 30 of the face's 37 mm
COPPER = (196, 118, 72)      # the copper tone of the colour map
SPECULAR = "{1,0.72,0.52,0}"  # copper-tinted highlights (the plain lighter: white)
DEPTH = 2.6                  # groove depth for the normal map, in pixels of slope


def hemtt_png(paa, png):
    if os.path.exists(png):
        os.remove(png)      # hemtt doesn't overwrite
    subprocess.run(["hemtt", "utils", "paa", "convert", paa, png], check=True, capture_output=True)
    return Image.open(png)


def to_paa(png, paa):
    if os.path.exists(paa):
        os.remove(paa)
    subprocess.run([PAA_TOOL, png, paa], check=True, capture_output=True)
    if not os.path.exists(paa):
        raise RuntimeError(f"ImageToPAA wrote no {paa}")


def box(r, inset=0):
    u0, v0, u1, v1 = r
    return tuple(int(round(c * K)) for c in (u0 + inset, v0 + inset, u1 - inset, v1 - inset))


def print_mask(co, smdi, nohq):
    """The plain Zippo's print on the front face (512 px): darker than its row in the colour map, less specular in
    the smdi, a slope in the normal map; grown by two pixels. True = print."""
    u0, v0, u1, v1 = FRONT[0] + INSET, PRINT_V[0], FRONT[2] - INSET, PRINT_V[1]
    m = np.zeros((512, 512), dtype=bool)
    lum = np.asarray(co.convert("L"), dtype=np.float32)[v0:v1, u0:u1]
    spec = np.asarray(smdi, dtype=np.float32)[v0:v1, u0:u1, 1]
    n = np.asarray(nohq, dtype=np.float32)[v0:v1, u0:u1]
    hit = lum < np.median(lum, axis=1, keepdims=True) - 22
    hit |= spec < np.median(spec, axis=1, keepdims=True) - 35
    hit |= (np.abs(n[..., 0] - 128) > 9) | (np.abs(n[..., 1] - np.median(n[..., 1])) > 9)
    m[v0:v1, u0:u1] = hit
    grown = Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(5))
    return np.asarray(grown) > 0


def clean_front(img, mask):
    """The print filled in along each row from the steel to its left and right (the brushing runs along the rows),
    then scaled up to the texture size."""
    a = np.asarray(img, dtype=np.float32).copy()
    xs = np.arange(a.shape[1])
    for y in np.nonzero(mask.any(axis=1))[0]:
        hole = mask[y]
        for c in range(a.shape[2]):
            a[y, hole, c] = np.interp(xs[hole], xs[~hole], a[y, ~hole, c])
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).resize((S, S), Image.LANCZOS)


def raven_mask():
    """The raven from the spray stencil as a clean etching mask at texture scale: the spray dust and the speckles
    at its edge removed, the outline smoothed. 1 = etched, 0 = polished (the daggers stay polished)."""
    a = hemtt_png(os.path.join(PROP, "cvo_stencil_black_ca.paa"), os.path.join(PNG_DIR, "stencil.png")).getchannel("A")
    a = a.point(lambda p: 255 if p > 128 else 0)
    # opening removes the dust, closing fills the speckled holes inside the body
    a = a.filter(ImageFilter.MinFilter(7)).filter(ImageFilter.MaxFilter(7))
    a = a.filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.MinFilter(5))
    a = a.filter(ImageFilter.GaussianBlur(2.5)).point(lambda p: 255 if p > 128 else 0)
    a = a.crop(a.getbbox())
    w = int(RAVEN_W * K)
    h = round(a.height * w / a.width)
    a = a.resize((w, h), Image.LANCZOS)
    full = Image.new("L", (S, S), 0)
    u0, v0, u1, v1 = box(FRONT)
    full.paste(a, ((u0 + u1 - w) // 2, (v0 + v1 - h) // 2 + int(2 * K)))
    return np.asarray(full, dtype=np.float32) / 255


def blurred(m, radius):
    return np.asarray(Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(radius)),
                      dtype=np.float32) / 255


def texture_co(base, m, pm):
    img = clean_front(base.convert("RGB"), pm)
    # copper: the steel's brightness in a copper tone (the highlights go a bit pale, like polished copper)
    lum = np.asarray(img.convert("L"), dtype=np.float32)[..., None] / 255
    copper = np.array(COPPER, dtype=np.float32)
    rgb = lum * copper * 1.35 + np.clip(lum - 0.75, 0, 1) * 160
    img = Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8))
    rgb = np.asarray(img, dtype=np.float32)
    # in the recess the brushing is etched away: blurred, darker, a fine grain on top
    frost = np.asarray(img.filter(ImageFilter.GaussianBlur(3)), dtype=np.float32)
    grain = np.random.default_rng(7).normal(0, 7, (S, S, 1)).astype(np.float32)
    etched = frost * 0.58 + grain
    # a thin dark line along the inside of the edge, the wall of the groove
    edge = np.asarray(Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.FIND_EDGES)
                      .filter(ImageFilter.GaussianBlur(0.8)), dtype=np.float32)[..., None] / 255
    mm = m[..., None]
    out = rgb * (1 - mm) + etched * mm
    out = out * (1 - 0.35 * np.clip(edge * 2, 0, 1))
    return Image.fromarray(np.clip(out, 0, 255).astype(np.uint8))


def nohq_rgb(base):
    # the plain Zippo's normal map is swizzled (DXT5nm): x in alpha, y in green
    _, g, b, a = base.split()
    return Image.merge("RGB", (a, g, b))


def texture_nohq(base, m, pm):
    img = clean_front(nohq_rgb(base), pm)
    n = np.asarray(img, dtype=np.float32) / 127.5 - 1
    # the groove: height = -depth in the raven, soft walls
    h = blurred(m, 1.6) * -DEPTH
    dx = np.gradient(h, axis=1)
    dy = np.gradient(h, axis=0)
    # R = towards +u, G = towards -v (up the texture), as the plain Zippo's bevels show
    nx, ny, nz = n[..., 0] - dx, n[..., 1] + dy, n[..., 2]
    ln = np.sqrt(nx * nx + ny * ny + nz * nz)
    out = np.stack([nx / ln, ny / ln, nz / ln], axis=-1)
    return Image.fromarray(np.clip((out + 1) * 127.5, 0, 255).astype(np.uint8))


def texture_smdi(base, m, pm):
    img = clean_front(base.convert("RGB"), pm)
    rgb = np.asarray(img, dtype=np.float32).copy()
    rgb[..., 0] = 255
    soft = blurred(m, 0.8)
    rgb[..., 1] *= 1 - 0.55 * soft      # specular
    rgb[..., 2] *= 1 - 0.6 * soft       # gloss
    return Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8))


def rvmat():
    with open(os.path.join(CORE, "lighter.rvmat"), encoding="utf-8") as fh:
        text = fh.read()
    text = text.replace("specular[] = {1,1,1,0};", f"specular[] = {SPECULAR};")
    return text.replace("core\\data\\lighter\\lighter_", "propaganda\\data\\zippo_raven\\zippo_raven_")


def model_cfg():
    with open(os.path.join(CORE, "model.cfg"), encoding="utf-8") as fh:
        text = fh.read()
    return text.replace("class lighter: Default {};", "class zippo_raven: Default {};")


def render(model, size, yaw, pitch, roll=0.0):
    from lighters import render_icon
    return render_icon(model, size, yaw, pitch, roll)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--no-paa", action="store_true", help="PNGs only: no PAAs, no model, no icon")
    args = parser.parse_args()
    os.makedirs(PNG_DIR, exist_ok=True)

    m = raven_mask()
    co, nohq, smdi = (hemtt_png(os.path.join(CORE, f"lighter{s}.paa"), os.path.join(PNG_DIR, f"base{s}.png"))
                      for s in ("", "_nohq", "_smdi"))
    pm = print_mask(co, smdi.convert("RGB"), nohq_rgb(nohq))
    tex = {
        "zippo_raven_co": texture_co(co, m, pm),
        "zippo_raven_nohq": texture_nohq(nohq, m, pm),
        "zippo_raven_smdi": texture_smdi(smdi, m, pm),
    }
    for name, img in tex.items():
        img.save(os.path.join(PNG_DIR, name + ".png"))
    if args.no_paa:
        return

    os.makedirs(OUT, exist_ok=True)
    for name in tex:
        to_paa(os.path.join(PNG_DIR, name + ".png"), os.path.join(OUT, name + ".paa"))

    model = mlod.load(os.path.join(CORE, "lighter.p3d"))
    for lod in model["lods"]:
        for f in lod["faces"]:
            if f["tex"].lower() == OLD_PATH + ".paa":
                f["tex"] = NEW_PATH + "_co.paa"
            if f["mat"].lower() == OLD_PATH + ".rvmat":
                f["mat"] = NEW_PATH + ".rvmat"
    p3d = os.path.join(OUT, "zippo_raven.p3d")
    mlod.save(model, p3d)
    with open(os.path.join(OUT, "zippo_raven.rvmat"), "w", newline="\n") as fh:
        fh.write(rvmat())
    with open(os.path.join(OUT, "model.cfg"), "w", newline="\n") as fh:
        fh.write(model_cfg())

    # gear icon: straight onto the front, lid up, like the plain Zippo's
    png = os.path.join(PNG_DIR, "gear_zippo_raven_x_ca.png")
    render(p3d, 128, 0, 89, 0).save(png)
    os.makedirs(os.path.join(PROP, "ui"), exist_ok=True)
    from gear_icons import hemtt_convert
    hemtt_convert(png, os.path.join(PROP, "ui", "gear_zippo_raven_x_ca.paa"))

    views = [(0, 89, 0), (30, 50, 0), (200, 30, 0), (90, 5, 0)]
    sheet = Image.new("RGBA", (256 * 4, 256 + 330), (70, 70, 70, 255))
    for k, (yaw, pitch, roll) in enumerate(views):
        sheet.alpha_composite(render(p3d, 256, yaw, pitch, roll), (256 * k, 0))
    u0, v0, u1, v1 = box(FRONT)
    for k, name in enumerate(tex):
        crop = tex[name].crop((u0, v0, u1, v1)).convert("RGBA")
        crop = crop.resize((340, round(340 * crop.height / crop.width)), Image.LANCZOS)
        sheet.alpha_composite(crop, (k * 342, 256 + 10))
    out = os.path.join(PNG_DIR, "preview.png")
    sheet.save(out)
    print(f"preview: {out}")


if __name__ == "__main__":
    main()
