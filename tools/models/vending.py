#!/usr/bin/env python3
"""
Builds the cigarette vending machine (issue #459): two MLOD models, their textures and materials.

    python tools/models/vending.py            # models, textures (PNG -> PAA with ImageToPAA), rvmats
    python tools/models/vending.py --no-paa   # skip the PAA conversion (PNGs land in .hemttout/vending/)

Writes into addons/vending/data/:
    vending_wall.p3d   the machine as it hangs on a wall (its back at z = 0, against the wall)
    vending_pole.p3d   the same machine on a square pole with a base plate
    *_co.paa / *_ca.paa, *.rvmat

Model space (Object Builder): x = the machine's own left (the viewer's right is -x), y = up, z = forward (the
front faces +z, like vectorDir). The origin is on the ground below the back of the machine, so both variants
stand at the right height where they are placed (autocenter = 0). Everything is generated, no third-party pixels.

hiddenSelections: pack_1..pack_8 (the pack front behind each window, mapped to the FRONT region of the shared pack
atlas, see addons/base/data/cigpack.p3d), sign (0..1 UVs, for a procedural text texture), plate, body.
Memory points: view, view_target, coin_slot, button_1..8, tray_1..8. Column 1 is the viewer's leftmost.
"""

import argparse
import math
import os
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "tools", "gear_icons"))
import mlod  # noqa: E402

OUT = os.path.join(ROOT, "addons", "vending", "data")
PNG_DIR = os.path.join(ROOT, ".hemttout", "vending")
PAA_TOOL = r"D:\SteamLibrary\steamapps\common\Arma 3 Tools\ImageToPAA\ImageToPAA.exe"
PREFIX = "zrn\\cigs\\addons\\vending\\data\\"
PACK_TEX = "zrn\\cigs\\addons\\base\\data\\texture.paa"
PACK_MAT = "zrn\\cigs\\addons\\base\\data\\texture.rvmat"

# ---------- sizes (metres) ----------
W = 0.73          # box width
H = 1.00          # box height
D = 0.25          # box depth
MOUNT = 1.05      # height of the box's underside above the ground: knobs at ~1.3 m
COLUMNS = 8
PITCH = 0.072     # column spacing
COL_RIGHT = -W / 2 + 0.02            # the viewer's right edge of the column area (x)
COIN_X = (W / 2 - 0.02, W / 2 - 0.12)  # coin mechanism strip, viewer's left (x from .. to)
TRAY = (0.03, 0.17)    # tray opening, y above the box's underside
TRAY_DEPTH = 0.13
LIP = 0.035            # height of the tray's front lip
KNOB_Y = 0.24
WIN = (0.32, 0.43)     # window, y
WIN_W = 0.062
PACK_W = 0.055         # pack front behind the window: real size, the pack is 55 x 86 mm
PACK_H = 0.086
PLATE = (0.49, 0.73)   # blank plate, y: 0.24 m tall, 0.48 m wide (PLATE_W) = 2:1, for a #(rgb,1024,512,3)text(...) texture
PLATE_W = 0.48
SIGN = (0.81, 0.96)    # sign strip, y
TRIM = 0.012           # chrome trim width around the front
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
                # weathered body texture (top: streaks start, bottom: grime and rust) lines up with the box.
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

    def cylinder_z(self, x, y, z0, z1, r, sides, tex, mat, sels=(), cap=True):
        """A cylinder along z (towards the viewer), from z0 to z1."""
        ring = [(x + r * math.cos(2 * math.pi * (k + 0.5) / sides), y + r * math.sin(2 * math.pi * (k + 0.5) / sides)) for k in range(sides)]
        for k in range(sides):
            (ax, ay), (bx, by) = ring[k], ring[(k + 1) % sides]
            mid = np.array([(ax + bx) / 2 - x, (ay + by) / 2 - y, 0])
            self.poly([(ax, ay, z0), (bx, by, z0), (bx, by, z1), (ax, ay, z1)],
                      [(k / sides, 1), ((k + 1) / sides, 1), ((k + 1) / sides, 0), (k / sides, 0)], tex, mat, sels, mid)
        if cap:
            for k in range(1, sides - 1):
                pts = [(ring[0][0], ring[0][1], z1), (ring[k][0], ring[k][1], z1), (ring[k + 1][0], ring[k + 1][1], z1)]
                self.poly(pts, [(0.5 + (p[0] - x) / (2 * r) * 0.5, 0.5 - (p[1] - y) / (2 * r) * 0.5) for p in pts], tex, mat, sels, (0, 0, 1))

    def panel(self, z, x0, x1, y0, y1, holes, tex, mat, sels=(), scale=4.0):
        """A flat front panel (facing +z) with rectangular holes [(x0, x1, y0, y1)], split into a grid of quads."""
        xs = sorted({x0, x1, *[h[0] for h in holes], *[h[1] for h in holes]})
        ys = sorted({y0, y1, *[h[2] for h in holes], *[h[3] for h in holes]})
        xs = [x for x in xs if x0 <= x <= x1]
        ys = [y for y in ys if y0 <= y <= y1]
        for i in range(len(xs) - 1):
            for j in range(len(ys) - 1):
                cx, cy = (xs[i] + xs[i + 1]) / 2, (ys[j] + ys[j + 1]) / 2
                if any(min(h[0], h[1]) < cx < max(h[0], h[1]) and h[2] < cy < h[3] for h in holes):
                    continue
                self.quad_axis(2, 1, z, xs[i], xs[i + 1], ys[j], ys[j + 1], tex, mat, sels, scale=scale)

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


TEX = dict(metal=T("metal_co.paa"), chrome=T("chrome_co.paa"), dark=T("dark_co.paa"), glass=T("glass_ca.paa"),
           plate=T("plate_co.paa"), sign=T("sign_co.paa"), knob=T("knob_co.paa"), grime=T("grime_ca.paa"))
MAT = dict(metal=T("metal.rvmat"), chrome=T("chrome.rvmat"), dark=T("dark.rvmat"), glass=T("glass.rvmat"),
           plate=T("plate.rvmat"), sign=T("sign.rvmat"), knob=T("knob.rvmat"), grime=T("grime.rvmat"))


def machine_visual(m, pole, detail):
    """The visual LOD. detail 0 = full, 1 = the far LOD (fewer sides, no small parts)."""
    y = lambda v: MOUNT + v  # noqa: E731  heights given above the box's underside
    x0, x1 = -W / 2, W / 2
    mt, mm = TEX["metal"], MAT["metal"]
    ct, cm = TEX["chrome"], MAT["chrome"]
    dt, dm = TEX["dark"], MAT["dark"]
    body = ("body",)

    windows = [(col_x(i) - WIN_W / 2, col_x(i) + WIN_W / 2, y(WIN[0]), y(WIN[1])) for i in range(1, COLUMNS + 1)]
    tray = (COL_RIGHT, COIN_X[1] - 0.01, y(TRAY[0]), y(TRAY[1]))

    # shell: sides, top, bottom, back (the back only on the pole variant, on the wall nobody sees it)
    m.box(x0, x1, y(0), y(H), 0, D, mt, mm, body, skip=("+z", "+y") + (() if pole else ("-z",)), uv_scale=1.0)
    # front panel with the tray opening and the windows
    m.panel(D, x0, x1, y(0), y(H), [tray] + windows, mt, mm, body, scale=1.0)
    # rain hood: a lid that overhangs the front and the sides, so rain runs off in front of the machine
    hx0, hx1, hy = x0 - HOOD_OVER, x1 + HOOD_OVER, y(H)
    m.box(hx0, hx1, hy, hy + HOOD_T, 0, D + HOOD_FRONT, mt, mm, body, skip=() if pole else ("-z",), uv_scale=1.0)

    # chrome trim around the front edge
    t, p = TRIM, 0.006
    m.box(x0, x1, y(H) - t, y(H), D, D + p, ct, cm, skip=("-z",))
    m.box(x0, x1, y(0), y(0) + t, D, D + p, ct, cm, skip=("-z",))
    m.box(x0, x0 + t, y(0) + t, y(H) - t, D, D + p, ct, cm, skip=("-z", "+y", "-y"))
    m.box(x1 - t, x1, y(0) + t, y(H) - t, D, D + p, ct, cm, skip=("-z", "+y", "-y"))

    # tray: an open recess under the columns, dark inside, chrome front lip
    tx0, tx1, ty0, ty1 = tray
    zb = D - TRAY_DEPTH
    m.quad_axis(1, 1, ty0, tx0, tx1, zb, D, dt, dm)       # floor
    m.quad_axis(1, -1, ty1, tx0, tx1, zb, D, dt, dm)      # ceiling
    m.quad_axis(2, 1, zb, tx0, tx1, ty0, ty1, dt, dm)     # back
    m.quad_axis(0, 1, tx0, ty0, ty1, zb, D, dt, dm)       # the viewer's right wall (faces +x into the tray)
    m.quad_axis(0, -1, tx1, ty0, ty1, zb, D, dt, dm)      # the viewer's left wall
    m.box(tx0, tx1, ty0, ty0 + LIP, D - 0.012, D + 0.004, ct, cm, skip=("-y",))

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

    # pull knobs: chrome escutcheon, chrome shaft, black knob
    sides = 10 if detail == 0 else 6
    for i in range(1, COLUMNS + 1):
        cx, cy = col_x(i), y(KNOB_Y)
        m.box(cx - 0.03, cx + 0.03, cy - 0.02, cy + 0.02, D, D + 0.004, ct, cm, skip=("-z",))
        m.cylinder_z(cx, cy, D + 0.004, D + 0.03, 0.006, max(6, sides - 4), ct, cm, cap=False)
        m.cylinder_z(cx, cy, D + 0.03, D + 0.05, 0.016, sides, TEX["knob"], MAT["knob"])

    # coin mechanism on the viewer's left: chrome plate, a boss with the slot, a return knob, the return cup
    cx0, cx1 = COIN_X[1], COIN_X[0]
    ccx = (cx0 + cx1) / 2
    m.box(cx0, cx1, y(0.30), y(0.74), D, D + 0.006, ct, cm, skip=("-z",))
    zc = D + 0.006
    m.box(ccx - 0.028, ccx + 0.028, y(0.60), y(0.70), zc, zc + 0.018, ct, cm, skip=("-z",))
    # the slot: a dark, slightly recessed strip on the boss (vertical, coins drop edge first)
    m.box(ccx - 0.003, ccx + 0.003, y(0.625), y(0.675), zc + 0.0175, zc + 0.0185, dt, dm, skip=("-z",))
    m.cylinder_z(ccx, y(0.48), zc, zc + 0.022, 0.014, sides, ct, cm)
    # coin return cup: a dark recess with a chrome rim
    m.box(ccx - 0.025, ccx + 0.025, y(0.34), y(0.39), zc, zc + 0.001, dt, dm, skip=("-z",))
    m.box(ccx - 0.028, ccx + 0.028, y(0.33), y(0.34), zc, zc + 0.012, ct, cm, skip=("-z",))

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
    m.quad_axis(2, 1, D + 0.003, sx0, sx1, y(SIGN[0]), y(SIGN[1]), TEX["sign"], MAT["sign"], ("sign",), uv=(0, 0, 1, 1))
    f = 0.008
    m.box(sx0 - f, sx1 + f, y(SIGN[1]), y(SIGN[1]) + f, D, D + 0.008, ct, cm, skip=("-z",))
    m.box(sx0 - f, sx1 + f, y(SIGN[0]) - f, y(SIGN[0]), D, D + 0.008, ct, cm, skip=("-z",))
    m.box(sx0 - f, sx0, y(SIGN[0]), y(SIGN[1]), D, D + 0.008, ct, cm, skip=("-z", "+y", "-y"))
    m.box(sx1, sx1 + f, y(SIGN[0]), y(SIGN[1]), D, D + 0.008, ct, cm, skip=("-z", "+y", "-y"))

    if pole:
        zc = D / 2
        m.box(-POLE / 2, POLE / 2, BASE_T, MOUNT, zc - POLE / 2, zc + POLE / 2, mt, mm, skip=("+y", "-y"), uv_scale=1.0)
        m.box(-BASE / 2, BASE / 2, 0, BASE_T, zc - BASE / 2, zc + BASE / 2, mt, mm, skip=("-y",), uv_scale=1.0)
        # a bracket plate where the pole meets the box, a collar at the foot of the pole
        m.box(-0.09, 0.09, MOUNT - 0.01, MOUNT, zc - 0.09, zc + 0.09, mt, mm, skip=("+y",), uv_scale=1.0)
        c = POLE / 2 + 0.012
        m.box(-c, c, BASE_T, BASE_T + 0.05, zc - c, zc + c, mt, mm, skip=("-y",), uv_scale=1.0)
        if detail == 0:
            # anchor bolts in the base plate's corners
            b, k = BASE / 2 - 0.035, 0.009
            for bx, bz in ((-b, -b), (b, -b), (-b, b), (b, b)):
                m.box(bx - k, bx + k, BASE_T, BASE_T + 0.008, zc + bz - k, zc + bz + k, ct, cm, skip=("-y",))

    # alpha faces last, they are drawn after the solid ones: grime over the sign and the plate (stays when either
    # gets another texture), then the wire glass
    if detail == 0:
        m.quad_axis(2, 1, D + 0.0045, sx0, sx1, y(SIGN[0]), y(SIGN[1]), TEX["grime"], MAT["grime"], uv=(0, 0, 1, 0.5))
        m.quad_axis(2, 1, D + 0.0055, px0, px1, py0, py1, TEX["grime"], MAT["grime"], uv=(0, 0.5, 1, 1))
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
# Lightly weathered, as a machine that has hung outside for a few years: faint rain streaks running down from the top,
# sun-bleached towards the top, a little grime and a few rust spots at the bottom edge, fine scratches, slightly dull
# chrome, dusty glass corners. All of it from seeded noise, so the
# script gives the same textures every time.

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


METAL_PX = 2048   # the body texture: 2048 px per metre
RUST = np.array([0.40, 0.20, 0.09])
RUST_DARK = np.array([0.22, 0.11, 0.06])
DIRT = np.array([0.20, 0.18, 0.14])


def _weather_maps(n):
    """The weathering masks of the body (1 x 1 m texture: v 0 = top of the machine, v 1 = its underside)."""
    yy = np.linspace(0, 1, n)[:, None] * np.ones((1, n))
    s = n / 1024   # widths and lengths are given for 1024 px
    stain = _smooth(_fbm(n, n, 11, base=3), 0.55, 0.9)
    streak = _streaks(n, n, 12, 45, width=(4.0 * s, 12.0 * s))
    bottom = _smooth(yy, 0.85, 1.0) * (0.5 + 0.5 * _fbm(n, n, 13, base=6))
    rust_field = _fbm(n, n, 14, base=10) * 0.6 + _smooth(yy, 0.93, 1.0) * 0.5 + _noise(n, n, 15) * 0.1
    rust = _smooth(rust_field, 0.84, 0.90)
    rust_streak = _streaks(n, n, 16, 6, top_bias=0.3, max_len=0.08, width=(0.8 * s, 2.0 * s)) * _smooth(yy, 0.85, 0.95)
    scratch = _scratches(n, n, 17, 90, length=(10 * s, 60 * s))
    sun = 1 - yy   # sun bleaching: strongest at the top
    return stain, streak, bottom, rust, rust_streak, scratch, sun


def tex_metal():
    """Lightly weathered brushed steel, 1 x 1 m (the machine's body is mapped at 1 texture per metre)."""
    n = METAL_PX
    brushed = _noise(n, n, 2)
    k = 128
    pad = np.concatenate([brushed, brushed[:, :k]], axis=1)
    cs = np.cumsum(pad, axis=1)
    brushed = (cs[:, k:] - cs[:, :-k])[:, :n] / k
    v = 0.30 + (brushed - 0.5) * 0.30 + (_noise(n, 1, 1) - 0.5) * 0.03
    rgb = np.stack([v * 0.97, v * 0.99, v * 1.02], axis=-1)
    stain, streak, bottom, rust, rust_streak, scratch, sun = _weather_maps(n)
    # sun: lighter and greyer towards the top
    grey = rgb.mean(axis=-1, keepdims=True)
    rgb = rgb * (1 - 0.5 * sun[..., None]) + (grey * 1.18 + 0.03) * 0.5 * sun[..., None]
    rgb = rgb * (1 - 0.10 * stain[..., None]) + DIRT * 0.04 * stain[..., None]
    rgb = rgb * (1 - 0.16 * streak[..., None]) + DIRT * 0.08 * streak[..., None]
    rgb = rgb * (1 - 0.22 * bottom[..., None]) + DIRT * 0.15 * bottom[..., None]
    rgb = rgb + scratch[..., None] * 0.07 * (1 - rust[..., None])
    rust_col = RUST_DARK + (RUST - RUST_DARK) * _fbm(n, n, 18, base=32)[..., None]
    rgb = rgb * (1 - 0.8 * rust[..., None]) + rust_col * 0.8 * rust[..., None]
    rgb = rgb * (1 - 0.3 * rust_streak[..., None]) + RUST * 0.3 * rust_streak[..., None]
    return _to_img(rgb)


def tex_metal_smdi():
    """Specular map of the body: clean steel shines, dirt and rust don't. R = 1, G = specular, B = gloss."""
    n = METAL_PX
    stain, streak, bottom, rust, rust_streak, scratch, sun = _weather_maps(n)
    dull = np.clip(0.3 * stain + 0.3 * streak + 0.4 * bottom + rust + rust_streak + 0.25 * sun, 0, 1)
    g = 0.70 * (1 - dull) + 0.08
    b = 0.55 * (1 - dull) + 0.12
    return _to_img(np.stack([np.ones_like(g), g, b], axis=-1))


def tex_chrome():
    """Old chrome: dulled patches, pitting, a few rust specks. Tiled at 4 per metre."""
    n = 512
    dull = _smooth(_fbm(n, n, 21, base=4), 0.5, 0.95)
    pits = (_noise(n, n, 22) > 0.995).astype(float)
    pits = np.array(_to_img(pits).filter(ImageFilter.GaussianBlur(0.8)), float) / 255
    specks = (_noise(n, n, 23) > 0.9995).astype(float)
    specks = np.array(_to_img(specks).filter(ImageFilter.GaussianBlur(1.2)), float) / 255 * 1.5
    v = 0.62 - 0.08 * dull - 0.15 * pits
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
    dirt = np.clip(dust * 0.30 + marks, 0, 0.5)
    img[..., 0:3] = img[..., 0:3] * (1 - dirt[..., None]) + np.array([0.45, 0.42, 0.36]) * dirt[..., None]
    img[..., 3] = np.clip(img[..., 3] + dirt * 0.6, 0, 1)
    rust_wire = _smooth(_fbm(h, w, 54, base=8), 0.75, 0.9) * wire * 0.6
    wire_col = np.array([0.30, 0.31, 0.30]) * (1 - rust_wire[..., None]) + RUST * rust_wire[..., None]
    img[..., 0:3] = img[..., 0:3] * (1 - wire[..., None]) + wire_col * wire[..., None]
    img[..., 3] = np.maximum(img[..., 3], wire * 0.85)
    # soft reflections
    gy, gx = np.mgrid[0:h, 0:w]
    refl = np.exp(-(((gx + gy * 0.6) % 440) - 140) ** 2 / 1600.0) * 0.08
    img[..., 0:3] = np.clip(img[..., 0:3] + refl[..., None] * 1.5, 0, 1)
    img[..., 3] = np.clip(img[..., 3] + refl, 0, 1)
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
    chips = _smooth(_fbm(h, w, 63, base=24), 0.93, 0.95)
    img = img * (1 - 0.7 * chips[..., None]) + RUST_DARK * 0.7 * chips[..., None]
    return _to_img(img)


def tex_sign():
    """The model's own sign texture, shown only when the object sets none: dark with a light border."""
    w, h = 512, 128
    img = np.zeros((h, w, 3), float) + 0.10
    for t in range(4):
        img[6 + t, 6:w - 6] = img[h - 7 - t, 6:w - 6] = 0.85
        img[6:h - 6, 6 + t] = img[6:h - 6, w - 7 - t] = 0.85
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
    alpha = np.clip(edge * (0.15 + 0.25 * noise) + bottom * 0.12 * noise + runs * 0.18 + spots * 0.12 + noise * 0.03, 0, 0.45)
    col = DIRT * (0.8 + 0.4 * _fbm(h, w, seed + 3, base=8)[..., None])
    return np.concatenate([col, alpha[..., None]], axis=-1)


def tex_grime():
    """Grime overlay: the top half for the sign (4:1), the bottom half for the plate (2:1)."""
    w = 1024
    return _to_img(np.concatenate([_grime_region(512, w, 71), _grime_region(512, w, 81)], axis=0))


TEXTURES = {
    "metal_co": tex_metal,
    "metal_smdi": tex_metal_smdi,
    "chrome_co": tex_chrome,
    "chrome_smdi": tex_chrome_smdi,
    "dark_co": tex_dark,
    "knob_co": tex_knob,
    "glass_ca": tex_glass,
    "plate_co": tex_plate,
    "sign_co": tex_sign,
    "grime_ca": tex_grime,
}


# ---------- materials ----------

def rvmat(diffuse=1.0, ambient=1.0, specular=0.1, power=40, smdi=(1, 0.3, 0.3), fresnel=(1.3, 0.8), env=True, emissive=0.0,
          smdi_tex=None):
    stage = """class Stage{n} {{
    texture = "{tex}";
    uvSource = "tex";
    class uvTransform {{
        aside[] = {{1,0,0}};
        up[] = {{0,1,0}};
        dir[] = {{0,0,0}};
        pos[] = {{0,0,0}};
    }};
}};
"""
    stages = [
        "#(argb,8,8,3)color(0.5,0.5,1,1,NOHQ)",
        "#(argb,8,8,3)color(0.5,0.5,0.5,0.5,DT)",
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
    body = "".join(stage.format(n=k + 1, tex=t) for k, t in enumerate(stages))
    return head + body


MATERIALS = {
    "metal": rvmat(diffuse=0.75, ambient=0.75, specular=0.45, power=60, fresnel=(1.4, 0.6), smdi_tex="metal_smdi.paa"),
    "chrome": rvmat(diffuse=0.6, ambient=0.65, specular=0.9, power=100, fresnel=(3.5, 1.0), smdi_tex="chrome_smdi.paa"),
    "dark": rvmat(specular=0.05, power=10, smdi=(1, 0.1, 0.1), env=False),
    "knob": rvmat(specular=0.35, power=60, smdi=(1, 0.6, 0.5), fresnel=(1.5, 0.6)),
    "glass": rvmat(specular=0.8, power=150, smdi=(1, 0.9, 0.9), fresnel=(1.5, 0.2)),
    "plate": rvmat(specular=0.2, power=40, smdi=(1, 0.35, 0.4), fresnel=(1.4, 0.4)),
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


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--no-paa", action="store_true", help="write the PNGs only, no PAA conversion")
    args = parser.parse_args()
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(PNG_DIR, exist_ok=True)

    for name, variant in (("vending_wall", False), ("vending_pole", True)):
        model = build(variant)
        path = os.path.join(OUT, name + ".p3d")
        mlod.save(model, path)
        mlod.load(path)  # reads back
        tris = sum(len(f["verts"]) - 2 for f in model["lods"][0]["faces"])
        print(f"{path}: {len(model['lods'])} LODs, {tris} triangles in LOD 0")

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
