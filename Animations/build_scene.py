# Собирает в Blender правильную сцену: меш из FBX + анимация из .re
#
# Запуск: новая сцена -> вкладка Scripting -> Open -> этот файл -> проверь пути ниже -> Run Script.
# Нужен включённый плагин "Red Engine animations importer exporter".
#
# Зачем скрипт: плагин теряет вращение костей вокруг своей оси (Reset pose bone rolls включён)
# или ставит скелету неверную исходную позу (выключен). Здесь вращения берутся из .re,
# а исходная поза - из FBX.

# ---------------------------------------------------------------- пути

FBX = r"C:\Projects\CowRage\Animations\cow.fbx"
RE  = r"C:\Projects\CowRage\Animations\eating_stop.re"

# ----------------------------------------------------------------

import os
import site
import sys

import bpy
from mathutils import Matrix, Quaternion, Vector

sys.path.append(site.getusersitepackages())
import h5py

CM = 0.01
FPS = 30


def object_mode():
    if bpy.context.object and bpy.context.object.mode != 'OBJECT':
        bpy.ops.object.mode_set(mode='OBJECT')


def select_only(obj):
    object_mode()
    bpy.ops.object.select_all(action='DESELECT')
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj


def no_scale(matrix):
    loc, rot, _ = matrix.decompose()
    return Matrix.Translation(loc) @ rot.to_matrix().to_4x4()


def read_clip(path):
    """Кадры каждой кости: x y z (см), qx qy qz qw, масштаб, время."""
    with h5py.File(path, 'r') as f:
        found = []
        f.visititems(lambda n, o: found.append(o) if n.endswith('.re_anim_clip') else None)
        if not found:
            raise RuntimeError("В файле .re нет анимации")
        return {k: [[float(x) for x in r] for r in found[0][k]['xformframes'][()].reshape(-1)]
                for k in found[0]}


def game_pose(clip, parents, frame):
    """Настоящие матрицы костей в игре."""
    pose = {}

    def solve(bone):
        if bone not in pose:
            if parents[bone] is None:
                pose[bone] = Matrix()
            else:
                keys = clip[bone]
                k = keys[min(frame, len(keys) - 1)]
                local = (Matrix.Translation(Vector(k[:3]) * CM)
                         @ Quaternion((k[6], k[3], k[4], k[5])).inverted().to_matrix().to_4x4())
                pose[bone] = solve(parents[bone]) @ local
        return pose[bone]

    for bone in parents:
        solve(bone)
    return pose


def find_axes(rest, parents, clip):
    """Как оси костей FBX повёрнуты относительно осей игры."""
    axes = [Vector(v) for v in ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1))]
    pairs = [(b, p) for b, p in parents.items() if b in rest and p in rest]
    best = None
    for x in axes:
        for y in axes:
            if abs(x.dot(y)) > 0.5:
                continue
            k = Matrix((x, y, x.cross(y))).transposed()
            error = 0.0
            for b, p in pairs:
                game = rest[p].to_3x3() @ k.inverted()
                offset = game.inverted() @ (rest[b].to_translation() - rest[p].to_translation())
                error += (offset - Vector(clip[b][0][:3]) * CM).length
            error /= len(pairs)
            if best is None or error < best[0]:
                best = (error, k)
    if best[0] > 0.01:
        raise RuntimeError("Скелеты FBX и .re не совпадают (расхождение %.1f см)" % (best[0] * 100))
    return best[1]


def build():
    for path in (FBX, RE):
        if not os.path.isfile(path):
            raise RuntimeError("Нет файла: " + path)
    if not hasattr(bpy.types, 'IMPORT_ANIMSET_OT_re'):
        raise RuntimeError("Включи плагин Red Engine animations importer exporter")

    scene = bpy.context.scene
    object_mode()

    # 1. меш и его исходная поза
    before = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=FBX, primary_bone_axis='X', secondary_bone_axis='Y')
    new = [o for o in bpy.data.objects if o not in before]
    arm = next((o for o in new if o.type == 'ARMATURE'), None)
    if arm is None:
        raise RuntimeError("В FBX нет скелета")
    bpy.context.view_layer.update()
    rest = {b.name: no_scale(arm.matrix_world @ b.matrix_local) for b in arm.data.bones}

    # меш отвязывается от объекта скелета, но остаётся на костях
    for o in new:
        if o.parent == arm:
            world = o.matrix_world.copy()
            o.parent = None
            o.matrix_world = world

    # 2. анимация с настоящими вращениями
    select_only(arm)
    bpy.ops.import_animset.re(
        filepath=RE, selected_armature=arm.name, remove_all_bones=True, rename_obj_name=True,
        object_scale=1, reset_bone_roll=False, rotate_imported_object=True,
        try_to_find_edit_bone_rolls=True, max_anim_length=0)
    object_mode()
    bpy.context.view_layer.update()

    clip = read_clip(RE)
    parents = {b.name: (b.parent.name if b.parent else None) for b in arm.data.bones}
    frames = max(len(v) for v in clip.values())
    poses = []
    for f in range(frames):
        scene.frame_set(f)
        poses.append({b.name: b.matrix.copy() for b in arm.pose.bones})

    # 3. исходная поза из FBX в осях плагина
    game = game_pose(clip, parents, 0)
    axes = find_axes(rest, parents, clip)
    to_arm = no_scale(arm.matrix_world).inverted()
    select_only(arm)
    bpy.ops.object.mode_set(mode='EDIT')
    for eb in arm.data.edit_bones:
        eb.use_connect = False
    for eb in arm.data.edit_bones:
        if eb.name in rest:
            plugin_axes = game[eb.name].to_quaternion().inverted() @ poses[0][eb.name].to_quaternion()
            r = to_arm @ rest[eb.name]
            q = (r.to_3x3() @ axes.inverted()).to_quaternion() @ plugin_axes
            eb.length = max(eb.length, 0.01)
            eb.matrix = Matrix.Translation(r.to_translation()) @ q.to_matrix().to_4x4()
    bpy.ops.object.mode_set(mode='OBJECT')

    # 4. те же позы относительно новой исходной
    for f, pose in enumerate(poses):
        for pb in arm.pose.bones:
            pb.rotation_mode = 'QUATERNION'
            extra = {}
            if pb.parent:
                extra = dict(parent_matrix=pose[pb.parent.name],
                             parent_matrix_local=pb.parent.bone.matrix_local)
            pb.matrix_basis = pb.bone.convert_local_to_pose(
                pose[pb.name], pb.bone.matrix_local, invert=True, **extra)
            pb.keyframe_insert('rotation_quaternion', frame=f)
            pb.keyframe_insert('location', frame=f)

    # 5. порядок в сцене: видна только подробная модель
    for o in new:
        if o.type == 'MESH' and 'lod0' not in o.name and any('lod0' in n.name for n in new):
            o.hide_set(True)
            o.hide_render = True
    scene.render.fps = FPS
    scene.frame_start = 0
    scene.frame_end = frames - 1
    scene.frame_set(0)
    select_only(arm)

    missing = sorted(b for b in rest if b not in parents)
    print("Готово: %s, кадров %d. Animation time для экспорта: %.4f" % (arm.name, frames, (frames - 1) / FPS))
    if missing:
        print("Этих костей нет в .re:", ", ".join(missing))
    return arm


build()
