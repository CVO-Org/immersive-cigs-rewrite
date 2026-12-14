#!/usr/bin/env python3
"""
Builds the cigarette vending machine (issue #459): two MLOD models, their textures and materials.

    python tools/models/vending.py            # models, textures (PNG -> PAA with ImageToPAA), rvmats
    python tools/models/vending.py --no-paa   # skip the PAA conversion (PNGs land in .hemttout/vending/)
    python tools/models/vending.py --bake     # bake ambient occlusion and rounded-edge normals in Blender first

The bake (tools/models/vending_bake.py, Blender 5.3 headless) writes tools/models/bake/body_ao.png and
body_normal.png; they are committed, so a plain run needs no Blender. Bake again after changing the shape.

To look at the result in game: build, then `hemtt launch default vendingshots` (pictures in
<profile>/Screenshots/cigs_vending).

Writes into addons/vending/data/:
    vending_wall.p3d   the machine as it hangs on a wall (its back at z = 0, against the wall)
    vending_pole.p3d   the same machine on a square pole with a base plate
    *_co.paa / *_ca.paa, *.rvmat

Model space (Object Builder): x = the machine's own left (the viewer's right is -x), y = up, z = forward (the
front faces +z, like vectorDir). The origin is on the ground below the back of the machine, so both variants
stand at the right height where they are placed (autocenter = 0). Everything is generated, no third-party pixels.

hiddenSelections: price_1..price_8 (a price sticker above each knob, the middle band of a square texture, see
price_uv), pack_1..pack_8 (the pack front behind each window, mapped to the FRONT region of the shared pack
atlas, see addons/base/data/cigpack.p3d), name_1..name_8 (the brand's name on the tag below each window, the middle
band of a square texture, see name_uv), sign (the middle band of a square texture, see sign_uv), plate, body
(an atlas, see ATLAS; colour x weathering: body_<colour>_<level>_co.paa with body_<level>.rvmat), grime (dirt over
the sign and the plate, hidden on a new machine), raven (the propaganda addon's CVO raven stencil sprayed on the
viewer's right side, on every machine), stickers and stickers_more (picture stickers on the sides, the back and
underneath, one atlas, see PICTURE_STICKERS and EARLY_STICKERS; stickers_more hidden on a new machine; from tools/models/stickers/, not own work, see addons/vending/license.md).
Memory points: view, view_target, coin_slot, button_1..8, tray_1..8, light_pos, light_dir, tag_cvo, return_button,
return_cup. Column 1 is the viewer's leftmost.

Also coin.p3d: the coin lying in the coin return cup (#546), flat, its underside at y = 0.
"""

import argparse
import math
import os
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "tools", "gear_icons"))
import mlod  # noqa: E402

OUT = os.path.join(ROOT, "addons", "vending", "data")
PNG_DIR = os.path.join(ROOT, ".hemttout", "vending")
BAKE_DIR = os.path.join(ROOT, "tools", "models", "bake")
BLENDER = r"C:\Program Files\Blender Foundation\Blender 5.3\blender.exe"
PAA_TOOL = r"D:\SteamLibrary\steamapps\common\Arma 3 Tools\ImageToPAA\ImageToPAA.exe"
PREFIX = "zrn\\cigs\\addons\\vending\\data\\"
PACK_TEX = "zrn\\cigs\\addons\\base\\data\\texture.paa"
PACK_MAT = "zrn\\cigs\\addons\\base\\data\\texture.rvmat"
# the CVO raven spray stencil of the propaganda addon (ACE tag), a small easter egg on the machine's side
RAVEN_Y = 0.27     # the raven's centre: height above the box's underside, depth as a fraction of D (memory point tag_cvo)
RAVEN_Z = 0.48
RAVEN_TEX = "zrn\\cigs\\addons\\propaganda\\data\\cvo_stencil_black_ca.paa"

# ---------- sizes (metres) ----------
W = 0.73          # box width
H = 1.00          # box height
D = 0.25          # box depth
MOUNT = 1.05      # height of the box's underside above the ground: knobs at ~1.3 m
COLUMNS = 8
PITCH = 0.072     # column spacing
COL_RIGHT = -W / 2 + 0.02            # the viewer's right edge of the column area (x)
COIN_X = (W / 2 - 0.02, W / 2 - 0.12)  # coin mechanism strip, viewer's left (x from .. to)
COIN_CX = (COIN_X[0] + COIN_X[1]) / 2
TRAY = (0.03, 0.17)    # tray opening, y above the box's underside
TRAY_DEPTH = 0.13
LIP = 0.035            # height of the tray's front lip
# coin return cup (#546) in the coin plate: y of its floor and of its top (above the box's underside), width, depth, lip:
# a small recess like the pack tray, into the plate and the body, with a rounded chrome lip; the lip stays low, so from
# eye height (the cup is at ~1.4 m) the coins on its floor show over it
CUP = (0.325, 0.395)
CUP_W = 0.056
CUP_D = 0.035       # depth of the recess behind the plate's front
CUP_LIP = 0.004     # the lip's height above the floor
# the coin in the cup (#546, coin.p3d): diameter, thickness
COIN_D = 0.021
COIN_T = 0.002
KNOB_Y = 0.24
# price sticker per column (#546), between the knob's escutcheon and the tag: y from .. to, width
PRICE = (0.265, 0.283)
PRICE_W = 0.046
WIN = (0.32, 0.43)     # window, y
WIN_W = 0.062
PACK_W = 0.055         # pack front behind the window: real size, the pack is 55 x 86 mm
PACK_H = 0.086
PLATE = (0.49, 0.73)   # blank plate, y: 0.24 m tall, 0.48 m wide (PLATE_W) = 2:1, for a #(rgb,1024,512,3)text(...) texture
PLATE_W = 0.48
SIGN = (0.81, 0.96)    # sign strip, y (0.15 m tall, 0.69 m wide)
TRIM = 0.012           # chrome trim width around the front
BEVEL = 0.006          # chamfer on the box's folded edges
HOOD_BEVEL = 0.005
HOOD_T = 0.02          # rain hood on top: thickness, overhang at the front and at each side
HOOD_FRONT = 0.045
HOOD_OVER = 0.012
POLE = 0.05            # square pole
BASE = 0.40            # base plate edge
BASE_T = 0.012
MASS = 60.0            # kg (wall); the pole variant adds POLE_MASS
POLE_MASS = 25.0

# pack atlas: the front of the pack (pixels of 1024), as in addons/base/data/cigpack.p3d face 3
PACK_FRONT_UV = (512 / 1024, 451 / 1024, 873 / 1024, 1015 / 1024)  # u left, v top, u right, v bottom

RES_GEOMETRY = 1e13
RES_MEMORY = 1e15
RES_VIEWGEO = 6e15
RES_FIREGEO = 7e15
RES_SHADOW = 1e4


def col_x(i):
    """Centre x of column i (1..5, the viewer's left to right)."""
    return COL_RIGHT + PITCH * (COLUMNS - i + 0.5)


# ---------- mesh building ----------

FACE_AXIS = {"+x": (0, 1), "-x": (0, -1), "+y": (1, 1), "-y": (1, -1), "+z": (2, 1), "-z": (2, -1)}
FACES = tuple(FACE_AXIS)


def face_frac(face, p, b):
    """Where point p lies on the face of box b = (x0, x1, y0, y1, z0, z1), as (right, down) fractions 0..1 seen from
    outside: the same convention as Mesh.quad_axis (u to the viewer's right, v down; on horizontal faces v runs from
    the back to the front)."""
    axis, sign = FACE_AXIS[face]
    outward = np.zeros(3)
    outward[axis] = sign
    right = -np.cross([0, 1, 0] if axis != 1 else [0, 0, -1], outward)
    vertical = 1 if axis != 1 else 2
    corners = [np.array([x, y, z]) for x in b[0:2] for y in b[2:4] for z in b[4:6]]
    rs = [np.dot(c, right) for c in corners]
    fr = (np.dot(p, right) - min(rs)) / ((max(rs) - min(rs)) or 1)
    lo, hi = b[2 * vertical], b[2 * vertical + 1]
    t = p[vertical]
    fd = (hi - t) / (hi - lo) if axis != 1 else (t - lo) / (hi - lo)
    return fr, fd


def planar_uv(face, p, b, scale):
    """Planar texture coordinates at `scale` per metre, for tiled textures (chrome)."""
    axis, sign = FACE_AXIS[face]
    outward = np.zeros(3)
    outward[axis] = sign
    right = -np.cross([0, 1, 0] if axis != 1 else [0, 0, -1], outward)
    return (np.dot(p, right) * scale, (-p[1] if axis != 1 else p[2]) * scale)


def region_uv(regions, b):
    """uvfn for bevel_box: each face maps onto its atlas region, which covers the whole face of b."""
    def fn(face, p):
        u0, v0, u1, v1 = atlas_uv(regions[face])
        fr, fd = face_frac(face, p, b)
        return (u0 + (u1 - u0) * fr, v0 + (v1 - v0) * fd)
    return fn


class Mesh:
    """One LOD under construction. Visual faces get their own points (flat shading); closed boxes for the
    geometry-type LODs share points (closed, convex components)."""

    def __init__(self):
        self.points = []      # [x, y, z]
        self.point_sel = []   # set of names per point
        self.faces = []       # dict(verts=[(pi, normal, u, v)], tex, mat, sel=set)
        self.mass = None

    def point(self, p, sels=()):
        self.points.append(list(p))
        self.point_sel.append(set(sels))
        return len(self.points) - 1

    def poly(self, pts, uvs, tex="", mat="", sels=(), outward=None, shared=None):
        """A quad or triangle. Turned so it faces `outward` (or as given). The engine wants the winding where
        (v1 - v0) x (v2 - v0) points inwards; the normals stored are the inward ones too (as Object Builder saves)."""
        pts = [np.array(p, float) for p in pts]
        n = np.cross(pts[1] - pts[0], pts[2] - pts[0])
        if outward is not None and np.dot(n, outward) > 0:
            pts = pts[::-1]
            uvs = uvs[::-1]
            if shared:
                shared = shared[::-1]
            n = -n
        n = n / (np.linalg.norm(n) or 1)
        verts = []
        for k, p in enumerate(pts):
            pi = shared[k] if shared else self.point(p, sels)
            if shared:
                self.point_sel[pi] |= set(sels)
            verts.append((pi, tuple(n), uvs[k][0], uvs[k][1]))
        self.faces.append(dict(verts=verts, tex=tex, mat=mat, sel=set(sels)))

    def quad_axis(self, axis, sign, c, a0, a1, b0, b1, tex="", mat="", sels=(), uv=None, scale=4.0):
        """Axis-aligned rectangle on the plane axis = c, facing sign * axis.
        a/b are the two other axes in (x, y, z) order without `axis`. uv: (u0, v0, u1, v1) for the corners
        (a0, b1) .. (a1, b0) as seen from outside (u to the viewer's right, v down), or None for planar
        texture coordinates (`scale` UV units per metre)."""
        others = [k for k in range(3) if k != axis]

        def P(a, b):
            p = [0.0, 0.0, 0.0]
            p[axis] = c
            p[others[0]] = a
            p[others[1]] = b
            return p

        corners = [P(a0, b0), P(a1, b0), P(a1, b1), P(a0, b1)]
        outward = [0.0, 0.0, 0.0]
        outward[axis] = sign
        # which corner is "top left" seen from outside
        vertical = 1 if axis != 1 else 2   # y is up, on horizontal faces z is "down the face"
        horiz = [k for k in range(3) if k not in (axis, vertical)][0]
        # the viewer's right on this face: right-handed with left-handed engine space, see module doc
        right = np.cross([0, 1, 0] if axis != 1 else [0, 0, -1], outward)
        right = -right  # the engine's left-handed space: x is the viewer's left when looking at a +z face
        uvs = []
        for p in corners:
            if uv is None:
                # planar: u = 0.5 at x = 0, v = 0 at the top of the box. At scale 1 one texture covers 1 x 1 m, so the
                # tiled textures (the steel of the pole) line up from part to part.
                if axis != 1:
                    uvs.append((0.5 + np.dot(p, right) * scale, (MOUNT + H - p[vertical]) * scale))
                else:
                    uvs.append((0.5 + np.dot(p, right) * scale, 0.5 + p[vertical] * scale))
            else:
                u0, v0, u1, v1 = uv
                # 0..1 across the face in the right / down directions
                lo_r = min(np.dot(q, right) for q in corners)
                hi_r = max(np.dot(q, right) for q in corners)
                tvals = [q[vertical] for q in corners]
                if axis == 1:
                    tvals = [-t for t in tvals]
                hi_t, lo_t = max(tvals), min(tvals)
                fr = (np.dot(p, right) - lo_r) / (hi_r - lo_r)
                t = p[vertical] if axis != 1 else -p[vertical]
                fd = (hi_t - t) / (hi_t - lo_t)
                uvs.append((u0 + (u1 - u0) * fr, v0 + (v1 - v0) * fd))
        self.poly(corners, uvs, tex, mat, sels, outward)

    def box(self, x0, x1, y0, y1, z0, z1, tex="", mat="", sels=(), skip=(), uv_scale=4.0, uvs=None):
        """An axis-aligned box of single faces. skip: faces to leave out, as '+x', '-y' ... uvs: {face: uv rect}."""
        uvs = uvs or {}
        spec = [
            ("+x", 0, 1, x1, (y0, y1), (z0, z1)), ("-x", 0, -1, x0, (y0, y1), (z0, z1)),
            ("+y", 1, 1, y1, (x0, x1), (z0, z1)), ("-y", 1, -1, y0, (x0, x1), (z0, z1)),
            ("+z", 2, 1, z1, (x0, x1), (y0, y1)), ("-z", 2, -1, z0, (x0, x1), (y0, y1)),
        ]
        for name, axis, sign, c, (a0, a1), (b0, b1) in spec:
            if name in skip:
                continue
            self.quad_axis(axis, sign, c, a0, a1, b0, b1, tex, mat, sels, uv=uvs.get(name), scale=uv_scale)

    def cylinder_z(self, x, y, z0, z1, r, sides, tex, mat, sels=(), cap=True, smooth=True):
        """A cylinder along z (towards the viewer), from z0 to z1."""
        self.frustum_z(x, y, z0, z1, r, r, sides, tex, mat, sels, cap, smooth)

    def frustum_z(self, x, y, z0, z1, r0, r1, sides, tex, mat, sels=(), cap=True, smooth=True):
        """A cylinder or cone along z: radius r0 at z0, r1 at z1, a flat cap at z1. smooth: the side shares its points,
        so the engine shades it round (no sharp edges in the visual LODs)."""
        ang = [2 * math.pi * (k + 0.5) / sides for k in range(sides)]
        ring0 = [(x + r0 * math.cos(a), y + r0 * math.sin(a), z0) for a in ang]
        ring1 = [(x + r1 * math.cos(a), y + r1 * math.sin(a), z1) for a in ang]
        i0 = [self.point(p, sels) for p in ring0] if smooth else None
        i1 = [self.point(p, sels) for p in ring1] if smooth else None
        for k in range(sides):
            j = (k + 1) % sides
            mid = np.array([math.cos(ang[k]) + math.cos(ang[j]), math.sin(ang[k]) + math.sin(ang[j]), 0.0])
            shared = [i0[k], i0[j], i1[j], i1[k]] if smooth else None
            self.poly([ring0[k], ring0[j], ring1[j], ring1[k]],
                      [(k / sides, 1), ((k + 1) / sides, 1), ((k + 1) / sides, 0), (k / sides, 0)], tex, mat, sels, mid,
                      shared=shared)
        if cap:
            for k in range(1, sides - 1):
                pts = [ring1[0], ring1[k], ring1[k + 1]]
                self.poly(pts, [(0.5 + (p[0] - x) / (2 * r1) * 0.5, 0.5 - (p[1] - y) / (2 * r1) * 0.5) for p in pts],
                          tex, mat, sels, (0, 0, 1))

    def bevel_box(self, b, r, tex, mat, sels=(), faces=FACES, edges=(), uvfn=None):
        """A box b = (x0, x1, y0, y1, z0, z1) with 45 degree chamfers of width r on the given edges.
        faces: the faces to build ('+x', '-y', ...); edges: (face, face) pairs to chamfer, also next to a face that
        is left out (a panel built on its own); the strip takes its texture from the first face of the pair.
        uvfn(face, point) -> (u, v), default: planar at 4 per metre."""
        uvfn = uvfn or (lambda f, p: planar_uv(f, p, b, 4.0))
        ch = {frozenset(e) for e in edges}
        first = {frozenset(e): e[0] for e in edges}

        def bound(f):
            return b[2 * FACE_AXIS[f][0] + (FACE_AXIS[f][1] > 0)]

        def inset(f, other):
            return r if frozenset((f, other)) in ch else 0.0

        def face_of(axis, sign):
            return ("+" if sign > 0 else "-") + "xyz"[axis]

        def unit(f):
            v = np.zeros(3)
            v[FACE_AXIS[f][0]] = FACE_AXIS[f][1]
            return v

        for f in faces:
            axis, sign = FACE_AXIS[f]
            k1, k2 = [k for k in range(3) if k != axis]
            lo1, hi1 = b[2 * k1] + inset(f, face_of(k1, -1)), b[2 * k1 + 1] - inset(f, face_of(k1, 1))
            lo2, hi2 = b[2 * k2] + inset(f, face_of(k2, -1)), b[2 * k2 + 1] - inset(f, face_of(k2, 1))
            pts = []
            for c1, c2 in ((lo1, lo2), (hi1, lo2), (hi1, hi2), (lo1, hi2)):
                q = [0.0, 0.0, 0.0]
                q[axis], q[k1], q[k2] = bound(f), c1, c2
                pts.append(q)
            self.poly(pts, [uvfn(f, q) for q in pts], tex, mat, sels, unit(f))

        for e in ch:
            fa, fb = sorted(e, key=lambda f: f != first[e])   # the texture face first
            a, sa = FACE_AXIS[fa]
            bb, sb = FACE_AXIS[fb]
            k = 3 - a - bb
            lo = b[2 * k] + (r if frozenset((fa, face_of(k, -1))) in ch and frozenset((fb, face_of(k, -1))) in ch else 0)
            hi = b[2 * k + 1] - (r if frozenset((fa, face_of(k, 1))) in ch and frozenset((fb, face_of(k, 1))) in ch else 0)
            pts = []
            for kv, on_a in ((lo, True), (hi, True), (hi, False), (lo, False)):
                q = [0.0, 0.0, 0.0]
                q[k] = kv
                q[a] = bound(fa) if on_a else bound(fa) - sa * r
                q[bb] = bound(fb) - sb * r if on_a else bound(fb)
                pts.append(q)
            self.poly(pts, [uvfn(fa, q) for q in pts], tex, mat, sels, unit(fa) + unit(fb))

        # corners where three chamfered edges meet
        for sx in (-1, 1):
            for sy in (-1, 1):
                for sz in (-1, 1):
                    fs = [face_of(0, sx), face_of(1, sy), face_of(2, sz)]
                    if not all(frozenset((fs[i], fs[j])) in ch for i, j in ((0, 1), (0, 2), (1, 2))):
                        continue
                    pts = []
                    for i in range(3):
                        q = [bound(f) - FACE_AXIS[f][1] * r for f in fs]
                        q[i] = bound(fs[i])
                        pts.append(q)
                    self.poly(pts, [uvfn(fs[0], q) for q in pts], tex, mat, sels, unit(fs[0]) + unit(fs[1]) + unit(fs[2]))

    def panel(self, z, x0, x1, y0, y1, holes, tex, mat, sels=(), scale=4.0, uv_rect=None):
        """A flat front panel (facing +z) with rectangular holes [(x0, x1, y0, y1)], split into a grid of quads.
        uv_rect: (u0, v0, u1, v1) for the whole panel as seen from the front, or None for planar coordinates."""
        xs = sorted({x0, x1, *[h[0] for h in holes], *[h[1] for h in holes]})
        ys = sorted({y0, y1, *[h[2] for h in holes], *[h[3] for h in holes]})
        xs = [x for x in xs if x0 <= x <= x1]
        ys = [y for y in ys if y0 <= y <= y1]
        for i in range(len(xs) - 1):
            for j in range(len(ys) - 1):
                cx, cy = (xs[i] + xs[i + 1]) / 2, (ys[j] + ys[j + 1]) / 2
                if any(min(h[0], h[1]) < cx < max(h[0], h[1]) and h[2] < cy < h[3] for h in holes):
                    continue
                uv = None
                if uv_rect:
                    u0, v0, u1, v1 = uv_rect
                    # the viewer's left is +x, so u runs from x1 down to x0
                    uv = (u0 + (u1 - u0) * (x1 - xs[i + 1]) / (x1 - x0), v0 + (v1 - v0) * (y1 - ys[j + 1]) / (y1 - y0),
                          u0 + (u1 - u0) * (x1 - xs[i]) / (x1 - x0), v0 + (v1 - v0) * (y1 - ys[j]) / (y1 - y0))
                self.quad_axis(2, 1, z, xs[i], xs[i + 1], ys[j], ys[j + 1], tex, mat, sels, uv=uv, scale=scale)

    def closed_box(self, x0, x1, y0, y1, z0, z1, sels=()):
        """A closed box with 8 shared points (geometry, view / fire geometry, shadow volume)."""
        idx = {}
        for xi, x in enumerate((x0, x1)):
            for yi, y in enumerate((y0, y1)):
                for zi, z in enumerate((z0, z1)):
                    idx[xi, yi, zi] = self.point((x, y, z), sels)
        c = np.array([(x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2])
        quads = [
            [(1, 0, 0), (1, 1, 0), (1, 1, 1), (1, 0, 1)], [(0, 0, 0), (0, 0, 1), (0, 1, 1), (0, 1, 0)],
            [(0, 1, 0), (0, 1, 1), (1, 1, 1), (1, 1, 0)], [(0, 0, 0), (1, 0, 0), (1, 0, 1), (0, 0, 1)],
            [(0, 0, 1), (1, 0, 1), (1, 1, 1), (0, 1, 1)], [(0, 0, 0), (0, 1, 0), (1, 1, 0), (1, 0, 0)],
        ]
        for q in quads:
            pis = [idx[k] for k in q]
            pts = [self.points[p] for p in pis]
            out = np.mean(pts, axis=0) - c
            # two triangles: geometry LODs are happier with triangles than with non-planar risk
            for tri in ((0, 1, 2), (0, 2, 3)):
                self.poly([pts[t] for t in tri], [(0, 0)] * 3, "", "", sels, out, shared=[pis[t] for t in tri])

    def to_lod(self, res, properties=(), sharp_all=False, uvset=True):
        names = []
        for s in self.point_sel + [f["sel"] for f in self.faces]:
            for n in s:
                if n not in names:
                    names.append(n)
        normals = []
        norm_idx = {}
        faces = []
        for f in self.faces:
            verts = []
            for pi, n, u, v in f["verts"]:
                key = tuple(round(c, 6) for c in n)
                if key not in norm_idx:
                    norm_idx[key] = len(normals)
                    normals.append(list(key))
                verts.append([pi, norm_idx[key], float(u), float(v)])
            faces.append(dict(verts=verts, spare=[[0, 0, 0.0, 0.0]] * (4 - len(verts)), flags=0, tex=f["tex"], mat=f["mat"],
                              sel={n: 1 for n in f["sel"]}, uv2=None))
        points = [dict(pos=list(map(float, p)), flag=0, sel={n: 1 for n in s}, mass=None) for p, s in zip(self.points, self.point_sel)]
        tags = []
        if sharp_all:
            edges = set()
            for f in faces:
                vs = [v[0] for v in f["verts"]]
                for k in range(len(vs)):
                    a, b = vs[k], vs[(k + 1) % len(vs)]
                    edges.add((min(a, b), max(a, b)))
            tags.append((1, "#SharpEdges#", "edges", b"".join(np.array(e, "<i4").tobytes() for e in sorted(edges))))
        for n in names:
            tags.append((1, n, "sel", b""))
        for k, v in properties:
            tags.append((1, "#Property#", "raw", k.encode("latin1").ljust(64, b"\0") + v.encode("latin1").ljust(64, b"\0")))
        if self.mass is not None:
            per = self.mass / max(1, len(points))
            for p in points:
                p["mass"] = per
            tags.append((1, "#Mass#", "mass", b""))
        if uvset:
            tags.append((1, "#UVSet#", "uvset", b"\0\0\0\0"))
        tags.append((1, "#EndOfFile#", "eof", b""))
        return dict(res=float(res), version=(28, 256), flags=0, points=points, normals=normals, faces=faces, tags=tags)


# ---------- the machine ----------

def T(name):
    return PREFIX + name


TEX = dict(body=T("body_red_weathered_co.paa"), steel=T("steel_co.paa"), labels=T("labels_ca.paa"), chrome=T("chrome_co.paa"), dark=T("dark_co.paa"), glass=T("glass_ca.paa"),
           plate=T("plate_co.paa"), sign=T("sign_co.paa"), knob=T("knob_co.paa"), grime=T("grime_ca.paa"))
MAT = dict(body=T("body_weathered.rvmat"), steel=T("steel.rvmat"), labels=T("labels.rvmat"), chrome=T("chrome.rvmat"), dark=T("dark.rvmat"), glass=T("glass.rvmat"),
           plate=T("plate.rvmat"), sign=T("sign.rvmat"), knob=T("knob.rvmat"), grime=T("grime.rvmat"))


def machine_visual(m, pole, detail):
    """The visual LOD. detail 0 = full, 1 = the far LOD (fewer sides, no small parts)."""
    y = lambda v: MOUNT + v  # noqa: E731  heights given above the box's underside
    x0, x1 = -W / 2, W / 2
    mt, mm = TEX["body"], MAT["body"]
    st, sm = TEX["steel"], MAT["steel"]
    ct, cm = TEX["chrome"], MAT["chrome"]
    dt, dm = TEX["dark"], MAT["dark"]
    body = ("body",)

    windows = [(col_x(i) - WIN_W / 2, col_x(i) + WIN_W / 2, y(WIN[0]), y(WIN[1])) for i in range(1, COLUMNS + 1)]
    tray = (COL_RIGHT, COIN_X[1] - 0.01, y(TRAY[0]), y(TRAY[1]))

    # shell: sides, bottom, back (on the wall variant too, so it can also stand free or back to back), the top is
    # under the hood. Folded sheet metal: the edges are chamfered (BEVEL), so they catch the light.
    # The body texture is an atlas (see ATLAS): each face maps onto its own region, so wear and shading follow the parts.
    r = BEVEL
    sb = (x0, x1, y(0), y(H), 0, D)
    shell_uv = region_uv({"+x": "side_l", "-x": "side_r", "-y": "bottom", "-z": "back", "+z": "front"}, sb)
    edges = [("+x", "+z"), ("-x", "+z"), ("+z", "-y"), ("+x", "-y"), ("-x", "-y"), ("+x", "-z"), ("-x", "-z"), ("-z", "-y")]
    m.bevel_box(sb, r, mt, mm, body, ("+x", "-x", "-y", "-z"), edges, shell_uv)
    # front panel with the tray opening and the windows, inside the chamfers
    ul, vt = shell_uv("+z", (x1 - r, y(H), D))
    ur, vb = shell_uv("+z", (x0 + r, y(0) + r, D))
    cup = (COIN_CX - CUP_W / 2, COIN_CX + CUP_W / 2, y(CUP[0]), y(CUP[1]))
    m.panel(D, x0 + r, x1 - r, y(0) + r, y(H), [tray, cup] + windows, mt, mm, body, uv_rect=(ul, vt, ur, vb))
    # rain hood: a lid that overhangs the front and the sides, so rain runs off in front of the machine
    hx0, hx1, hy = x0 - HOOD_OVER, x1 + HOOD_OVER, y(H)
    hb = (hx0, hx1, hy, hy + HOOD_T, 0, D + HOOD_FRONT)
    hood_uv = region_uv({"+y": "hood_top", "-y": "hood_under", "+z": "hood_front", "-z": "hood_front",
                         "+x": "hood_side", "-x": "hood_side"}, hb)
    edges = [("+y", "+z"), ("+y", "+x"), ("+y", "-x"), ("+z", "+x"), ("+z", "-x"), ("+z", "-y"), ("+x", "-y"), ("-x", "-y"),
             ("+y", "-z"), ("-z", "+x"), ("-z", "-x"), ("-z", "-y")]
    m.bevel_box(hb, HOOD_BEVEL, mt, mm, body, FACES, edges, hood_uv)

    # chrome trim around the front, inside the chamfers, its front edges rounded off
    t, p = TRIM, 0.006
    ix0, ix1, iy0, iy1 = x0 + r, x1 - r, y(0) + r, y(H)
    front_edges = [("+z", "+x"), ("+z", "-x"), ("+z", "+y"), ("+z", "-y")]
    for tb in ((ix0, ix1, iy1 - t, iy1), (ix0, ix1, iy0, iy0 + t), (ix0, ix0 + t, iy0 + t, iy1 - t), (ix1 - t, ix1, iy0 + t, iy1 - t)):
        m.bevel_box(tb + (D, D + p), 0.002, ct, cm, faces=("+z", "+x", "-x", "+y", "-y"), edges=front_edges)

    # tray: an open recess under the columns, dark inside, chrome front lip
    tx0, tx1, ty0, ty1 = tray
    zb = D - TRAY_DEPTH
    m.quad_axis(1, 1, ty0, tx0, tx1, zb, D, dt, dm)       # floor
    m.quad_axis(1, -1, ty1, tx0, tx1, zb, D, dt, dm)      # ceiling
    m.quad_axis(2, 1, zb, tx0, tx1, ty0, ty1, dt, dm)     # back
    m.quad_axis(0, 1, tx0, ty0, ty1, zb, D, dt, dm)       # the viewer's right wall (faces +x into the tray)
    m.quad_axis(0, -1, tx1, ty0, ty1, zb, D, dt, dm)      # the viewer's left wall
    m.bevel_box((tx0, tx1, ty0, ty0 + LIP, D - 0.012, D + 0.004), 0.003, ct, cm, faces=("+z", "+y", "+x", "-x", "-z"),
                edges=[("+z", "+y")])

    # windows: dark reveal, the pack front, wire glass in front of it, chrome frame
    zg = D - 0.006     # glass
    zp = D - 0.030     # pack front
    zw = D - 0.040     # back wall of the window
    for i, (wx0, wx1, wy0, wy1) in enumerate(windows, start=1):
        m.quad_axis(2, 1, zw, wx0, wx1, wy0, wy1, dt, dm)
        m.quad_axis(1, 1, wy0, wx0, wx1, zw, D, dt, dm)
        m.quad_axis(1, -1, wy1, wx0, wx1, zw, D, dt, dm)
        m.quad_axis(0, 1, wx0, wy0, wy1, zw, D, dt, dm)
        m.quad_axis(0, -1, wx1, wy0, wy1, zw, D, dt, dm)
        cx, cy = col_x(i), (wy0 + wy1) / 2
        m.quad_axis(2, 1, zp, cx - PACK_W / 2, cx + PACK_W / 2, cy - PACK_H / 2, cy + PACK_H / 2,
                    PACK_TEX, PACK_MAT, (f"pack_{i}",), uv=PACK_FRONT_UV)
        f = 0.007
        m.box(wx0 - f, wx1 + f, wy1, wy1 + f, D, D + 0.005, ct, cm, skip=("-z",))
        m.box(wx0 - f, wx1 + f, wy0 - f, wy0, D, D + 0.005, ct, cm, skip=("-z",))
        m.box(wx0 - f, wx0, wy0, wy1, D, D + 0.005, ct, cm, skip=("-z", "+y", "-y"))
        m.box(wx1, wx1 + f, wy0, wy1, D, D + 0.005, ct, cm, skip=("-z", "+y", "-y"))
        # a small cream label below the window (the price tag of the old machines)
        if detail == 0:
            m.box(cx - 0.03, cx + 0.03, wy0 - 0.032, wy0 - 0.014, D, D + 0.002, TEX["plate"], MAT["plate"], skip=("-z",),
                  uvs={"+z": (0.1, 0.3, 0.9, 0.7)})
            # the price sticker above the knob (#546): its own selection for a procedural text texture
            # (cigs_vending_fnc_setPriceTag), the middle band of a square texture, see price_uv
            m.quad_axis(2, 1, D + 0.001, cx - PRICE_W / 2, cx + PRICE_W / 2, y(PRICE[0]), y(PRICE[1]), TEX["plate"],
                        MAT["plate"], (f"price_{i}",), uv=price_uv())

    # pull knobs: chrome escutcheon, chrome shaft, black knob with a chamfered front and a chrome cap; round parts
    # share their points, so they shade smooth
    sides = 16 if detail == 0 else 8
    kt, km = TEX["knob"], MAT["knob"]
    front_edges = [("+z", "+x"), ("+z", "-x"), ("+z", "+y"), ("+z", "-y")]
    no_back = ("+z", "+x", "-x", "+y", "-y")
    for i in range(1, COLUMNS + 1):
        cx, cy = col_x(i), y(KNOB_Y)
        m.bevel_box((cx - 0.03, cx + 0.03, cy - 0.02, cy + 0.02, D, D + 0.004), 0.0015, ct, cm, faces=no_back, edges=front_edges)
        m.cylinder_z(cx, cy, D + 0.004, D + 0.03, 0.006, max(8, sides // 2), ct, cm, cap=False)
        m.frustum_z(cx, cy, D + 0.03, D + 0.033, 0.013, 0.016, sides, kt, km, cap=False)
        m.cylinder_z(cx, cy, D + 0.033, D + 0.045, 0.016, sides, kt, km, cap=False)
        m.frustum_z(cx, cy, D + 0.045, D + 0.05, 0.016, 0.012, sides, kt, km)
        if detail == 0:
            m.frustum_z(cx, cy, D + 0.0495, D + 0.0515, 0.0075, 0.006, sides, ct, cm)

    # coin mechanism on the viewer's left: chrome plate, a boss with the slot, a return knob, the return cup
    cx0, cx1 = COIN_X[1], COIN_X[0]
    ccx = (cx0 + cx1) / 2
    zc = D + 0.006
    # the plate in four pieces around the return cup's opening, every edge rounded
    kx0, kx1, ky0, ky1 = ccx - CUP_W / 2, ccx + CUP_W / 2, y(CUP[0]), y(CUP[1])
    for pb in ((cx0, cx1, y(0.30), ky0), (cx0, cx1, ky1, y(0.74)), (cx0, kx0, ky0, ky1), (kx1, cx1, ky0, ky1)):
        m.bevel_box(pb + (D, zc), 0.003 if pb[2] in (y(0.30), ky1) else 0.0015, ct, cm, faces=no_back,
                    edges=front_edges)
    m.bevel_box((ccx - 0.028, ccx + 0.028, y(0.60), y(0.70), zc, zc + 0.018), 0.003, ct, cm, faces=no_back,
                edges=front_edges)
    # the slot: a dark, slightly recessed strip on the boss (vertical, coins drop edge first)
    m.box(ccx - 0.003, ccx + 0.003, y(0.625), y(0.675), zc + 0.0175, zc + 0.0185, dt, dm, skip=("-z",))
    m.cylinder_z(ccx, y(0.48), zc, zc + 0.018, 0.014, sides, ct, cm, cap=False)
    m.frustum_z(ccx, y(0.48), zc + 0.018, zc + 0.022, 0.014, 0.011, sides, ct, cm)
    # coin return cup (#546): a small recess like the pack tray, dark inside, a rounded chrome lip along the front of
    # its floor; the change lies on the floor (memory point return_cup)
    kb = zc - CUP_D
    # (the walls stop at the body's front: the plate's rounded inner edges cover its own thickness)
    m.quad_axis(1, 1, ky0, kx0, kx1, kb, D, dt, dm)        # floor
    m.quad_axis(1, -1, ky1, kx0, kx1, kb, D, dt, dm)       # ceiling
    m.quad_axis(2, 1, kb, kx0, kx1, ky0, ky1, dt, dm)      # back
    m.quad_axis(0, 1, kx0, ky0, ky1, kb, D, dt, dm)        # the viewer's right wall
    m.quad_axis(0, -1, kx1, ky0, ky1, kb, D, dt, dm)       # the viewer's left wall
    m.bevel_box((kx0, kx1, ky0, ky0 + CUP_LIP, zc - 0.006, zc + 0.003), 0.002, ct, cm,
                faces=("+z", "+y", "+x", "-x", "-z"), edges=[("+z", "+y")])

    # blank plate above the windows, held by four screws
    pcx = (COL_RIGHT + col_x(1) + PITCH / 2) / 2   # centred over the columns
    px0, px1, py0, py1 = pcx - PLATE_W / 2, pcx + PLATE_W / 2, y(PLATE[0]), y(PLATE[1])
    m.box(px0, px1, py0, py1, D, D + 0.004, TEX["plate"], MAT["plate"], ("plate",),
          skip=("-z",), uvs={"+z": (0, 0, 1, 1)})
    if detail == 0:
        s = 0.012
        for sx, sy in ((px0 + s, py0 + s), (px1 - s, py0 + s), (px0 + s, py1 - s), (px1 - s, py1 - s)):
            m.cylinder_z(sx, sy, D + 0.004, D + 0.0065, 0.004, 6, ct, cm)
        for sy in (y(0.315), y(0.725)):
            m.cylinder_z(ccx, sy, zc, zc + 0.0025, 0.004, 6, ct, cm)

    # sign strip with a chrome frame
    sx0, sx1 = x0 + 0.02, x1 - 0.02
    # the sign shows the middle band of a square texture: the engine draws procedural text in the right proportions
    # only on square textures, so "#(rgb,1024,1024,3)text(1,1,...)" keeps its letter shapes on the long strip
    m.quad_axis(2, 1, D + 0.003, sx0, sx1, y(SIGN[0]), y(SIGN[1]), TEX["sign"], MAT["sign"], ("sign",), uv=sign_uv())
    f = 0.008
    m.box(sx0 - f, sx1 + f, y(SIGN[1]), y(SIGN[1]) + f, D, D + 0.008, ct, cm, skip=("-z",))
    m.box(sx0 - f, sx1 + f, y(SIGN[0]) - f, y(SIGN[0]), D, D + 0.008, ct, cm, skip=("-z",))
    m.box(sx0 - f, sx0, y(SIGN[0]), y(SIGN[1]), D, D + 0.008, ct, cm, skip=("-z", "+y", "-y"))
    m.box(sx1, sx1 + f, y(SIGN[0]), y(SIGN[1]), D, D + 0.008, ct, cm, skip=("-z", "+y", "-y"))

    if pole:
        zc = D / 2
        m.box(-POLE / 2, POLE / 2, BASE_T, MOUNT, zc - POLE / 2, zc + POLE / 2, st, sm, skip=("+y", "-y"), uv_scale=2.0)
        m.box(-BASE / 2, BASE / 2, 0, BASE_T, zc - BASE / 2, zc + BASE / 2, st, sm, skip=("-y",), uv_scale=2.0)
        # a bracket plate where the pole meets the box, a collar at the foot of the pole
        m.box(-0.09, 0.09, MOUNT - 0.01, MOUNT, zc - 0.09, zc + 0.09, st, sm, skip=("+y",), uv_scale=2.0)
        c = POLE / 2 + 0.012
        m.box(-c, c, BASE_T, BASE_T + 0.05, zc - c, zc + c, st, sm, skip=("-y",), uv_scale=2.0)
        if detail == 0:
            # anchor bolts in the base plate's corners
            b, k = BASE / 2 - 0.035, 0.009
            for bx, bz in ((-b, -b), (b, -b), (-b, b), (b, b)):
                m.box(bx - k, bx + k, BASE_T, BASE_T + 0.008, zc + bz - k, zc + bz + k, ct, cm, skip=("-y",))

    if not pole and detail == 0:
        # wall brackets: steel angles at the back corners, screwed to the wall and to the sides
        for sx in (1, -1):
            for yb in (0.12, 0.84):
                xa = sx * W / 2
                # closed all round: the wall machine can stand free too, and the box's bevelled back edge leaves a gap
                m.box(min(xa, xa + sx * 0.03), max(xa, xa + sx * 0.03), y(yb), y(yb + 0.04), 0, 0.003, st, sm, uv_scale=2.0)
                m.box(min(xa, xa + sx * 0.003), max(xa, xa + sx * 0.003), y(yb), y(yb + 0.04), 0, 0.03, st, sm, uv_scale=2.0)
                m.cylinder_z(xa + sx * 0.019, y(yb + 0.02), 0.003, 0.007, 0.0045, 6, ct, cm, smooth=False)

    # alpha faces last, they are drawn after the solid ones: the printed labels (price tags, maker's badge, the
    # instructions and the age sticker on the coin plate), grime over the sign and the plate (stays when either gets
    # another texture), then the wire glass
    if detail == 0:
        lt, lm = TEX["labels"], MAT["labels"]
        for i, (wx0, wx1, wy0, wy1) in enumerate(windows, start=1):
            cx = col_x(i)
            # the tag: the column number from the labels texture, then the brand's name next to it on a quad of its
            # own (side by side: a face over the alpha decal would be hidden by it), its own selection for a
            # procedural text texture (cigs_vending_fnc_setPackName), so it follows the pack put into the column
            u0, v0, u1, v1 = labels_uv(f"tag_{i}")
            split = cx + 0.03 - 0.06 * NAME_PX / 512
            m.quad_axis(2, 1, D + 0.0025, split, cx + 0.03, wy0 - 0.032, wy0 - 0.014, lt, lm,
                        uv=(u0, v0, u0 + (u1 - u0) * NAME_PX / 512, v1))
            m.quad_axis(2, 1, D + 0.0025, cx - 0.03, split, wy0 - 0.032, wy0 - 0.014, TEX["plate"], MAT["plate"],
                        (f"name_{i}",), uv=name_uv())
        m.quad_axis(2, 1, D + 0.001, pcx - 0.0375, pcx + 0.0375, y(0.745), y(0.79), lt, lm, uv=labels_uv("badge"))
        m.quad_axis(2, 1, D + 0.0065, ccx - 0.0375, ccx + 0.0375, y(0.52), y(0.58), lt, lm, uv=labels_uv("instructions"))
        m.quad_axis(2, 1, D + 0.0065, ccx - 0.0125, ccx + 0.0125, y(0.41), y(0.435), lt, lm, uv=labels_uv("age"))
        # coin rubs on the boss, below the slot
        m.quad_axis(2, 1, D + 0.0243, ccx - 0.026, ccx + 0.026, y(0.602), y(0.623), lt, lm, uv=labels_uv("coin_rub"))
        # easter egg: the CVO raven sprayed low on the viewer's right side (-x), a little askew. Seen from outside
        # the side's right is -z; the stencil keeps its own texture (propaganda addon), hidden on a new machine
        rs, ang = 0.11, math.radians(-12)
        rc_y, rc_z = y(RAVEN_Y), D * RAVEN_Z
        pts, uvs = [], []
        for du, dv in ((-1, -1), (1, -1), (1, 1), (-1, 1)):    # u to the right, v down
            a, b = du * rs / 2, -dv * rs / 2
            ar, br = a * math.cos(ang) - b * math.sin(ang), a * math.sin(ang) + b * math.cos(ang)
            pts.append((x0 - 0.0006, rc_y + br, rc_z - ar))
            uvs.append(((du + 1) / 2, (dv + 1) / 2))
        m.poly(pts, uvs, RAVEN_TEX, MAT["labels"], ("raven",), outward=(-1, 0, 0))
        # picture stickers people put on it (see PICTURE_STICKERS): all from one atlas, two selections (the early
        # ones on every machine, the rest not on a new one, see EARLY_STICKERS). A hair off the face, a little askew; each reads the right way up seen from outside its face
        for layer, (sname, face, (fc, fh), (sw, sh), deg, *_) in enumerate(BOMB_LAYOUT):
            ang = math.radians(deg)
            su0, sv0, su1, sv1 = sticker_uv(sname)
            pts, uvs = [], []
            for du, dv in ((-1, -1), (1, -1), (1, 1), (-1, 1)):    # u to the right, v down
                a, b = du * sw / 2, -dv * sh / 2
                ar, br = a * math.cos(ang) - b * math.sin(ang), a * math.sin(ang) + b * math.cos(ang)
                if face == "+x":      # the viewer's left side: its right is +z
                    pts.append((x1 + 0.0006, y(fh) + br, fc + ar))
                elif face == "-x":    # the viewer's right side: its right is -z
                    pts.append((x0 - 0.0006, y(fh) + br, fc - ar))
                elif face == "-z":    # the back: its right is +x
                    pts.append((fc + ar, y(fh) + br, -0.0006 - 0.00012 * layer))    # stacked: later ones on top
                elif face == "+z":    # the front panel (between the plate and the sign): its right is -x
                    pts.append((fc - ar, y(fh) + br, D + 0.0006))
                else:                 # "-y", the underside, seen looking up from the front: its right is -x, its top the back
                    pts.append((fc - ar, y(0) - 0.0006, fh - br))
                uvs.append((su0 + (su1 - su0) * (du + 1) / 2, sv0 + (sv1 - sv0) * (dv + 1) / 2))
            outward = {"+x": (1, 0, 0), "-x": (-1, 0, 0), "-z": (0, 0, -1), "+z": (0, 0, 1), "-y": (0, -1, 0)}[face]
            sel = ("stickers",) if sname in EARLY_STICKERS else ("stickers_more",)
            m.poly(pts, uvs, T("stickers_ca.paa"), MAT["labels"], sel, outward=outward)
        m.quad_axis(2, 1, D + 0.0045, sx0, sx1, y(SIGN[0]), y(SIGN[1]), TEX["grime"], MAT["grime"], ("grime",), uv=(0, 0, 1, 0.5))
        m.quad_axis(2, 1, D + 0.0055, px0, px1, py0, py1, TEX["grime"], MAT["grime"], ("grime",), uv=(0, 0.5, 1, 1))
    for i, (wx0, wx1, wy0, wy1) in enumerate(windows, start=1):
        # every other window mirrored, so the dirt doesn't repeat from window to window
        m.quad_axis(2, 1, zg, wx0, wx1, wy0, wy1, TEX["glass"], MAT["glass"], uv=(0, 0, 1, 1) if i % 2 else (1, 0, 0, 1))


def collision_boxes(pole):
    """Convex pieces for the geometry LODs: the box around the tray recess, plus pole and plate."""
    yb = MOUNT
    tx0, tx1 = COL_RIGHT, COIN_X[1] - 0.01
    boxes = [
        (-W / 2, W / 2, yb + TRAY[1], yb + H, 0, D),                 # above the tray
        (-W / 2, W / 2, yb, yb + TRAY[0], 0, D),                     # below the tray floor
        (tx0, tx1, yb + TRAY[0], yb + TRAY[1], 0, D - TRAY_DEPTH),   # behind the tray
        (-W / 2, tx0, yb + TRAY[0], yb + TRAY[1], 0, D),             # the viewer's right of the tray
        (tx1, W / 2, yb + TRAY[0], yb + TRAY[1], 0, D),              # the viewer's left of the tray (coin side)
    ]
    boxes.append(hood_box())
    if pole:
        zc = D / 2
        boxes.append((-POLE / 2, POLE / 2, BASE_T, MOUNT, zc - POLE / 2, zc + POLE / 2))
        boxes.append((-BASE / 2, BASE / 2, 0, BASE_T, zc - BASE / 2, zc + BASE / 2))
    return boxes


def hood_box():
    return (-W / 2 - HOOD_OVER, W / 2 + HOOD_OVER, MOUNT + H, MOUNT + H + HOOD_T, 0, D + HOOD_FRONT)


def geometry_lod(pole, res, mass=None, properties=()):
    m = Mesh()
    for k, b in enumerate(collision_boxes(pole), start=1):
        m.closed_box(*b, sels=(f"Component{k:02d}",))
    m.mass = mass
    return m.to_lod(res, properties, sharp_all=True)


def shadow_lod(pole):
    m = Mesh()
    yb = MOUNT
    m.closed_box(-W / 2, W / 2, yb, yb + H, 0, D)
    m.closed_box(*hood_box())
    if pole:
        zc = D / 2
        m.closed_box(-POLE / 2, POLE / 2, BASE_T, MOUNT, zc - POLE / 2, zc + POLE / 2)
        m.closed_box(-BASE / 2, BASE / 2, 0, BASE_T, zc - BASE / 2, zc + BASE / 2)
    return m.to_lod(RES_SHADOW, sharp_all=True)


def memory_points():
    """name -> (x, y, z) in model space (Object Builder axes)."""
    yb = MOUNT
    zc = D + 0.006 + 0.018
    pts = {
        "view": (0.0, yb + 0.52, D + 0.75),
        "view_target": (0.0, yb + H / 2, D),
        "coin_slot": ((COIN_X[0] + COIN_X[1]) / 2, yb + 0.65, zc),
        # the return knob and the floor of the coin return cup, half way in (#546)
        "return_button": ((COIN_X[0] + COIN_X[1]) / 2, yb + 0.48, D + 0.006 + 0.022),
        # behind the lip (its back is at the body's front, D): a coin's radius plus the 4 mm the second coin of a pair lies
        # further forward (cigs_vending_fnc_updateReturn) and 1.5 mm air, so no coin pokes into it
        "return_cup": (COIN_CX, yb + CUP[0], D - COIN_D / 2 - 0.004 - 0.0015),
        # for a sign light (the logic PR, a scripted light): under the front of the rain hood, shining down the front
        "light_pos": (0.0, yb + H - 0.006, D + 0.03),
        "light_dir": (0.0, yb + H - 0.5, D + 0.08),
        # the CVO raven sprayed on the viewer's right side, a little off its face (an ACE action for CVO members)
        "tag_cvo": (-W / 2 - 0.015, yb + RAVEN_Y, D * RAVEN_Z),
    }
    for i in range(1, COLUMNS + 1):
        pts[f"button_{i}"] = (col_x(i), yb + KNOB_Y, D + 0.05)
        # tray floor, half way into the recess: a pack lying there sits in front of the back wall, behind the lip
        pts[f"tray_{i}"] = (col_x(i), yb + TRAY[0], D - TRAY_DEPTH / 2)
    return pts


def memory_lod():
    m = Mesh()
    for name, p in memory_points().items():
        m.point(p, (name,))
    return m.to_lod(RES_MEMORY, uvset=False)


def build(pole):
    lods = []
    autocenter = (("autocenter", "0"),)
    for detail, res in ((0, 1.0), (1, 4.0)):
        m = Mesh()
        machine_visual(m, pole, detail)
        lods.append(m.to_lod(res, autocenter if detail == 0 else ()))
    lods.append(shadow_lod(pole))
    mass = MASS + (POLE_MASS if pole else 0)
    lods.append(geometry_lod(pole, RES_GEOMETRY, mass, autocenter + (("class", "house"), ("map", "hide"))))
    lods.append(memory_lod())
    lods.append(geometry_lod(pole, RES_VIEWGEO))
    lods.append(geometry_lod(pole, RES_FIREGEO))
    return dict(version=257, lods=lods)


# ---------- textures ----------
# Weathered, as a machine that has hung outside for years: sun-bleached paint, rain running down from every part,
# chipped edges and worn paint where hands go, dull chrome, dusty glass. All of it from seeded noise, so the script
# gives the same textures every time.

def _noise(h, w, seed):
    return np.random.default_rng(seed).random((h, w))


def _fbm(h, w, seed, octaves=6, base=4):
    """Fractal noise 0..1 (h x w), tileable enough for the sizes used here."""
    rng = np.random.default_rng(seed)
    out = np.zeros((h, w))
    amp, total = 1.0, 0.0
    for o in range(octaves):
        cells = base * 2 ** o
        grid = rng.random((max(2, cells * h // max(h, w)), max(2, cells * w // max(h, w))))
        layer = np.array(Image.fromarray((grid * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC), float) / 255
        out += layer * amp
        total += amp
        amp *= 0.5
    out /= total
    return (out - out.min()) / (np.ptp(out) or 1)


def _smooth(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def _streaks(h, w, seed, count, top_bias=2.0, max_len=0.7, width=(1.5, 6.0)):
    """Rain streaks: thin vertical runs that start near the top and fade out downwards. 0..1."""
    rng = np.random.default_rng(seed)
    out = np.zeros((h, w))
    xs = np.arange(w)
    ys = np.arange(h)[:, None]
    for _ in range(count):
        x0 = rng.random() * w
        y0 = (rng.random() ** top_bias) * h * 0.8
        length = (0.1 + rng.random() * max_len) * h
        wid = rng.uniform(*width)
        strength = rng.uniform(0.3, 1.0)
        wobble = rng.uniform(-2, 2)
        t = (ys - y0) / length
        along = np.where((t >= 0) & (t <= 1), np.clip(1 - t, 0, 1) ** 1.5 * np.clip(t / 0.06, 0, 1), 0.0)
        cx = x0 + wobble * np.sin(ys / 40.0 + x0)
        d = np.minimum(np.abs(xs[None, :] - cx), w - np.abs(xs[None, :] - cx))
        out = np.maximum(out, strength * along * np.exp(-(d / wid) ** 2))
    return out


def _scratches(h, w, seed, count, length=(10, 80)):
    rng = np.random.default_rng(seed)
    img = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(img)
    for _ in range(count):
        x, y = rng.random() * w, rng.random() * h
        a = rng.uniform(0, np.pi)
        l = rng.uniform(*length)
        d.line([(x, y), (x + np.cos(a) * l, y + np.sin(a) * l)], fill=int(rng.uniform(60, 200)), width=1)
    return np.array(img, float) / 255


def _to_img(a):
    return Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8))


RUST = np.array([0.40, 0.20, 0.09])
RUST_DARK = np.array([0.22, 0.11, 0.06])
DIRT = np.array([0.20, 0.18, 0.14])

# ---------- body atlas ----------
# The body (shell, front panel, rain hood) is painted enamel over steel. Its texture is an atlas: every face has its own
# region at the same density, so the texture can follow the parts: shading around everything that stands out of the
# front, rain running down from under each part, worn paint where hands go (knobs, coin plate, tray) and chipped edges.
# The sides sit left and right of the front, so the texture runs on around the corners.

BODY_PX = (2048, 4096)     # atlas width, height
PPM = 1600                 # atlas pixels per metre
# enamel colours: (paint, the same paint chalky and bleached by the sun). "red" is the default body_co.paa, the others
# are body_<colour>_co.paa; all of them share the specular and normal maps (same chips, same wear)
PAINTS = {
    "red": (np.array([0.40, 0.105, 0.085]), np.array([0.58, 0.39, 0.35])),
    "cream": (np.array([0.70, 0.64, 0.50]), np.array([0.80, 0.77, 0.68])),
    "green": (np.array([0.15, 0.26, 0.18]), np.array([0.37, 0.44, 0.37])),
    "blue": (np.array([0.12, 0.20, 0.34]), np.array([0.36, 0.42, 0.50])),
}
PRIMER = np.array([0.43, 0.34, 0.29])
BARE = np.array([0.47, 0.47, 0.48])


def _px(m):
    return int(round(m * PPM))


ATLAS = {   # name: (x, y, w, h) in atlas pixels; the face as seen from outside, its right to the viewer's right, top up
    "side_l": (0, 0, _px(D), _px(H)),                  # +x, the viewer's left side: the front edge is on the right
    "front": (_px(D), 0, _px(W), _px(H)),
    "side_r": (_px(D + W), 0, _px(D), _px(H)),         # -x: the front edge is on the left
    "back": (0, 1632, _px(W), _px(H)),
    "bottom": (1200, 1632, 816, 280),                  # the underside, at a lower density (hardly ever seen)
    "hood_under": (1200, 1944, 816, 216),
    "hood_top": (0, 3264, _px(W + 2 * HOOD_OVER), _px(D + HOOD_FRONT)),   # the front edge at the bottom
    "hood_front": (0, 3768, _px(W + 2 * HOOD_OVER), _px(HOOD_T)),
    "hood_side": (0, 3832, _px(D + HOOD_FRONT), _px(HOOD_T)),
}


def atlas_uv(name):
    x, y, w, h = ATLAS[name]
    bw, bh = BODY_PX
    return (x / bw, y / bh, (x + w) / bw, (y + h) / bh)


def _box1(a, r, axis):
    pad = [(0, 0), (0, 0)]
    pad[axis] = (r + 1, r)
    c = np.cumsum(np.pad(a, pad, mode="edge"), axis=axis)
    if axis == 0:
        return (c[2 * r + 1:] - c[:-2 * r - 1]) / (2 * r + 1)
    return (c[:, 2 * r + 1:] - c[:, :-2 * r - 1]) / (2 * r + 1)


def _blur(a, r):
    """About a Gaussian blur of radius r (three box blurs), edges clamped."""
    r = max(1, int(r))
    for _ in range(3):
        a = _box1(_box1(a, r, 0), r, 1)
    return a


def _drip(field, x0, y0, length, width, strength, rng):
    """One run of rain water from (x0, y0) downwards, strongest where it starts. Painted into field (max)."""
    h, w = field.shape
    y0 = int(y0)
    y1 = min(h, int(y0 + length))
    if y1 <= y0 or not 0 <= x0 < w:
        return
    ys = np.arange(y0, y1)
    t = (ys - y0) / length
    along = (1 - t) ** 1.3
    cx = x0 + rng.uniform(0.3, 1.0) * width * np.sin(ys / rng.uniform(25, 70) + rng.uniform(0, 6))
    xa, xb = int(max(0, cx.min() - 3 * width)), int(min(w, cx.max() + 3 * width + 1))
    if xb <= xa:
        return
    xs = np.arange(xa, xb)
    val = strength * along[:, None] * np.exp(-((xs[None, :] - cx[:, None]) / width) ** 2)
    sub = field[y0:y1, xa:xb]
    np.maximum(sub, val, out=sub)


def _edge_dist(h, w):
    """Distances in pixels to the top, bottom, left and right edge."""
    yy = np.arange(h)[:, None] * np.ones((1, w))
    xx = np.ones((h, 1)) * np.arange(w)[None, :]
    return dict(top=yy, bottom=h - 1 - yy, left=xx, right=w - 1 - xx)


def _front_parts():
    """What stands out of the front panel: (x0, x1, yl0, yl1, depth, drips, shape), x in model space, yl above the
    box's underside. shape "rect" or "disk" (x0 = centre x, x1 = radius, yl0 = centre yl)."""
    parts = []
    f = 0.008
    sx0, sx1 = -W / 2 + 0.02, W / 2 - 0.02
    parts.append((sx0 - f, sx1 + f, SIGN[0] - f, SIGN[1] + f, 0.008, 7, "rect"))
    pcx = (COL_RIGHT + col_x(1) + PITCH / 2) / 2
    parts.append((pcx - PLATE_W / 2, pcx + PLATE_W / 2, PLATE[0], PLATE[1], 0.004, 5, "rect"))
    cx0, cx1 = COIN_X[1], COIN_X[0]
    ccx = (cx0 + cx1) / 2
    parts.append((cx0, cx1, 0.30, 0.74, 0.006, 3, "rect"))
    parts.append((ccx - 0.028, ccx + 0.028, 0.60, 0.70, 0.024, 1, "rect"))
    parts.append((ccx, 0.014, 0.48, 0, 0.028, 1, "disk"))
    for i in range(1, COLUMNS + 1):
        cx = col_x(i)
        g = 0.007
        parts.append((cx - WIN_W / 2 - g, cx + WIN_W / 2 + g, WIN[0] - g, WIN[1] + g, 0.005, 2, "rect"))
        parts.append((cx - 0.03, cx + 0.03, WIN[0] - 0.032, WIN[0] - 0.014, 0.002, 1, "rect"))
        parts.append((cx - 0.03, cx + 0.03, KNOB_Y - 0.02, KNOB_Y + 0.02, 0.004, 0, "rect"))
        parts.append((cx, 0.016, KNOB_Y, 0, 0.05, 2, "disk"))
    tx0, tx1 = COL_RIGHT, COIN_X[1] - 0.01
    parts.append((tx0, tx1, TRAY[0], TRAY[0] + LIP, 0.004, 4, "rect"))
    return parts


def _front_a(x):
    return (W / 2 - x) * PPM     # pixels from the front region's left edge (the viewer's left, +x)


def _front_b(yl):
    return (H - yl) * PPM        # pixels from its top edge


# stickers someone put on the machine long ago, now torn and faded: region: [(a, b, size, kind)], a and b in metres
# from the region's left and top edge
STICKERS = {
    "side_l": [(0.10, 0.52, 0.085, "round")],
    "front": [(W / 2 - (COIN_X[0] + COIN_X[1]) / 2, H - 0.235, 0.07, "rect")],
    "back": [(0.42, 0.38, 0.11, "round"), (0.20, 0.70, 0.08, "rect")],
}


# what people wrote on it, region: [(a, b, text, letter size, angle, kind)], a and b in metres from the region's left
# and top edge, the size in metres, the angle in degrees. "marker": black felt pen, fading in the sun; "scratch":
# scratched in with a key, down to the primer. Not on a new machine.
WRITINGS = {
    "side_r": [(0.125, 0.46, "FUCK\nNAZIS", 0.03, 4, "scratch")],
}

# scratched letters: the strokes someone draws with a key, in a box 0..1 wide and high (y down)
SCRATCH_STROKES = {
    "A": [[(0, 1), (0.5, 0), (1, 1)], [(0.22, 0.6), (0.8, 0.58)]],
    "C": [[(1, 0.15), (0.7, 0), (0.3, 0), (0, 0.3), (0, 0.7), (0.3, 1), (0.7, 1), (1, 0.85)]],
    "F": [[(0, 1), (0, 0), (0.85, 0)], [(0, 0.45), (0.65, 0.45)]],
    "I": [[(0.5, 0), (0.5, 1)]],
    "K": [[(0, 0), (0, 1)], [(0.9, 0), (0, 0.6)], [(0.3, 0.42), (1, 1)]],
    "N": [[(0, 1), (0, 0), (1, 1), (1, 0)]],
    "S": [[(1, 0.1), (0.6, 0), (0.2, 0.05), (0, 0.25), (0.2, 0.45), (0.8, 0.55), (1, 0.75), (0.8, 0.95), (0.4, 1), (0, 0.9)]],
    "U": [[(0, 0), (0, 0.75), (0.15, 0.95), (0.5, 1), (0.85, 0.95), (1, 0.75), (1, 0)]],
    "Z": [[(0, 0), (1, 0), (0, 1), (1, 1)]],
}


def _scratched(h, w, ca, cb, text, size, angle, seed):
    """Text scratched into the paint with a key, as a mask (h, w) 0..1 of the groove, centred on (ca, cb): each
    letter's strokes (SCRATCH_STROKES) drawn by hand - wobbling, overshooting their ends, most of them gone over twice."""
    rng = np.random.default_rng(seed)
    lines = text.split("\n")
    lw, step = size * 0.72, size * 1.35   # letter width, line step
    s = 2   # supersampling
    width = int(max(len(line) for line in lines) * lw * 1.3 + 4 * size)
    height = int(len(lines) * step + 4 * size)
    img = Image.new("L", (width * s, height * s), 0)
    d = ImageDraw.Draw(img)
    for li, line in enumerate(lines):
        x0 = 2 * size + rng.normal(0, size * 0.1)
        for ch in line:
            y0 = 2 * size + li * step + rng.normal(0, size * 0.06)
            tilt = rng.normal(0, 0.08)
            for stroke in SCRATCH_STROKES.get(ch, ()):
                pts = np.array([(x0 + (px + tilt * (1 - py)) * lw, y0 + py * size) for px, py in stroke], float)
                # overshoot at both ends, as the key slips on
                for end, nxt in ((0, 1), (-1, -2)):
                    v = pts[end] - pts[nxt]
                    pts[end] = pts[end] + v / (np.linalg.norm(v) or 1) * rng.uniform(0, size * 0.12)
                for _ in range(rng.integers(1, 3) + 1):   # passes
                    fine = []
                    for a, b in zip(pts[:-1], pts[1:]):
                        for t in np.linspace(0, 1, 6, endpoint=False):
                            fine.append(a + (b - a) * t + rng.normal(0, size * 0.012, 2))
                    fine.append(pts[-1] + rng.normal(0, size * 0.012, 2))
                    off = rng.normal(0, size * 0.02, 2)
                    d.line([tuple((q + off) * s) for q in fine], fill=int(rng.uniform(170, 255)), width=int(rng.choice((2, 3))))
            x0 += lw * 1.3 + rng.normal(0, size * 0.05)
    img = img.resize((width, height), Image.LANCZOS).rotate(angle, resample=Image.BICUBIC, expand=True)
    out = Image.new("L", (w, h), 0)
    out.paste(img, (int(ca - img.width / 2), int(cb - img.height / 2)))
    return np.array(out, float) / 255


def _writing(h, w, ca, cb, text, size, angle, seed):
    """A hand-written text as a mask (h, w) 0..1, centred on (ca, cb): letter by letter, each a little turned and
    off the line, the whole text turned by angle; broken strokes."""
    rng = np.random.default_rng(seed)
    font = _font(max(8, int(size * 1.35)))
    lines = text.split("\n")
    pad = int(size)
    step = size * 1.25
    lw = int(max(font.getlength(line) for line in lines) * 1.15) + 2 * pad
    lh = int(step * len(lines)) + 2 * pad
    img = Image.new("L", (lw, lh), 0)
    cell = int(size * 2.2)
    for li, line in enumerate(lines):
        x = pad
        for ch in line:
            g = Image.new("L", (cell, cell), 0)
            ImageDraw.Draw(g).text((cell * 0.2, cell * 0.05), ch, font=font, fill=255, stroke_width=max(1, int(size * 0.05)),
                                   stroke_fill=255)
            g = g.rotate(rng.normal(0, 7), resample=Image.BICUBIC)
            img.paste(255, (int(x + rng.normal(0, size * 0.04)), int(pad + li * step + rng.normal(0, size * 0.06))), g)
            x += font.getlength(ch) * rng.uniform(1.0, 1.15)
    img = img.rotate(angle, resample=Image.BICUBIC, expand=True)
    out = Image.new("L", (w, h), 0)
    out.paste(img, (int(ca - img.width / 2), int(cb - img.height / 2)))
    return np.array(out, float) / 255 * (_noise(h, w, seed + 1) > 0.15)


# coin rubs, region: [(a, b, size)] in metres: on the side next to the coin mechanism, near the front edge, at about
# the height of the slot
COIN_RUBS = {
    "side_l": [(D - 0.045, H - 0.64, 0.07), (D - 0.03, H - 0.55, 0.045)],
}


def _coin_rubs(h, w, ca, cb, size, seed, count=None):
    """A patch of coin rubs (0..1). The hand pivots at the wrist or the elbow, below the patch, so the coin swings on
    an arc round it: back and forth, the radius drifting a little with each pass. That leaves zigzags of nearly
    parallel, curved scratches, a few lines per pass from the coin's rough rim. Several rubbing sessions overlap."""
    rng = np.random.default_rng(seed)
    img = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(img)
    for _ in range(rng.integers(3, 6)):
        cx, cy = ca + rng.normal(0, size / 6), cb + rng.normal(0, size / 8)
        # the pivot: below the patch, a wrist (short radius) or an elbow (long), a little to either side
        radius = rng.uniform(0.9, 2.2) * size
        towards = math.radians(90 + rng.uniform(-30, 30))          # image y points down
        px, py = cx + radius * math.cos(towards), cy + radius * math.sin(towards)
        mid = math.atan2(cy - py, cx - px)
        half = rng.uniform(0.3, 0.55) * size / radius                # half the swing, as an angle
        creep = rng.choice((-1, 1)) * size * rng.uniform(0.008, 0.02)   # the hand slowly moves in or out
        rims = rng.normal(0, size * 0.012, rng.integers(2, 5))      # lines from one pass
        r0 = radius
        sweep = 1
        for _ in range(rng.integers(10, 22)):
            r1 = r0 + creep + rng.normal(0, size * 0.012)
            a0 = mid - sweep * half * rng.uniform(0.8, 1.1)
            a1 = mid + sweep * half * rng.uniform(0.8, 1.1)
            # pressure changes along the stroke: it builds up, wavers, eases off at the turn, the coin may lift
            ts = np.linspace(0, 1, 28)
            phase, freq = rng.uniform(0, 6.3), rng.uniform(0.7, 1.8)
            pressure = np.sin(np.pi * ts) ** 0.7 * (0.55 + 0.45 * np.sin(freq * 2 * np.pi * ts + phase))
            pressure *= rng.uniform(0.35, 1.0)
            for off in rims:
                rim = pressure * rng.uniform(0.5, 1.0) * (rng.random(len(ts)) > 0.015)   # a burr skips now and then
                pts = [(px + (r0 + (r1 - r0) * t + off) * math.cos(a0 + (a1 - a0) * t),
                        py + (r0 + (r1 - r0) * t + off) * math.sin(a0 + (a1 - a0) * t)) for t in ts]
                for k in range(len(ts) - 1):
                    v = int(220 * (rim[k] + rim[k + 1]) / 2)
                    if v > 8:
                        d.line(pts[k:k + 2], fill=v, width=1)
            r0, sweep = r1, -sweep
    return np.array(img, float) / 255 * 0.8


# per region: sun (bleaching), edge wear and bevels per edge, the shade of the hood along the top, rain from the top
REGIONS = {
    "front": dict(sun=0.45, wear=dict(top=0.25, bottom=0.35, left=0.35, right=0.35), bevel=(), hood=(0.45, 0.07),
                  rain=0, seed=100),
    "side_l": dict(sun=0.55, wear=dict(top=0.2, bottom=0.8, left=0.35, right=1.0), bevel=("bottom", "left", "right"),
                   hood=(0.3, 0.025), rain=14, seed=200),
    "side_r": dict(sun=0.40, wear=dict(top=0.2, bottom=0.8, left=1.0, right=0.35), bevel=("bottom", "left", "right"),
                   hood=(0.3, 0.025), rain=14, seed=300),
    "back": dict(sun=0.30, wear=dict(top=0.2, bottom=0.6, left=0.6, right=0.6), bevel=("bottom", "left", "right"),
                 hood=(0.25, 0.025), rain=30, seed=400),
    "bottom": dict(sun=0.0, wear=dict(top=0.5, bottom=0.6, left=0.5, right=0.5), bevel=("top", "bottom", "left", "right"),
                   hood=None, rain=0, seed=500, dirt=0.5),
    "hood_under": dict(sun=0.0, wear=dict(top=0.3, bottom=0.6, left=0.5, right=0.5), bevel=("bottom", "left", "right"),
                       hood=None, rain=0, seed=600, dirt=0.35),
    "hood_top": dict(sun=0.9, wear=dict(top=0.45, bottom=1.0, left=0.85, right=0.85), bevel=("top", "bottom", "left", "right"),
                     hood=None, rain=0, seed=700, dirt=0.3, flat=True),
    "hood_front": dict(sun=0.7, wear=dict(top=1.0, bottom=0.9, left=1.0, right=1.0), bevel=("top", "bottom"),
                       hood=None, rain=0, seed=800),
    "hood_side": dict(sun=0.6, wear=dict(top=0.9, bottom=0.8, left=0.6, right=1.0), bevel=("top", "bottom"),
                      hood=None, rain=0, seed=900),
}


_BAKED = {}
# the regions the bake covers (all; it bakes the wall machine, so the pole doesn't shade the back)
BAKED_REGIONS = tuple(ATLAS)


def _baked():
    """(ao (h, w), normal (h, w, 3) in -1..1) over the whole atlas from tools/models/bake/, or None."""
    if "maps" not in _BAKED:
        ao_png, n_png = (os.path.join(BAKE_DIR, n) for n in ("body_ao.png", "body_normal.png"))
        if os.path.exists(ao_png) and os.path.exists(n_png):
            ao = Image.open(ao_png).convert("L").resize(BODY_PX, Image.BICUBIC)
            nrm = Image.open(n_png).convert("RGB").resize(BODY_PX, Image.BICUBIC)
            _BAKED["maps"] = (_blur(np.array(ao, float) / 255, 2), np.array(nrm, float) / 255 * 2 - 1)   # soften the grain
        else:
            print("no bake in tools/models/bake/: painted shade only (run with --bake)")
            _BAKED["maps"] = None
    return _BAKED["maps"]


def _baked_region(name):
    maps = _baked()
    if maps is None or name not in BAKED_REGIONS:
        return None
    x, y, w, h = ATLAS[name]
    return maps[0][y:y + h, x:x + w], maps[1][y:y + h, x:x + w]


# weathering levels: how much of each kind of ageing. "weathered" is the full look, the others scale it down; the same
# seeds everywhere, so a light machine has the weathered one's chips, only fewer of them
WEATHERING = {
    "new": dict(sun=0.1, chips=1.0, rust=0.0, rain=0.05, dirt=0.15, grease=0.15, stickers=False, rubs=0.0, scratches=0.08,
                dents=0.0),
    "light": dict(sun=0.45, chips=0.055, rust=0.3, rain=0.45, dirt=0.5, grease=0.5, stickers=True, rubs=0.5, scratches=0.45,
                  dents=0.5),
    "weathered": dict(sun=1.0, chips=0.0, rust=1.0, rain=1.0, dirt=1.0, grease=1.0, stickers=True, rubs=1.0, scratches=1.0,
                      dents=1.0),
}


def _paint_region(name, colour="red", level="weathered"):
    """Colour (h, w, 3), specular, gloss and height (h, w) of one atlas region."""
    L = WEATHERING[level]
    cfg = REGIONS[name]
    _, _, w, h = ATLAS[name]
    rng = np.random.default_rng(cfg["seed"])
    seed = cfg["seed"]
    big = max(h, w)
    yy = np.arange(h)[:, None] / max(1, h - 1) * np.ones((1, w))   # 0 at the top, 1 at the bottom
    dist = _edge_dist(h, w)

    def fbm(k, cell_m, octaves=5):
        return _fbm(h, w, seed + k, octaves=octaves, base=max(2, int(big / (cell_m * PPM))))

    # wear: chipped edges, hand wear; shade: ambient occlusion; protrusions drip rain
    wear = np.zeros((h, w))
    for edge, weight in cfg["wear"].items():
        d = dist[edge]
        wear = np.maximum(wear, weight * (np.exp(-d / 24.0) + 0.3 * np.exp(-d / 80.0)))
    shade = np.zeros((h, w))
    grease = np.zeros((h, w))
    rain = np.zeros((h, w))
    baked = _baked_region(name)
    if baked is not None:
        # baked ambient occlusion: the hood, the trim, the knobs, the coin plate shade the paint
        shade = np.clip((1 - baked[0]) * 0.9, 0, 0.6)
    elif cfg["hood"]:
        amount, reach = cfg["hood"]
        shade = np.maximum(shade, amount * np.exp(-dist["top"] / (reach * PPM)))
    for _ in range(cfg["rain"]):
        _drip(rain, rng.uniform(0, w), rng.uniform(0, 6), rng.uniform(0.15, 0.7) * h, rng.uniform(2.5, 7.0),
              rng.uniform(0.25, 0.7), rng)

    if name == "front":
        occ = np.zeros((h, w))
        lift = 16   # the shade falls a little below each part: the part blocks the sky
        gy, gx = np.mgrid[0:h, 0:w]
        for x0, x1, y0, y1, depth, drips, shape in _front_parts():
            k = min(1.0, depth / 0.02) * 0.6 + 0.4
            if shape == "disk":
                ca, cb, r = _front_a(x0), _front_b(y0), x1 * PPM
                occ = np.maximum(occ, k * ((gx - ca) ** 2 + (gy - cb - lift) ** 2 < (r * 1.1) ** 2))
                bottom, left, right = cb + r, ca - r * 0.7, ca + r * 0.7
            else:
                a0, a1 = sorted((_front_a(x0), _front_a(x1)))
                b0, b1 = sorted((_front_b(y0), _front_b(y1)))
                occ[int(b0 + lift * 0.4):int(b1 + lift * 0.4), int(a0):int(a1)] = np.maximum(
                    occ[int(b0 + lift * 0.4):int(b1 + lift * 0.4), int(a0):int(a1)], k)
                bottom, left, right = b1, a0, a1
            for _ in range(drips):
                _drip(rain, rng.uniform(left, right), bottom, rng.uniform(0.04, 0.30) * PPM, rng.uniform(2.0, 5.0),
                      rng.uniform(0.35, 0.8), rng)
        if baked is None:
            shade = np.maximum(shade, np.clip(_blur(occ, 8) * 0.40 + _blur(occ, 28) * 0.15, 0, 0.45))
            # the chrome trim along the edges stands out a little too
            trim = _px(TRIM)
            shade = np.maximum(shade, 0.25 * np.exp(-(np.minimum.reduce([dist[e] for e in dist]) - trim).clip(0) / 10.0))
        # hand wear: around each knob, around the coin plate, at the sides and below the tray opening
        for i in range(1, COLUMNS + 1):
            ca, cb = _front_a(col_x(i)), _front_b(KNOB_Y)
            r2 = ((gx - ca) ** 2 + (gy - cb) ** 2) / (0.04 * PPM) ** 2
            wear = np.maximum(wear, 0.55 * np.exp(-r2))
            grease = np.maximum(grease, 0.7 * np.exp(-r2 * 0.6))
        a0, a1 = sorted((_front_a(COIN_X[0]), _front_a(COIN_X[1])))
        b0, b1 = sorted((_front_b(0.30), _front_b(0.74)))
        out = np.maximum(np.maximum(a0 - gx, gx - a1), np.maximum(b0 - gy, gy - b1)).clip(0)
        wear = np.maximum(wear, 0.5 * np.exp(-out / 30.0))
        grease = np.maximum(grease, 0.5 * np.exp(-out / 45.0))
        a0, a1 = sorted((_front_a(COL_RIGHT), _front_a(COIN_X[1] - 0.01)))
        b0, b1 = sorted((_front_b(TRAY[0]), _front_b(TRAY[1])))
        out = np.maximum(np.maximum(a0 - gx, gx - a1), np.maximum(b0 - gy, gy - b1)).clip(0)
        wear = np.maximum(wear, 0.6 * np.exp(-out / 35.0))
        grease = np.maximum(grease, 0.45 * np.exp(-out / 50.0))

    # paint: mottled, bleached where the sun gets to it (less in the shade)
    mottle = fbm(1, 0.25)
    rain = rain * L["rain"]
    grease = grease * L["grease"]
    sun = L["sun"] * cfg["sun"] * (0.55 + 0.45 * (1 - yy if not cfg.get("flat") else 1)) * (0.6 + 0.8 * fbm(2, 0.35))
    sun = np.clip(sun * (1 - shade * 1.6), 0, 1)
    paint, faded = PAINTS[colour]
    rgb = paint * (1 - sun[..., None]) + faded * sun[..., None]
    rgb = rgb * (1 + (mottle[..., None] - 0.5) * 0.16)

    # chips: through the paint to the primer, then to the bare steel, which rusts lower down
    chip_n = fbm(3, 0.06, octaves=5)
    grain = fbm(15, 0.01, octaves=3)
    fine = _noise(h, w, seed + 4)
    score = chip_n * 0.62 + wear * 0.42 + grain * 0.06
    sprinkle = _blur((_noise(h, w, seed + 5) > 0.99985).astype(float), 2) * 30
    score = score + np.clip(sprinkle, 0, 1) * 0.3 - L["chips"]   # fewer chips on a younger machine
    primer = _smooth(score, 0.715, 0.73)
    metal = _smooth(score, 0.77, 0.78)
    low = yy if not cfg.get("flat") else np.ones_like(yy)
    rusty = metal * _smooth(fbm(6, 0.04) + 0.35 * low, 0.55, 0.8) * L["rust"]
    rust_col = RUST_DARK + (RUST - RUST_DARK) * fbm(7, 0.01)[..., None]
    rgb = rgb * (1 - primer[..., None]) + PRIMER * (0.9 + 0.2 * grain[..., None]) * primer[..., None]
    rgb = rgb * (1 - metal[..., None]) + BARE * (0.85 + 0.3 * grain[..., None]) * metal[..., None]
    rgb = rgb * (1 - rusty[..., None]) + rust_col * rusty[..., None]
    # rust runs from the rusty chips
    ys, xs = np.nonzero(rusty[::8, ::8] > 0.5)
    rust_run = np.zeros((h, w))
    if len(ys):
        for k in rng.choice(len(ys), size=min(len(ys), 40), replace=False):
            _drip(rust_run, xs[k] * 8 + 4, ys[k] * 8 + 4, rng.uniform(0.01, 0.06) * PPM, rng.uniform(1.0, 2.5),
                  rng.uniform(0.3, 0.6), rng)
    rgb = rgb * (1 - 0.6 * rust_run[..., None]) + RUST * 0.6 * rust_run[..., None]

    # stickers: paper remains with faded print, torn at the edges
    paper = np.zeros((h, w))
    gy, gx = np.mgrid[0:h, 0:w]
    for k, (am, bm, size, kind) in enumerate(STICKERS.get(name, ()) if L["stickers"] else ()):
        ca, cb, rr = am * PPM, bm * PPM, size * PPM / 2
        if kind == "round":
            dn = np.sqrt((gx - ca) ** 2 + (gy - cb) ** 2) / rr
        else:
            dn = np.maximum(np.abs(gx - ca), np.abs(gy - cb) * 1.5) / rr
        torn = fbm(30 + k, 0.015, octaves=4)
        keep = (dn < 1) & (torn > 0.32 + 0.35 * dn)
        paper = np.maximum(paper, keep.astype(float))
        print_ = np.zeros((h, w))
        if kind == "round":
            print_ = ((dn > 0.72) & (dn < 0.88)).astype(float) + ((dn < 0.45) & (np.abs(gx - ca) < rr * 0.12)) * 1.0
            ink = np.array([0.15, 0.25, 0.55])
        else:
            print_ = ((np.abs(gy - cb) < rr * 0.25) & ((gx // 9) % 3 > 0) & (np.abs(gx - ca) < rr * 0.8)).astype(float)
            ink = np.array([0.55, 0.12, 0.10])
        col = np.array([0.64, 0.60, 0.50]) * (1 - 0.45 * print_[..., None]) + ink * 0.45 * print_[..., None]
        col = col * (0.75 + 0.25 * fbm(40 + k, 0.05)[..., None]) * (1 - 0.3 * _smooth(fbm(50 + k, 0.03), 0.5, 0.9)[..., None])
        rgb = np.where(keep[..., None], col, rgb)

    # writings: felt pen and scratches (see WRITINGS)
    carved = np.zeros((h, w))
    for k, (am, bm, text, size, angle, kind) in enumerate(WRITINGS.get(name, ()) if L["stickers"] else ()):
        if kind == "marker":
            mask = _writing(h, w, am * PPM, bm * PPM, text, size * PPM, angle, seed + 70 + k)
            ink = mask * (0.9 - 0.4 * cfg["sun"] * L["sun"])
            rgb = rgb * (1 - ink[..., None]) + np.array([0.05, 0.05, 0.06]) * ink[..., None]
        else:
            carved = np.maximum(carved, _scratched(h, w, am * PPM, bm * PPM, text, size * PPM, angle, seed + 70 + k))
    # the groove shows bare steel, rusting a little on an old machine; the paint around it is crushed and lighter
    halo = np.clip(_blur(carved, 2) * 1.6 - carved, 0, 1) * 0.5
    rgb = rgb * (1 - halo[..., None]) + np.clip(rgb * 1.35 + 0.04, 0, 1) * halo[..., None]
    groove = BARE * (0.95 + 0.3 * grain[..., None]) * (1 - 0.5 * L["rust"]) + RUST * 0.5 * L["rust"]
    rgb = rgb * (1 - carved[..., None]) + groove * carved[..., None]

    # coin rubs: where people scrubbed a coin on the metal when the machine wouldn't take it - swirls of short
    # curved scratches down to the bare steel
    rubs = np.zeros((h, w))
    for k, (am, bm, size) in enumerate(COIN_RUBS.get(name, ())):
        rubs = np.maximum(rubs, _coin_rubs(h, w, am * PPM, bm * PPM, size * PPM, seed + 60 + k) * L["rubs"])
    rgb = rgb * (1 - rubs[..., None]) + BARE * (1.05 + 0.2 * grain[..., None]) * rubs[..., None]

    # scratches (lighter, through to the primer), more where hands go
    n_scr = int(h * w / PPM ** 2 * 260) + 5
    scr = _scratches(h, w, seed + 8, n_scr, length=(8, 70)) * 0.7
    scr = np.maximum(scr, _scratches(h, w, seed + 9, n_scr * 3, length=(5, 40)) * np.clip(wear * 1.5, 0, 1))
    scr = scr * L["scratches"]
    rgb = rgb * (1 - 0.45 * scr[..., None]) + PRIMER * 1.25 * 0.45 * scr[..., None]

    # dirt: rain runs, grime collecting low down and on flat faces, hand grease, then the baked shade
    dirt = rain * (0.7 + 0.6 * fbm(10, 0.05))
    dirt = np.maximum(dirt, cfg.get("dirt", 0.0) * fbm(11, 0.1))
    if not cfg.get("flat"):
        dirt = np.maximum(dirt, 0.35 * _smooth(yy, 0.85, 1.0) * fbm(12, 0.08))
    else:
        dirt = np.maximum(dirt, 0.45 * _smooth(fbm(12, 0.12), 0.5, 0.85))
    dirt = dirt * L["dirt"]
    rgb = rgb * (1 - 0.45 * dirt[..., None]) + DIRT * 0.4 * dirt[..., None]
    rgb = rgb * (1 - 0.18 * grease[..., None] * fbm(13, 0.03)[..., None])
    rgb = rgb * (1 - shade[..., None])

    spec = (0.30 * (1 - sun * 0.6)) * (1 - primer) + 0.08 * primer
    spec = spec * (1 - metal) + 0.55 * metal
    spec = spec * (1 - rusty) + 0.03 * rusty
    spec = spec * (1 - 0.7 * dirt) * (1 - 0.8 * shade) + grease * 0.15
    gloss = (0.50 * (1 - sun * 0.7)) * (1 - primer) + 0.12 * primer
    gloss = gloss * (1 - metal) + 0.5 * metal
    gloss = gloss * (1 - rusty) + 0.05 * rusty
    gloss = gloss * (1 - 0.7 * dirt) + grease * 0.3
    spec, gloss = spec * (1 - 0.7 * paper), gloss * (1 - 0.7 * paper)
    spec, gloss = np.maximum(spec, 0.6 * rubs), np.maximum(gloss, 0.45 * rubs)
    spec, gloss = np.maximum(spec, 0.5 * carved), np.maximum(gloss, 0.4 * carved)

    # height for the normal map: orange peel, the paint's thickness at the chips, scratches, a few dents, round edges
    height = 0.25 * fbm(14, 0.004, octaves=3) - 0.8 * primer - 0.6 * metal - 0.5 * scr + 0.5 * paper - 0.4 * rubs - 1.2 * carved
    if name in ("side_l", "side_r", "back", "hood_top"):
        gy, gx = np.mgrid[0:h, 0:w]
        for _ in range(rng.integers(1, 4)):
            ca, cb, r = rng.uniform(0, w), rng.uniform(0, h), rng.uniform(0.02, 0.05) * PPM
            height -= 3.0 * L["dents"] * np.exp(-((gx - ca) ** 2 + (gy - cb) ** 2) / r ** 2)
    R = 7.0
    for edge in cfg["bevel"]:
        d = dist[edge]
        height -= np.where(d < R, R * (1 - d / R) ** 2, 0)
    return np.clip(rgb, 0, 1), np.clip(spec, 0, 1), np.clip(gloss, 0, 1), height


_ATLAS_CACHE = {}


def _body_atlas(colour="red", level="weathered"):
    """colour, smdi and normal map of the body, as float arrays (h, w, 3)."""
    if (colour, level) in _ATLAS_CACHE:
        return _ATLAS_CACHE[colour, level]
    bw, bh = BODY_PX
    col = np.ones((bh, bw, 3)) * (PAINTS[colour][0] * 0.6 + PAINTS[colour][1] * 0.4)
    smdi = np.ones((bh, bw, 3)) * np.array([1.0, 0.25, 0.35])
    nrm = np.ones((bh, bw, 3)) * np.array([0.5, 0.5, 1.0])
    for name, (x, y, w, h) in ATLAS.items():
        rgb, spec, gloss, height = _paint_region(name, colour, level)
        dy, dx = np.gradient(height)
        k = 0.55
        n = np.stack([-dx * k, -dy * k, np.ones_like(height)], axis=-1)   # DirectX style: green points down the image
        baked = _baked_region(name)
        if baked is not None:
            # the baked rounded edges under the painted detail (both DirectX style): add the slopes
            b = baked[1]
            n = np.stack([n[..., 0] + b[..., 0], n[..., 1] + b[..., 1], n[..., 2] * np.clip(b[..., 2], 0.05, 1)], axis=-1)
        n /= np.linalg.norm(n, axis=-1, keepdims=True)
        col[y:y + h, x:x + w] = rgb
        smdi[y:y + h, x:x + w] = np.stack([np.ones_like(spec), spec, gloss], axis=-1)
        nrm[y:y + h, x:x + w] = n * 0.5 + 0.5
    _ATLAS_CACHE.clear()   # keep one: the TEXTURES order builds all maps of one atlas in a row
    _ATLAS_CACHE[colour, level] = (col, smdi, nrm)
    return col, smdi, nrm


def _tex_body(colour, level, k):
    """k: 0 colour, 1 smdi, 2 normal map. Specular and normal maps are the same for every colour: from red."""
    return lambda: _to_img(_body_atlas(colour, level)[k])


def tex_detail():
    """Fine grain for close-ups (mid grey = no change): a little noise and a faint orange-peel ripple. Tileable."""
    n = 256
    rng = np.random.default_rng(95)
    f = np.fft.fft2(rng.standard_normal((n, n)))
    ky, kx = np.meshgrid(np.fft.fftfreq(n), np.fft.fftfreq(n), indexing="ij")
    k = np.sqrt(kx ** 2 + ky ** 2)
    grain = np.real(np.fft.ifft2(f * np.exp(-((k - 0.12) / 0.06) ** 2)))   # tileable band-passed noise
    grain = grain / (np.abs(grain).max() or 1)
    v = 0.5 + grain * 0.07
    return _to_img(np.stack([v, v, v, v], axis=-1))   # grey in colour and alpha, as the engine's empty DT


def tex_steel():
    """Galvanised steel for the pole and its base, tiled at 2 per metre: brushed, a few stains and rust specks."""
    n = 1024
    brushed = _noise(n, n, 2)
    k = 96
    pad = np.concatenate([brushed, brushed[:, :k]], axis=1)
    cs = np.cumsum(pad, axis=1)
    brushed = (cs[:, k:] - cs[:, :-k])[:, :n] / k
    v = 0.42 + (brushed - 0.5) * 0.25
    rgb = np.stack([v * 0.98, v, v * 1.02], axis=-1)
    stain = _smooth(_fbm(n, n, 11, base=3), 0.5, 0.9)
    rgb = rgb * (1 - 0.25 * stain[..., None]) + DIRT * 0.15 * stain[..., None]
    rust = _smooth(_fbm(n, n, 14, base=24), 0.82, 0.9)
    rgb = rgb * (1 - 0.7 * rust[..., None]) + RUST * 0.7 * rust[..., None]
    rgb = rgb + _scratches(n, n, 17, 120, length=(10, 60))[..., None] * 0.06
    return _to_img(rgb)


def tex_chrome():
    """Old chrome: dulled patches, pitting, a few rust specks. Tiled at 4 per metre."""
    n = 512
    dull = _smooth(_fbm(n, n, 21, base=4), 0.5, 0.95)
    pits = (_noise(n, n, 22) > 0.992).astype(float)
    pits = np.array(_to_img(pits).filter(ImageFilter.GaussianBlur(0.8)), float) / 255
    specks = (_noise(n, n, 23) > 0.999).astype(float)
    specks = np.array(_to_img(specks).filter(ImageFilter.GaussianBlur(1.2)), float) / 255 * 1.5
    v = 0.62 - 0.12 * dull - 0.18 * pits
    rgb = np.stack([v, v * 1.01, v * 1.04], axis=-1)
    rgb = rgb * (1 - np.clip(specks, 0, 1)[..., None]) + RUST * np.clip(specks, 0, 1)[..., None]
    return _to_img(rgb)


def tex_chrome_smdi():
    n = 512
    dull = _smooth(_fbm(n, n, 21, base=4), 0.5, 0.95)
    g = 0.95 - 0.30 * dull
    b = 0.85 - 0.25 * dull
    return _to_img(np.stack([np.ones_like(g), g, b], axis=-1))


def tex_dark():
    """The inside of the tray and the windows: dark, dusty, some grit."""
    n = 512
    v = 0.08 + _fbm(n, n, 31, base=4) * 0.05
    grit = (_noise(n, n, 32) > 0.985) * _noise(n, n, 33) * 0.10
    rgb = np.stack([v + grit, v * 0.97 + grit * 0.9, v * 0.9 + grit * 0.7], axis=-1)
    return _to_img(rgb)


def tex_knob():
    """Black bakelite, worn lighter where hands grab it."""
    n = 128
    v = 0.07 + _fbm(n, n, 41, base=2) * 0.05
    return _to_img(np.stack([v * 1.05, v, v * 0.95], axis=-1))


def tex_glass():
    """Wired glass, one window (0.062 x 0.11 m): a light green-grey tint, a square wire mesh, dust collecting at the
    bottom and in the corners, rain marks, a bit of rust on the wires."""
    w, h = 512, 1024
    img = np.zeros((h, w, 4), float)
    img[..., 0:3] = np.array([0.62, 0.72, 0.68])
    img[..., 3] = 0.14
    cell = 104
    wire = np.zeros((h, w))
    for k in range(0, w, cell):
        wire[:, k:k + 3] = 1
    for k in range(0, h, cell):
        wire[k:k + 3, :] = 1
    yy = np.linspace(0, 1, h)[:, None] * np.ones((1, w))
    xx = np.arange(w) / (w - 1)
    corner = np.maximum(_smooth(np.abs(xx - 0.5)[None, :] * 2, 0.75, 1.0), _smooth(yy, 0.85, 1.0))
    dust = np.clip(corner * (0.4 + 0.6 * _fbm(h, w, 51, base=6)) + _smooth(_fbm(h, w, 52, base=3), 0.7, 0.95) * 0.2, 0, 1)
    marks = _streaks(h, w, 53, 10, top_bias=1.0, max_len=0.5, width=(2.0, 5.0)) * 0.35
    dirt = np.clip(dust * 0.38 + marks, 0, 0.55)
    img[..., 0:3] = img[..., 0:3] * (1 - dirt[..., None]) + np.array([0.45, 0.42, 0.36]) * dirt[..., None]
    img[..., 3] = np.clip(img[..., 3] + dirt * 0.6, 0, 1)
    rust_wire = _smooth(_fbm(h, w, 54, base=8), 0.75, 0.9) * wire * 0.6
    wire_col = np.array([0.30, 0.31, 0.30]) * (1 - rust_wire[..., None]) + RUST * rust_wire[..., None]
    img[..., 0:3] = img[..., 0:3] * (1 - wire[..., None]) + wire_col * wire[..., None]
    img[..., 3] = np.maximum(img[..., 3], wire * 0.85)
    # no painted reflections: every other window shows this texture mirrored (so the dust doesn't repeat), a painted
    # streak would run the other way there. The glass material's specular and env map reflect the light instead.
    return _to_img(img)


def tex_plate():
    """A blank cream enamel plate, a little sun-faded, with a thin dark inset line and two tiny chips."""
    w, h = 1024, 512
    base = np.array([228, 222, 204], float) / 255
    img = np.ones((h, w, 3)) * base
    img = img * (1 - 0.05 * _fbm(h, w, 61, base=3)[..., None]) + np.array([0.55, 0.45, 0.2]) * 0.03 * _fbm(h, w, 62)[..., None]
    m = 28
    for t in range(5):
        img[m + t, m:w - m] = img[h - m - 1 - t, m:w - m] = (0.25, 0.22, 0.20)
        img[m:h - m, m + t] = img[m:h - m, w - m - 1 - t] = (0.25, 0.22, 0.20)
    chips = _smooth(_fbm(h, w, 63, base=24), 0.91, 0.93)
    img = img * (1 - 0.7 * chips[..., None]) + RUST_DARK * 0.7 * chips[..., None]
    return _to_img(img)


NAME_PX = 150   # where the name starts on a tag (512 x 160 px in the labels texture, 60 x 18 mm): right of the number


def price_uv():
    """The band of a square texture a price sticker shows: as tall as the sticker is, its width being 1."""
    half = 0.5 * (PRICE[1] - PRICE[0]) / PRICE_W
    return (0, 0.5 - half, 1, 0.5 + half)


def name_uv():
    """The band of a square texture a tag's name shows (see sign_uv)."""
    half = 0.5 * 0.018 / (0.06 * (512 - NAME_PX) / 512)
    return (0, 0.5 - half, 1, 0.5 + half)


def sign_uv():
    """The band of a square texture that the sign shows: full width, centred, as tall as the sign's aspect allows."""
    half = 0.5 * (SIGN[1] - SIGN[0]) / (W - 0.04)
    return (0, 0.5 - half, 1, 0.5 + half)


def tex_sign():
    """The model's own sign texture, shown only when the object sets none: dark with a light border around the band
    the sign shows (square, see sign_uv)."""
    n = 512
    img = np.zeros((n, n, 3), float) + 0.10
    _, v0, _, v1 = sign_uv()
    top, bot = int(round(v0 * n)), int(round(v1 * n)) - 1
    for t in range(3):
        img[top + 3 + t, 4:n - 4] = img[bot - 3 - t, 4:n - 4] = 0.85
        img[top + 3:bot - 2, 4 + t] = img[top + 3:bot - 2, n - 5 - t] = 0.85
    return _to_img(img)


def _grime_region(h, w, seed):
    """Dirt over a sign or plate (alpha): along the edges and the bottom, rain runs from the top edge, a few spots."""
    yy = np.linspace(0, 1, h)[:, None] * np.ones((1, w))
    xx = np.ones((h, 1)) * np.linspace(0, 1, w)[None, :]
    edge = np.maximum(_smooth(np.minimum(xx, 1 - xx), 0.06, 0.0) * 0.0 + _smooth(0.06 - np.minimum(xx, 1 - xx), 0, 0.06),
                      _smooth(0.10 - np.minimum(yy, 1 - yy), 0, 0.10))
    bottom = _smooth(yy, 0.6, 1.0)
    noise = _fbm(h, w, seed, base=5)
    runs = _streaks(h, w, seed + 1, 10, top_bias=4.0, max_len=0.6, width=(2.0, 6.0))
    spots = _smooth(_fbm(h, w, seed + 2, base=12), 0.88, 0.95)
    alpha = np.clip(edge * (0.15 + 0.25 * noise) + bottom * 0.12 * noise + runs * 0.24 + spots * 0.14 + noise * 0.04, 0, 0.55)
    col = DIRT * (0.8 + 0.4 * _fbm(h, w, seed + 3, base=8)[..., None])
    return np.concatenate([col, alpha[..., None]], axis=-1)


def tex_grime():
    """Grime overlay: the top half for the sign (4:1), the bottom half for the plate (2:1)."""
    w = 1024
    return _to_img(np.concatenate([_grime_region(512, w, 71), _grime_region(512, w, 81)], axis=0))


LABELS_PX = 1024
LABELS = {   # name: (x, y, w, h) in the 1024 x 1024 labels texture
    **{f"tag_{i}": (((i - 1) % 2) * 512, ((i - 1) // 2) * 160, 512, 160) for i in range(1, COLUMNS + 1)},
    "instructions": (0, 640, 480, 384),
    "age": (512, 640, 192, 192),
    "badge": (704, 640, 320, 192),
    "coin_rub": (512, 832, 512, 192),
}


def labels_uv(name):
    x, y, w, h = LABELS[name]
    return (x / LABELS_PX, y / LABELS_PX, (x + w) / LABELS_PX, (y + h) / LABELS_PX)


def _font(size):
    # Pillow's own font (Aileron, CC0), so no third-party font goes into the texture
    return ImageFont.load_default(size=size)


def _text_centre(d, box, text, size, fill, bold=0):
    f = _font(size)
    l, t, r, b = d.textbbox((0, 0), text, font=f, stroke_width=bold)
    x = box[0] + (box[2] - box[0] - (r - l)) / 2 - l
    y = box[1] + (box[3] - box[1] - (b - t)) / 2 - t
    d.text((x, y), text, font=f, fill=fill, stroke_width=bold, stroke_fill=fill)


STICKER_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "stickers")


# picture stickers (not own work, see addons/vending/license.md), all in one atlas (stickers_ca.paa):
# name: (face, (across, height), (w, h), angle, file, atlas slot (x, y, w, h) in px of 2048 x 1024, look)
#   face: "+x" the viewer's left side, "-x" the right side, "-z" the back, "+z" the front, "-y" the underside.
#   across: z on the sides (0 back .. D front), x on the back, the front and the underside; height: metres above the box's
#   underside (on the underside: z). The slot has the sticker's proportions (w : h).
#   look: paper (white border in px, 0 = printed to the edge), sun (fading 0..1), crop (l, t, r, b fractions of the
#   source cut away), torn (a corner torn or peeled off: "tl", "tr", "bl", "br" or ""), fit ("contain": the whole
#   picture with paper around it; default: fill the slot, cutting what sticks out), alpha (keep the source's outline),
#   diecut (px: a vinyl sticker cut around the picture's own shape, an outline this wide), vinyl (its colour, white)
PICTURE_STICKERS = [
    ("believe", "+x", (D * 0.5, 0.80), (0.09, 0.045), 5, "i_want_to_believe.png", (0, 0, 512, 256),
     dict(paper=14, sun=1.0, crop=(0, 0, 0, 0), torn="br", fit="contain")),
    ("voron", "-x", (D * 0.5, 0.79), (0.10, 0.042), -4, "chorni_voron.png", (512, 0, 512, 214),
     dict(paper=0, sun=0.8, crop=(0, 0, 0, 0), torn="tl")),
    ("squad", "-y", (0.20, D * 0.5), (0.12, 0.062), 7, "squad_photo.png", (0, 256, 512, 265),
     dict(paper=0, sun=0.0, crop=(0, 0, 0, 0), torn="", alpha=True)),
    ("heli", "+x", (D * 0.45, 0.20), (0.08, 0.04), -5, "heli_ride.png", (512, 256, 512, 256),
     dict(paper=10, sun=0.9, crop=(0, 0, 0, 0), torn="tl")),
    ("mortar", "-z", (-0.26, 0.385), (0.075, 0.042), 6, "mortar.png", (0, 528, 512, 286),
     dict(paper=10, sun=0.7, crop=(0, 0, 0, 0), torn="")),
    ("convoy", "-z", (0.12, 0.30), (0.09, 0.053), 3, "dust_convoy.png", (512, 512, 512, 300),
     dict(paper=12, sun=0.4, crop=(0, 0, 0, 0), torn="br")),
    ("capybara", "-z", (0.22, 0.56), (0.075, 0.075), -6, "capybara.png", (0, 816, 208, 208),
     dict(paper=6, sun=0.4, crop=(0, 0, 0, 0.022), torn="")),
    ("kiwi", "-z", (-0.22, 0.72), (0.06, 0.082), 4, "kiwi_comic.png", (208, 816, 150, 205),
     dict(paper=5, sun=0.4, crop=(0, 0, 0.022, 0), torn="tr", fit="contain")),
    # small die-cut vinyl emojis (a white outline around the picture's own shape). The front keeps to small, neutral
    # ones, spread unevenly into the free spots (above the coin plate, under the plate, below the coin plate and
    # below the last knob)
    ("goofy", "+z", (0.15, 0.775), (0.04, 0.04), -8, "emoji_goofy.png", (358, 816, 96, 96),
     dict(paper=0, sun=0.7, crop=(0, 0, 0, 0), torn="", diecut=5)),
    ("dog", "-z", (0.0, 0.0), (0.035, 0.035), 6, "emoji_dog.png", (454, 816, 96, 96),
     dict(paper=0, sun=0.7, crop=(0, 0, 0, 0), torn="", diecut=5)),
    ("frog", "+z", (0.30, 0.047), (0.04, 0.04), 2, "emoji_frog.png", (550, 816, 96, 96),
     dict(paper=0, sun=0.6, crop=(0, 0, 0, 0), torn="", diecut=5)),
    ("laughing", "+z", (0.322, 0.772), (0.03, 0.03), 6, "emoji_laughing.png", (646, 816, 96, 96),
     dict(paper=0, sun=0.6, crop=(0, 0, 0, 0), torn="", diecut=5)),
    ("blob", "+z", (-0.325, 0.193), (0.03, 0.03), -12, "emoji_pink_blob.png", (838, 816, 96, 96),
     dict(paper=0, sun=0.4, crop=(0, 0, 0, 0), torn="", diecut=5)),
    # the units' stickers, all about the same size, low on the viewer's right side under the raven (front to back,
    # two rows)
    ("eagle", "-x", (0.205, 0.055), (0.04, 0.04), 4, "emoji_eagle_badge.png", (486, 912, 96, 96),
     dict(paper=0, sun=0.7, crop=(0, 0, 0, 0), torn="", diecut=5)),
    ("hex", "-x", (0.125, 0.052), (0.04, 0.04), -4, "emoji_hex_symbol.png", (582, 912, 96, 96),
     dict(paper=0, sun=0.6, crop=(0, 0, 0, 0), torn="", diecut=5)),
    ("jou", "-x", (0.045, 0.058), (0.04, 0.04), 3, "emoji_47th_jou.png", (742, 816, 96, 96),
     dict(paper=0, sun=0.6, crop=(0, 0, 0, 0), torn="", diecut=5)),
    ("red_a", "-x", (0.168, 0.118), (0.04, 0.04), 8, "emoji_red_a.png", (678, 912, 96, 96),
     dict(paper=0, sun=0.6, crop=(0, 0, 0, 0), torn="", diecut=5)),
    ("mioof", "-x", (0.083, 0.115), (0.05, 0.034), -6, "emoji_mioof.png", (358, 912, 128, 87),
     dict(paper=0, sun=0.6, crop=(0, 0, 0, 0), torn="", diecut=4, vinyl=(0.06, 0.06, 0.07))),
    # the mods' stickers, low on the other side
    ("acre2", "+x", (0.195, 0.062), (0.04, 0.04), -3, "emoji_acre2.png", (846, 952, 72, 72),
     dict(paper=0, sun=0.6, crop=(0, 0, 0, 0), torn="", diecut=4)),
    ("cba", "+x", (0.12, 0.058), (0.04, 0.04), 5, "emoji_cba.png", (774, 952, 72, 72),
     dict(paper=0, sun=0.6, crop=(0, 0, 0, 0), torn="", diecut=4)),
    ("ace3", "+x", (0.065, 0.11), (0.06, 0.015), -4, "emoji_ace3.png", (774, 912, 160, 40),
     dict(paper=0, sun=0.6, crop=(0, 0, 0, 0), torn="", diecut=4)),
    # own work: a round white sticker with a plea to the engine's programmer, drawn here (no source file)
    ("dedmen", "+z", (-0.325, 0.46), (0.03, 0.03), -6, None, (934, 816, 90, 90),
     dict(paper=0, sun=0.6, crop=(0, 0, 0, 0), torn="", round_text="dedmen\nfix plz")),
    # the back as the sticker-bombed side: cut-outs (die-cut) and photos (in a paper border)
    ("granny", "-z", (0.28, 0.32), (0.06, 0.0444), -4, "cut_granny_ak.png", (1024, 0, 270, 200),
     dict(paper=0, sun=0.4, crop=(0, 0, 0, 0), torn="", diecut=6)),
    ("pointing", "-z", (-0.28, 0.30), (0.05, 0.05), 5, "cut_pointing.png", (1879, 0, 168, 168),
     dict(paper=0, sun=0.4, crop=(0, 0, 0, 0), torn="", diecut=6)),
    ("balaclava", "-z", (-0.11, 0.185), (0.035, 0.035), -7, "cut_blue_balaclava.png", (1680, 400, 150, 150),
     dict(paper=0, sun=0.6, crop=(0, 0, 0, 0), torn="", diecut=5)),
    ("suppressed", "-z", (-0.10, 0.60), (0.06, 0.0418), -6, "cut_suppressed.png", (1592, 0, 287, 200),
     dict(paper=0, sun=0.4, crop=(0, 0, 0, 0), torn="", diecut=6)),
    ("mg_smoke", "-z", (0.29, 0.70), (0.045, 0.0462), 6, "mg_orange_smoke.png", (1024, 200, 195, 200),
     dict(paper=8, sun=0.4, crop=(0, 0, 0, 0), torn="tr")),
    ("airliner", "-z", (-0.25, 0.90), (0.05, 0.0376), -3, "airliner_assault.png", (1421, 200, 266, 200),
     dict(paper=8, sun=0.4, crop=(0, 0, 0, 0), torn="")),
    ("chinook", "-z", (0.06, 0.10), (0.04, 0.0476), 4, "chinook_ladder.png", (1687, 200, 168, 200),
     dict(paper=8, sun=0.4, crop=(0, 0, 0, 0), torn="bl")),
    ("village", "-z", (-0.22, 0.10), (0.06, 0.0337), 2, "village_roofs.png", (1024, 400, 356, 200),
     dict(paper=8, sun=0.4, crop=(0, 0, 0, 0), torn="")),
    ("desert", "-z", (0.30, 0.12), (0.05, 0.0333), -5, "desert_gas_mask.png", (1380, 400, 300, 200),
     dict(paper=8, sun=0.4, crop=(0, 0, 0, 0), torn="tl")),
    # under the machine, next to the squad photo on the other side of the pole's plate
    ("hovercraft", "-y", (-0.22, D * 0.5), (0.07, 0.0693), -6, "hovercraft_hinds.png", (1219, 200, 202, 200),
     dict(paper=8, sun=0.0, crop=(0, 0, 0, 0), torn="")),
    # one more for the back
    ("meadow", "-z", (0.205, 0.255), (0.035, 0.0345), 7, "meadow_balaclava.png", (1855, 200, 190, 187),
     dict(paper=8, sun=0.6, crop=(0, 0, 0, 0), torn="")),
    # the left side, up high next to the believe sticker
    ("muppet", "+x", (0.045, 0.86), (0.035, 0.035), -6, "emoji_muppet.png", (1830, 400, 96, 96),
     dict(paper=0, sun=0.7, crop=(0, 0, 0, 0), torn="", diecut=5)),
    ("bear", "+x", (0.215, 0.31), (0.035, 0.035), 9, "emoji_bear.png", (1926, 400, 96, 96),
     dict(paper=0, sun=0.7, crop=(0, 0, 0, 0), torn="", diecut=5)),
    ("combined_ops", "+x", (0.168, 0.125), (0.038, 0.0405), -5, "emoji_combined_ops.png", (1926, 496, 90, 96),
     dict(paper=0, sun=0.6, crop=(0, 0, 0, 0), torn="", diecut=5, vinyl=(0.06, 0.06, 0.07))),
    # more photos in the gaps on the back
    ("squat", "-z", (-0.065, 0.42), (0.06, 0.045), 4, "squat_salute.png", (1024, 600, 267, 200),
     dict(paper=8, sun=0.4, crop=(0, 0, 0, 0), torn="")),
    ("cuddle", "-z", (0.195, 0.19), (0.06, 0.0392), -3, "cuddle_violence.png", (1291, 600, 306, 200),
     dict(paper=8, sun=0.4, crop=(0, 0, 0, 0), torn="br")),
    ("cavalry", "-z", (-0.245, 0.58), (0.05, 0.0281), 6, "gas_mask_cavalry.png", (1597, 600, 356, 200),
     dict(paper=8, sun=0.4, crop=(0, 0, 0, 0), torn="")),
    ("pink_suit", "-z", (0.255, 0.43), (0.05, 0.0281), -7, "pink_suit_rifle.png", (1024, 800, 356, 200),
     dict(paper=8, sun=0.4, crop=(0, 0, 0, 0), torn="tl")),
    ("rider", "-z", (0.145, 0.685), (0.05, 0.0281), 2, "desert_rider.png", (1380, 800, 356, 200),
     dict(paper=8, sun=0.4, crop=(0, 0, 0, 0), torn="")),
    ("svd", "-z", (-0.305, 0.17), (0.045, 0.045), -5, "balaclava_svd.png", (1736, 800, 150, 150),
     dict(paper=8, sun=0.4, crop=(0, 0, 0, 0), torn="")),
    # and one high up on the left side, above the believe sticker
    ("btr", "-z", (-0.175, 0.435), (0.045, 0.045), 6, "btr_night.png", (1886, 800, 150, 150),
     dict(paper=8, sun=0.7, crop=(0, 0, 0, 0), torn="bl")),
    # the last one: a crow, top and centre on the back
    ("crow", "-z", (0.02, 0.92), (0.05, 0.05), -4, "crow.png", (1953, 600, 95, 95),
     dict(paper=0, sun=0.4, crop=(0, 0, 0, 0), torn="", diecut=5)),
]
STICKER_ATLAS_W, STICKER_ATLAS_H = 2048, 1024
DIECUT_THIN = 0.5    # the die-cut outlines' width, a share of their diecut px (the full width looked too thick)
# the early ones (selection "stickers") are there on every machine, a new one too; the rest (selection
# "stickers_more", most of them on the back: the sticker-bombed side) not on a new machine
EARLY_STICKERS = ('believe', 'voron', 'squad')


# the back is sticker-bombed: its stickers bigger (BOMB_SCALE) and spread over the whole back, overlapping a little
# like real ones stuck over each other. Their places (x, height on the back; the "across, height" of PICTURE_STICKERS
# is not used for them) came from a seeded search (the biggest first, each where it covered the ones already there
# least) and are kept fixed here, so adding a sticker doesn't shuffle the others. The order is the layering: the
# first at the bottom, each next one a hair above
BOMB_SCALE = 2.8
BOMB_POSITIONS = {
    "capybara": (-0.171, 0.499),
    "kiwi": (0.180, 0.216),
    "convoy": (0.160, 0.767),
    "mortar": (-0.141, 0.221),
    "squat": (0.134, 0.552),
    "granny": (0.038, 0.405),
    "suppressed": (0.251, 0.422),
    "pointing": (-0.045, 0.694),
    "crow": (-0.029, 0.888),
    "cuddle": (-0.182, 0.089),
    "mg_smoke": (0.003, 0.120),
    "dog": (-0.214, 0.679),
    "svd": (0.269, 0.623),
    "btr": (0.019, 0.264),
    "village": (0.182, 0.912),
    "chinook": (-0.278, 0.333),
    "airliner": (-0.125, 0.352),
    "desert": (-0.017, 0.526),
    "cavalry": (0.108, 0.665),
    "pink_suit": (0.266, 0.876),
    "rider": (0.273, 0.520),
    "balaclava": (-0.205, 0.800),    # in the place of the masked duo it was cut from
    "meadow": (-0.290, 0.896),
}


def _bomb_layout(stickers):
    """PICTURE_STICKERS with the back's ones scaled up and at their BOMB_POSITIONS, in layering order."""
    back = {st[0]: st for st in stickers if st[1] == "-z"}
    missing = set(back) - set(BOMB_POSITIONS)
    assert not missing, f"stickers on the back without a place in BOMB_POSITIONS: {sorted(missing)}"
    placed = [(n, "-z", BOMB_POSITIONS[n], (back[n][3][0] * BOMB_SCALE, back[n][3][1] * BOMB_SCALE)) + tuple(back[n][4:])
              for n in BOMB_POSITIONS if n in back]
    return [st for st in stickers if st[1] != "-z"] + placed


BOMB_LAYOUT = _bomb_layout(PICTURE_STICKERS)


def sticker_uv(name):
    """UV rectangle (u0, v0, u1, v1) of a picture sticker in the atlas."""
    x, y_, w, h = next(s[6] for s in PICTURE_STICKERS if s[0] == name)
    return x / STICKER_ATLAS_W, y_ / STICKER_ATLAS_H, (x + w) / STICKER_ATLAS_W, (y_ + h) / STICKER_ATLAS_H


def _picture_sticker(file, w, h, look, seed):
    """One picture sticker (RGBA floats, h x w): the picture, cover-fitted, in a white paper border or printed to the
    edge, faded by the sun (warm colours first, then a cyan cast), dusty and scratched, rounded corners, worn edges, a
    corner torn off. With alpha=True the source's own outline is kept (its half transparent shadow dropped)."""
    if file is None:    # a round white sticker with black text on it
        n = 512
        src = Image.new("RGBA", (n, n), (0, 0, 0, 0))
        d = ImageDraw.Draw(src)
        d.ellipse((4, 4, n - 5, n - 5), fill=(238, 236, 228, 255))
        f = ImageFont.truetype(r"C:\Windows\Fonts\georgiab.ttf", 92)
        d.multiline_text((n / 2, n / 2), look["round_text"], font=f, fill=(20, 20, 20, 255), anchor="mm", align="center",
                         spacing=4)
        look = dict(look, alpha=True)
    else:
        src = Image.open(os.path.join(STICKER_DIR, file)).convert("RGBA")
    l, t, r, b = look["crop"]
    src = src.crop((int(src.width * l), int(src.height * t), int(src.width * (1 - r)), int(src.height * (1 - b))))
    bp = look["paper"]
    iw, ih = w - 2 * bp, h - 2 * bp
    if look.get("diecut"):    # leave room for the outline
        bp = look["diecut"] + 1
        iw, ih = w - 2 * bp, h - 2 * bp
    if look.get("alpha") or look.get("diecut") or look.get("fit") == "contain":    # keep it whole: fit inside
        k = min(iw / src.width, ih / src.height)
    else:                    # fill the slot: cut what sticks out
        k = max(iw / src.width, ih / src.height)
    pic = src.resize((max(1, int(round(src.width * k))), max(1, int(round(src.height * k)))), Image.LANCZOS)
    ox, oy = (pic.width - iw) // 2, (pic.height - ih) // 2
    if ox >= 0 and oy >= 0:
        pic = pic.crop((ox, oy, ox + iw, oy + ih))
    arr = np.zeros((h, w, 4))
    arr[..., :3] = np.array([0.93, 0.92, 0.88])
    arr[..., 3] = 1.0
    px, py = bp + max(0, -ox), bp + max(0, -oy)
    p = np.array(pic, float) / 255
    if look.get("alpha") or look.get("diecut"):
        arr[..., 3] = 0.0
        arr[py:py + p.shape[0], px:px + p.shape[1]] = p
    else:
        arr[py:py + p.shape[0], px:px + p.shape[1], :3] = p[..., :3]
    img, a = arr[..., :3], arr[..., 3]
    sun = look["sun"]
    grey = img.mean(axis=-1, keepdims=True)
    img = img * (1 - 0.4 * sun) + grey * 0.4 * sun
    img = img * (1 - 0.22 * sun) + np.array([0.15, 0.18, 0.19]) * sun
    dirt = _smooth(_fbm(h, w, seed, base=6), 0.5, 0.9)[..., None]
    img = img * (1 - 0.25 * dirt) + DIRT * 0.25 * dirt
    scr = _scratches(h, w, seed + 1, max(6, int(40 * w * h / (512 * 256))), length=(6, 50))
    img = img * (1 - 0.5 * scr[..., None]) + 0.9 * 0.5 * scr[..., None]
    yy, xx = np.mgrid[0:h, 0:w]
    if look.get("diecut"):
        # the white vinyl around the shape: the picture's alpha grown by the outline's width
        shape = Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8))
        grown = np.array(shape.filter(ImageFilter.MaxFilter(2 * look["diecut"] + 1)), float) / 255
        cover = a[..., None]
        img = img * cover + np.array(look.get("vinyl", (0.93, 0.92, 0.88))) * (1 - cover)
        alpha = _smooth(grown, 0.3, 0.7)
    elif look.get("alpha"):
        alpha = _smooth(a, 0.75, 0.95)
    else:
        rr = max(4, min(w, h) // 18)
        cx, cy = np.clip(xx, rr, w - 1 - rr), np.clip(yy, rr, h - 1 - rr)
        inside = np.hypot(xx - cx, yy - cy) <= rr
        edge = np.minimum.reduce([xx, w - 1 - xx, yy, h - 1 - yy]).astype(float)
        worn = edge > 3 * _fbm(h, w, seed + 2, base=24)
        alpha = (inside & worn).astype(float)
    if look["torn"]:
        dx = xx if "l" in look["torn"] else w - 1 - xx
        dy = yy if "t" in look["torn"] else h - 1 - yy
        cut = 0.14 * min(w, h) * 2
        alpha = alpha * ((dx + dy) > cut + 0.1 * cut * 2 * _fbm(h, w, seed + 3, base=16))
    return np.dstack([np.clip(img, 0, 1), alpha * 0.97])


def tex_stickers():
    """The picture stickers' atlas (alpha, 2048 x 1024): each in its slot, see PICTURE_STICKERS."""
    out = np.zeros((STICKER_ATLAS_H, STICKER_ATLAS_W, 4))
    for k, (_, face, _p, _s, _a, file, (x, y_, w, h), look) in enumerate(PICTURE_STICKERS):
        if look.get("diecut"):
            # a thin vinyl edge: DIECUT_THIN of the outline set above. The back's stickers are BOMB_SCALE times bigger
            # from the same slot: thinner still in the slot, so it is about as wide on the machine as on the others
            scale = BOMB_SCALE if face == "-z" else 1
            look = dict(look, diecut=max(1, round(look["diecut"] * DIECUT_THIN / scale)))
        out[y_:y_ + h, x:x + w] = _picture_sticker(file, w, h, look, 120 + 10 * k)
    return _to_img(out)



def tex_labels():
    """Printed labels (alpha): the tag under each window (its number; the brand's name is a quad of its own), the maker's badge, the instructions and the age
    sticker on the coin plate. Yellowed paper, faded print."""
    n = LABELS_PX
    img = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    ink, paper, red = (38, 34, 30, 255), (236, 230, 212, 255), (168, 40, 32, 255)
    for i in range(1, COLUMNS + 1):
        x, y, w, h = LABELS[f"tag_{i}"]
        d.rectangle((x + 4, y + 4, x + w - 5, y + h - 5), fill=paper)   # no outline: the name quad continues the tag on the right
        d.rectangle((x + 18, y + 18, x + 18 + h - 36, y + h - 19), fill=ink)
        _text_centre(d, (x + 18, y + 18, x + 18 + h - 36, y + h - 19), str(i), 92, paper, bold=2)
    x, y, w, h = LABELS["instructions"]
    d.rectangle((x + 4, y + 4, x + w - 5, y + h - 5), fill=paper, outline=ink, width=4)
    d.rectangle((x + 4, y + 4, x + w - 5, y + 104), fill=red)
    _text_centre(d, (x, y + 8, x + w, y + 100), "INSERT COIN", 64, paper, bold=2)
    for k, line in enumerate(("1  Insert one coin", "2  Pull the knob", "3  Take your pack")):
        d.text((x + 30, y + 130 + k * 72), line, font=_font(50), fill=ink, stroke_width=1, stroke_fill=ink)
    x, y, w, h = LABELS["age"]
    d.ellipse((x + 6, y + 6, x + w - 7, y + h - 7), fill=paper, outline=red, width=22)
    _text_centre(d, (x, y, x + w, y + h), "18", 84, ink, bold=3)
    x, y, w, h = LABELS["badge"]
    d.ellipse((x + 4, y + 4, x + w - 5, y + h - 5), fill=(200, 200, 205, 255))
    d.ellipse((x + 16, y + 16, x + w - 17, y + h - 17), fill=(30, 30, 34, 255))
    _text_centre(d, (x, y + 30, x + w, y + 118), "CIGOMAT", 50, (215, 210, 196, 255), bold=2)
    _text_centre(d, (x, y + 112, x + w, y + 160), "MODELL 8", 30, (170, 166, 156, 255), bold=1)

    # coin rubs on the chrome below the slot: bright scratches with a dull haze around them
    x, y, w, h = LABELS["coin_rub"]
    rub = _coin_rubs(h, w, w / 2, h * 0.45, h * 0.9, 77)
    haze = _blur(rub, 10) * 2.5
    patch = np.zeros((h, w, 4))
    patch[..., :3] = np.where(rub[..., None] > 0.05, 0.92, 0.55)
    patch[..., 3] = np.clip(np.maximum(rub, haze * 0.35), 0, 0.9)
    edge = _smooth(np.minimum.reduce([np.arange(w)[None, :] * np.ones((h, 1)), (w - 1 - np.arange(w))[None, :] * np.ones((h, 1)),
                                      np.arange(h)[:, None] * np.ones((1, w)), (h - 1 - np.arange(h))[:, None] * np.ones((1, w))]), 0, 20)
    patch[..., 3] *= edge
    img.paste(_to_img(patch), (x, y))

    # ageing: yellowed, faded, a little dirt
    a = np.array(img, float) / 255
    fade = 0.25 + 0.35 * _fbm(n, n, 91, base=8)
    a[..., :3] = a[..., :3] * (1 - fade[..., None] * 0.35) + np.array([0.80, 0.72, 0.52]) * fade[..., None] * 0.35
    dirt = _smooth(_fbm(n, n, 92, base=16), 0.6, 0.95) * 0.2
    a[..., :3] = a[..., :3] * (1 - dirt[..., None]) + DIRT * dirt[..., None]
    return _to_img(a)


TEXTURES = {
    **{k: v for level in WEATHERING for k, v in (
        (f"body_red_{level}_co", _tex_body("red", level, 0)),
        (f"body_{level}_smdi", _tex_body("red", level, 1)),
        (f"body_{level}_nohq", _tex_body("red", level, 2)),
        *((f"body_{c}_{level}_co", _tex_body(c, level, 0)) for c in PAINTS if c != "red"))},
    "steel_co": tex_steel,
    "detail_dt": tex_detail,
    "chrome_co": tex_chrome,
    "chrome_smdi": tex_chrome_smdi,
    "dark_co": tex_dark,
    "knob_co": tex_knob,
    "glass_ca": tex_glass,
    "plate_co": tex_plate,
    "sign_co": tex_sign,
    "grime_ca": tex_grime,
    "labels_ca": tex_labels,
    "stickers_ca": tex_stickers,
}


# ---------- materials ----------

def rvmat(diffuse=1.0, ambient=1.0, specular=0.1, power=40, smdi=(1, 0.3, 0.3), fresnel=(1.3, 0.8), env=True, emissive=0.0,
          smdi_tex=None, nohq_tex=None, dt_scale=None):
    """A Super shader material. dt_scale: (u, v) repeats of the fine detail texture (detail_dt.paa) across the
    texture, so close up the surface keeps some grain; None for no detail texture."""
    stage = """class Stage{n} {{
    texture = "{tex}";
    uvSource = "tex";
    class uvTransform {{
        aside[] = {{{su:g},0,0}};
        up[] = {{0,{sv:g},0}};
        dir[] = {{0,0,0}};
        pos[] = {{0,0,0}};
    }};
}};
"""
    stages = [
        T(nohq_tex) if nohq_tex else "#(argb,8,8,3)color(0.5,0.5,1,1,NOHQ)",
        T("detail_dt.paa") if dt_scale else "#(argb,8,8,3)color(0.5,0.5,0.5,0.5,DT)",
        "#(argb,8,8,3)color(0,0,0,0,MC)",
        "#(argb,8,8,3)color(1,1,1,1,AS)",
        T(smdi_tex) if smdi_tex else "#(argb,8,8,3)color({:g},{:g},{:g},1,SMDI)".format(*smdi),
        "#(ai,64,64,1)fresnel({:g},{:g})".format(*fresnel),
        "a3\\data_f\\env_land_co.paa" if env else "#(argb,8,8,3)color(0,0,0,1,CO)",
    ]
    a, d, s, e = ambient, diffuse, specular, emissive
    head = f"""// generated by tools/models/vending.py
ambient[] = {{{a:g},{a:g},{a:g},1}};
diffuse[] = {{{d:g},{d:g},{d:g},1}};
forcedDiffuse[] = {{0,0,0,0}};
emmisive[] = {{{e:g},{e:g},{e:g},1}};
specular[] = {{{s:g},{s:g},{s:g},1}};
specularPower = {power};
PixelShaderID = "Super";
VertexShaderID = "Super";
class StageTI {{
    texture = "a3\\data_f\\default_ti_ca.paa";
}};
"""
    scales = [(1, 1)] * len(stages)
    if dt_scale:
        scales[1] = dt_scale
    body = "".join(stage.format(n=k + 1, tex=t, su=scales[k][0], sv=scales[k][1]) for k, t in enumerate(stages))
    return head + body


MATERIALS = {
    # the detail texture repeats every 4 cm on the body (the atlas is 1.28 x 2.56 m)
    **{f"body_{level}": rvmat(diffuse=0.85, ambient=0.85, specular=0.5, power=50, fresnel=(1.4, 0.5),
                              smdi_tex=f"body_{level}_smdi.paa", nohq_tex=f"body_{level}_nohq.paa", dt_scale=(32, 64))
       for level in WEATHERING},
    "steel": rvmat(diffuse=0.8, ambient=0.8, specular=0.35, power=50, smdi=(1, 0.4, 0.35), fresnel=(1.4, 0.6),
                   dt_scale=(12, 12)),
    "chrome": rvmat(diffuse=0.45, ambient=0.55, specular=1.0, power=160, fresnel=(3.5, 1.0), smdi_tex="chrome_smdi.paa",
                    dt_scale=(4, 4)),
    "dark": rvmat(specular=0.05, power=10, smdi=(1, 0.1, 0.1), env=False),
    "knob": rvmat(specular=0.35, power=60, smdi=(1, 0.6, 0.5), fresnel=(1.5, 0.6)),
    "glass": rvmat(specular=0.8, power=150, smdi=(1, 0.9, 0.9), fresnel=(1.5, 0.2)),
    "plate": rvmat(specular=0.2, power=40, smdi=(1, 0.35, 0.4), fresnel=(1.4, 0.4)),
    "labels": rvmat(specular=0.15, power=30, smdi=(1, 0.3, 0.35), fresnel=(1.4, 0.4)),
    "sign": rvmat(specular=0.15, power=40, smdi=(1, 0.3, 0.4), fresnel=(1.4, 0.4), emissive=0.12),
    "grime": rvmat(specular=0.02, power=10, smdi=(1, 0.05, 0.1), env=False),
}


# ---------- main ----------

def to_paa(png, paa):
    if os.path.exists(paa):
        os.remove(paa)
    subprocess.run([PAA_TOOL, png, paa], check=True, capture_output=True)
    if not os.path.exists(paa):
        raise RuntimeError(f"ImageToPAA wrote no {paa}")


def write_bake_obj(path):
    """The wall machine's full visual LOD as an OBJ for vending_bake.py: "body" = the faces on the body atlas (with
    its UVs), "occluders" = the other solid parts. Left out: steel parts (brackets, pole), alpha faces, the pack
    fronts. Points go out as (x, z, y), Blender's axes; the swap also turns the inward winding outward."""
    m = Mesh()
    machine_visual(m, False, 0)
    solid = {TEX["chrome"], TEX["dark"], TEX["knob"], TEX["plate"], TEX["sign"]}
    groups = dict(body=[], occluders=[])
    for f in m.faces:
        if f["tex"] == TEX["body"]:
            groups["body"].append(f)
        elif f["tex"] in solid:
            groups["occluders"].append(f)
    lines, nv, nt = [], 0, 0
    for name, faces in groups.items():
        lines.append(f"o {name}")
        for f in faces:
            idx = []
            for pi, _, u, v in f["verts"]:
                x, y, z = m.points[pi]
                lines.append(f"v {x:.6f} {z:.6f} {y:.6f}")
                lines.append(f"vt {u:.6f} {1 - v:.6f}")
                nv += 1
                nt += 1
                idx.append(f"{nv}/{nt}")
            lines.append("f " + " ".join(idx))
    with open(path, "w", newline="\n") as fh:
        fh.write("\n".join(lines) + "\n")


def run_bake():
    os.makedirs(BAKE_DIR, exist_ok=True)
    obj = os.path.join(PNG_DIR, "bake_low.obj")
    write_bake_obj(obj)
    script = os.path.join(os.path.dirname(os.path.abspath(__file__)), "vending_bake.py")
    bw, bh = BODY_PX
    subprocess.run([BLENDER, "-b", "--factory-startup", "--python", script, "--", obj, BAKE_DIR, str(bw), str(bh)],
                   check=True)
    for name in ("body_ao.png", "body_normal.png"):
        if not os.path.exists(os.path.join(BAKE_DIR, name)):
            raise RuntimeError(f"the bake wrote no {name}")
    _BAKED.clear()


def build_coin():
    """The coin in the coin return cup (#546): a flat chrome disc, its underside on y = 0, centred on x and z."""
    m = Mesh()
    sides, r = 16, COIN_D / 2
    ct, cm = TEX["chrome"], MAT["chrome"]
    ang = [2 * math.pi * (k + 0.5) / sides for k in range(sides)]
    ring = lambda h: [(r * math.cos(a), h, r * math.sin(a)) for a in ang]  # noqa: E731
    lo, hi = ring(0.0), ring(COIN_T)
    uv = lambda p: (0.5 + p[0] / COIN_D, 0.5 + p[2] / COIN_D)  # noqa: E731
    for k in range(sides):
        j = (k + 1) % sides
        mid = (math.cos(ang[k]) + math.cos(ang[j]), 0.0, math.sin(ang[k]) + math.sin(ang[j]))
        m.poly([lo[k], lo[j], hi[j], hi[k]], [(0, 0), (1, 0), (1, 1), (0, 1)], ct, cm, outward=mid)
        for cap, h, out in ((hi, COIN_T, (0, 1, 0)), (lo, 0.0, (0, -1, 0))):
            tri = [(0.0, h, 0.0), cap[k], cap[j]]
            m.poly(tri, [uv(p) for p in tri], ct, cm, outward=out)
    return dict(version=257, lods=[m.to_lod(1.0, (("autocenter", "0"),))])


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--no-paa", action="store_true", help="write the PNGs only, no PAA conversion")
    parser.add_argument("--bake", action="store_true", help="bake ambient occlusion and normals in Blender first")
    args = parser.parse_args()
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(PNG_DIR, exist_ok=True)
    if args.bake:
        run_bake()

    for name, variant in (("vending_wall", False), ("vending_pole", True)):
        model = build(variant)
        path = os.path.join(OUT, name + ".p3d")
        mlod.save(model, path)
        mlod.load(path)  # reads back
        tris = sum(len(f["verts"]) - 2 for f in model["lods"][0]["faces"])
        print(f"{path}: {len(model['lods'])} LODs, {tris} triangles in LOD 0")
    path = os.path.join(OUT, "coin.p3d")
    mlod.save(build_coin(), path)
    mlod.load(path)
    print(f"{path}: the coin")

    for name, fn in TEXTURES.items():
        png = os.path.join(PNG_DIR, name + ".png")
        fn().save(png)
        if not args.no_paa:
            to_paa(png, os.path.join(OUT, name + ".paa"))
    print(f"{len(TEXTURES)} textures" + ("" if args.no_paa else " converted to PAA"))

    for name, text in MATERIALS.items():
        with open(os.path.join(OUT, name + ".rvmat"), "w", newline="\n") as fh:
            fh.write(text)
    print(f"{len(MATERIALS)} materials")


if __name__ == "__main__":
    main()
