# Экспортирует анимацию коровы для игры, заменяет экспорт через плагин.
#
# Перемещение коровы делается костью Root или pelvis, смотри MOVE_BONE. Скрипт создаёт два файла:
#   1. Animations/re/<ANIM>.re - анимация без сдвига Root по полу и без его поворота вокруг вертикали.
#      Высота и наклоны Root в анимации остаются. Масштаб костей записывается тоже: сам плагин его теряет.
#      Но игра почти не применяет масштаб к повёрнутым костям. Поэтому масштаб udders в .re не пишется:
#      он идёт в cow_paths.ws, и по нему скрипт мода растягивает отдельный меш вымени.
#      Туда же идёт сдвиг udders вдоль кости: по нему растягивается перемычка между телом и выменем.
#   2. cow_paths.ws - этот самый сдвиг и поворот по кадрам, по ним корову ведёт скрипт мода, и масштаб вымени.
# Ключи в сцене не меняются. Берутся кадры от Start до End на таймлайне.
#
# Запуск: сцена с коровой -> вкладка Scripting -> Open -> этот файл -> Run Script.
# Потом в REDkit: импорт .re под именем ANIM и Tools -> Debuggers -> Reload scripts.

# ---------------------------------------------------------------- настройки

ANIM = "cow_counter"     # имя анимации в cow_animation.w2anims

MOVE_BONE = "pelvis"      # какая кость ведёт корову по полу:
                        #   Root    только движение Root, движение таза остаётся в анимации
                        #   pelvis  движение таза вместе с Root: всё, что таз прошёл по полу, пройдёт и корова

# ----------------------------------------------------------------

import glob
import json
import math
import os
import re
import shutil

import addon_utils
import bpy
from mathutils import Matrix

RE_FOLDER = r"C:\Projects\CowRage\Animations\re"
PATHS = r"C:\Projects\CowRage\Animations\paths"
SCRIPT = r"C:\Projects\CowRage\cowrage\workspace\scripts\local\cow_paths.ws"
FREE_MB = 20        # столько места на диске нужно для экспорта


def find_cow():
    cow = next((o for o in bpy.context.scene.objects
                if o.type == 'ARMATURE' and 'udders' in o.data.bones), None)
    if cow is None:
        raise RuntimeError("В сцене нет скелета коровы")
    if not (cow.animation_data and cow.animation_data.action):
        raise RuntimeError("У коровы нет анимации")
    if cow.pose.bones.get("Root") is None:
        raise RuntimeError("В скелете коровы нет кости Root")
    return cow


def split_root(cow, first, last):
    """Делит движение Root на путь по полу и остаток, который остаётся в анимации."""
    scene = bpy.context.scene
    root = cow.pose.bones["Root"]
    lead = cow.pose.bones[MOVE_BONE]
    frames, rest = [], []
    yaw = 0.0
    for f in range(first, last + 1):
        scene.frame_set(f)
        m = root.matrix.copy()
        if f == first:
            base = lead.matrix.copy()
            base_rot = m.to_quaternion()

        # поворот вокруг вертикали с первого кадра, без скачков через 180 градусов
        q = m.to_quaternion() @ base_rot.inverted()
        step = math.degrees(2.0 * math.atan2(q.z, q.w)) - yaw
        yaw += (step + 180.0) % 360.0 - 180.0

        # оси скелета совпадают с осями коровы в игре: X вправо, Y вперёд
        turn = Matrix.Rotation(math.radians(yaw), 4, 'Z')
        place = lead.matrix.translation - turn @ base.translation
        place.z = 0.0
        frames.append([round(place.x, 4), round(place.y, 4), round(yaw, 2)])
        rest.append((Matrix.Translation(place) @ turn).inverted() @ m)
    return frames, rest


def export_re(cow, first, last, rest, file):
    """Экспорт плагином с временной копией анимации, где вместо движения Root записан остаток."""
    if not addon_utils.check("blender_re_animations_plugin")[1]:
        raise RuntimeError("Не включён плагин для файлов .re")
    scene = bpy.context.scene
    layer = bpy.context.view_layer
    root = cow.pose.bones["Root"]
    fps = scene.render.fps / scene.render.fps_base

    action = cow.animation_data.action
    active = layer.objects.active
    mode = active.mode if active else 'OBJECT'
    selected = list(bpy.context.selected_objects)
    if active and mode != 'OBJECT':
        bpy.ops.object.mode_set(mode='OBJECT')

    temp = action.copy()
    try:
        for c in list(temp.fcurves):
            if c.data_path.startswith('pose.bones["Root"].') and not c.data_path.endswith('scale'):
                temp.fcurves.remove(c)
        cow.animation_data.action = temp
        turn = {'QUATERNION': 'rotation_quaternion', 'AXIS_ANGLE': 'rotation_axis_angle'}.get(
            root.rotation_mode, 'rotation_euler')
        for f, m in zip(range(first, last + 1), rest):
            scene.frame_set(f)
            root.matrix = m
            root.keyframe_insert('location', frame=f)
            root.keyframe_insert(turn, frame=f)

        # плагин берёт первый выделенный скелет, поэтому Геральт должен быть снят с выделения
        bpy.ops.object.select_all(action='DESELECT')
        cow.select_set(True)
        layer.objects.active = cow
        bpy.ops.export_animset.re('EXEC_DEFAULT', filepath=file, anim_length=(last - first) / fps,
                                  reset_bone_roll=False, create_root_bone=False,
                                  rotate_imported_object=False)
    finally:
        cow.animation_data.action = action
        bpy.data.actions.remove(temp)
        scene.frame_start, scene.frame_end = first, last
        if bpy.context.object and bpy.context.object.mode != 'OBJECT':
            bpy.ops.object.mode_set(mode='OBJECT')
        bpy.ops.object.select_all(action='DESELECT')
        for o in selected:
            o.select_set(True)
        layer.objects.active = active
        if active and mode != 'OBJECT':
            bpy.ops.object.mode_set(mode=mode)


def read_scales(cow, first, last):
    """Масштаб костей по кадрам, только для тех костей, где он не равен 1."""
    scene = bpy.context.scene
    scales = {b.name: [] for b in cow.pose.bones}
    for f in range(first, last + 1):
        scene.frame_set(f)
        for b in cow.pose.bones:
            # в .re оси кости повёрнуты: X это Y в Blender, Y это -X
            scales[b.name].append((b.scale.y, b.scale.x, b.scale.z))
    return {n: v for n, v in scales.items() if any(abs(c - 1.0) > 0.001 for k in v for c in k)}


def read_move(cow, first, last):
    """На сколько кость udders отодвинута от своего места вдоль себя, по кадрам."""
    scene = bpy.context.scene
    bone = cow.pose.bones["udders"]
    out = []
    for f in range(first, last + 1):
        scene.frame_set(f)
        out.append(round((bone.matrix_basis.to_quaternion().inverted() @ bone.location).y, 4))
    return out


def write_scales(file, scales):
    """Плагин всегда пишет масштаб 1, поэтому настоящий вписывается в готовый файл."""
    import h5py
    with h5py.File(file, "r+") as f:
        clip = f[".re_asset_node/.re_animation_container/.re_animation/.re_anim_clip"]
        for name, values in scales.items():
            if name not in clip:
                raise RuntimeError("В файле .re нет кости " + name)
            track = clip[name + "/xformframes"]
            data = track[()]
            if len(data) != len(values):
                raise RuntimeError("В файле .re другое число кадров: %d, нужно %d" % (len(data), len(values)))
            for i, axis in enumerate(("scale.x", "scale.y", "scale.z")):
                data[axis] = [v[i] for v in values]
            track[...] = data


def write_script():
    out = ["// Made by Animations/export_path.py, do not edit: the next export replaces this file.",
           "// One element is one frame: X = meters to the right, Y = meters forward, Z = turn to the left in degrees,",
           "// all counted from the place and direction of the cow in the first frame.",
           "",
           "// Returns the number of frames per second, 0 = there is no path for this animation",
           "function CowRagePath( animation : name, out path : array< Vector > ) : float",
           "{",
           "\tpath.Clear();"]
    for file in sorted(glob.glob(os.path.join(PATHS, "*.json"))):
        name = os.path.splitext(os.path.basename(file))[0]
        with open(file, encoding="utf-8") as f:
            data = json.load(f)
        out += ["", "\tif ( animation == '%s' )" % name, "\t{"]
        out += ["\t\tpath.PushBack( Vector( %.4ff, %.4ff, %.2ff ) );" % tuple(v) for v in data["frames"]]
        out += ["\t\treturn %.3ff;" % data["fps"], "\t}"]
    out += ["", "\treturn 0.0f;", "}", "",
            "// Scale of the bone 'udders' in every frame, along the axes of the bone in the game. Empty = it does not change",
            "function CowRageUdderScale( animation : name, out scales : array< Vector > )", "{", "\tscales.Clear();"]
    for file in sorted(glob.glob(os.path.join(PATHS, "*.json"))):
        name = os.path.splitext(os.path.basename(file))[0]
        with open(file, encoding="utf-8") as f:
            data = json.load(f)
        if data.get("udders"):
            out += ["", "\tif ( animation == '%s' )" % name, "\t{"]
            out += ["\t\tscales.PushBack( Vector( %.4ff, %.4ff, %.4ff ) );" % tuple(v) for v in data["udders"]]
            out += ["\t}"]
    out += ["}", "",
            "// How far the bone 'udders' is moved along itself in every frame, m. Empty = it does not move",
            "function CowRageUdderMove( animation : name, out moves : array< float > )", "{", "\tmoves.Clear();"]
    for file in sorted(glob.glob(os.path.join(PATHS, "*.json"))):
        name = os.path.splitext(os.path.basename(file))[0]
        with open(file, encoding="utf-8") as f:
            data = json.load(f)
        if data.get("udders") and any(data.get("udder_move", [])):
            out += ["", "\tif ( animation == '%s' )" % name, "\t{"]
            out += ["\t\tmoves.PushBack( %.4ff );" % v for v in data["udder_move"]]
            out += ["\t}"]
    out += ["}", ""]
    with open(SCRIPT, "w", encoding="utf-8-sig", newline="\r\n") as f:
        f.write("\n".join(out))


def remove_temp(temp):
    for f in glob.glob(glob.escape(temp) + "*.re"):
        os.remove(f)


def main():
    if not re.fullmatch(r"[A-Za-z0-9_]+", ANIM):
        raise RuntimeError("В имени анимации можно только латинские буквы, цифры и _")
    if MOVE_BONE not in ("Root", "pelvis"):
        raise RuntimeError('MOVE_BONE может быть только "Root" или "pelvis"')
    scene = bpy.context.scene
    cow = find_cow()
    first, last = scene.frame_start, scene.frame_end
    if last <= first:
        raise RuntimeError("На таймлайне меньше двух кадров")

    current = scene.frame_current
    file = os.path.join(RE_FOLDER, ANIM + ".re")
    os.makedirs(RE_FOLDER, exist_ok=True)
    free = shutil.disk_usage(RE_FOLDER).free / 1048576
    if free < FREE_MB:
        raise RuntimeError("На диске почти нет места: свободно %.0f МБ" % free)

    # Плагин не сообщает, что файл не записался, а молча берёт другое имя с "_new". Поэтому он пишет
    # во временный файл, и готовая анимация заменяется только после удачного экспорта.
    temp = os.path.join(RE_FOLDER, ANIM + "_export_temp")
    try:
        remove_temp(temp)
        frames, rest = split_root(cow, first, last)
        scales = read_scales(cow, first, last)
        udders = [[round(c, 4) for c in v] for v in scales.pop("udders", [])]
        move = read_move(cow, first, last)
        export_re(cow, first, last, rest, temp + ".re")
        if not os.path.isfile(temp + ".re") or os.path.getsize(temp + ".re") < 1000:
            raise RuntimeError("Анимация не записалась в папку " + RE_FOLDER)
        write_scales(temp + ".re", scales)
        os.replace(temp + ".re", file)
    finally:
        scene.frame_set(current)
        remove_temp(temp)

    os.makedirs(PATHS, exist_ok=True)
    with open(os.path.join(PATHS, ANIM + ".json"), "w", encoding="utf-8") as f:
        json.dump({"fps": scene.render.fps / scene.render.fps_base, "frames": frames, "udders": udders,
                   "udder_move": move}, f)
    write_script()

    x, y, yaw = frames[-1]
    lines = ["%s: кадры %d-%d, в конце вперёд %.2f м, вправо %.2f м, поворот %.0f°" % (
        ANIM, first, last, y, x, yaw)]
    if all(v == [0, 0, 0] for v in frames):
        lines.append("Корова не двигается: у %s нет сдвига по полу" % MOVE_BONE)
    if scales:
        lines.append("Внимание: масштаб этих костей игра почти не применит, если они повёрнуты: " + ", ".join(sorted(scales)))
    if udders:
        lines.append("Масштаб вымени записан в cow_paths.ws, до %.1f" % max(max(v) for v in udders))
    curves = cow.animation_data.action.fcurves
    if any(not c.data_path.startswith("pose.") and len({round(k.co[1], 4) for k in c.keyframe_points}) > 1
           for c in curves):
        lines.append("Внимание: есть ключи движения объекта скелета, в игру они не попадут, двигай Root")
    if any(k.co[0] > last + 0.5 for c in curves for k in c.keyframe_points):
        lines.append("Внимание: есть ключи после кадра End, они не попали в экспорт")
    print("\n".join(lines))
    if not bpy.app.background:
        def draw(self, context):
            for line in lines:
                self.layout.label(text=line)
        bpy.context.window_manager.popup_menu(draw, title="Экспорт готов", icon='INFO')


main()
