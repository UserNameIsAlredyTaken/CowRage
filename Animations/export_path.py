# Экспортирует анимацию коровы для игры, заменяет экспорт через плагин.
#
# Перемещение коровы делается костью Root или pelvis, смотри MOVE_BONE. Скрипт создаёт два файла:
#   1. Animations/re/<ANIM>.re - анимация без сдвига Root по полу и без его поворота вокруг вертикали.
#      Высота и наклоны Root в анимации остаются. Масштаб костей записывается тоже: сам плагин его теряет.
#      Но игра почти не применяет масштаб к повёрнутым костям. Поэтому масштаб udders в .re не пишется:
#      он идёт в cow_paths.ws, и по нему скрипт мода растягивает отдельный меш вымени.
#      Туда же идёт сдвиг udders вдоль кости: по нему растягивается перемычка между телом и выменем.
#   2. cow_paths.ws - этот самый сдвиг и поворот по кадрам, по ним корову ведёт скрипт мода, и масштаб вымени.
# Если в сцене две коровы из настройки PAIR, экспортируются обе сразу.
# Если коровы сидят друг на друге (cow_tower.py), экспортируется вся башня: по одной анимации на корову, снизу вверх.
# Имена берутся из имени .blend: Megacow_walk_f.blend даст megacow_walk_f_1, _2 и _3. ANIM и PAIR не используются.
# Все три записаны от одной точки, места нижней коровы: в игре три коровы стоят в одной точке и смотрят в одну
# сторону, а анимации идут одновременно. Путь у них тоже общий, его ведёт нижняя.
# Если верхняя корова в первом или последнем кадре стоит на земле в стороне, у неё свой путь: от своего места до места
# нижней (сборка) или обратно (распад). Поэтому в начале и в конце она стоит в игре прямо под своим телом, без рывка.
# Ключи в сцене не меняются. Берутся кадры от Start до End на таймлайне.
#
# Запуск: сцена с коровой -> вкладка Scripting -> Open -> этот файл -> Run Script.
# Потом в REDkit: импорт .re под именем ANIM и Tools -> Debuggers -> Reload scripts.

# ---------------------------------------------------------------- настройки

ANIM = "cow_counter"     # имя анимации в cow_animation.w2anims

MOVE_BONE = "pelvis"      # какая кость ведёт корову по полу:
                        #   Root    только движение Root, движение таза остаётся в анимации
                        #   pelvis  движение таза вместе с Root: всё, что таз прошёл по полу, пройдёт и корова

# Парная анимация. Если в сцене есть оба этих скелета, то ANIM и MOVE_BONE не используются: одним запуском
# экспортируются обе коровы, а в cow_paths.ws пишется, как они стоят друг относительно друга и когда бросок.
#      скелет: имя анимации в cow_animation.w2anims. Первая бросает, вторая летит
PAIR = {"Cow1": "pair_throw",
        "Cow2": "pair_fly"}

# ----------------------------------------------------------------

import glob
import json
import math
import os
import re
import shutil

import addon_utils
import bpy
from mathutils import Matrix, Vector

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


def pair_cows():
    cows = [bpy.context.scene.objects.get(n) for n in PAIR]
    return cows if all(c and c.type == 'ARMATURE' for c in cows) else None


def body_yaw(cow):
    """Куда смотрит тело, градусы от вперёд влево, в осях скелета."""
    v = cow.pose.bones["spine1"].matrix.translation - cow.pose.bones["pelvis"].matrix.translation
    return math.degrees(math.atan2(-v.x, v.y))


def read_pair(cows, first, last):
    """Взаимное положение коров и моменты броска. Всё находится по самой анимации."""
    scene = bpy.context.scene
    a, b = cows
    near, high = [], []
    for f in range(first, last + 1):
        scene.frame_set(f)
        pa, pb = ([(c.matrix_world @ p.matrix).translation for p in c.pose.bones
                   if p.name not in ("Root", "Trajectory")] for c in cows)
        near.append(min((x - y).length for x in pa for y in pb))
        high.append((b.matrix_world @ b.pose.bones["pelvis"].matrix).translation.z)
        if f == first:
            pelvis = b.pose.bones["pelvis"].matrix.translation.copy()

    top = high.index(max(high))
    floor = min(high[top:])
    land = next(i for i in range(top, len(high)) if high[i] <= floor + 0.05)
    lift = next(i for i in range(len(high)) if high[i] > high[0] + 0.1)
    throw = max((i for i in range(lift, land) if near[i] < 0.3), default=None)
    if throw is None or lift >= land:
        raise RuntimeError("Не нашёл бросок: %s и %s не касаются друг друга" % tuple(PAIR))
    up = next((i for i in range(land, len(high)) if high[i] > high[0] * 0.75), len(high) - 1)

    def heading(m):
        v = m.to_3x3() @ Vector((0.0, 1.0, 0.0))
        return math.degrees(math.atan2(-v.x, v.y))

    def wrap(x):
        return (x + 180.0) % 360.0 - 180.0

    start = heading(a.matrix_world)
    to_b = Matrix.Rotation(math.radians(-start), 3, 'Z') @ (b.matrix_world.translation - a.matrix_world.translation)
    scene.frame_set(first + land)
    fall = (b.matrix_world @ b.pose.bones["pelvis"].matrix).translation - a.matrix_world.translation
    fps = scene.render.fps / scene.render.fps_base
    return {"place": [round(to_b.x, 4), round(to_b.y, 4), round(wrap(heading(b.matrix_world) - start), 2)],
            "aim": round(wrap(math.degrees(math.atan2(-fall.x, fall.y)) - start), 2),
            "pelvis": [round(pelvis.x, 4), round(pelvis.y, 4)],
            "lift": round(lift / fps, 4), "throw": round(throw / fps, 4), "land": round(land / fps, 4),
            "up": round(up / fps, 4)}


def split_pair(cow, first, last, info, flies):
    """Путь коровы в парной анимации и остаток для Root.

    До броска обе коровы для игры стоят на месте: раскрутка целиком остаётся в анимации, поэтому хват не расходится.
    От броска до падения летящая корова догоняет свой меш. После падения коровы поворачиваются туда,
    куда к концу анимации смотрит тело. На вид анимации это не влияет, остаток всё возвращает обратно.
    """
    scene = bpy.context.scene
    fps = scene.render.fps / scene.render.fps_base
    throw, land = round(info["throw"] * fps), round(info["land"] * fps)
    root, lead = cow.pose.bones["Root"], cow.pose.bones["pelvis"]
    scene.frame_set(last)
    end = body_yaw(cow)
    scene.frame_set(first)
    end = (end - body_yaw(cow) + 180.0) % 360.0 - 180.0
    base = lead.matrix.translation.copy()
    frames, rest = [], []
    for i in range(last - first + 1):
        scene.frame_set(first + i)
        t = min(1.0, max(0.0, (i - land) / max(1, last - first - land)))
        yaw = end * t * t * (3.0 - 2.0 * t)
        part = min(1.0, max(0.0, (i - throw) / (land - throw))) if flies else t
        turn = Matrix.Rotation(math.radians(yaw), 4, 'Z')
        place = (lead.matrix.translation - turn @ base) * part
        place.z = 0.0
        frames.append([round(place.x, 4), round(place.y, 4), round(yaw, 2)])
        rest.append((Matrix.Translation(place) @ turn).inverted() @ root.matrix)
    return frames, rest


BEHIND = 0.46       # на столько таз стоящей коровы позади её места в игре, м


def tower_cows():
    """Коровы башни снизу вверх или None. Сидящая узнаётся по соединениям из cow_tower.py"""
    cows = [o for o in bpy.context.scene.objects if o.type == 'ARMATURE' and 'udders' in o.data.bones]
    links = {o: [c.target for c in o.pose.bones["pelvis"].constraints
                 if c.type == 'CHILD_OF' and c.name.startswith("Tower ") and c.target] for o in cows}
    if not any(links.values()):
        return None
    out = [o for o in cows if not links[o]]
    if len(out) != 1:
        raise RuntimeError("Башня должна стоять на одной корове, а сами по себе движутся: " +
                           (", ".join(o.name for o in out) or "ни одной"))
    while len(out) < len(cows):
        more = [o for o in cows if o not in out and any(c in out for c in links[o])]
        if not more:
            raise RuntimeError("Не понял, кто на ком сидит")
        out += sorted(more, key=lambda o: o.name)
    return out


def split_tower(cows, first, last):
    """Для каждой коровы её путь и положение Root и pelvis по кадрам. Путь у всех общий, кроме стоящих в стороне."""
    scene = bpy.context.scene
    frames, rest = split_root(cows[0], first, last)
    out = [[] for _ in cows]
    ends = [[] for _ in cows]
    for i, f in enumerate(range(first, last + 1)):
        scene.frame_set(f)
        low = cows[0].pose.bones["Root"].matrix
        back = rest[i] @ low.inverted() @ cows[0].matrix_world.inverted()       # из сцены в место коровы в игре
        for cow, poses in zip(cows, out):
            root = rest[i] if cow == cows[0] else cow.data.bones["Root"].matrix_local
            poses.append((root.copy(), back @ cow.matrix_world @ cow.pose.bones["pelvis"].matrix))
        if f in (first, last):
            for cow, end in zip(cows, ends):
                end.append(own_place(back @ cow.matrix_world, cow) if cow != cows[0] else None)
    ways = [frames]
    for poses, end in zip(out[1:], ends[1:]):
        ways.append(own_way(frames, poses, *end) if any(end) else frames)
    return ways, out


def own_place(space, cow):
    """Где стоит верхняя корова, если она на земле в стороне от нижней: X вправо, Y вперёд, поворот влево. Иначе None."""
    pelvis = space @ cow.pose.bones["pelvis"].matrix.translation
    v = space @ cow.pose.bones["spine1"].matrix.translation - pelvis
    if pelvis.z > 1.3 or math.hypot(pelvis.x, pelvis.y + BEHIND) < 0.5:
        return None
    yaw = math.atan2(-v.x, v.y)
    return pelvis.x - math.sin(yaw) * BEHIND, pelvis.y + math.cos(yaw) * BEHIND, math.degrees(yaw)


def own_way(frames, poses, start, end):
    """Плавный путь от start до end, None = место нижней коровы. Из поз он вычитается, на вид анимации не влияет."""
    start, end = start or (0.0, 0.0, 0.0), end or (0.0, 0.0, 0.0)
    out, zero = [], None
    for i, (x, y, yaw) in enumerate(frames):
        t = i / (len(frames) - 1)
        t = t * t * (3.0 - 2.0 * t)
        own = [a + (b - a) * t for a, b in zip(start, end)]
        own_m = Matrix.Translation((own[0], own[1], 0.0)) @ Matrix.Rotation(math.radians(own[2]), 4, 'Z')
        low_m = Matrix.Translation((x, y, 0.0)) @ Matrix.Rotation(math.radians(yaw), 4, 'Z')
        poses[i] = (poses[i][0], own_m.inverted() @ poses[i][1])
        if zero is None:
            zero = (low_m @ own_m).inverted()
        place = (zero @ low_m @ own_m).translation
        out.append([round(place.x, 4), round(place.y, 4), round(yaw + own[2] - start[2], 2)])
    return out


def export_re(cow, first, last, rest, file, pelvis=None):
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
    lead = cow.pose.bones["pelvis"]
    muted = [c for c in lead.constraints if pelvis and not c.mute]
    try:
        for c in muted:                     # соединения башни уже посчитаны в pelvis
            c.mute = True
        for c in list(temp.fcurves):
            if (c.data_path.startswith('pose.bones["Root"].') and not c.data_path.endswith('scale')
                    or pelvis and c.data_path.startswith('pose.bones["pelvis"].')):
                temp.fcurves.remove(c)
        cow.animation_data.action = temp
        turn = {'QUATERNION': 'rotation_quaternion', 'AXIS_ANGLE': 'rotation_axis_angle'}.get(
            root.rotation_mode, 'rotation_euler')
        for f, m in zip(range(first, last + 1), rest):
            scene.frame_set(f)
            root.matrix = m
            root.keyframe_insert('location', frame=f)
            root.keyframe_insert(turn, frame=f)
            if pelvis:
                layer.update()
                lead.matrix = pelvis[f - first]
                for p in ('location', turn, 'scale'):
                    lead.keyframe_insert(p, frame=f)

        # плагин берёт первый выделенный скелет, поэтому Геральт должен быть снят с выделения
        bpy.ops.object.select_all(action='DESELECT')
        cow.select_set(True)
        layer.objects.active = cow
        bpy.ops.export_animset.re('EXEC_DEFAULT', filepath=file, anim_length=(last - first) / fps,
                                  reset_bone_roll=False, create_root_bone=False,
                                  rotate_imported_object=False)
    finally:
        for c in muted:
            c.mute = False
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


PART = 200          # кадров в одной функции


def write_parts(kind, arg, name, lines):
    """Кадры одной анимации отдельными функциями. Большую функцию движок не выдерживает: REDkit падает при загрузке скриптов."""
    calls, out = [], []
    for i in range(0, len(lines), PART):
        func = "CowRage%s_%s_%d" % (kind, re.sub(r"\W", "_", name), i // PART)
        calls.append("\t\t%s( %s );" % (func, arg))
        out += ["", "function %s( out %s : array< %s > )" % (func, arg, "float" if arg == "moves" else "Vector"), "{"]
        out += lines[i:i + PART] + ["}"]
    return calls, out


def write_script():
    parts = []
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
        calls, funcs = write_parts("Path", "path", name,
                                   ["\tpath.PushBack( Vector( %.4ff, %.4ff, %.2ff ) );" % tuple(v) for v in data["frames"]])
        out += calls
        parts += funcs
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
            calls, funcs = write_parts("Scale", "scales", name,
                                       ["\tscales.PushBack( Vector( %.4ff, %.4ff, %.4ff ) );" % tuple(v) for v in data["udders"]])
            out += calls
            parts += funcs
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
            calls, funcs = write_parts("Move", "moves", name, ["\tmoves.PushBack( %.4ff );" % v for v in data["udder_move"]])
            out += calls
            parts += funcs
            out += ["\t}"]
    out += ["}", "",
            "// The attack of two cows. The second one relative to the first at the start: X = meters to the right, Y = meters",
            "// forward, Z = turn to the left in degrees. aim = where it is thrown, degrees to the left of the first cow's front.",
            "// pelvis = its pelvis relative to the cow. Seconds: off the ground, thrown, on the ground, on its feet again.",
            "function CowRagePairInfo( animation : name, out place : Vector, out aim : float, out pelvis : Vector,",
            "\tout lift : float, out thrown : float, out land : float, out up : float ) : bool", "{"]
    for file in sorted(glob.glob(os.path.join(PATHS, "*.json"))):
        name = os.path.splitext(os.path.basename(file))[0]
        with open(file, encoding="utf-8") as f:
            p = json.load(f).get("pair")
        if p:
            out += ["\tif ( animation == '%s' )" % name, "\t{",
                    "\t\tplace = Vector( %.4ff, %.4ff, %.2ff );" % tuple(p["place"]),
                    "\t\taim = %.2ff;" % p["aim"],
                    "\t\tpelvis = Vector( %.4ff, %.4ff, 0.0f );" % tuple(p["pelvis"])]
            out += ["\t\t%s = %.4ff;" % (k, p[j]) for k, j in
                    (("lift", "lift"), ("thrown", "throw"), ("land", "land"), ("up", "up"))]
            out += ["\t\treturn true;", "\t}"]
    out += ["\treturn false;", "}"] + parts + [""]
    with open(SCRIPT, "w", encoding="utf-8-sig", newline="\r\n") as f:
        f.write("\n".join(out))


def remove_temp(temp):
    for f in glob.glob(glob.escape(temp) + "*.re"):
        os.remove(f)


def main():
    if MOVE_BONE not in ("Root", "pelvis"):
        raise RuntimeError('MOVE_BONE может быть только "Root" или "pelvis"')
    scene = bpy.context.scene
    first, last = scene.frame_start, scene.frame_end
    if last <= first:
        raise RuntimeError("На таймлайне меньше двух кадров")

    current = scene.frame_current
    os.makedirs(RE_FOLDER, exist_ok=True)
    os.makedirs(PATHS, exist_ok=True)
    free = shutil.disk_usage(RE_FOLDER).free / 1048576
    if free < FREE_MB:
        raise RuntimeError("На диске почти нет места: свободно %.0f МБ" % free)

    lines = []
    tower = tower_cows()
    pair = None if tower else pair_cows()
    try:
        if tower:
            name = os.path.splitext(os.path.basename(bpy.data.filepath))[0].lower()
            if not name:
                raise RuntimeError("Сначала сохрани сцену: из имени файла берётся имя анимации")
            ways, poses = split_tower(tower, first, last)
            for i, cow in enumerate(tower):
                report = export_cow(cow, "%s_%d" % (name, i + 1), first, last, None, False, (ways[i], poses[i]))
                lines += ["%s -> %s" % (cow.name, report[0])] + report[1:]
        elif pair:
            info = read_pair(pair, first, last)
            for i, cow in enumerate(pair):
                lines += export_cow(cow, PAIR[cow.name], first, last, info, i == 1)
            lines += ["Событие броска в игре: около %.2f с, падения: %.2f с, оба в %s" % (
                info["throw"], info["land"], PAIR[pair[1].name])]
        else:
            lines += export_cow(find_cow(), ANIM, first, last, None, False)
    finally:
        scene.frame_set(current)
    write_script()

    print("\n".join(lines))
    if not bpy.app.background:
        def draw(self, context):
            for line in lines:
                self.layout.label(text=line)
        bpy.context.window_manager.popup_menu(draw, title="Экспорт готов", icon='INFO')


def export_cow(cow, anim, first, last, pair, flies, tower=None):
    """Анимация одной коровы и её путь. Возвращает строки отчёта."""
    if not re.fullmatch(r"[A-Za-z0-9_]+", anim):
        raise RuntimeError("В имени анимации можно только латинские буквы, цифры и _")
    if not (cow.animation_data and cow.animation_data.action):
        raise RuntimeError("У коровы нет анимации: " + cow.name)
    scene = bpy.context.scene
    file = os.path.join(RE_FOLDER, anim + ".re")

    # Плагин не сообщает, что файл не записался, а молча берёт другое имя с "_new". Поэтому он пишет
    # во временный файл, и готовая анимация заменяется только после удачного экспорта.
    temp = os.path.join(RE_FOLDER, anim + "_export_temp")
    try:
        remove_temp(temp)
        pelvis = None
        if tower:
            frames, rest = tower[0], [p[0] for p in tower[1]]
            pelvis = [p[1] for p in tower[1]]
        elif pair:
            frames, rest = split_pair(cow, first, last, pair, flies)
        else:
            frames, rest = split_root(cow, first, last)
        scales = read_scales(cow, first, last)
        udders = [[round(c, 4) for c in v] for v in scales.pop("udders", [])]
        move = read_move(cow, first, last)
        export_re(cow, first, last, rest, temp + ".re", pelvis)
        if not os.path.isfile(temp + ".re") or os.path.getsize(temp + ".re") < 1000:
            raise RuntimeError("Анимация не записалась в папку " + RE_FOLDER)
        write_scales(temp + ".re", scales)
        os.replace(temp + ".re", file)
    finally:
        remove_temp(temp)

    data = {"fps": scene.render.fps / scene.render.fps_base, "frames": frames, "udders": udders, "udder_move": move}
    if pair and not flies:
        data["pair"] = pair
    with open(os.path.join(PATHS, anim + ".json"), "w", encoding="utf-8") as f:
        json.dump(data, f)

    x, y, yaw = frames[-1]
    lines = ["%s: кадры %d-%d, в конце вперёд %.2f м, вправо %.2f м, поворот %.0f°" % (
        anim, first, last, y, x, yaw)]
    if all(v == [0, 0, 0] for v in frames):
        lines.append("Корова не двигается: у %s нет сдвига по полу" % ("pelvis" if pair else MOVE_BONE))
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
    return lines


main()
