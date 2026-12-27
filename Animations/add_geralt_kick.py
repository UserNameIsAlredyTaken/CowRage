# Ставит в сцену Геральта, который бьёт корову ногой после парирования: анимация из игры, покадрово.
#
# Запуск: открой свою сцену с коровой -> вкладка Scripting -> Open -> этот файл -> Run Script.
# Корову и её анимацию скрипт не меняет. Повторный запуск заменяет Геральта,
# в том числе того, которого поставил add_geralt.py.

# ---------------------------------------------------------------- настройки

ANIM = "kick_left"      # что делает Геральт:
                        #   kick_left   пинок левой ногой
                        #   kick_right  пинок правой ногой
                        #   bash_left   толчок из левой стойки
                        #   bash_right  толчок из правой стойки

START_FRAME = None      # кадр сцены, в котором удар коровы парирован и Геральт начинает двигаться,
                        # None - первый кадр сцены

START_DISTANCE = 1.5    # от коровы (Root) до Геральта в момент парирования, метры
KICK_DISTANCE = 1.0     # то же через 0.3 секунды: в игре Геральт к этому времени подходит вплотную,
                        # это радиус коровы 0.6 + радиус Геральта 0.4

FOLDER = r"C:\Projects\CowRage\Animations"

# ----------------------------------------------------------------

import json
import os

import bpy

NAME = "Geralt"
SLIDE_TIME = 0.3        # длина события SlideToTarget в анимациях игры


def remove_old():
    old = bpy.data.collections.get(NAME)
    if old:
        for o in list(old.objects):
            data = o.data
            bpy.data.objects.remove(o)
            if data and data.users == 0:
                bpy.data.batch_remove([data])
        bpy.data.collections.remove(old)
    for m in [m for m in bpy.data.materials if m.name.startswith("geralt_") and m.users == 0]:
        bpy.data.materials.remove(m)
    for a in [a for a in bpy.data.actions if a.name.startswith("geralt_") and a.users == 0]:
        bpy.data.actions.remove(a)


def add_curve(action, path, index, group, frames, values):
    curve = action.fcurves.new(path, index=index, action_group=group)
    curve.keyframe_points.add(len(values))
    curve.keyframe_points.foreach_set("co", [x for pair in zip(frames, values) for x in pair])
    for k in curve.keyframe_points:
        k.interpolation = 'LINEAR'
    curve.update()


def cow_point(cow, frame):
    scene = bpy.context.scene
    current = scene.frame_current
    scene.frame_set(frame)
    root = cow.pose.bones.get('Root')
    p = (cow.matrix_world @ root.head) if root else cow.matrix_world.translation.copy()
    z = cow.matrix_world.translation.z
    scene.frame_set(current)
    return p.x, p.y, z


def geralt_path(motion, fps):
    """Расстояние вбок и до коровы в каждом кадре анимации."""
    last = SLIDE_TIME * fps
    i = min(int(round(last)), len(motion) - 1)
    sx, sy = motion[i]
    path = []
    for n, (x, y) in enumerate(motion):
        if n <= i:
            part = y / sy
            path.append((0.0, START_DISTANCE + (KICK_DISTANCE - START_DISTANCE) * part))
        else:
            path.append((x - sx, KICK_DISTANCE - (y - sy)))
    return path


def add_geralt():
    model = os.path.join(FOLDER, "geralt.blend")
    data = os.path.join(FOLDER, "geralt_repel.json")
    for f in (model, data):
        if not os.path.isfile(f):
            raise RuntimeError("Нет файла: " + f)
    with open(data) as f:
        data = json.load(f)
    if ANIM not in data["anims"]:
        raise RuntimeError("Нет анимации %s, есть: %s" % (ANIM, ", ".join(data["anims"])))
    anim = data["anims"][ANIM]

    scene = bpy.context.scene
    cow = next((o for o in scene.objects
                if o.type == 'ARMATURE' and 'udders' in o.data.bones), None)
    if cow is None:
        raise RuntimeError("В сцене нет скелета коровы")

    active = bpy.context.view_layer.objects.active
    mode = active.mode if active else 'OBJECT'
    if active and active.name.startswith("geralt_"):
        active = cow
        mode = 'OBJECT'
    if bpy.context.object and bpy.context.object.mode != 'OBJECT':
        bpy.ops.object.mode_set(mode='OBJECT')
    selected = [o.name for o in bpy.context.selected_objects]

    remove_old()
    with bpy.data.libraries.load(model, link=False) as (src, dst):
        dst.collections = [NAME]
    col = dst.collections[0]
    scene.collection.children.link(col)
    rig = next(o for o in col.objects if o.type == 'ARMATURE')

    start = scene.frame_start if START_FRAME is None else START_FRAME
    x, y, z = cow_point(cow, start)
    step = scene.render.fps / scene.render.fps_base / data["fps"]
    frames = [start + n * step for n in range(len(anim["motion"]))]

    action = bpy.data.actions.new("geralt_" + ANIM)
    rig.animation_data_create().action = action

    # корова в сцене смотрит вдоль -Y, Геральт - вдоль +Y, навстречу ей
    path = geralt_path(anim["motion"], data["fps"])
    add_curve(action, "location", 0, "Geralt", frames, [x + p[0] for p in path])
    add_curve(action, "location", 1, "Geralt", frames, [y - p[1] for p in path])
    add_curve(action, "location", 2, "Geralt", frames, [z] * len(path))

    for bone, keys in zip(data["bones"], anim["tracks"]):
        at = frames if len(keys) > 1 else frames[:1]
        prefix = 'pose.bones["%s"].' % bone
        for c in range(3):
            add_curve(action, prefix + "location", c, bone, at, [k[c] for k in keys])
        for c in range(4):
            add_curve(action, prefix + "rotation_quaternion", c, bone, at, [k[3 + c] for k in keys])

    bpy.ops.object.select_all(action='DESELECT')
    for name in selected:
        if name in bpy.data.objects:
            bpy.data.objects[name].select_set(True)
    if active:
        bpy.context.view_layer.objects.active = active
        if mode != 'OBJECT':
            bpy.ops.object.mode_set(mode=mode)
    scene.frame_set(scene.frame_current)
    print("Геральт: %s, кадры %d - %d" % (ANIM, round(frames[0]), round(frames[-1])))


add_geralt()
