#!/usr/bin/env python3
r"""
Builds each brand's copy of a base model, so the copies can't drift apart (#457, #514):

- pack: addons/<brand>/data/cigpack.p3d from addons/base/data/cigpack.p3d
- cigar box: addons/<brand>/data/cigarbox_5/cigarbox_5.p3d from addons/cigars/data/cigarbox_5/cigarbox_5.p3d

A brand's pack is the base pack with:
- the texture path pointing at the brand's own data\texture.paa,
- the material pointing at the brand's own data\texture.rvmat if the brand has one
  (Morley), else the base material,
- without the parts only the pack pickup objects use: the geometry LOD and the "camo"
  selection. A dropped pack is a weapon holder, which brings its own geometry, and config
  can't reach a selection in a weapon holder.

A brand's cigar box is the cigars box with:
- the addon name in its own paths swapped for the brand's: the box texture
  (data\cigarbox_5\cigarbox_5_co.paa), its material (data\cigarbox_5\cigarbox_5.rvmat) and the
  cigar texture (data\cigars\cigar_co.paa); the shared cigar material (base\data\cigar.rvmat) stays,
- without the "camo" and "camo1" selections, for the same reason as the pack. The geometry LOD
  stays: the box has always had one.

Write one brand, several, or all of them (each gets the models it has: a pack, a cigar box):

    python tools/gear_icons/pack_models.py mybrand
    python tools/gear_icons/pack_models.py --all

Check that every copy is what the script would write (used by CI); exits 1 on a difference:

    python tools/gear_icons/pack_models.py --check
"""

import argparse
import glob
import os
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mlod  # noqa: E402

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
PREFIX = "zrn\\cigs\\addons\\"

PACK = os.path.join("data", "cigpack.p3d")
PACK_BASE = os.path.join(ROOT, "addons", "base", PACK)
PACK_BASE_MATERIAL = PREFIX + "base\\data\\texture.rvmat"
PACK_PICKUP_ONLY = ("camo",)

BOX = os.path.join("data", "cigarbox_5", "cigarbox_5.p3d")
BOX_BASE_ADDON = "cigars"
BOX_BASE = os.path.join(ROOT, "addons", BOX_BASE_ADDON, BOX)
BOX_PICKUP_ONLY = ("camo", "camo1")


def target(brand, model):
    return os.path.join(ROOT, "addons", brand, model)


def brands(model, base):
    """Every addon with its own copy of the model, the base addon left out."""
    found = glob.glob(os.path.join(ROOT, "addons", "*", model))
    return sorted(os.path.basename(os.path.normpath(p[: -len(model)])) for p in found if os.path.normpath(p) != base)


def drop_selections(lod, names):
    lod["tags"] = [t for t in lod["tags"] if t[1] not in names]
    for item in lod["points"] + lod["faces"]:
        for name in names:
            item["sel"].pop(name, None)


def pack_material(brand):
    own = os.path.join(ROOT, "addons", brand, "data", "texture.rvmat")
    return PREFIX + brand + "\\data\\texture.rvmat" if os.path.isfile(own) else PACK_BASE_MATERIAL


def build_pack(brand):
    """The brand's pack model, built from the base pack."""
    model = mlod.load(PACK_BASE)
    # the geometry LOD (and anything after the visual and shadow LODs) is for the pickup objects
    model["lods"] = [lod for lod in model["lods"] if lod["res"] < 1e12]
    texture = PREFIX + brand + "\\data\\texture.paa"
    rvmat = pack_material(brand)
    for lod in model["lods"]:
        drop_selections(lod, PACK_PICKUP_ONLY)
        for face in lod["faces"]:
            if face["tex"]:
                face["tex"] = texture
            if face["mat"]:
                face["mat"] = rvmat
    return model


def build_box(brand):
    """The brand's cigar box model, built from the cigars box."""
    model = mlod.load(BOX_BASE)
    old, new = PREFIX + BOX_BASE_ADDON + "\\", PREFIX + brand + "\\"
    for lod in model["lods"]:
        drop_selections(lod, BOX_PICKUP_ONLY)
        for face in lod["faces"]:
            for key in ("tex", "mat"):
                if face[key].lower().startswith(old):
                    face[key] = new + face[key][len(old):]
    return model


KINDS = [
    # model path in the addon, base model, builder, what the summary calls it
    (PACK, PACK_BASE, build_pack, "pack models match the base pack"),
    (BOX, BOX_BASE, build_box, "cigar box models match the cigars box"),
]


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("brands", nargs="*", help="addon folder names, e.g. marlboro")
    parser.add_argument("--all", action="store_true", help="every addon that has a data/cigpack.p3d or data/cigarbox_5/cigarbox_5.p3d")
    parser.add_argument("--check", action="store_true", help="write nothing; fail if a copy differs from what the script builds")
    args = parser.parse_args()

    every = args.all or args.check and not args.brands
    if not every and not args.brands:
        parser.error("name a brand, or use --all or --check")

    if args.check:
        tmp = os.path.join(tempfile.mkdtemp(prefix="pack_models_"), "model.p3d")
        failed = False
        for model, base, build, summary in KINDS:
            names = brands(model, base) if every else [b for b in args.brands if os.path.isfile(target(b, model))]
            bad = []
            for brand in names:
                mlod.save(build(brand), tmp)
                if open(tmp, "rb").read() != open(target(brand, model), "rb").read():
                    bad.append(brand)
            for brand in bad:
                print(f"DIFF addons/{brand}/{model.replace(os.sep, '/')}: not what the base model gives, run: python tools/gear_icons/pack_models.py {brand}")
            print(f"{len(names) - len(bad)}/{len(names)} {summary}")
            failed = failed or bool(bad)
        raise SystemExit(1 if failed else 0)

    if every:
        jobs = [(brand, model, build) for model, base, build, _ in KINDS for brand in brands(model, base)]
    else:
        jobs = []
        for brand in args.brands:
            if not os.path.isdir(os.path.join(ROOT, "addons", brand, "data")):
                raise SystemExit(f"addons/{brand}/data doesn't exist")
            if brand == BOX_BASE_ADDON or brand == "base":
                raise SystemExit(f"addons/{brand} holds a base model, edit it in Object Builder (and run pickup_models.py)")
            own = [(brand, model, build) for model, base, build, _ in KINDS if os.path.isfile(target(brand, model))]
            # a new cigarette brand copied from a cigar brand, or the other way round, has no copy yet: a pack by default
            jobs += own or [(brand, PACK, build_pack)]
    for brand, model, build in jobs:
        os.makedirs(os.path.dirname(target(brand, model)), exist_ok=True)
        mlod.save(build(brand), target(brand, model))
        print(f"addons/{brand}/{model.replace(os.sep, '/')} written")


if __name__ == "__main__":
    main()
