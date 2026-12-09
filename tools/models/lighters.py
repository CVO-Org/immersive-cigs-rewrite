#!/usr/bin/env python3
"""
Builds the small lighting items of addons/core (issue #464): models, textures, materials and gear icons.

    python tools/models/lighters.py            # models, textures (PNG -> PAA with ImageToPAA), rvmats, icons
    python tools/models/lighters.py --no-paa   # PNGs only (in .hemttout/lighters/), no PAA, no icons
    python tools/models/lighters.py --preview  # also a sheet of the models from four sides: .hemttout/lighters/preview.png

Writes:
    addons/core/data/lighter_disposable/
        disposable.p3d          Bic-style disposable lighter: slim oval body, metal hood, flint wheel, thumb button.
                                The body and the button are the hiddenSelection `camo` (cigs_lighter_cheap, green).
        disposable_cricket.p3d  the same model with the orange texture in its faces (cigs_lighter_cricket): a weapon
                                holder shows the magazine's model and can't retexture it, so every look needs a model.
        disposable_<look>_co.paa, parts_co.paa, plastic.rvmat, metal.rvmat
    addons/core/data/matches_storm/
        matches_storm.p3d       a box of six thick storm matches, closed (cigs_matches_hunting)
        matches_storm_open.p3d  the same box, its drawer pulled out (cigs_matches_hunting_openObject)
    addons/core/data/matchbook/
        matchbook.p3d           a folded cardboard matchbook, closed, cover up (cigs_matchbook)
    addons/core/data/UI/gear_matchbook_x_ca.paa, gear_matches_hunting_x_ca.paa (rendered from the models)

Every model lies on the ground: y up, the lowest point at y = 0 and autocenter = 0 in the visual and geometry LODs,
so a pickup object placed at ground height sits on the ground. Each has a visual LOD, a shadow volume and a geometry
LOD with its mass. Model space as in tools/models/vending.py (x = the model's left, y = up, z = forward).
Placed like the cigarette packs: seen from above, the top of the item (a lighter's hood, the readable side of a label)
points forward (+z). The builders below work along x; main() turns the models before saving (mlod.turn).

Everything is generated from code (shapes, flat colours, noise, Pillow's own CC0 font): own work, no photos, stock or
marketplace pixels.
"""

import argparse
import math
import os
import shutil
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, "tools", "gear_icons"))
sys.path.insert(0, HERE)
import mlod  # noqa: E402
from vending import Mesh, RES_GEOMETRY, RES_SHADOW, to_paa, _font  # noqa: E402

CORE = os.path.join(ROOT, "addons", "core", "data")
PNG_DIR = os.path.join(ROOT, ".hemttout", "lighters")
PREFIX = "zrn\\cigs\\addons\\core\\data\\"
MM = 0.001


def P(folder, name):
    return PREFIX + folder + "\\" + name


def rect(x, y, w, h, size):
    """A pixel rectangle of a square texture as a quad_axis uv (u0, v0, u1, v1)."""
    sw, sh = size if isinstance(size, tuple) else (size, size)
    return (x / sw, y / sh, (x + w) / sw, (y + h) / sh)


def remap(m, start, r):
    """Maps the 0..1 UVs of the faces added since `start` into the rectangle r = (u0, v0, u1, v1)."""
    u0, v0, u1, v1 = r
    for f in m.faces[start:]:
        f["verts"] = [(pi, n, u0 + (u1 - u0) * u, v0 + (v1 - v0) * v) for pi, n, u, v in f["verts"]]


def cylinder_z(m, x, y, z0, z1, r, sides, tex, mat, sels, side_uv, cap_uv):
    """A closed cylinder along z with smooth sides: the side maps onto side_uv, both caps onto cap_uv."""
    ang = [2 * math.pi * (k + 0.5) / sides for k in range(sides)]
    rings = [[(x + r * math.cos(a), y + r * math.sin(a), z) for a in ang] for z in (z0, z1)]
    ids = [[m.point(p, sels) for p in ring] for ring in rings]
    start = len(m.faces)
    for k in range(sides):
        j = (k + 1) % sides
        mid = (math.cos(ang[k]) + math.cos(ang[j]), math.sin(ang[k]) + math.sin(ang[j]), 0.0)
        m.poly([rings[0][k], rings[0][j], rings[1][j], rings[1][k]],
               [(k / sides, 1), ((k + 1) / sides, 1), ((k + 1) / sides, 0), (k / sides, 0)], tex, mat, sels, mid,
               shared=[ids[0][k], ids[0][j], ids[1][j], ids[1][k]])
    remap(m, start, side_uv)
    start = len(m.faces)
    for ring, out in ((rings[0], (0, 0, -1)), (rings[1], (0, 0, 1))):
        for k in range(1, sides - 1):
            pts = [ring[0], ring[k], ring[k + 1]]
            m.poly(pts, [(0.5 + (p[0] - x) / (2 * r), 0.5 - (p[1] - y) / (2 * r)) for p in pts], tex, mat, sels, out)
    remap(m, start, cap_uv)


def oval(a, b, n, sides, phase=0.0):
    """A superellipse |z/a|^n + |y/b|^n = 1 as (angle, z, y): n = 2 an ellipse, larger n squarer."""
    out = []
    for k in range(sides):
        t = 2 * math.pi * k / sides + phase
        c, s = math.cos(t), math.sin(t)
        out.append((t, a * math.copysign(abs(c) ** (2 / n), c), b * math.copysign(abs(s) ** (2 / n), s)))
    return out


def oval_prism_x(m, x0, x1, cy, prof, tex, mat, sels, side_uv, cap_uv=None, caps=(True, True)):
    """Extrudes the profile (from oval(), around y = cy, z = 0) along x from x0 to x1, smooth sides.
    side_uv: u along x (x0 -> u0, x1 -> u1), v around the profile (angle 0 -> v0, 2 pi -> v1).
    cap_uv: rectangle for the end caps, planar."""
    sides = len(prof)
    rings = [[(x, cy + y, z) for _, z, y in prof] for x in (x0, x1)]
    ids = [[m.point(p, sels) for p in ring] for ring in rings]
    u0, v0, u1, v1 = side_uv
    for k in range(sides):
        j = (k + 1) % sides
        tk, tj = prof[k][0], prof[j][0] if j else prof[0][0] + 2 * math.pi
        vk = v0 + (v1 - v0) * (tk - prof[0][0]) / (2 * math.pi)
        vj = v0 + (v1 - v0) * (tj - prof[0][0]) / (2 * math.pi)
        out = (0.0, prof[k][2] + prof[j][2], prof[k][1] + prof[j][1])
        m.poly([rings[0][k], rings[0][j], rings[1][j], rings[1][k]], [(u0, vk), (u0, vj), (u1, vj), (u1, vk)],
               tex, mat, sels, out, shared=[ids[0][k], ids[0][j], ids[1][j], ids[1][k]])
    if cap_uv:
        za = max(abs(z) for _, z, _ in prof)
        yb = max(abs(y) for _, _, y in prof)
        cu0, cv0, cu1, cv1 = cap_uv
        for ring, out, on in ((rings[0], (-1, 0, 0), caps[0]), (rings[1], (1, 0, 0), caps[1])):
            if not on:
                continue
            for k in range(1, sides - 1):
                pts = [ring[0], ring[k], ring[k + 1]]
                uvs = [(cu0 + (cu1 - cu0) * (0.5 + p[2] / (2 * za)), cv0 + (cv1 - cv0) * (0.5 - (p[1] - cy) / (2 * yb))) for p in pts]
                m.poly(pts, uvs, tex, mat, sels, out)


def closed_box_lod(boxes, res, mass=None, props=()):
    m = Mesh()
    for k, b in enumerate(boxes, start=1):
        m.closed_box(*b, sels=(f"Component{k:02d}",) if mass is not None else ())
    m.mass = mass
    return m.to_lod(res, props, sharp_all=True)


def assemble(visual, boxes, mass):
    """visual LOD + shadow volume + geometry with mass, all lying on y = 0, autocenter = 0."""
    ac = (("autocenter", "0"),)
    lods = [visual.to_lod(1.0, ac), closed_box_lod(boxes, RES_SHADOW), closed_box_lod(boxes, RES_GEOMETRY, mass, ac)]
    return dict(version=257, lods=lods)


def rvmat(specular, power, fresnel=(1.3, 0.8), env=True, diffuse=1.0):
    """A Super shader material with flat stages (no texture maps of its own)."""
    stages = [
        "#(argb,8,8,3)color(0.5,0.5,1,1,NOHQ)",
        "#(argb,8,8,3)color(0.5,0.5,0.5,0.5,DT)",
        "#(argb,8,8,3)color(0,0,0,0,MC)",
        "#(argb,8,8,3)color(1,1,1,1,AS)",
        f"#(argb,8,8,3)color(1,{specular:g},{min(1.0, power / 160):g},1,SMDI)",
        "#(ai,64,64,1)fresnel({:g},{:g})".format(*fresnel),
        "a3\\data_f\\env_land_co.paa" if env else "#(argb,8,8,3)color(0,0,0,1,CO)",
    ]
    d, s = diffuse, specular
    out = [f"""// generated by tools/models/lighters.py
ambient[] = {{{d:g},{d:g},{d:g},1}};
diffuse[] = {{{d:g},{d:g},{d:g},1}};
forcedDiffuse[] = {{0,0,0,0}};
emmisive[] = {{0,0,0,1}};
specular[] = {{{s:g},{s:g},{s:g},1}};
specularPower = {power};
PixelShaderID = "Super";
VertexShaderID = "Super";
class StageTI {{
    texture = "a3\\data_f\\default_ti_ca.paa";
}};
"""]
    for k, t in enumerate(stages, start=1):
        out.append(f"""class Stage{k} {{
    texture = "{t}";
    uvSource = "tex";
    class uvTransform {{
        aside[] = {{1,0,0}};
        up[] = {{0,1,0}};
        dir[] = {{0,0,0}};
        pos[] = {{0,0,0}};
    }};
}};
""")
    return "".join(out)


def model_cfg(models, sections):
    body = "\n".join(f"    class {name}: Default {{{' sections[] = {' + ', '.join(chr(34) + s + chr(34) for s in sections) + '};' if sections else ''} }};" for name in models)
    return f"""// generated by tools/models/lighters.py
// Gives each model here its own CfgModels entry and a skeleton (issue #343).
class CfgSkeletons {{
    class Default {{
        isDiscrete = 1;
        skeletonInherit = "";
        skeletonBones[] = {{}};
    }};
    class cigs_static {{
        isDiscrete = 1;
        skeletonInherit = "";
        skeletonBones[] = {{"cigs_root", ""}};
    }};
}};

class CfgModels {{
    class Default {{
        sectionsInherit = "";
        sections[] = {{}};
        skeletonName = "cigs_static";
    }};
{body}
}};
"""


# ---------- texture helpers ----------

def noise(h, w, seed, blur=1.0):
    img = Image.fromarray((np.random.default_rng(seed).random((h, w)) * 255).astype(np.uint8))
    return np.asarray(img.filter(ImageFilter.GaussianBlur(blur)), dtype=float) / 255


def tint(base, amount, n):
    """base rgb (0..255) varied by noise n (0..1) by +-amount."""
    return np.clip(np.array(base, float)[None, None, :] * (1 + amount * (n[..., None] - 0.5) * 2), 0, 255)


def paste(img, arr, x, y):
    img.paste(Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8)), (x, y))


def text_centre(d, box, text, size, fill, bold=0, anchor_mid=True):
    f = _font(size)
    l, t, r, b = d.textbbox((0, 0), text, font=f, stroke_width=bold)
    x = box[0] + (box[2] - box[0] - (r - l)) / 2 - l
    y = box[1] + (box[3] - box[1] - (b - t)) / 2 - t
    d.text((x, y), text, font=f, fill=fill, stroke_width=bold, stroke_fill=fill)


def fit_text(d, box, text, fill, bold=0, max_size=200):
    """The largest font size that fits text into box, centred."""
    size = max_size
    while size > 6:
        l, t, r, b = d.textbbox((0, 0), text, font=_font(size), stroke_width=bold)
        if r - l <= box[2] - box[0] and b - t <= box[3] - box[1]:
            break
        size -= 1
    text_centre(d, box, text, size, fill, bold)


def flame(d, cx, cy, h, fill, inner=None):
    """A simple flame: two mirrored curves to a point."""
    pts = []
    for k in range(25):
        t = k / 24
        x = math.sin(t * math.pi) ** 0.8 * (1 - t) ** 0.3 * h * 0.36
        y = cy + h / 2 - t * h
        pts.append((cx + x * (1 - 0.25 * t), y))
    pts += [(cx - (px - cx) * 0.9, py) for px, py in reversed(pts)]
    d.polygon(pts, fill=fill)
    if inner:
        flame(d, cx, cy + h * 0.16, h * 0.55, inner)


# ---------- the disposable lighter ----------
# A Bic-style lighter lying on its side: 80 mm long (x), 25 mm wide (z), 14 mm thick (y); the hood and wheel at +x.

DL = dict(x0=-40.0, x1=26.0, hood=36.5, a=12.5, b=7.0, ha=11.6, hb=6.2)
DL_TEX = 512, 256   # body texture: the side strip u 0..416 (x), v around; caps and button right of it
DL_SIDE = (0, 0, 416, 256)
DL_CAP = (424, 8, 80, 48)
DL_BUTTON = (424, 72, 80, 176)
PARTS = 256
PARTS_CHROME = (0, 0, 256, 128)
PARTS_KNURL = (0, 128, 128, 128)
PARTS_DARK = (128, 128, 128, 128)

LOOKS = {
    # name: body colour, highlight colour, button colour, label
    "green": dict(body=(18, 150, 70), shade=(6, 70, 34), button=(28, 28, 30), alpha_look=True, item="cheap"),
    "orange": dict(body=(240, 108, 18), shade=(170, 62, 6), button=(170, 210, 30), alpha_look=False, item="cricket"),
}


def disposable_visual(look_tex):
    m = Mesh()
    cy = DL["b"]
    t = lambda name: P("lighter_disposable", name)  # noqa: E731
    mt, mp = t("plastic.rvmat"), t("metal.rvmat")
    pt = t("parts_co.paa")
    body = oval(DL["a"], DL["b"], 3.0, 24, phase=math.pi / 24)
    oval_prism_x(m, DL["x0"] * MM, DL["x1"] * MM, cy * MM, [(a, z * MM, y * MM) for a, z, y in body], look_tex, mt, ("camo",),
                 rect(*DL_SIDE, DL_TEX), rect(*DL_CAP, DL_TEX))
    hood = oval(DL["ha"], DL["hb"], 3.0, 24, phase=math.pi / 24)
    oval_prism_x(m, DL["x1"] * MM, DL["hood"] * MM, cy * MM, [(a, z * MM, y * MM) for a, z, y in hood], pt, mp, (),
                 rect(*PARTS_CHROME, PARTS), rect(*PARTS_DARK, PARTS), caps=(False, True))
    # the flint wheel on top of the hood, at the back half (-z); the thumb button in front of it (+z)
    cylinder_z(m, (DL["hood"] + 1.6) * MM, cy * MM, -8.0 * MM, -0.8 * MM, 3.7 * MM, 16, pt, mp, (),
               rect(*PARTS_KNURL, PARTS), rect(*PARTS_DARK, PARTS))
    start = len(m.faces)
    m.box((DL["hood"] - 4.0) * MM, (DL["hood"] + 2.6) * MM, (cy - 4.4) * MM, (cy + 4.4) * MM, 0.2 * MM, 9.2 * MM, look_tex, mt, ("camo",),
          uvs={f: rect(*DL_BUTTON, DL_TEX) for f in ("+x", "-x", "+y", "-y", "+z", "-z")})
    # the gas valve nozzle beside the wheel
    m.box((DL["hood"]) * MM, (DL["hood"] + 1.4) * MM, (cy - 1.2) * MM, (cy + 1.2) * MM, -0.6 * MM, 0.6 * MM, pt, mp, (),
          uvs={f: rect(*PARTS_DARK, PARTS) for f in ("+x", "-x", "+y", "-y", "+z", "-z")})
    return m


def disposable_model(look):
    tex = P("lighter_disposable", f"disposable_{look}_co.paa")
    boxes = [(DL["x0"] * MM, (DL["hood"] + 5.4) * MM, 0.0, 2 * DL["b"] * MM, -DL["a"] * MM, DL["a"] * MM)]
    return assemble(disposable_visual(tex), boxes, 0.02)


def tex_disposable(look):
    c = LOOKS[look]
    w, h = DL_TEX
    img = Image.new("RGB", (w, h), c["body"])
    n = noise(h, w, 7, 0.6)
    x, y, sw, sh = DL_SIDE
    # around the body: v = angle / 2 pi from +z: the top (+y) at v 0.25, the far side (-z) at 0.5, the bottom at 0.75.
    # Shade the edges darker (the oval's sides), keep the flat faces bright.
    v = (np.arange(sh) + 0.5) / sh
    ang = v * 2 * math.pi + math.pi / 24
    flat = np.abs(np.sin(ang)) ** 2.5   # 1 on the flat faces (top, bottom), 0 on the narrow sides
    body = np.array(c["body"], float)
    shade = np.array(c["shade"], float)
    col = shade[None, :] + (body - shade)[None, :] * (0.55 + 0.45 * flat)[:, None]
    arr = np.repeat(col[:, None, :], sw, axis=1) * (0.96 + 0.08 * n[:sh, :sw, None])
    if c["alpha_look"]:
        # a see-through body: the darker gas tank inside, the liquid line along it, a bright reflex on the top face
        u = (np.arange(sw) + 0.5) / sw
        tank = ((u > 0.04) & (u < 0.97))[None, :] & (flat[:, None] > 0.35)
        arr = np.where(tank[..., None], arr * 0.78, arr)
        liquid = (u > 0.04) & (u < 0.62)
        arr[:, liquid] *= 0.88
        reflex = np.exp(-((v - 0.18) / 0.03) ** 2)
        arr += (reflex[:, None, None] * 70)
    img_arr = np.asarray(img, dtype=float).copy()
    img_arr[y:y + sh, x:x + sw] = arr
    img = Image.fromarray(np.clip(img_arr, 0, 255).astype(np.uint8))
    d = ImageDraw.Draw(img)
    # a small moulded label on the bottom face (v 0.75): the "child resistant / keep away" text block, generic
    lx0, lx1 = int(sw * 0.20), int(sw * 0.62)
    ly0, ly1 = int(sh * 0.70), int(sh * 0.80)
    if c["alpha_look"]:
        d.rectangle([lx0, ly0, lx1, ly1], fill=tuple(int(k * 0.85) for k in c["body"]))
        for k in range(3):
            yy = ly0 + 5 + k * 8
            d.line([lx0 + 8, yy, lx1 - 8 - k * 30, yy], fill=tuple(min(255, int(k2 * 1.25)) for k2 in c["body"]), width=2)
    else:
        d.rectangle([lx0, ly0, lx1, ly1], fill=(245, 240, 230))
        for k in range(3):
            yy = ly0 + 5 + k * 8
            d.line([lx0 + 8, yy, lx1 - 8 - k * 30, yy], fill=(60, 60, 60), width=2)
        # a printed band on the top face: a small white wordmark-free stripe with dots
        ty = int(sh * 0.25)
        d.rectangle([int(sw * 0.55), ty - 3, int(sw * 0.92), ty + 3], fill=(255, 236, 210))
        for k in range(5):
            cx = int(sw * 0.20) + k * 16
            d.ellipse([cx - 4, ty - 4, cx + 4, ty + 4], fill=(255, 236, 210))
    # the bottom cap and the button
    d.rectangle(list(np.add(DL_CAP[:2], 0)) + [DL_CAP[0] + DL_CAP[2], DL_CAP[1] + DL_CAP[3]], fill=c["shade"])
    bx, by, bw, bh = DL_BUTTON
    bn = noise(bh, bw, 9, 0.5)
    paste(img, tint(c["button"], 0.12, bn), bx, by)
    for k in range(0, bh, 10):   # grip ridges
        d.line([bx, by + k, bx + bw, by + k], fill=tuple(int(q * 0.7) for q in c["button"]), width=2)
    return img


def tex_parts():
    img = Image.new("RGB", (PARTS, PARTS), (150, 150, 155))
    x, y, w, h = PARTS_CHROME
    n = noise(h, w, 3, 0.4)
    streak = np.repeat(noise(1, w, 4, 0.8), h, axis=0)   # brushed along v (the hood's length is u)
    v = (np.arange(h) + 0.5) / h
    band = 0.75 + 0.35 * np.abs(np.sin(v * 2 * math.pi))
    arr = (170 + 50 * (streak - 0.5) + 12 * (n - 0.5)) * band[:, None]
    paste(img, np.repeat(arr[..., None], 3, axis=2) * np.array([1.0, 1.0, 1.03]), x, y)
    x, y, w, h = PARTS_KNURL
    u = (np.arange(w) + 0.5) / w
    ridges = 0.5 + 0.5 * np.sign(np.sin(u * 2 * math.pi * 24))
    arr = np.repeat((55 + 60 * ridges)[None, :], h, axis=0) + 10 * (noise(h, w, 5) - 0.5)
    paste(img, np.repeat(arr[..., None], 3, axis=2), x, y)
    x, y, w, h = PARTS_DARK
    paste(img, np.repeat((40 + 15 * noise(h, w, 6))[..., None], 3, axis=2), x, y)
    return img


# ---------- storm matches ----------
# A card box (58 x 38 x 15 mm). Closed (matches_storm.p3d, the item and its pickup object), or its drawer pulled out
# 16 mm at +x, showing the long heads of six thick storm matches (matches_storm_open.p3d, an object of its own).

SM = dict(x=29.0, z=19.0, y=15.0, t=0.8, pull=16.0)
SM_TEX = 512
SM_TOP = (0, 0, 256, 168)
SM_BOTTOM = (256, 0, 256, 168)
SM_SIDE_A = (0, 176, 256, 66)
SM_SIDE_B = (256, 176, 256, 66)
SM_DRAWER = (0, 256, 128, 128)
SM_INSIDE = (128, 256, 64, 64)
SM_WOOD = (192, 256, 64, 64)
SM_HEAD = (256, 256, 128, 64)
SM_END = (384, 256, 128, 34)
SM_COL = (196, 52, 28)          # the box: brick red
SM_INK = (250, 232, 190)


def storm_visual(pull):
    m = Mesh()
    tex = P("matches_storm", "matches_storm_co.paa")
    mat = P("matches_storm", "card.rvmat")
    X, Z, Y, T = SM["x"] * MM, SM["z"] * MM, SM["y"] * MM, SM["t"] * MM
    R = lambda r: rect(*r, SM_TEX)  # noqa: E731
    # the sleeve: outside, open at +x
    m.box(-X, X, 0, Y, -Z, Z, tex, mat, uvs={"+y": R(SM_TOP), "-y": R(SM_BOTTOM), "+z": R(SM_SIDE_A), "-z": R(SM_SIDE_B), "-x": R(SM_END)},
          skip=("+x",))
    # its inside at the open end (dark card) and the cut edges
    inside = R(SM_INSIDE)
    m.quad_axis(1, -1, Y - T, X - 0.012, X, -Z + T, Z - T, tex, mat, uv=inside)
    m.quad_axis(2, -1, Z - T, X - 0.012, X, T, Y - T, tex, mat, uv=inside)
    m.quad_axis(2, 1, -Z + T, X - 0.012, X, T, Y - T, tex, mat, uv=inside)
    edge = R(SM_DRAWER)
    for b in ((X, X, Y - T, Y, -Z, Z), (X, X, 0, T, -Z, Z), (X, X, T, Y - T, Z - T, Z), (X, X, T, Y - T, -Z, -Z + T)):
        m.quad_axis(0, 1, X, b[2], b[3], b[4], b[5], tex, mat, uv=edge)
    if pull <= 0:
        # closed: only the drawer's end wall shows, flush with the sleeve's open end
        m.quad_axis(0, 1, X, T, Y - T, -Z + T, Z - T, tex, mat, uv=R(SM_DRAWER))
        return m
    # the drawer: floor and three walls, from inside the sleeve to its pulled-out end
    dx0, dx1 = X - 0.012, X + pull * MM
    dz, dy0, dy1 = Z - T, T, Y - T - 0.3 * MM
    w = 0.7 * MM
    dr = R(SM_DRAWER)
    m.quad_axis(1, 1, dy0 + w, dx0, dx1 - w, -dz + w, dz - w, tex, mat, uv=dr)                  # floor, inside
    m.quad_axis(1, -1, dy0, dx0, dx1, -dz, dz, tex, mat, uv=dr)                               # floor, underside
    for s in (1, -1):
        m.quad_axis(2, s, s * dz, dx0, dx1, dy0, dy1, tex, mat, uv=dr)                        # side wall, outside
        m.quad_axis(2, -s, s * (dz - w), dx0, dx1 - w, dy0 + w, dy1, tex, mat, uv=dr)         # side wall, inside
        m.quad_axis(1, 1, dy1, dx0, dx1, min(s * dz, s * (dz - w)), max(s * dz, s * (dz - w)), tex, mat, uv=dr)  # its top edge
    m.quad_axis(0, 1, dx1, dy0, dy1, -dz, dz, tex, mat, uv=dr)                                # end wall, outside
    m.quad_axis(0, -1, dx1 - w, dy0 + w, dy1, -dz + w, dz - w, tex, mat, uv=dr)               # end wall, inside
    m.quad_axis(1, 1, dy1, dx1 - w, dx1, -dz, dz, tex, mat, uv=dr)                            # its top edge
    # six matches: square sticks with long heads towards the pulled-out end, the outer ones a little askew
    floor = dy0 + w
    wood, head = R(SM_WOOD), R(SM_HEAD)
    s, hs = 2.6 * MM, 4.2 * MM
    for k in range(6):
        zc = (-12.5 + k * 5.0) * MM
        tip = dx1 - w - (0.6 + 0.4 * (k % 2)) * MM
        hx0 = tip - 17.0 * MM
        y0 = floor + (0.35 if k % 3 == 1 else 0.0) * MM
        m.box(X - 0.010, hx0, y0, y0 + s, zc - s / 2, zc + s / 2, tex, mat, skip=("-x",), uvs={f: wood for f in ("+x", "+y", "-y", "+z", "-z")})
        m.box(hx0, tip, y0 - 0.0002, y0 + hs - 0.4 * MM, zc - hs / 2, zc + hs / 2, tex, mat, uvs={f: head for f in ("+x", "-x", "+y", "-y", "+z", "-z")})
    return m


def storm_model(pull=0.0):
    X, Z, Y = SM["x"] * MM, SM["z"] * MM, SM["y"] * MM
    boxes = [(-X, X + pull * MM, 0.0, Y, -Z, Z)]
    return assemble(storm_visual(pull), boxes, 0.03)


def tex_storm():
    img = Image.new("RGB", (SM_TEX, SM_TEX), (40, 30, 24))
    d = ImageDraw.Draw(img)
    card = lambda r, col, seed, amt=0.06: paste(img, tint(col, amt, noise(r[3], r[2], seed, 0.8)), r[0], r[1])  # noqa: E731
    for r, seed in ((SM_TOP, 1), (SM_BOTTOM, 2), (SM_END, 3)):
        card(r, SM_COL, seed)
    # top: a white-bordered label, a big flame between wind lines, STORM / MATCHES
    x, y, w, h = SM_TOP
    d.rectangle([x + 6, y + 6, x + w - 7, y + h - 7], outline=SM_INK, width=3)
    d.rectangle([x + 12, y + 12, x + w - 13, y + h - 13], outline=SM_INK, width=1)
    flame(d, x + 52, y + h / 2, 104, (255, 200, 40), inner=(255, 245, 200))
    for k, yy in enumerate((y + 52, y + 70, y + 98, y + 116)):
        d.arc([x + 18 - k * 2, yy - 10, x + 92, yy + 10], 200, 340, fill=SM_INK, width=3)
    fit_text(d, (x + 98, y + 28, x + w - 18, y + 92), "STORM", SM_INK, bold=1)
    fit_text(d, (x + 100, y + 96, x + w - 20, y + 124), "MATCHES", SM_INK)
    fit_text(d, (x + 100, y + 128, x + w - 20, y + 146), "WINDPROOF  WATERPROOF", (255, 210, 120))
    # bottom: plain, a big 6 and a few lines of small print
    x, y, w, h = SM_BOTTOM
    d.rectangle([x + 6, y + 6, x + w - 7, y + h - 7], outline=SM_INK, width=2)
    fit_text(d, (x + 24, y + 24, x + 100, y + h - 24), "6", SM_INK, bold=2)
    for k in range(5):
        yy = y + 40 + k * 20
        d.line([x + 118, yy, x + w - 26 - (k % 2) * 30, yy], fill=SM_INK, width=4)
    # the two long sides: striker strips (dark brown grit) with a thin red border
    for r, seed in ((SM_SIDE_A, 11), (SM_SIDE_B, 12)):
        x, y, w, h = r
        card(r, SM_COL, seed)
        grit = noise(h - 16, w - 12, seed + 20, 0.3)
        paste(img, tint((70, 42, 30), 0.35, grit), x + 6, y + 8)
    card(SM_DRAWER, (226, 214, 188), 21, 0.08)
    card(SM_INSIDE, (82, 70, 58), 22, 0.1)
    # wood along u (the stick runs along x, so the grain lines run along u on its sides)
    x, y, w, h = SM_WOOD
    grain = np.repeat(noise(h, 1, 23, 0)[:, :1], w, axis=1)
    paste(img, tint((222, 190, 132), 0.12, grain), x, y)
    # the long head: dark grey-green composition, a small dark red tip at the far end (u high)
    x, y, w, h = SM_HEAD
    hn = noise(h, w, 24, 0.5)
    arr = tint((78, 84, 70), 0.3, hn)
    arr[:, int(w * 0.86):] = tint((120, 30, 24), 0.25, hn[:, int(w * 0.86):])
    paste(img, arr, x, y)
    return img


# ---------- the matchbook ----------
# A closed book of paper matches, 38 x 50 x 5 mm, lying cover up: the fold at +z, the tucked-in flap with its staple
# at -z, the striker across the back near the flap.

MB = dict(x=19.0, z=25.0, y=4.6, flap=8.0, ft=0.45)
MB_TEX = 512
MB_COVER = (0, 0, 256, 336)        # 38 x 50 mm -> 6.7 px/mm
MB_BACK = (256, 0, 256, 336)
MB_SIDE = (0, 344, 336, 32)        # the long sides: 50 x 4.6 mm, the fold end at u high
MB_FOLD = (0, 384, 256, 32)
MB_BOTTOM = (0, 424, 256, 24)
MB_FLAP = (256, 344, 256, 56)
MB_METAL = (256, 408, 32, 32)
MB_CREAM = (238, 228, 200)
MB_RED = (176, 30, 32)
MB_DARK = (40, 30, 30)


def matchbook_visual():
    m = Mesh()
    tex = P("matchbook", "matchbook_co.paa")
    mat = P("matchbook", "card.rvmat")
    X, Z, Y = MB["x"] * MM, MB["z"] * MM, MB["y"] * MM
    R = lambda r: rect(*r, MB_TEX)  # noqa: E731
    r = 1.1 * MM
    b = (-X, X, 0.0, Y, -Z, Z)
    from vending import face_frac

    regions = {"+y": MB_COVER, "-y": MB_BACK, "+x": MB_SIDE, "-x": MB_SIDE, "+z": MB_FOLD, "-z": MB_BOTTOM}

    def uvfn(face, p):
        u0, v0, u1, v1 = R(regions[face])
        fr, fd = face_frac(face, np.array(p), b)
        return (u0 + (u1 - u0) * fr, v0 + (v1 - v0) * fd)

    # the fold at +z is round: chamfer its two edges
    m.bevel_box(b, r, tex, mat, edges=(("+z", "+y"), ("+z", "-y")), uvfn=uvfn)
    # the flap folded up from the back over the cover's lower end, the cover tucked under it
    fz1 = -Z + MB["flap"] * MM
    ft = MB["ft"] * MM
    m.box(-X, X, Y, Y + ft, -Z - 0.15 * MM, fz1, tex, mat, uvs={"+y": R(MB_FLAP), "+z": R(MB_BOTTOM), "-z": R(MB_BOTTOM),
                                                               "+x": R(MB_BOTTOM), "-x": R(MB_BOTTOM)}, skip=("-y",))
    # the staple through the flap
    sz = -Z + 2.0 * MM
    metal = R(MB_METAL)
    for x0, x1 in ((-4.5 * MM, 4.5 * MM),):
        m.box(x0, x1, Y + ft, Y + ft + 0.35 * MM, sz - 0.5 * MM, sz + 0.5 * MM, tex, mat, uvs={f: metal for f in ("+x", "-x", "+y", "+z", "-z")}, skip=("-y",))
    return m


def matchbook_model():
    X, Z, Y = MB["x"] * MM, MB["z"] * MM, MB["y"] * MM
    boxes = [(-X, X, 0.0, Y + MB["ft"] * MM, -Z - 0.15 * MM, Z)]
    return assemble(matchbook_visual(), boxes, 0.008)


def tex_matchbook():
    img = Image.new("RGB", (MB_TEX, MB_TEX), MB_CREAM)
    d = ImageDraw.Draw(img)
    card = lambda r, col, seed, amt=0.05: paste(img, tint(col, amt, noise(r[3], r[2], seed, 0.8)), r[0], r[1])  # noqa: E731
    for rr, seed in ((MB_COVER, 1), (MB_BACK, 2), (MB_FOLD, 3), (MB_BOTTOM, 4), (MB_FLAP, 5)):
        card(rr, MB_CREAM, seed)
    # cover (v runs along z: v 0 = the fold end at +z? see the preview; the flap covers the last 8 mm at the other end)
    x, y, w, h = MB_COVER
    px = h / 50.0
    flap_px = int(MB["flap"] * px)
    top, bottom = y, y + h - flap_px   # the visible cover above the flap
    d.rectangle([x + 8, top + 8, x + w - 9, bottom - 4], outline=MB_RED, width=5)
    cx, cy = x + w / 2, top + (bottom - top) * 0.42
    d.ellipse([cx - 70, cy - 70, cx + 70, cy + 70], fill=MB_RED)
    d.ellipse([cx - 60, cy - 60, cx + 60, cy + 60], outline=MB_CREAM, width=3)
    flame(d, cx, cy + 4, 92, (255, 205, 60), inner=(255, 246, 214))
    fit_text(d, (x + 24, bottom - 74, x + w - 24, bottom - 34), "SAFETY MATCHES", MB_RED, bold=1)
    fit_text(d, (x + 40, top + 18, x + w - 40, top + 40), "* * *", MB_RED)
    # back: the striker strip near the flap end, plain card above
    x, y, w, h = MB_BACK
    sy = y + h - flap_px - 46
    grit = noise(30, w - 20, 31, 0.3)
    paste(img, tint((62, 40, 32), 0.35, grit), x + 10, sy)
    fit_text(d, (x + 30, y + 60, x + w - 30, y + 90), "STRIKE ON BACK", MB_RED)
    for k in range(3):
        d.line([x + 50, y + 120 + k * 18, x + w - 50 - k * 24, y + 120 + k * 18], fill=(150, 130, 110), width=3)
    # flap: "CLOSE COVER BEFORE STRIKING" in red on cream
    x, y, w, h = MB_FLAP
    d.rectangle([x, y, x + w - 1, y + h - 1], outline=MB_RED, width=2)
    fit_text(d, (x + 14, y + 26, x + w - 14, y + h - 8), "CLOSE COVER BEFORE STRIKING", MB_RED)
    # sides: the cover and the back as cream lines, between them the comb of paper matches with red heads at the fold end
    x, y, w, h = MB_SIDE
    paste(img, tint((214, 206, 190), 0.12, noise(h, w, 33, 0.4)), x, y)
    d.rectangle([x, y, x + w, y + 4], fill=MB_CREAM)
    d.rectangle([x, y + h - 5, x + w, y + h], fill=MB_CREAM)
    for k in range(0, w, 7):
        d.line([x + k, y + 5, x + k, y + h - 6], fill=(170, 160, 146), width=1)
    d.rectangle([x + int(w * 0.05), y + 6, x + int(w * 0.22), y + h - 7], fill=(150, 28, 30))
    # fold: the cover's card bent over, a little darker in the middle
    x, y, w, h = MB_FOLD
    for k in range(h):
        f = 0.85 + 0.15 * abs(k - h / 2) / (h / 2)
        d.line([x, y + k, x + w, y + k], fill=tuple(int(c * f) for c in MB_CREAM))
    card(MB_METAL, (180, 182, 188), 34, 0.2)
    # the cover and the back are drawn with the flap at the bottom; on the model v runs from the flap end (-z) to the
    # fold, so turn them (and the flap) by 180 degrees
    for x, y, w, h in (MB_COVER, MB_BACK, MB_FLAP):
        img.paste(img.crop((x, y, x + w, y + h)).rotate(180), (x, y))
    return img


# ---------- icons ----------

def render_icon(model_path, size, yaw, pitch, roll=0.0):
    """A 3/4 view of the model's first LOD with its own textures (tools/gear_icons/cigar_icons.py's renderer)."""
    import cigar_icons as ci
    mesh = ci.Mesh(model_path)
    yaw, pitch, roll = math.radians(yaw), math.radians(pitch), math.radians(roll)
    right = np.array([math.cos(yaw), 0, math.sin(yaw)])
    fwd = np.array([-math.sin(yaw), 0, math.cos(yaw)])
    up = np.array([0, math.cos(pitch), 0]) + fwd * math.sin(pitch)
    right, up = right * math.cos(roll) + up * math.sin(roll), up * math.cos(roll) - right * math.sin(roll)

    def place(xy):
        lo, hi = xy.min(axis=0), xy.max(axis=0)
        scale = size * 0.92 / (hi - lo).max()
        return scale, size / 2 - (lo + hi) / 2 * scale

    return ci.render(mesh, right, up, size, place)


def write_icon(img, name):
    png = os.path.join(PNG_DIR, name + ".png")
    img.save(png)
    from gear_icons import hemtt_convert
    hemtt_convert(png, os.path.join(CORE, "UI", name + ".paa"))


# ---------- main ----------

def save_model(model, path):
    mlod.save(model, path)
    mlod.load(path)
    tris = sum(len(f["verts"]) - 2 for f in model["lods"][0]["faces"])
    print(f"{os.path.relpath(path, ROOT)}: {len(model['lods'])} LODs, {tris} triangles")


def preview(paths):
    """Each model from four sides, for checking (not committed)."""
    views = [(30, 30, 0), (210, 30, 0), (0, 89, 0), (90, 5, 0)]
    rows = []
    for p in paths:
        row = Image.new("RGBA", (256 * len(views), 256), (70, 70, 70, 255))
        for k, (yaw, pitch, roll) in enumerate(views):
            row.alpha_composite(render_icon(p, 256, yaw, pitch, roll), (256 * k, 0))
        rows.append(row)
    sheet = Image.new("RGBA", (256 * len(views), 256 * len(rows)))
    for k, r in enumerate(rows):
        sheet.paste(r, (0, 256 * k))
    out = os.path.join(PNG_DIR, "preview.png")
    sheet.save(out)
    print(f"preview: {out}")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--no-paa", action="store_true", help="write the PNGs only: no PAA conversion, no icons")
    parser.add_argument("--preview", action="store_true", help="render a preview sheet of the models")
    args = parser.parse_args()
    os.makedirs(PNG_DIR, exist_ok=True)

    folders = {
        "lighter_disposable": dict(
            models={"disposable": disposable_model("green"), "disposable_cricket": disposable_model("orange")},
            textures={"disposable_green_co": lambda: tex_disposable("green"), "disposable_orange_co": lambda: tex_disposable("orange"),
                      "parts_co": tex_parts},
            materials={"plastic": rvmat(0.45, 70, (1.4, 0.4)), "metal": rvmat(0.9, 120, (2.5, 1.0), diffuse=0.7)},
            sections=["camo"]),
        "matches_storm": dict(models={"matches_storm": storm_model(), "matches_storm_open": storm_model(SM["pull"])}, textures={"matches_storm_co": tex_storm},
                              materials={"card": rvmat(0.06, 10, (1.3, 0.3), env=False)}, sections=[]),
        "matchbook": dict(models={"matchbook": matchbook_model()}, textures={"matchbook_co": tex_matchbook},
                          materials={"card": rvmat(0.06, 10, (1.3, 0.3), env=False)}, sections=[]),
    }
    # the cricket model bakes the orange texture into its body faces
    for f in folders["lighter_disposable"]["models"]["disposable_cricket"]["lods"][0]["faces"]:
        f["tex"] = f["tex"].replace("disposable_green_co", "disposable_orange_co")
    # placed like the cigarette packs (top forward, +z): the lighters are built along x with the hood at +x, so they
    # turn a quarter, hood forward; the Storm box is built with its label upside down seen from the front, so it turns
    # around (its drawer then pulls out at -x)
    for name in ("disposable", "disposable_cricket"):
        mlod.turn(folders["lighter_disposable"]["models"][name], 1)
    for name in ("matches_storm", "matches_storm_open"):
        mlod.turn(folders["matches_storm"]["models"][name], 2)

    for folder, spec in folders.items():
        out = os.path.join(CORE, folder)
        os.makedirs(out, exist_ok=True)
        for name, fn in spec["textures"].items():
            png = os.path.join(PNG_DIR, name + ".png")
            fn().save(png)
            if not args.no_paa:
                to_paa(png, os.path.join(out, name + ".paa"))
        for name, text in spec["materials"].items():
            with open(os.path.join(out, name + ".rvmat"), "w", newline="\n") as fh:
                fh.write(text)
        for name, model in spec["models"].items():
            save_model(model, os.path.join(out, name + ".p3d"))
        with open(os.path.join(out, "model.cfg"), "w", newline="\n") as fh:
            fh.write(model_cfg(list(spec["models"]), spec["sections"]))

    if args.no_paa:
        return
    write_icon(render_icon(os.path.join(CORE, "matchbook", "matchbook.p3d"), 128, 28, 40, -38), "gear_matchbook_x_ca")
    write_icon(render_icon(os.path.join(CORE, "matches_storm", "matches_storm.p3d"), 128, 30, 38, 38), "gear_matches_hunting_x_ca")
    print("icons written")
    if args.preview:
        preview([os.path.join(CORE, *p) for p in (("lighter_disposable", "disposable.p3d"), ("lighter_disposable", "disposable_cricket.p3d"),
                                                   ("matches_storm", "matches_storm.p3d"), ("matchbook", "matchbook.p3d"))])


if __name__ == "__main__":
    main()
