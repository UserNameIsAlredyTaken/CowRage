# Ставит в сцену Геральта напротив коровы: в натуральную величину, в стойке из игры.
#
# Запуск: открой свою сцену с коровой -> вкладка Scripting -> Open -> этот файл -> Run Script.
# Корову и её анимацию скрипт не меняет. Повторный запуск ставит Геральта заново,
# поза, которую ты ему задал вручную, при этом сбрасывается.

# ---------------------------------------------------------------- настройки

DISTANCE = 2.0      # от точки коровы (Root) до точки Геральта, метры, как в скрипте мода

POSE = "guard_left"  # стойка Геральта, одна из этих:
                     #   guard_left   присел, меч поднят, левая нога сзади
                     #   guard_right  присел, меч поднят, правая нога сзади
                     #   alert_left   присел, меч опущен, левая нога сзади
                     #   alert_right  присел, меч опущен, правая нога сзади
                     #   stand        стоит прямо

FILE = r"C:\Projects\CowRage\Animations\geralt.blend"

# ----------------------------------------------------------------

import json
import os

import bpy

NAME = "Geralt"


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


def add_geralt():
    if not os.path.isfile(FILE):
        raise RuntimeError("Нет файла: " + FILE)
    cow = next((o for o in bpy.context.scene.objects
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
    with bpy.data.libraries.load(FILE, link=False) as (src, dst):
        dst.collections = [NAME]
    col = dst.collections[0]
    bpy.context.scene.collection.children.link(col)

    # корова в сцене смотрит вдоль -Y, Геральт - вдоль +Y, навстречу ей
    rig = next(o for o in col.objects if o.type == 'ARMATURE')
    # место коровы берётся из первого кадра: дальше она может двигаться
    scene = bpy.context.scene
    current = scene.frame_current
    scene.frame_set(scene.frame_start)
    x, y, z = cow.matrix_world.translation
    scene.frame_set(current)
    rig.location = (x, y - DISTANCE, z)

    poses = json.loads(rig["poses"])
    if POSE not in poses:
        raise RuntimeError("Нет стойки %s, есть: %s" % (POSE, ", ".join(poses)))
    for bone, v in poses[POSE].items():
        pb = rig.pose.bones[bone]
        pb.location = v[:3]
        pb.rotation_quaternion = v[3:]

    bpy.ops.object.select_all(action='DESELECT')
    for name in selected:
        if name in bpy.data.objects:
            bpy.data.objects[name].select_set(True)
    if active:
        bpy.context.view_layer.objects.active = active
        if mode != 'OBJECT':
            bpy.ops.object.mode_set(mode=mode)
    print("Геральт стоит в %.2f м от коровы, стойка %s" % (DISTANCE, POSE))


add_geralt()
