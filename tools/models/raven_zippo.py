#!/usr/bin/env python3
"""
Builds the CVO Raven Zippos of addons/propaganda: the refillable lighter of addons/core with the CVO raven on its
front, in one of the looks below.

    python tools/models/raven_zippo.py               # brass: model, textures (PNG -> PAA with ImageToPAA), rvmat, icon
    python tools/models/raven_zippo.py --look black  # the same for the black one
    python tools/models/raven_zippo.py --no-paa      # PNGs only (in .hemttout/raven_zippo/)

Looks (--look), each in addons/propaganda/data/<name>/:
    brass   zippo_raven_brass: the brushing in brass, the raven etched in: a darker, matte recess, the brushing blurred
            in it, a groove in the normal map, less specular and glossy. The members' lighter.
    black   zippo_raven_black: black satin paint over the steel, worn through at the edges, rubbed off in patches,
            scratched; the raven a shallow recess filled with glossy white enamel, chipped here and there;
            ZORN in serif capitals on the lid's front, also in white enamel. Zorn's.
    copper  zippo_raven: the brass look in copper. Shelved, not in the mod.

Reads:
    addons/core/data/lighter/lighter.p3d, lighter.paa, lighter_nohq.paa, lighter_smdi.paa   the plain Zippo
    addons/propaganda/data/cvo_stencil_black_ca.paa                                         the CVO raven (owner's art)
Writes, per look:
    addons/propaganda/data/<name>/
        <name>.p3d              the Zippo's model, its faces pointing at the textures below (a magazine's model
                                can't be retextured, so every look needs its own model)
        <name>_co.paa, <name>_nohq.paa, <name>_smdi.paa   1024 px, the plain Zippo's print gone
        <name>.rvmat            the Zippo's material (brass and copper: tinted highlights), model.cfg
    addons/propaganda/data/ui/gear_<name>_x_ca.paa      the gear icon, rendered from the model
    .hemttout/raven_zippo/preview_<look>.png            renders and the three textures' front face (not committed)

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
PNG_DIR = os.path.join(ROOT, ".hemttout", "raven_zippo")
PAA_TOOL = r"D:\SteamLibrary\steamapps\common\Arma 3 Tools\ImageToPAA\ImageToPAA.exe"
OLD_PATH = "zrn\\cigs\\addons\\core\\data\\lighter\\lighter"
NEW_DIR = "zrn\\cigs\\addons\\propaganda\\data\\"

S = 1024                     # texture size (the plain Zippo's are 512)
K = S / 512                  # scale from the plain Zippo's pixel UVs (tools/gear_icons/mlod.py --faces --size 512)
FRONT = (1, 329, 212, 511)   # the top face of the body (face 3): u0, v0, u1, v1, lid seam at v0
PRINT_V = (355, 470)         # the rows of the plain Zippo's print on the front face (512 px)
INSET = 10                   # keeps the faces' bevels (512 px)
RAVEN_W = 168                # width of the raven (512 px): about 30 of the face's 37 mm
COPPER = (196, 118, 72)      # the copper tone of the colour map
SPECULAR = "{0.9,0.65,0.47,1}"  # copper-tinted highlights (the plain lighter: white)
BRASS = (212, 166, 80)       # the brass tone
BRASS_SPECULAR = "{0.9,0.81,0.56,1}"
DEPTH = 2.6                  # groove depth for the normal map, in pixels of slope
SHINE = 0.25                 # the specular maps are this strong: more burns out in the inspect view (#571)
LOOKS = {
    "copper": dict(name="zippo_raven", specular=SPECULAR, depth=DEPTH, tone=COPPER),
    "brass": dict(name="zippo_raven_brass", specular=BRASS_SPECULAR, depth=DEPTH, tone=BRASS),
    # the enamel fills the groove almost to the top
    "black": dict(name="zippo_raven_black", specular="{0.9,0.9,0.9,1}", depth=1.0, engraving="ZORN"),
}
PAINT = (27, 27, 29)         # black paint
ENAMEL = (234, 231, 222)     # white enamel, a little warm
LID = (2, 208, 213, 327)     # the lid's front face (face 19): u0, v0, u1, v1, the lid's top at v0, the seam at v1
NAME_H = 24                  # cap height of the engraved name (512 px): about 4 of the lid's 21 mm
NAME_FONT = r"C:\Windows\Fonts\DejaVuSerif-Bold.ttf"  # DejaVu Serif (Bitstream Vera licence: free to use)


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


def shine(img, factor):
    """A specular map with its specular (green) multiplied."""
    r, g, b = img.convert("RGB").split()
    return Image.merge("RGB", (r, g.point(lambda p: min(255, round(p * factor))), b))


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


def name_mask(text):
    """The name in serif capitals, centred on the lid's front face, at texture scale. 1 = engraved."""
    from PIL import ImageDraw, ImageFont
    if not os.path.exists(NAME_FONT):
        raise SystemExit(f"{NAME_FONT} not found: DejaVu Serif is needed for the engraved name")
    # drawn large, then scaled down, for clean edges
    big = 8
    font = ImageFont.truetype(NAME_FONT, int(NAME_H * K * big * 1.37))
    l, t, r, b = font.getbbox(text)
    img = Image.new("L", (r - l + 4 * big, b - t + 4 * big), 0)
    ImageDraw.Draw(img).text((2 * big - l, 2 * big - t), text, font=font, fill=255)
    img = img.crop(img.getbbox())
    h = int(NAME_H * K)
    w = round(img.width * h / img.height)
    img = img.resize((w, h), Image.LANCZOS)
    full = Image.new("L", (S, S), 0)
    u0, v0, u1, v1 = box(LID)
    full.paste(img, ((u0 + u1 - w) // 2, (v0 + v1 - h) // 2))
    return np.asarray(full, dtype=np.float32) / 255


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


def texture_co(base, m, pm, tone=COPPER):
    """Copper or brass, the raven etched in."""
    img = clean_front(base.convert("RGB"), pm)
    # copper: the steel's brightness in a copper tone (the highlights go a bit pale, like polished copper)
    lum = np.asarray(img.convert("L"), dtype=np.float32)[..., None] / 255
    copper = np.array(tone, dtype=np.float32)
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


def texture_nohq(base, m, pm, depth=DEPTH, wear=None):
    img = clean_front(nohq_rgb(base), pm)
    n = np.asarray(img, dtype=np.float32) / 127.5 - 1
    # the groove: height = -depth in the raven, soft walls
    h = blurred(m, 1.6) * -depth
    if wear is not None:
        # where the paint is worn through, the steel lies a hair lower: a small step at each chip's edge
        h = h - 0.7 * blurred(wear, 0.7) * (1 - m)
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


def wear_mask(nohq_clean, m, seed=11):
    """Where the black paint is worn through to the steel (1 = bare): the edges and bevels (from the normal map's
    slope), ragged; a few rubbed patches; scratches. Not inside the raven: the enamel lies below the surface."""
    rng = np.random.default_rng(seed)
    n = np.asarray(nohq_clean, dtype=np.float32) / 127.5 - 1
    slope = np.sqrt(n[..., 0] ** 2 + n[..., 1] ** 2)
    edge = blurred(np.clip((slope - 0.06) / 0.2, 0, 1), 2.5)

    def noise(cells, blur):
        small = rng.random((cells, cells)).astype(np.float32)
        img = Image.fromarray((small * 255).astype(np.uint8)).resize((S, S), Image.BICUBIC)
        return np.asarray(img.filter(ImageFilter.GaussianBlur(blur)), dtype=np.float32) / 255

    fine = noise(256, 1.0)
    mid = noise(48, 3)
    big = noise(12, 8)
    # the edges: worn through where the edge is strong and the fine noise lets it, so the border is ragged
    worn = np.clip((edge * 1.1 + fine * 0.75 - 1.08) * 6, 0, 1)
    # rubbed patches where a thumb and a pocket wear the paint
    worn += np.clip((mid * 0.6 + big * 0.7 - 0.93) * 6, 0, 1)
    # scratches: thin straight lines, most of them short
    scr = Image.new("L", (S, S), 0)
    from PIL import ImageDraw
    d = ImageDraw.Draw(scr)
    for _ in range(170):
        x, y = rng.random(2) * S
        a = rng.random() * np.pi
        ln = rng.choice([6, 10, 18, 30, 55]) * (0.5 + rng.random())
        d.line([x, y, x + np.cos(a) * ln, y + np.sin(a) * ln], fill=int(150 + rng.random() * 105), width=1)
    worn += np.asarray(scr, dtype=np.float32) / 255
    worn = np.clip(worn, 0, 1)
    return worn * (1 - blurred(m, 1.0))


def enamel_chips(m, seed=5):
    """Small spots where the enamel has chipped out of the groove (1 = chipped), mostly near its edge."""
    rng = np.random.default_rng(seed)
    small = rng.random((180, 180)).astype(np.float32)
    n = np.asarray(Image.fromarray((small * 255).astype(np.uint8)).resize((S, S), Image.BICUBIC)
                   .filter(ImageFilter.GaussianBlur(1.2)), dtype=np.float32) / 255
    inner = blurred((m > 0.5).astype(np.float32), 4)            # < 1 near the edge of the raven
    near_edge = np.clip((1 - inner) * 2.2, 0, 1)
    return np.clip((n + near_edge * 0.22 - 0.86) * 12, 0, 1) * (m > 0.5)


def texture_co_black(base, m, pm, wear, chips):
    steel = np.asarray(clean_front(base.convert("RGB"), pm), dtype=np.float32)
    rng = np.random.default_rng(3)
    paint = np.array(PAINT, dtype=np.float32) + rng.normal(0, 2.5, (S, S, 1)).astype(np.float32)
    # the paint is a bit lighter where it's rubbed but not yet through
    paint = paint + 22 * blurred(wear, 4)[..., None]
    enamel = np.array(ENAMEL, dtype=np.float32) + rng.normal(0, 3, (S, S, 1)).astype(np.float32)
    # the groove wall shows as a thin dark line around the enamel
    edge = np.asarray(Image.fromarray(((m > 0.5) * 255).astype(np.uint8)).filter(ImageFilter.FIND_EDGES)
                      .filter(ImageFilter.GaussianBlur(0.9)), dtype=np.float32)[..., None] / 255
    enamel = enamel * (1 - 0.45 * np.clip(edge * 2, 0, 1))
    w, c, mm = wear[..., None], chips[..., None], m[..., None]
    outside = paint * (1 - w) + steel * w
    # a chip shows the bottom of the groove: rough steel, in shadow
    inside = enamel * (1 - c) + steel * 0.45 * c
    out = outside * (1 - mm) + inside * mm
    return Image.fromarray(np.clip(out, 0, 255).astype(np.uint8))


def texture_smdi_black(base, m, pm, wear, chips):
    steel = np.asarray(clean_front(base.convert("RGB"), pm), dtype=np.float32)
    w, c, mm = wear[..., None], chips[..., None], m[..., None]
    paint = np.array((255, 70, 105), dtype=np.float32)            # satin paint
    enamel = np.array((255, 150, 205), dtype=np.float32)          # glossy enamel
    outside = paint * (1 - w) + steel * w
    inside = enamel * (1 - c) + steel * 0.5 * c
    out = outside * (1 - mm) + inside * mm
    out[..., 0] = 255
    return Image.fromarray(np.clip(out, 0, 255).astype(np.uint8))


def rvmat(name, specular):
    with open(os.path.join(CORE, "lighter.rvmat"), encoding="utf-8") as fh:
        text = fh.read()
    text = text.replace("specular[] = {0.9,0.9,0.9,1};", f"specular[] = {specular};")
    return text.replace("core\\data\\lighter\\lighter_", f"propaganda\\data\\{name}\\{name}_")


def model_cfg(name):
    with open(os.path.join(CORE, "model.cfg"), encoding="utf-8") as fh:
        text = fh.read()
    return text.replace("class lighter: Default {};", f"class {name}: Default {{}};")


def render(model, size, yaw, pitch, roll=0.0):
    from lighters import render_icon
    return render_icon(model, size, yaw, pitch, roll)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--look", choices=sorted(LOOKS), default="brass", help="which look to build (default brass)")
    parser.add_argument("--no-paa", action="store_true", help="PNGs only: no PAAs, no model, no icon")
    args = parser.parse_args()
    look = LOOKS[args.look]
    name = look["name"]
    out_dir = os.path.join(PROP, name)
    new_path = NEW_DIR + name + "\\" + name
    os.makedirs(PNG_DIR, exist_ok=True)

    m = raven_mask()
    co, nohq, smdi = (hemtt_png(os.path.join(CORE, f"lighter{s}.paa"), os.path.join(PNG_DIR, f"base{s}.png"))
                      for s in ("", "_nohq", "_smdi"))
    smdi = shine(smdi, 1 / SHINE)
    pm = print_mask(co, smdi, nohq_rgb(nohq))
    if args.look == "black":
        # the name: in white enamel like the raven, never chipped (the letters are too fine)
        chips = enamel_chips(m)
        if look.get("engraving"):
            m = np.maximum(m, name_mask(look["engraving"]))
        wear = wear_mask(clean_front(nohq_rgb(nohq), pm), m)
        tex = {
            name + "_co": texture_co_black(co, m, pm, wear, chips),
            name + "_nohq": texture_nohq(nohq, m, pm, look["depth"], wear),
            name + "_smdi": texture_smdi_black(smdi, m, pm, wear, chips),
        }
    else:
        tex = {
            name + "_co": texture_co(co, m, pm, look["tone"]),
            name + "_nohq": texture_nohq(nohq, m, pm, look["depth"]),
            name + "_smdi": texture_smdi(smdi, m, pm),
        }
    tex[name + "_smdi"] = shine(tex[name + "_smdi"], SHINE)
    for tname, img in tex.items():
        img.save(os.path.join(PNG_DIR, tname + ".png"))
    if args.no_paa:
        return

    os.makedirs(out_dir, exist_ok=True)
    for tname in tex:
        to_paa(os.path.join(PNG_DIR, tname + ".png"), os.path.join(out_dir, tname + ".paa"))

    model = mlod.load(os.path.join(CORE, "lighter.p3d"))
    for lod in model["lods"]:
        for f in lod["faces"]:
            if f["tex"].lower() == OLD_PATH + ".paa":
                f["tex"] = new_path + "_co.paa"
            if f["mat"].lower() == OLD_PATH + ".rvmat":
                f["mat"] = new_path + ".rvmat"
    p3d = os.path.join(out_dir, name + ".p3d")
    mlod.save(model, p3d)
    with open(os.path.join(out_dir, name + ".rvmat"), "w", newline="\n") as fh:
        fh.write(rvmat(name, look["specular"]))
    with open(os.path.join(out_dir, "model.cfg"), "w", newline="\n") as fh:
        fh.write(model_cfg(name))

    # gear icon: straight onto the front, lid up, like the plain Zippo's
    icon = f"gear_{name}_x_ca"
    png = os.path.join(PNG_DIR, icon + ".png")
    render(p3d, 128, 0, 89, 0).save(png)
    os.makedirs(os.path.join(PROP, "ui"), exist_ok=True)
    from gear_icons import hemtt_convert
    hemtt_convert(png, os.path.join(PROP, "ui", icon + ".paa"))

    views = [(0, 89, 0), (30, 50, 0), (200, 30, 0), (90, 5, 0)]
    sheet = Image.new("RGBA", (256 * 4, 256 + 330), (70, 70, 70, 255))
    for k, (yaw, pitch, roll) in enumerate(views):
        sheet.alpha_composite(render(p3d, 256, yaw, pitch, roll), (256 * k, 0))
    u0, v0, u1, v1 = box(FRONT)
    for k, tname in enumerate(tex):
        crop = tex[tname].crop((u0, v0, u1, v1)).convert("RGBA")
        crop = crop.resize((340, round(340 * crop.height / crop.width)), Image.LANCZOS)
        sheet.alpha_composite(crop, (k * 342, 256 + 10))
    out = os.path.join(PNG_DIR, f"preview_{args.look}.png")
    sheet.save(out)
    print(f"preview: {out}")


if __name__ == "__main__":
    main()
