#!/usr/bin/env python3
r"""
Builds each brand's pack model (addons/<brand>/data/cigpack.p3d) from the base model
(addons/base/data/cigpack.p3d), so the copies can't drift apart (#457).

A brand's copy is the base model with:
- the texture path pointing at the brand's own data\texture.paa,
- the material pointing at the brand's own data\texture.rvmat if the brand has one
  (Morley), else the base material,
- without the parts only the pack pickup objects use: the geometry LOD and the "camo"
  selection. A dropped pack is a weapon holder, which brings its own geometry, and config
  can't reach a selection in a weapon holder.

Write one brand, several, or all of them:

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
BASE = os.path.join(ROOT, "addons", "base", "data", "cigpack.p3d")
PREFIX = "zrn\\cigs\\addons\\"
BASE_MATERIAL = PREFIX + "base\\data\\texture.rvmat"
PICKUP_ONLY_SELECTIONS = ("camo",)


def brands():
    """Every addon with its own data/cigpack.p3d, the base addon left out."""
    found = glob.glob(os.path.join(ROOT, "addons", "*", "data", "cigpack.p3d"))
    return sorted(os.path.basename(os.path.dirname(os.path.dirname(p))) for p in found if os.path.normpath(p) != BASE)


def material(brand):
    own = os.path.join(ROOT, "addons", brand, "data", "texture.rvmat")
    return PREFIX + brand + "\\data\\texture.rvmat" if os.path.isfile(own) else BASE_MATERIAL


def build(brand):
    """The brand's pack model, built from the base model."""
    model = mlod.load(BASE)
    # the geometry LOD (and anything after the visual and shadow LODs) is for the pickup objects
    model["lods"] = [lod for lod in model["lods"] if lod["res"] < 1e12]
    texture = PREFIX + brand + "\\data\\texture.paa"
    rvmat = material(brand)
    for lod in model["lods"]:
        lod["tags"] = [t for t in lod["tags"] if t[1] not in PICKUP_ONLY_SELECTIONS]
        for item in lod["points"] + lod["faces"]:
            for name in PICKUP_ONLY_SELECTIONS:
                item["sel"].pop(name, None)
        for face in lod["faces"]:
            if face["tex"]:
                face["tex"] = texture
            if face["mat"]:
                face["mat"] = rvmat
    return model


def target(brand):
    return os.path.join(ROOT, "addons", brand, "data", "cigpack.p3d")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("brands", nargs="*", help="addon folder names, e.g. marlboro")
    parser.add_argument("--all", action="store_true", help="every addon that has a data/cigpack.p3d")
    parser.add_argument("--check", action="store_true", help="write nothing; fail if a copy differs from what the script builds")
    args = parser.parse_args()

    names = brands() if (args.all or args.check and not args.brands) else args.brands
    if not names:
        parser.error("name a brand, or use --all or --check")

    if args.check:
        tmp = os.path.join(tempfile.mkdtemp(prefix="pack_models_"), "cigpack.p3d")
        bad = []
        for brand in names:
            mlod.save(build(brand), tmp)
            path = target(brand)
            if not os.path.isfile(path) or open(tmp, "rb").read() != open(path, "rb").read():
                bad.append(brand)
        for brand in bad:
            print(f"DIFF addons/{brand}/data/cigpack.p3d: not what the base model gives, run: python tools/gear_icons/pack_models.py {brand}")
        print(f"{len(names) - len(bad)}/{len(names)} pack models match the base model")
        raise SystemExit(1 if bad else 0)

    for brand in names:
        if not os.path.isdir(os.path.join(ROOT, "addons", brand, "data")):
            raise SystemExit(f"addons/{brand}/data doesn't exist")
        mlod.save(build(brand), target(brand))
        print(f"addons/{brand}/data/cigpack.p3d written ({material(brand)})")


if __name__ == "__main__":
    main()
