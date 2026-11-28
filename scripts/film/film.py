import argparse
import json
import math
import os
import sys

import bpy
from mathutils import Matrix, Vector

PITCH = 0.1
SHAPES = {"dot": {"half": 0.34 * PITCH, "base": 0.14}, "square": {"half": 0.4 * PITCH, "base": 0.2}, "squircle": {"half": 0.4 * PITCH, "base": 0.2}}
BACKGROUND = (11, 11, 12)
LABEL_INK = (216, 216, 220)
FONT = "/System/Library/Fonts/SFNS.ttf"
FOCUS_CELL = 27
MOVE_END = 132
PUSH_START = 618
SEAM = 24
FOCAL = 100.0
SENSOR = 36.0
SPILL = 12.0
MORPH = 5


def parse_args():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    parser = argparse.ArgumentParser()
    parser.add_argument("frames")
    parser.add_argument("out")
    parser.add_argument("--start", type=int, default=0)
    parser.add_argument("--end", type=int, default=None)
    parser.add_argument("--only", type=str, default=None)
    parser.add_argument("--samples", type=int, default=48)
    parser.add_argument("--percent", type=int, default=100)
    return parser.parse_args(argv)


def linear(channel):
    c = channel / 255.0
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def clamp(v, a, b):
    return a if v < a else b if v > b else v


def lerp(a, b, k):
    return a + (b - a) * k


def ease_out(k):
    return 1 - (1 - k) ** 3


def smooth(k):
    return k * k * (3 - 2 * k)


def cell_position(index):
    x, y = index % 8, index // 8
    return Vector(((x - 3.5) * PITCH, (3.5 - y) * PITCH, 0.0))


def lens_material(name):
    material = bpy.data.materials.new(name)
    material.use_nodes = True
    tree = material.node_tree
    shader = tree.nodes["Principled BSDF"]
    shader.inputs["Base Color"].default_value = (0.004, 0.004, 0.005, 1.0)
    shader.inputs["Roughness"].default_value = 0.07
    shader.inputs["IOR"].default_value = 1.5
    path = tree.nodes.new("ShaderNodeLightPath")
    facing = tree.nodes.new("ShaderNodeLayerWeight")
    facing.inputs["Blend"].default_value = 0.5
    seen = tree.nodes.new("ShaderNodeMapRange")
    seen.inputs["To Min"].default_value = 1.0
    seen.inputs["To Max"].default_value = 0.5
    strength = tree.nodes.new("ShaderNodeMix")
    strength.data_type = "FLOAT"
    strength.inputs["A"].default_value = SPILL
    tree.links.new(facing.outputs["Facing"], seen.inputs["Value"])
    tree.links.new(path.outputs["Is Camera Ray"], strength.inputs["Factor"])
    tree.links.new(seen.outputs["Result"], strength.inputs["B"])
    tree.links.new(strength.outputs["Result"], shader.inputs["Emission Strength"])
    return material, shader.inputs["Emission Color"]


def flat_material(name):
    material = bpy.data.materials.new(name)
    material.use_nodes = True
    tree = material.node_tree
    tree.nodes.clear()
    emission = tree.nodes.new("ShaderNodeEmission")
    clear = tree.nodes.new("ShaderNodeBsdfTransparent")
    mix = tree.nodes.new("ShaderNodeMixShader")
    output = tree.nodes.new("ShaderNodeOutputMaterial")
    tree.links.new(clear.outputs[0], mix.inputs[1])
    tree.links.new(emission.outputs[0], mix.inputs[2])
    tree.links.new(mix.outputs[0], output.inputs[0])
    emission.inputs[0].default_value = (*[linear(c) for c in LABEL_INK], 1.0)
    return material, mix.inputs[0]


def lens_mesh(shape):
    half = SHAPES[shape]["half"]
    if shape == "dot":
        bpy.ops.mesh.primitive_uv_sphere_add(segments=64, ring_count=32, radius=half)
        lens = bpy.context.active_object
        lens.scale = (1.0, 1.0, 0.42)
    else:
        bpy.ops.mesh.primitive_cube_add(size=2 * half)
        lens = bpy.context.active_object
        lens.scale = (1.0, 1.0, 0.3)
        bpy.ops.object.transform_apply(scale=True)
        bevel = lens.modifiers.new("bevel", "BEVEL")
        bevel.width = half * 0.44
        bevel.segments = 10
        bpy.ops.object.modifier_apply(modifier="bevel")
    bpy.ops.object.transform_apply(scale=True)
    bpy.ops.object.shade_smooth()
    return lens


def softbox(scene, name, location, size, energy):
    data = bpy.data.lights.new(name, "AREA")
    data.shape = "RECTANGLE"
    data.size = size
    data.size_y = size * 0.5
    light = bpy.data.objects.new(name, data)
    light.location = location
    light.rotation_euler = (Vector((0, 0, 0)) - Vector(location)).to_track_quat("-Z", "Y").to_euler()
    light.visible_diffuse = False
    scene.collection.objects.link(light)
    return data, energy


def text_object(scene, body, font):
    curve = bpy.data.curves.new("glyph", "FONT")
    curve.size = 1.7 * PITCH
    curve.align_x = "LEFT"
    curve.align_y = "CENTER"
    curve.body = body
    if font:
        curve.font = font
    glyph = bpy.data.objects.new("glyph", curve)
    scene.collection.objects.link(glyph)
    return glyph


def build_labels(scene, labels):
    font = bpy.data.fonts.load(FONT) if os.path.exists(FONT) else None
    probe = text_object(scene, "H", font)

    def right_edge(text):
        probe.data.body = text
        bpy.context.view_layer.update()
        return max(corner[0] for corner in probe.bound_box)

    built = {}
    for label in labels:
        glyphs = []
        for i, char in enumerate(label):
            if char == " ":
                continue
            glyph = text_object(scene, char, font)
            material, alpha = flat_material(f"{label}{i}")
            glyph.data.materials.append(material)
            glyph.hide_render = True
            glyphs.append((glyph, alpha, i, 4.6 * PITCH + right_edge(label[: i + 1]) - right_edge(char)))
        built[label] = glyphs
    bpy.data.objects.remove(probe)
    return built


def build_scene(samples, percent, labels):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    preferences = bpy.context.preferences.addons["cycles"].preferences
    preferences.compute_device_type = "METAL"
    preferences.get_devices()
    for device in preferences.devices:
        device.use = True
    scene.cycles.device = "GPU"
    scene.cycles.samples = samples
    scene.cycles.use_adaptive_sampling = False
    scene.cycles.use_denoising = True
    scene.cycles.caustics_reflective = False
    scene.cycles.caustics_refractive = False
    scene.cycles.sample_clamp_indirect = 4.0
    scene.render.use_persistent_data = True
    scene.render.resolution_x = 1600
    scene.render.resolution_y = 800
    scene.render.resolution_percentage = percent
    scene.render.image_settings.file_format = "PNG"
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"

    world = bpy.data.worlds.new("world")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (*[linear(c) for c in BACKGROUND], 1.0)
    scene.world = world

    bpy.ops.mesh.primitive_plane_add(size=400)
    panel = bpy.context.active_object
    material = bpy.data.materials.new("panel")
    material.use_nodes = True
    shader = material.node_tree.nodes["Principled BSDF"]
    shader.inputs["Base Color"].default_value = (0.02, 0.02, 0.023, 1.0)
    shader.inputs["Roughness"].default_value = 0.38
    shader.inputs["Emission Color"].default_value = (*[linear(c) for c in BACKGROUND], 1.0)
    shader.inputs["Emission Strength"].default_value = 1.0
    panel.data.materials.append(material)

    templates = {shape: lens_mesh(shape) for shape in SHAPES}
    cells = []
    for index in range(64):
        material, color = lens_material(f"cell{index}")
        lenses = {}
        for shape, template in templates.items():
            lens = template.copy()
            lens.data = template.data.copy()
            scene.collection.objects.link(lens)
            lens.location = cell_position(index)
            lens.data.materials.append(material)
            lenses[shape] = lens
        cells.append((lenses, color))
    for template in templates.values():
        bpy.data.objects.remove(template)

    lights = [
        softbox(scene, "back", (0.6, 3.2, 1.1), 2.4, 110.0),
        softbox(scene, "side", (-2.6, -0.8, 1.6), 1.6, 40.0),
    ]
    glyphs = build_labels(scene, labels)

    camera_data = bpy.data.cameras.new("camera")
    camera_data.lens = FOCAL
    camera_data.sensor_width = SENSOR
    camera_data.clip_start = 0.01
    camera_data.clip_end = 1000
    camera_data.dof.use_dof = True
    camera_data.dof.aperture_blades = 0
    camera = bpy.data.objects.new("camera", camera_data)
    scene.collection.objects.link(camera)
    scene.camera = camera
    return scene, cells, lights, glyphs, camera


def progress(frame, total):
    if frame <= MOVE_END:
        return ease_out(clamp(frame / MOVE_END, 0, 1) ** 3)
    if frame >= PUSH_START:
        return 1 - ease_out(clamp((frame - PUSH_START) / (total - PUSH_START), 0, 1) ** 2.2)
    return 1.0


def place_camera(camera, lights, frame, total):
    k = progress(frame, total)
    turn = smooth(k)
    far_distance = 8 * PITCH / 0.55 * FOCAL / (SENSOR / 2)
    far_target = Vector((far_distance * (SENSOR / FOCAL) * 0.16, 0.0, 0.0))
    distance = math.exp(lerp(math.log(7.2 * PITCH), math.log(far_distance), k))
    elevation = math.radians(lerp(15, 90, turn))
    azimuth = math.radians(lerp(34, 0, turn))
    roll = math.radians(lerp(-7, 0, turn))
    target = cell_position(FOCUS_CELL).lerp(far_target, k ** 3)
    offset = Vector((
        math.sin(azimuth) * math.cos(elevation),
        -math.cos(azimuth) * math.cos(elevation),
        math.sin(elevation),
    )) * distance
    camera.location = target + offset
    forward = (-offset).normalized()
    hint = Vector((0.0, 0.0, 1.0)).lerp(Vector((0.0, 1.0, 0.0)), turn).normalized()
    right = forward.cross(hint).normalized()
    up = right.cross(forward)
    right, up = right * math.cos(roll) + up * math.sin(roll), up * math.cos(roll) - right * math.sin(roll)
    camera.rotation_euler = Matrix((right, up, -forward)).transposed().to_euler()
    seam = min(frame, total - frame)
    soft = 0.5 * (1 + math.cos(math.pi * clamp(seam / SEAM, 0, 1)))
    camera.data.dof.focus_distance = distance * (1 - 0.34 * soft)
    camera.data.dof.aperture_fstop = math.exp(lerp(math.log(1.6), math.log(22), turn))
    for data, energy in lights:
        data.energy = energy * lerp(1.0, 0.12, turn)


def cell_color(frame_data, value):
    r, g, b = frame_data["color"]
    base = SHAPES[frame_data["shape"]]["base"]
    out = [BACKGROUND[i] + (c - BACKGROUND[i]) * base for i, c in enumerate((r, g, b))]
    v = clamp(value, 0, 1.5)
    w = clamp((v - 0.85) / 0.55, 0, 1)
    if v >= 0.03:
        a = clamp(v, 0, 1)
        hot = [c + (255 - c) * w for c in (r, g, b)]
        out = [out[i] + (hot[i] - out[i]) * a for i in range(3)]
    return (*[linear(c) for c in out], 1.0), 1 + w * 0.12


def morph(frames, frame):
    total = len(frames)
    shape = frames[frame]["shape"]
    for step in range(MORPH + 1):
        if frames[(frame + step) % total]["shape"] != shape or frames[(frame - step) % total]["shape"] != shape:
            return smooth(step / (MORPH + 1))
    return 1.0


def label_changes(frames):
    since, previous = [], []
    start, before = 0, ""
    for i, frame in enumerate(frames):
        if i and frame["label"] != frames[i - 1]["label"]:
            start, before = i, frames[i - 1]["label"]
        since.append(i - start)
        previous.append(before)
    return since, previous


def place_label(glyphs, frames, frame, since, previous):
    shown = clamp((frame - MOVE_END + 12) / 10, 0, 1) * (1 - clamp((frame - PUSH_START + 6) / 8, 0, 1))
    current = frames[frame]["label"]
    age = since[frame]
    rise = 0.45 * 1.7 * PITCH
    for label, items in glyphs.items():
        for glyph, alpha, i, x in items:
            if label == current:
                local = clamp((age - 3 - i * 0.9) / 9, 0, 1) if previous[frame] else 1.0
                opacity, lift = smooth(local), -rise * (1 - ease_out(local))
            elif label == previous[frame]:
                local = clamp(age / 8, 0, 1)
                opacity, lift = 1 - smooth(local), rise * smooth(local)
            else:
                opacity, lift = 0.0, 0.0
            opacity *= shown
            glyph.hide_render = opacity <= 0.001
            glyph.location = (x, lift, 0.004)
            alpha.default_value = opacity


def main():
    args = parse_args()
    with open(args.frames) as handle:
        frames = json.load(handle)["frames"]
    total = len(frames)
    end = total - 1 if args.end is None else min(args.end, total - 1)
    wanted = [int(f) for f in args.only.split(",")] if args.only else range(args.start, end + 1)
    labels = sorted({frame["label"] for frame in frames})
    scene, cells, lights, glyphs, camera = build_scene(args.samples, args.percent, labels)
    since, previous = label_changes(frames)
    os.makedirs(args.out, exist_ok=True)
    for frame in wanted:
        frame_data = frames[frame]
        squeeze = morph(frames, frame)
        for index, (lenses, color) in enumerate(cells):
            value, scale = cell_color(frame_data, frame_data["values"][index])
            color.default_value = value
            for shape, lens in lenses.items():
                lens.hide_render = shape != frame_data["shape"]
                lens.scale = (scale * squeeze, scale * squeeze, squeeze)
        place_label(glyphs, frames, frame, since, previous)
        place_camera(camera, lights, frame, total)
        scene.frame_set(frame)
        scene.render.filepath = os.path.join(args.out, f"{frame:04d}.png")
        bpy.ops.render.render(write_still=True)


main()
