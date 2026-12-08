"""
Blender side of the vending machine's bake (run by `python tools/models/vending.py --bake`, not by hand):

    blender -b --factory-startup --python tools/models/vending_bake.py -- <low.obj> <out dir> <width> <height>

The OBJ (written by vending.py) holds two objects: "body", the faces that use the body atlas, with the atlas UVs,
and "occluders", the other solid parts (trim, knobs, coin plate, plate, sign, windows). It writes into <out dir>:

    body_ao.png      ambient occlusion of the body, from all the parts (half the atlas size, it is soft anyway)
    body_normal.png  tangent-space normals (DirectX style, green down) of a high-poly copy of the body with
                     rounded edges, baked onto the flat low-poly faces

Cycles on the CPU, a few minutes.
"""

import os
import sys

import bpy

argv = sys.argv[sys.argv.index("--") + 1:]
OBJ, OUT, BW, BH = os.path.abspath(argv[0]), os.path.abspath(argv[1]), int(argv[2]), int(argv[3])
AO_SAMPLES = 128
AO_DISTANCE = 0.12   # metres: the hood, the knobs and the trim shade the panel, the far parts don't
ROUND = 0.004        # radius of the rounded edges on the high-poly copy

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.engine = "CYCLES"
scene.cycles.device = "CPU"
scene.world = bpy.data.worlds.new("world")
scene.world.light_settings.distance = AO_DISTANCE

# vending.py writes the points already in Blender's axes (x, z, y): no conversion on import
bpy.ops.wm.obj_import(filepath=OBJ, forward_axis="Y", up_axis="Z")
body = bpy.data.objects["body"]
occ = bpy.data.objects.get("occluders")


def bake_target(obj, name, w, h, colourspace):
    img = bpy.data.images.new(name, w, h, alpha=False, float_buffer=False)
    img.colorspace_settings.name = colourspace
    obj.data.materials.clear()
    mat = bpy.data.materials.new(name)
    obj.data.materials.append(mat)
    node = mat.node_tree.nodes.new("ShaderNodeTexImage")
    node.image = img
    mat.node_tree.nodes.active = node
    return img


def select_only(*objs):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[-1]


def save(img, name):
    img.filepath_raw = os.path.join(OUT, name)
    img.file_format = "PNG"
    img.save()
    print("BAKED", img.filepath_raw)


# flat low-poly faces, as in the game (every face has its own points)
for p in body.data.polygons:
    p.use_smooth = False

bake = scene.render.bake
bake.margin = 16
bake.margin_type = "EXTEND"

# --- ambient occlusion: the body shaded by itself and by everything in front of it
img = bake_target(body, "ao", BW // 2, BH // 2, "Non-Color")
scene.cycles.samples = AO_SAMPLES
select_only(body)
bake.use_selected_to_active = False
bpy.ops.object.bake(type="AO")
save(img, "body_ao.png")

# --- normals: a high-poly copy with welded points and rounded edges, baked onto the flat faces
high = body.copy()
high.data = body.data.copy()
high.name = "body_high"
scene.collection.objects.link(high)
if occ:
    occ.hide_render = True
select_only(high)
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.mesh.remove_doubles(threshold=0.0002)
bpy.ops.object.mode_set(mode="OBJECT")
for p in high.data.polygons:
    p.use_smooth = True
bev = high.modifiers.new("round", "BEVEL")
bev.width = ROUND
bev.segments = 4
bev.limit_method = "ANGLE"
bev.angle_limit = 0.5   # radians, about 29 degrees: the 45 degree chamfers and the right-angled folds
bev.harden_normals = True
bev.use_clamp_overlap = True

img = bake_target(body, "normal", BW, BH, "Non-Color")
scene.cycles.samples = 4
select_only(high, body)
bake.use_selected_to_active = True
bake.cage_extrusion = 0.003
bake.max_ray_distance = 0.008
bake.normal_space = "TANGENT"
bake.normal_r, bake.normal_g, bake.normal_b = "POS_X", "NEG_Y", "POS_Z"
bpy.ops.object.bake(type="NORMAL")
save(img, "body_normal.png")
