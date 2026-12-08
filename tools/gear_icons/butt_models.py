#!/usr/bin/env python3
"""
Builds the butt models (issue #456): what's left of a cigarette or cigar, lying on the ground.

Four variants per shape (filter, slim, filterless, papirosa, cigar): straight, bent, kinked, stubbed out flat.
Plus what field-stripping leaves: stripped_filter (the filter) and stripped_tube (a papirosa's cardboard tube).
They are built from scratch as tubes along a bent centre line, with the texture layout of the cigarettes the
shape belongs to, so every brand's texture fits through hiddenSelectionsTextures[] ("Camo" for the paper, filter
and wrapper, "CamoB" for the burnt end), without a model per brand:

- cigarettes (1024 px texture): the side runs along u (filter u 0.571 -> 0.380 over 29.5 mm, then paper about
  0.0064 u per mm, slims 0.0051), the circumference along v 0.0457 -> 0.2027; the filter end disc around
  (0.643, 0.116), the burnt end disc around (0.737, 0.117), the charred edge at u 0.004 - 0.012.
- cigars (cigar_co.paa): the wrapper runs along u from 0.99 at the head (0.00985 u per mm, the band about 25 mm
  from the head), the circumference along v 0.589 -> 0.995; the rounded head around (0.201, 0.514), the ash disc
  around (0.068, 0.500).

Each model lies along x with its lowest point at y = 0 and its middle over the origin (autocenter = 0, like the
pickup objects of #458), with a box geometry LOD so it can be found and picked up.

    python tools/gear_icons/butt_models.py
    python tools/gear_icons/mlod.py addons/base/data/butts/butt_filter_1.p3d
"""

import copy
import math
from pathlib import Path

import mlod
import pickup_models

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "addons/base/data/butts"
TEMPLATE = ROOT / "addons/base/data/cig0.p3d"  # LOD header, properties and the #UVSet# header
SIDES = 8
MASS = 0.002  # kg

# --- texture layouts ---------------------------------------------------------------------------------------

CIG_V = (0.0457, 0.2027)
CIG_FILTER_DISC = (0.6429, 0.1164, 0.033)
CIG_BURNT_DISC = (0.7370, 0.1174, 0.035)
CIGAR_V = (0.589, 0.995)
CIGAR_HEAD = (0.2014, 0.5135)
CIGAR_ASH_DISC = (0.068, 0.500, 0.062)


def cig_u(s, filter_len, rate, start=0.571, junction=0.380):
    """u at s mm from the mouth end: the filter (or papirosa tube) from `start` to `junction`, then paper."""
    if filter_len and s <= filter_len:
        return start - (start - junction) * s / filter_len
    return junction - rate * (s - (filter_len or 0))


def cigar_u(s):
    return 0.99 - 0.00985 * max(s - 2.7, 0.0)


# --- shapes and variants -----------------------------------------------------------------------------------
# length: mm from the mouth end to the burnt end. bend: degrees over the whole length, in the ground plane.
# kink: (degrees, at fraction of the length). crush: (height left, over the last fraction): stubbed out.
# crimp: [(start mm, end mm, axis)] flattened tube (papirosa), axis "h" flat, "w" squeezed from the sides.
# roll: degrees about the long axis, so the print isn't always on top.

SHAPES = {
    "filter": dict(radius=4.0, filter=29.5, rate=0.0064, variants=[
        dict(length=33.5, roll=20, crush=(0.75, 0.15)),
        dict(length=38.5, roll=110, bend=18, crush=(0.55, 0.25)),
        dict(length=36.0, roll=200, kink=(35, 0.72), crush=(0.6, 0.2)),
        dict(length=41.5, roll=290, bend=-10, crush=(0.4, 0.35)),
    ]),
    "slim": dict(radius=2.8, filter=29.5, rate=0.0051, variants=[
        dict(length=35.5, roll=30, crush=(0.75, 0.15)),
        dict(length=41.5, roll=120, bend=20, crush=(0.55, 0.25)),
        dict(length=38.5, roll=210, kink=(30, 0.75), crush=(0.6, 0.2)),
        dict(length=44.5, roll=300, bend=-12, crush=(0.4, 0.3)),
    ]),
    "filterless": dict(radius=4.0, filter=0, rate=0.0064, mouth_disc=CIG_BURNT_DISC, variants=[
        dict(length=14.0, roll=40, crush=(0.75, 0.2)),
        dict(length=20.0, roll=130, bend=22, crush=(0.55, 0.3)),
        dict(length=17.0, roll=220, kink=(30, 0.55), crush=(0.6, 0.25)),
        dict(length=24.0, roll=310, bend=-10, crush=(0.45, 0.35)),
    ]),
    "papirosa": dict(radius=4.0, filter=60.0, rate=0.0064, variants=[
        dict(length=65.0, roll=0, crimp=[(0, 12, "h")], crush=(0.7, 0.06)),
        dict(length=70.0, roll=90, bend=14, crimp=[(0, 10, "h"), (14, 24, "w")], crush=(0.6, 0.1)),
        dict(length=67.0, roll=180, kink=(28, 0.6), crimp=[(0, 12, "h")], crush=(0.6, 0.08)),
        dict(length=72.0, roll=270, crimp=[(0, 9, "w"), (12, 21, "h")], crush=(0.45, 0.12)),
    ]),
    "cigar": dict(radius=6.94, cigar=True, variants=[
        dict(length=38.0, roll=0, crush=(0.85, 0.15)),
        dict(length=48.0, roll=100, crush=(0.6, 0.2)),
        dict(length=42.0, roll=200, bend=8, crush=(0.75, 0.2)),
        dict(length=33.0, roll=300, crush=(0.55, 0.3)),
    ]),
}

# What field-stripping leaves (#456): one model each, with clean ends instead of a burnt one. "stripped" shapes
# have no CamoB part. The filter keeps its tipping paper; the papirosa tube is the empty cardboard mouthpiece.
LEFTOVERS = {
    "stripped_filter": dict(radius=4.0, filter=29.5, rate=0.0064, stripped=True, end_disc=CIG_FILTER_DISC,
                            variants=[dict(length=23.5, roll=60, bend=6, crush=(0.8, 0.3))]),
    "stripped_tube": dict(radius=4.0, filter=60.0, rate=0.0064, stripped=True, end_disc=CIG_FILTER_DISC,
                          variants=[dict(length=60.0, roll=150, bend=8, crimp=[(0, 11, "h")], crush=(0.75, 0.1))]),
}


def smooth(x):
    x = min(max(x, 0.0), 1.0)
    return x * x * (3 - 2 * x)


def centre_line(length, bend=0.0, kink=None, step=0.1):
    """Heading (radians, in the ground plane) and position of the centre line at every `step` mm."""
    n = int(round(length / step))
    heading = []
    for i in range(n + 1):
        s = i * step
        h = math.radians(bend) * s / length
        if kink:
            at = kink[1] * length
            # over 6 mm: a tighter turn than the tube's radius folds the inner side through itself
            h += math.radians(kink[0]) * smooth((s - at + 3.0) / 6.0)
        heading.append(h)
    pos = [(0.0, 0.0)]
    for i in range(1, n + 1):
        h = (heading[i - 1] + heading[i]) / 2
        x, z = pos[-1]
        pos.append((x + math.cos(h) * step, z + math.sin(h) * step))

    def at(s):
        i = min(int(round(s / step)), n)
        return pos[i], heading[i]
    return at


def section_scale(s, length, variant):
    """(width, height) scale of the cross-section at s."""
    w = h = 1.0
    for a, b, axis in variant.get("crimp", []):
        if a <= s <= b + 2:
            f = 1 - smooth((s - b) / 2.0) if s > b else 1.0
            f *= smooth((s - a) / 1.0) if a > 0 else 1.0
            if axis == "h":
                h *= 1 - 0.7 * f
                w *= 1 + 0.35 * f
            else:
                w *= 1 - 0.7 * f
                h *= 1 + 0.35 * f
    if "crush" in variant:
        left, frac = variant["crush"]
        f = smooth((s - length * (1 - frac)) / (length * frac))
        h *= 1 - (1 - left) * f
        w *= 1 + (1 - left) * 0.5 * f
    return w, h


def radius_at(shape, s):
    if not shape.get("cigar"):
        return shape["radius"]
    r = shape["radius"]
    if s <= 1.0:
        return 4.7 * s / 1.0 if s > 0 else 0.0
    if s <= 2.7:
        return 4.7 + (5.9 - 4.7) * (s - 1.0) / 1.7
    if s <= 4.5:
        return 5.9 + (r - 5.9) * (s - 2.7) / 1.8
    return r


def ring_stations(shape, length, variant):
    """The s values (mm) of the rings: every 2.5 mm, plus the junctions, crimp edges and the charred edge."""
    st = {0.0, length}
    s = 0.0
    while s < length:
        st.add(round(s, 3))
        s += 2.5
    if shape.get("filter"):
        st.add(shape["filter"])
    for a, b, _ in variant.get("crimp", []):
        st.update({a, b, b + 1.0, b + 2.0})
    if shape.get("cigar"):
        st.update({1.0, 2.7, 4.5})
    st.add(length - 1.0)
    if "kink" in variant:
        at = variant["kink"][1] * length
        st.update({at - 3.0, at - 1.5, at, at + 1.5, at + 3.0})
    return sorted(x for x in st if 0.0 <= x <= length)


def build(shape, variant):
    """Returns (points, faces) of the visual LOD in mm, before centring. faces: (point indices, uvs, normals, sel)."""
    length = variant["length"]
    line = centre_line(length, variant.get("bend", 0.0), variant.get("kink"))
    roll = math.radians(variant.get("roll", 0))
    stations = ring_stations(shape, length, variant)
    is_cigar = bool(shape.get("cigar"))
    points, normals, faces = [], [], []

    rings = []  # per station: (s, [point index per side], [normal per side], tangent)
    for s in stations:
        (x, z), h = line(s)
        tangent = (math.cos(h), 0.0, math.sin(h))
        side = (-math.sin(h), 0.0, math.cos(h))
        w, hh = section_scale(s, length, variant)
        r = radius_at(shape, s)
        idx, nrm = [], []
        for k in range(SIDES):
            a = 2 * math.pi * k / SIDES + roll
            cw, ch = math.cos(a) * r * w, math.sin(a) * r * hh
            points.append((x + side[0] * cw, ch, z + side[2] * cw))
            # the ellipse's normal: (cos/w, sin/h)
            nw, nh = math.cos(a) / max(w, 0.05), math.sin(a) / max(hh, 0.05)
            ln = math.hypot(nw, nh)
            nrm.append((side[0] * nw / ln, nh / ln, side[2] * nw / ln))
            idx.append(len(points) - 1)
        rings.append((s, idx, nrm, tangent, r))

    def side_uv(s, k, last):
        if is_cigar:
            u = cigar_u(s)
            v0, v1 = CIGAR_V
            if last:  # the charred band at the burnt end: the black part of the texture
                u = 0.45
                v0, v1 = 0.10, 0.50
        else:
            u = cig_u(s, shape.get("filter"), shape["rate"])
            v0, v1 = CIG_V
            if last:
                u = 0.004
        return (u, v0 + (v1 - v0) * k / SIDES)

    # the sides
    for i in range(len(rings) - 1):
        s0, a, na, _, r0 = rings[i]
        s1, b, nb, _, r1 = rings[i + 1]
        if r0 == 0.0:
            continue
        last = i == len(rings) - 2 and not shape.get("stripped")
        head = is_cigar and s1 <= 2.7
        for k in range(SIDES):
            k1 = (k + 1) % SIDES
            if head:
                uvs = [head_uv(s0, k, roll), head_uv(s1, k, roll), head_uv(s1, k + 1, roll), head_uv(s0, k + 1, roll)]
            else:
                uvs = [side_uv(s0, k, False), side_uv(s1, k, last), side_uv(s1, k + 1, last), side_uv(s0, k + 1, False)]
            faces.append(([a[k], b[k], b[k1], a[k1]], uvs, [na[k], nb[k], nb[k1], na[k1]], "CamoB" if last else "Camo"))

    # the mouth end: a disc (cigarettes) or the rounded head (cigar)
    s0, first, _, tangent, r0 = rings[0]
    back = tuple(-t for t in tangent)
    if is_cigar:
        # the head starts in a point: rings[0] has radius 0; fan from its first point to the 1 mm ring
        tip = first[0]
        s1, ring, nr, _, _ = rings[1]
        for k in range(SIDES):
            k1 = (k + 1) % SIDES
            faces.append(([tip, ring[k], ring[k1]], [CIGAR_HEAD, head_uv(s1, k, roll), head_uv(s1, k + 1, roll)],
                          [back, nr[k], nr[k1]], "Camo"))
    else:
        cu, cv, cr = shape.get("mouth_disc", CIG_FILTER_DISC)
        centre = centre_of(points, first)
        points.append(centre)
        c = len(points) - 1
        for k in range(SIDES):
            k1 = (k + 1) % SIDES
            uv = lambda kk: (cu + cr * math.cos(2 * math.pi * kk / SIDES), cv + cr * math.sin(2 * math.pi * kk / SIDES))
            faces.append(([c, first[k], first[k1]], [(cu, cv), uv(k), uv(k1)], [back, back, back], "Camo"))

    # the burnt end: a disc, slightly sunk in (a stripped leftover: a clean end, in Camo)
    s1, last, _, tangent, _ = rings[-1]
    cu, cv, cr = CIGAR_ASH_DISC if is_cigar else shape.get("end_disc", CIG_BURNT_DISC)
    end_sel = "Camo" if shape.get("stripped") else "CamoB"
    centre = centre_of(points, last)
    centre = (centre[0] - tangent[0] * 0.4, centre[1], centre[2] - tangent[2] * 0.4)
    points.append(centre)
    c = len(points) - 1
    for k in range(SIDES):
        k1 = (k + 1) % SIDES
        uv = lambda kk: (cu + cr * math.cos(2 * math.pi * kk / SIDES), cv + cr * math.sin(2 * math.pi * kk / SIDES))
        faces.append(([c, last[k1], last[k]], [(cu, cv), uv(k1), uv(k)], [tangent, tangent, tangent], end_sel))
    return points, faces


def head_uv(s, k, roll):
    """The cigar's rounded head: rings around (0.201, 0.514), 0.042 at 1 mm, 0.062 at 2.7 mm."""
    rr = 0.0 if s <= 0 else (0.042 if s <= 1.0 else 0.062)
    a = 2 * math.pi * k / SIDES
    return (CIGAR_HEAD[0] + rr * math.cos(a), CIGAR_HEAD[1] + rr * math.sin(a))


def centre_of(points, idx):
    return tuple(sum(points[i][j] for i in idx) / len(idx) for j in range(3))


def to_lod(template, points, faces):
    """A visual LOD from the template (cig0's first LOD): new points, normals and faces, the selections Camo and
    CamoB, the template's properties (autocenter = 0, LODNoShadow = 1) and #UVSet#. Points in mm -> m."""
    lod = copy.deepcopy(template)
    lod["points"] = [dict(pos=[p[0] / 1000, p[1] / 1000, p[2] / 1000], flag=0, sel={}, mass=None) for p in points]
    lod["normals"] = []
    lod["faces"] = []
    for idx, uvs, nrms, sel in faces:
        # the engine's front side is clockwise: reverse the counter-clockwise order built above
        idx, uvs, nrms = idx[::-1], uvs[::-1], nrms[::-1]
        verts = []
        for pi, uv, n in zip(idx, uvs, nrms):
            lod["normals"].append(list(n))
            verts.append([pi, len(lod["normals"]) - 1, float(uv[0]), float(uv[1])])
            lod["points"][pi]["sel"][sel] = 1
        face = dict(verts=verts, spare=[[0, 0, 0.0, 0.0]] * (4 - len(verts)), flags=0, tex="", mat="",
                    sel={sel: 1}, uv2=None)
        lod["faces"].append(face)
    uvset = next(t for t in template["tags"] if t[1] == "#UVSet#")
    props = [t for t in template["tags"] if t[1] == "#Property#"]
    eof = next(t for t in template["tags"] if t[1] == "#EndOfFile#")
    lod["tags"] = [(1, "Camo", "sel", b""), (1, "CamoB", "sel", b"")] + props + [uvset, eof]
    return lod


def place(model):
    """Every LOD alike: the visual LOD's lowest point at y = 0, its middle over the origin in x and z."""
    pts = [p["pos"] for p in model["lods"][0]["points"]]
    mx = (min(p[0] for p in pts) + max(p[0] for p in pts)) / 2
    mz = (min(p[2] for p in pts) + max(p[2] for p in pts)) / 2
    low = min(p[1] for p in pts)
    for lod in model["lods"]:
        for p in lod["points"]:
            p["pos"] = [p["pos"][0] - mx, p["pos"][1] - low, p["pos"][2] - mz]


def check_winding(lod):
    """Counts faces whose cross(b - a, c - a) agrees with their stored normal (clockwise faces should be 0)."""
    agree = 0
    for f in lod["faces"]:
        p = [lod["points"][v[0]]["pos"] for v in f["verts"][:3]]
        ab = [p[1][i] - p[0][i] for i in range(3)]
        ac = [p[2][i] - p[0][i] for i in range(3)]
        n = [ab[1] * ac[2] - ab[2] * ac[1], ab[2] * ac[0] - ab[0] * ac[2], ab[0] * ac[1] - ab[1] * ac[0]]
        sn = [sum(lod["normals"][v[1]][i] for v in f["verts"]) for i in range(3)]
        if sum(n[i] * sn[i] for i in range(3)) > 0:
            agree += 1
    return agree


def main():
    template = mlod.load(str(TEMPLATE))
    geo_template = next(l for l in mlod.load(str(ROOT / pickup_models.BOX))["lods"] if pickup_models._is_geometry(l))
    OUT.mkdir(parents=True, exist_ok=True)
    models = [(f"butt_{name}_{n}", shape, v) for name, shape in SHAPES.items() for n, v in enumerate(shape["variants"], 1)]
    models += [(name, shape, shape["variants"][0]) for name, shape in LEFTOVERS.items()]
    for file, shape, variant in models:
        if True:
            points, faces = build(shape, variant)
            model = dict(version=template["version"], lods=[to_lod(template["lods"][0], points, faces)])
            place(model)
            pickup_models.add_box_geometry(model, geo_template, MASS)
            path = OUT / f"{file}.p3d"
            mlod.save(model, str(path))
            mlod.load(str(path))  # reads back
            lod = model["lods"][0]
            pts = [p["pos"] for p in lod["points"]]
            ext = [round((max(p[i] for p in pts) - min(p[i] for p in pts)) * 1000, 1) for i in range(3)]
            bad = check_winding(lod)
            print(f"{path.relative_to(ROOT)}: {len(pts)} points, {len(lod['faces'])} faces, {ext} mm"
                  + (f", {bad} faces wound the wrong way" if bad else ""))


if __name__ == "__main__":
    main()
