#!/usr/bin/env python3
"""
Quick preview of the vending machine models without the game: perspective, flat-shaded, painter's algorithm.
Window packs, plate and sign get their textures; everything else is shaded with the texture's average colour.
Good for proportions and layout - the real look (chrome, glass) only shows in game (autotest suite 'vending').

    python tools/models/vending_preview.py                       # .hemttout/vending/preview.png
    python tools/models/vending_preview.py --out preview.png --brands marlboro camel matelot parliament nil
"""

import argparse
import os
import sys
import tempfile

import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, "tools", "gear_icons"))
sys.path.insert(0, HERE)
import mlod  # noqa: E402
from gear_icons import hemtt_convert, warp  # noqa: E402

DATA = os.path.join(ROOT, "addons", "vending", "data")
PNG_DIR = os.path.join(ROOT, ".hemttout", "vending")
BG = (92, 98, 104)
LIGHT = np.array([0.45, 0.75, 0.5])  # towards the light, model space (x = the machine's left, y up, z forward)
LIGHT = LIGHT / np.linalg.norm(LIGHT)


def load_png(path_in_mod):
    """Texture path as written in the model (zrn\\cigs\\addons\\...) -> PIL image, or None."""
    rel = path_in_mod.lower().replace("zrn\\cigs\\", "").replace("\\", os.sep)
    name = os.path.splitext(os.path.basename(rel))[0]
    png = os.path.join(PNG_DIR, name + ".png")
    if os.path.dirname(rel).endswith(os.path.join("vending", "data")) and os.path.exists(png):
        return Image.open(png).convert("RGBA")
    paa = os.path.join(ROOT, rel)
    if not os.path.exists(paa):
        return None
    tmp = os.path.join(tempfile.mkdtemp(prefix="vending_preview_"), name + ".png")
    hemtt_convert(paa, tmp)
    return Image.open(tmp).convert("RGBA")


def sign_texture(text="CIGARETTES"):
    img = Image.new("RGBA", (512, 128), (26, 26, 26, 255))
    try:
        font = ImageFont.truetype("arialbd.ttf", 64)
    except OSError:
        font = ImageFont.load_default()
    d = ImageDraw.Draw(img)
    w = d.textlength(text, font=font)
    d.text(((512 - w) / 2, 28), text, fill=(242, 239, 230, 255), font=font)
    return img


def look_at(eye, target):
    eye, target = np.array(eye, float), np.array(target, float)
    f = target - eye
    f /= np.linalg.norm(f)
    r = np.cross([0, 1, 0], f)  # the engine's left-handed space: right = up x forward
    r /= np.linalg.norm(r)
    u = np.cross(f, r)
    return eye, r, u, f


def render(path, eye, target, size=(900, 900), fov=0.6, textures=None):
    lod = mlod.load(path)["lods"][0]
    pts = np.array([p["pos"] for p in lod["points"]])
    eye, r, u, f = look_at(eye, target)
    rel = pts - eye
    cam = np.stack([rel @ r, rel @ u, rel @ f], axis=1)
    focal = size[0] / 2 / np.tan(fov / 2)
    scr = np.stack([size[0] / 2 + cam[:, 0] / cam[:, 2] * focal, size[1] / 2 - cam[:, 1] / cam[:, 2] * focal], axis=1)

    ss = 2
    img = Image.new("RGBA", (size[0] * ss, size[1] * ss), BG + (255,))
    avg = {}
    order = []
    for face in lod["faces"]:
        idx = [v[0] for v in face["verts"]]
        c = pts[idx].mean(axis=0)
        outward = -np.array(lod["normals"][face["verts"][0][1]])  # stored normals point inwards
        if np.dot(outward, eye - c) <= 0:
            continue  # back face
        # depth along the view axis, so thin layers in front of a big panel (sign, plate) are drawn after it
        order.append((float(np.dot(c - eye, f)), face, idx, outward))
    order.sort(key=lambda t: -t[0])

    for _, face, idx, outward in order:
        quad = [tuple(scr[i] * ss) for i in idx]
        shade = 0.45 + 0.55 * max(0.0, float(np.dot(outward, LIGHT)))
        sel = [k for k, v in face["sel"].items() if v]
        tex_key = face["tex"]
        tex = None
        for s in sel:
            if textures and s in textures:
                tex = textures[s]
        if tex is None:
            if tex_key not in avg:
                timg = load_png(tex_key)
                avg[tex_key] = (timg, tuple(np.array(timg.convert("RGBA")).reshape(-1, 4).mean(axis=0)) if timg else (200, 0, 200, 255))
            timg, colour = avg[tex_key]
            uvs = [(v[2], v[3]) for v in face["verts"]]
            in_unit = all(-0.001 <= a <= 1.001 and -0.001 <= b <= 1.001 for a, b in uvs)
            if timg is not None and in_unit and len(idx) == 4 and ("pack_" in "".join(sel) or "plate" in sel or "sign" in sel):
                tex = timg
        layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
        if tex is not None and len(idx) == 4:
            uvs = [(v[2], v[3]) for v in face["verts"]]
            w, h = tex.size
            us, vs = [a for a, _ in uvs], [b for _, b in uvs]
            box = (round(min(us) * w), round(min(vs) * h), round(max(us) * w), round(max(vs) * h))
            crop = tex.crop(box)
            # corners in crop order TL, TR, BR, BL by their UVs
            corner = {}
            for k, (a, b) in enumerate(uvs):
                corner[(a > (min(us) + max(us)) / 2, b > (min(vs) + max(vs)) / 2)] = quad[k]
            q = [corner[(False, False)], corner[(True, False)], corner[(True, True)], corner[(False, True)]]
            face_img, mask = warp(crop.convert("RGB"), q, img.size)
            face_img = face_img.point(lambda p: int(p * (0.75 + 0.25 * shade)))
            img.paste(face_img.convert("RGBA"), (0, 0), mask)
        else:
            colour = avg[tex_key][1]
            rgb = tuple(int(min(255, ch * shade)) for ch in colour[:3])
            alpha = int(colour[3])
            ImageDraw.Draw(layer).polygon(quad, fill=rgb + (alpha,))
            img = Image.alpha_composite(img, layer)
    return img.resize(size, Image.LANCZOS)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--out", default=os.path.join(PNG_DIR, "preview.png"))
    parser.add_argument("--brands", nargs=8, default=["marlboro", "camel", "matelot", "parliament", "nil", "kosmos", "ernte_23", "sobranie"])
    args = parser.parse_args()

    textures = {"sign": sign_texture()}
    for i, brand in enumerate(args.brands, start=1):
        textures[f"pack_{i}"] = load_png(f"zrn\\cigs\\addons\\{brand}\\data\\texture.paa")

    wall = os.path.join(DATA, "vending_wall.p3d")
    pole = os.path.join(DATA, "vending_pole.p3d")
    views = [
        render(wall, (0, 1.55, 2.4), (0, 1.55, 0.15), textures=textures),
        render(wall, (1.3, 1.85, 1.6), (0, 1.5, 0.15), textures=textures),
        render(pole, (-1.6, 1.6, 3.2), (0, 1.0, 0.15), textures=textures),
    ]
    sheet = Image.new("RGB", (900 * len(views), 900), BG)
    for k, v in enumerate(views):
        sheet.paste(v.convert("RGB"), (900 * k, 0))
    os.makedirs(os.path.dirname(args.out) or ".", exist_ok=True)
    sheet.save(args.out)
    print(f"wrote {args.out}")


if __name__ == "__main__":
    main()
