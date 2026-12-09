#!/usr/bin/env python3
"""
Prepares the two base models for the pickup objects (cigs_base_packObject, cigs_cigars_boxObject, issue #458).

- addons/base/data/cigpack.p3d: adds a geometry LOD (a box around the pack, 0.1 kg, autocenter = 0 like the
  visual LODs) and the named selection `camo` on every face of the visual LOD.
- addons/cigars/data/cigarbox_5/cigarbox_5.p3d: already has a geometry LOD. Adds `camo` on the box faces and
  `camo1` on the cigar faces, so hiddenSelectionsTextures[] = {box, cigars} retextures both. Lays the box on its
  back like the packs, logo up (it was standing on its short side), and sets autocenter = 0 so it sits on the
  ground where it's placed. Papa Schultz's copy of the box gets the same two changes.
- the matches, the lighter, the PopRocks pack and the crayon pack (their own pickup objects, not retextured):
  a geometry LOD, autocenter = 0, and moved up or down so they rest on y = 0 (the PopRocks pack was centred on
  the origin). The lighter is turned to lie like the packs, lid forward (LENGTHWISE).

Safe to run again: selections are replaced, the geometry LOD is only added when there is none.

    python tools/gear_icons/pickup_models.py
    python tools/gear_icons/mlod.py addons/base/data/cigpack.p3d addons/cigars/data/cigarbox_5/cigarbox_5.p3d
"""

import copy
import struct

import mlod

GEOMETRY = 1e13
PACK = "addons/base/data/cigpack.p3d"
BOX = "addons/cigars/data/cigarbox_5/cigarbox_5.p3d"
# brand copies of the box (used by their dropped weapon holder): only laid down, like the base box
BOX_COPIES = ["addons/papa_schultz/data/cigarbox_5/cigarbox_5.p3d"]
PACK_MASS = 0.1  # kg, the whole pack
# models with their own pickup object: path, mass in kg
SMALL = [
    ("addons/core/data/matches/matches.p3d", 0.05),
    ("addons/core/data/lighter/lighter.p3d", 0.05),
    ("addons/pops/data/poppack/poppack.p3d", 0.05),
    ("addons/crayons/data/crayonpack/crayonpack.p3d", 0.15),
]
# lying like the cigarette packs, their long side forward: the Zippo-style lighter came with its height along x, the
# lid at +x, so it turns a quarter, lid forward (+z). The matches box stays as it is, a landscape box like its label.
LENGTHWISE = {"addons/core/data/lighter/lighter.p3d"}


def lay_lengthwise(model):
    """Turns the model a quarter (+x forward) while its visual LOD is longer along x than along z. True if turned."""
    pts = [p["pos"] for p in model["lods"][0]["points"]]
    length_x = max(p[0] for p in pts) - min(p[0] for p in pts)
    length_z = max(p[2] for p in pts) - min(p[2] for p in pts)
    if length_x <= length_z:
        return False
    mlod.turn(model, 1)
    return True


def _property(name, value):
    return name.encode("latin1").ljust(64, b"\0") + value.encode("latin1").ljust(64, b"\0")


def _is_geometry(lod):
    return abs(lod["res"] - GEOMETRY) < 1e9


def add_box_geometry(model, template, mass=PACK_MASS):
    """Adds a geometry LOD: the template's box geometry (8 points, 12 faces, Component01, #Mass#)
    moved onto the extents of the model's first LOD."""
    if any(_is_geometry(l) for l in model["lods"]):
        return False
    pts = [p["pos"] for p in model["lods"][0]["points"]]
    lo = [min(p[i] for p in pts) for i in range(3)]
    hi = [max(p[i] for p in pts) for i in range(3)]
    geo = copy.deepcopy(template)
    tlo = [min(p["pos"][i] for p in geo["points"]) for i in range(3)]
    for p in geo["points"]:
        p["pos"] = [lo[i] if abs(p["pos"][i] - tlo[i]) < 1e-6 else hi[i] for i in range(3)]
        p["mass"] = mass / len(geo["points"])
    tags = [t for t in geo["tags"] if t[1] != "#Property#"]
    at = next(i for i, t in enumerate(tags) if t[1] in ("#Mass#", "#UVSet#", "#EndOfFile#"))
    tags.insert(at, (1, "#Property#", "raw", _property("autocenter", "0")))
    geo["tags"] = tags
    model["lods"].append(geo)
    model["lods"].sort(key=lambda l: l["res"])
    return True


def lay_box_down(model):
    """The cigar box was built standing on its short side (185 mm tall), the packs lie on their back.
    Turns every LOD by 90 degrees about x: the front (-z, the logo) up, the back on y = 0, the box's top end with
    the open lid towards +z and the box centred along z. The lid then stands up at that end, above the table.
    Returns False when the box already lies (height under 100 mm)."""
    visual = model["lods"][0]
    if max(p["pos"][1] for p in visual["points"]) < 0.1:
        return False
    geo = next(l for l in model["lods"] if _is_geometry(l))
    back = max(p["pos"][2] for p in geo["points"])  # 12.5 mm: the box's back
    length = max(p["pos"][1] for p in geo["points"])  # 159.3 mm without the lid
    for lod in model["lods"]:
        for p in lod["points"]:
            x, y, z = p["pos"]
            p["pos"] = [x, back - z, y - length / 2]
        lod["normals"] = [[n[0], -n[2], n[1]] for n in lod["normals"]]
    return True


def autocenter_off(model):
    """Adds the named property autocenter = 0 to the visual and geometry LODs, like the pack has: the model's origin
    stays at the bottom of the box. Without it the engine centres the model on its origin, and an object placed at
    ground height (createVehicle with CAN_COLLIDE, setPosATL, mission.sqm) sinks half into the ground.
    Returns False when every LOD has it already."""
    changed = False
    for lod in (model["lods"][0], next(l for l in model["lods"] if _is_geometry(l))):
        if any(n == "#Property#" and r[:64].rstrip(b"\0") == b"autocenter" for a, n, k, r in lod["tags"]):
            continue
        tags = lod["tags"]
        at = max((i + 1 for i, t in enumerate(tags) if t[1] == "#Property#"), default=None)
        if at is None:
            at = next(i for i, t in enumerate(tags) if t[1] in ("#Mass#", "#UVSet#", "#EndOfFile#"))
        tags.insert(at, (1, "#Property#", "raw", _property("autocenter", "0")))
        changed = True
    return changed


def rest_on_ground(model):
    """Moves every LOD up or down so the first LOD's lowest point is at y = 0. Returns the shift in metres."""
    low = min(p["pos"][1] for p in model["lods"][0]["points"])
    if abs(low) < 0.0005:
        return 0.0
    for lod in model["lods"]:
        for p in lod["points"]:
            p["pos"][1] -= low
    return -low


def main():
    box = mlod.load(BOX)
    geo_template = next(l for l in box["lods"] if _is_geometry(l))

    pack = mlod.load(PACK)
    added = add_box_geometry(pack, geo_template)
    visual = pack["lods"][0]
    mlod.add_selection(visual, "camo", range(len(visual["faces"])))
    mlod.save(pack, PACK)
    print(f"{PACK}: camo on {len(visual['faces'])} faces, geometry LOD {'added' if added else 'already there'}")

    laid = lay_box_down(box)
    autocenter_off(box)
    visual = box["lods"][0]
    box_faces = [i for i, f in enumerate(visual["faces"]) if "cigarbox_5_co" in f["tex"].lower()]
    cigar_faces = [i for i, f in enumerate(visual["faces"]) if i not in box_faces]
    mlod.add_selection(visual, "camo", box_faces)
    mlod.add_selection(visual, "camo1", cigar_faces)
    mlod.save(box, BOX)
    print(f"{BOX}: camo on {len(box_faces)} box faces, camo1 on {len(cigar_faces)} cigar faces, {'laid on its back' if laid else 'already lying'}")

    for path in BOX_COPIES:
        copy = mlod.load(path)
        laid = lay_box_down(copy)
        autocenter_off(copy)
        mlod.save(copy, path)
        print(f"{path}: {'laid on its back' if laid else 'already lying'}")

    for path, mass in SMALL:
        model = mlod.load(path)
        turned = path in LENGTHWISE and lay_lengthwise(model)
        if turned:
            print(f"{path}: turned a quarter, top forward")
        shift = rest_on_ground(model)
        added = add_box_geometry(model, geo_template, mass)
        autocenter_off(model)
        mlod.save(model, path)
        print(f"{path}: {f'moved up {shift * 1000:.1f} mm, ' if shift else ''}geometry LOD {'added' if added else 'already there'}")


if __name__ == "__main__":
    main()
