"""Headless Blender preview of the Workshop map (no Roblox Studio needed).

1. Export parts:   lune run .lune/preview/export-parts /tmp/mapshots/parts.json
2. Render:         /opt/blender/blender-4.5.3-linux-x64/blender -b --factory-startup \
                       --python tools/map_preview.py -- /tmp/mapshots/parts.json /tmp/mapshots [shot ...]

With no shot names every shot below is rendered. Roblox (x, y, z) maps to Blender (x, -z, y), so north (-Z) is +Y.
Uses the fast WORKBENCH engine with per-corner vertex colours (sRGB converted to linear, "Standard" view transform).
"""

import json
import math
import sys

import bpy
import bmesh  # noqa: F401  (kept for ad-hoc debugging in Blender's console)
from mathutils import Vector

# name: (camera, target, lens, cull_radius or None, extra)  -- coordinates in Roblox studs
SHOTS = {
    "overview_se": ((235, 175, 245), (0, 8, -25), 30, 175, {}),
    "overview_far": ((330, 250, 330), (0, 10, -20), 34, None, {}),
    "overview_top": ((0, 330, 60), (0, 0, -10), 40, 175, {}),
    "spawn_view": ((0, 6.5, 126), (0, 16, -40), 26, None, {}),
    "hall_interior": ((0, 8, -16), (0, 6, -66), 20, None, {"cutaway_roof": True}),
    "toy_lines": ((-8, 11, -44), (-22, 2, -68), 26, None, {"cutaway_roof": True}),
    "toy_lines_east": ((14, 11, -44), (30, 2, -68), 26, None, {"cutaway_roof": True}),
    "benches": ((14, 13, -21.5), (-8, 1, -44), 30, None, {"cutaway_roof": True}),
    "hall_west": ((-30, 9, -26), (-56, 6, -40), 24, None, {"cutaway_roof": True}),
    "sleigh": ((74, 16, 8), (108, 5, -42), 30, None, {}),
    "plaza": ((-30, 26, 138), (20, 8, 104), 30, None, {}),
    "west_village": ((-50, 34, 26), (-100, 4, -10), 30, None, {}),
    "east_village": ((48, 26, 34), (100, 8, 70), 30, None, {}),
    "hall_front": ((14, 12, 16), (0, 14, -40), 28, None, {}),
    "pond": ((-28, 34, 52), (-70, 0, 84), 30, None, {}),
    "crossroads": ((0, 9, 96), (0, 6, 40), 28, None, {}),
}


def srgb_to_linear(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def rbx_to_bl(p):
    return (p[0], -p[2], p[1])


def build_mesh(parts, cull, cutaway_roof):
    verts, faces, cols = [], [], []
    corners = [(-1, -1, -1), (1, -1, -1), (1, 1, -1), (-1, 1, -1), (-1, -1, 1), (1, -1, 1), (1, 1, 1), (-1, 1, 1)]
    quad = [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (2, 3, 7, 6), (1, 2, 6, 5), (0, 4, 7, 3)]
    for p in parts:
        if p["transparency"] >= 0.95:
            continue
        cf = p["cf"]
        px, py, pz = cf[0], cf[1], cf[2]
        if cull and (abs(px) > cull or abs(pz) > cull):
            continue
        if cutaway_roof and py > 17.5 and -66 < px < 66 and -86 < pz < -14 and "WorkHall" in p["path"]:
            # drop roof / ceiling / tower / lights above the ceiling line so interior shots can see in
            if py - p["size"][1] / 2 >= 17.5 and p["name"] not in ("Fascia", "FasciaTrim"):
                continue
        r = (cf[3:6], cf[6:9], cf[9:12])  # rows of the rotation matrix: [R00 R01 R02], [R10 ...], [R20 ...]
        sx, sy, sz = p["size"]
        base = len(verts)
        for cx, cy, cz in corners:
            lx, ly, lz = cx * sx / 2, cy * sy / 2, cz * sz / 2
            wx = px + r[0][0] * lx + r[0][1] * ly + r[0][2] * lz
            wy = py + r[1][0] * lx + r[1][1] * ly + r[1][2] * lz
            wz = pz + r[2][0] * lx + r[2][1] * ly + r[2][2] * lz
            verts.append(rbx_to_bl((wx, wy, wz)))
        col = [srgb_to_linear(c) for c in p["color"]]
        if p["material"].endswith("Neon"):
            col = [min(1.0, c * 1.25 + 0.1) for c in col]
        if p["transparency"] > 0:
            t = p["transparency"]
            col = [c * (1 - t) + 0.9 * t for c in col]
        for q in quad:
            faces.append([base + i for i in q])
            for _ in q:
                cols.extend((col[0], col[1], col[2], 1.0))
    mesh = bpy.data.meshes.new("WorkshopMesh")
    mesh.from_pydata(verts, [], faces)
    mesh.update()
    attr = mesh.color_attributes.new("Col", "FLOAT_COLOR", "CORNER")
    attr.data.foreach_set("color", cols)
    obj = bpy.data.objects.new("Workshop", mesh)
    bpy.context.scene.collection.objects.link(obj)
    return obj


def setup_scene(width, height):
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.render.resolution_x, scene.render.resolution_y = width, height
    scene.render.image_settings.file_format = "PNG"
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.exposure = 1.5
    shading = scene.display.shading
    shading.light = "STUDIO"
    shading.color_type = "VERTEX"
    shading.show_cavity = True
    shading.cavity_type = "BOTH"
    shading.cavity_ridge_factor = 0.6
    shading.cavity_valley_factor = 0.9
    shading.show_shadows = True
    shading.shadow_intensity = 0.35
    shading.background_type = "WORLD"
    scene.display.light_direction = (0.45, -0.35, -0.82)
    scene.display.render_aa = "8"
    world = bpy.data.worlds.new("Sky")
    world.use_nodes = False
    world.color = (0.30, 0.55, 0.85)
    scene.world = world
    cam_data = bpy.data.cameras.new("Cam")
    cam_data.clip_start, cam_data.clip_end = 0.5, 3000
    cam = bpy.data.objects.new("Cam", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    return scene, cam


def aim(cam, pos, target, lens):
    cam.location = Vector(rbx_to_bl(pos))
    direction = Vector(rbx_to_bl(target)) - cam.location
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    cam.data.lens = lens
    cam.data.sensor_width = 36


def main():
    argv = sys.argv[sys.argv.index("--") + 1 :]
    parts_path, out_dir = argv[0], argv[1]
    wanted = argv[2:] or list(SHOTS)
    with open(parts_path) as fh:
        parts = json.load(fh)
    scene, cam = setup_scene(1600, 900)
    current = None
    for name in wanted:
        pos, target, lens, cull, extra = SHOTS[name]
        key = (cull, bool(extra.get("cutaway_roof")))
        if key != current:
            for o in [o for o in bpy.data.objects if o.name.startswith("Workshop")]:
                bpy.data.objects.remove(o, do_unlink=True)
            build_mesh(parts, cull, extra.get("cutaway_roof", False))
            current = key
        aim(cam, pos, target, lens)
        scene.render.filepath = f"{out_dir}/{name}.png"
        bpy.ops.render.render(write_still=True)
        print("rendered", scene.render.filepath)


main()
