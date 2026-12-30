# Башня из коров: кто на ком сидит, с какого кадра и по какой.
#
# Таз сидящей коровы (MOVE_BONE) едет за выбранной костью той, на ком она сидит: наклон нижней ведёт всех, кто выше.
# В момент посадки и снятия корова остаётся на месте, рывка нет.
# Внутри это обычный констрейнт Child Of на кости таза, влияние которого включается и выключается ключами.
#
# Запуск: вкладка Scripting -> Open -> этот файл -> Run Script. В 3D-виде появится панель: клавиша N, вкладка "Коровы".
# После перезапуска Blender скрипт нужно запустить снова. Уже сделанные соединения работают и без него.
#
# Посадить: встать на нужный кадр, нажать в списке на корову, потом на ту, на кого её посадить.
# Снять:    встать на нужный кадр и нажать крестик. На кадре, где посадка начинается, она удаляется целиком.
# Выделение и режим (Object или Pose) не важны. Всё действует с текущего кадра и дальше.
# Если движение нижней коровы изменилось и на стыке появился рывок, встань на кадр стыка и повтори то же действие:
# посади на ту же корову или сними ещё раз. Стык пересчитается.
#
# Вставить анимацию из файла с другой коровой: раздел "Вставить анимацию". Берётся сохранённый .blend из той же папки,
# его кадры от Start до End ложатся в выбранную корову с текущего кадра. Старые ключи этих костей на этих кадрах заменяются.
# Посадки сохраняются. Таз сидящей коровы поворачивается от той позы, в которой она сидит, а сдвигается, только если
# снять галочку "Таз на месте".

# ---------------------------------------------------------------- настройки

MOVE_BONE = "pelvis"      # какая кость сидящей коровы едет за нижней
COW_BONE = "udders"       # коровой считается скелет, где есть эта кость: так в список не попадает Геральт

# К какой кости нижней коровы крепить. Первая выбрана по умолчанию, поменять можно в панели
LEGS = ("thigh", "shin", "horse", "toe")      # части имён костей ног, для "Без ног"
SEATS = ["spine3", "neck1", "neck2", "head", "spine2", "spine1", "pelvis"]

# ----------------------------------------------------------------

import os

import bpy
from mathutils import Matrix, Quaternion, Vector

PREFIX = "Tower "


def path(con):
    return 'pose.bones["%s"].constraints["%s"].influence' % (MOVE_BONE, con.name)


def curve(obj, con):
    ad = obj.animation_data
    return ad.action.fcurves.find(path(con)) if ad and ad.action else None


def value(obj, con, frame):
    c = curve(obj, con)
    return c.evaluate(frame) if c else con.influence


def tower(obj):
    return [c for c in obj.pose.bones[MOVE_BONE].constraints if c.type == 'CHILD_OF' and c.name.startswith(PREFIX)]


def starts(obj, con, frame):
    return value(obj, con, frame) > 0.5 and (value(obj, con, frame - 1) < 0.5 or frame <= bpy.context.scene.frame_start)


def dead(obj, con):
    """Соединение, которое нигде не действует: например, его ключи удалили на таймлайне"""
    c = curve(obj, con)
    return not con.target or (max(k.co.y for k in c.keyframe_points) if c and len(c.keyframe_points) else con.influence) < 0.5


def drop(obj, con):
    """Удаляет соединение вместе с его ключами"""
    c = curve(obj, con)
    if c:
        obj.animation_data.action.fcurves.remove(c)
    obj.pose.bones[MOVE_BONE].constraints.remove(con)


def rides(obj, other):
    """obj хоть когда-нибудь сидит на other, прямо или через других"""
    seen, todo = set(), [obj]
    while todo:
        o = todo.pop()
        if o == other:
            return True
        if o is None or o.name in seen:
            continue
        seen.add(o.name)
        todo += [c.target for c in tower(o) if not dead(o, c)]
    return False


def key_influence(obj, con, frame, val):
    con.influence = val
    con.keyframe_insert("influence", frame=frame)
    for k in curve(obj, con).keyframe_points:
        k.interpolation = 'CONSTANT'


def pose_paths(pb):
    rot = {'QUATERNION': "rotation_quaternion", 'AXIS_ANGLE': "rotation_axis_angle"}.get(pb.rotation_mode, "rotation_euler")
    return ["location", rot, "scale"]


def uncycle(obj, pb, frame):
    """Убирает Cycles с кривых кости: после новых ключей он вернул бы её на старое место.
    Движение, которое цикл давал до этого кадра, записывается ключами"""
    for p in pose_paths(pb):
        for c in obj.animation_data.action.fcurves:
            cycles = [m for m in c.modifiers if m.type == 'CYCLES']
            if not cycles or c.data_path != 'pose.bones["%s"].%s' % (pb.name, p):
                continue
            keys = c.keyframe_points
            made = []
            if len(keys) > 1:
                first, last = round(keys[0].co.x), round(keys[-1].co.x)
                begin = min(first, bpy.context.scene.frame_start)
                made = [(f, c.evaluate(f)) for f in [*range(begin, first), *range(last + 1, frame + 1)]]
                for k in keys:
                    k.handle_left_type = k.handle_right_type = 'FREE'
            for m in cycles:
                c.modifiers.remove(m)
            for f, v in made:
                keys.insert(f, v).interpolation = 'LINEAR'
            c.update()


def hold_pose(obj, pb, frame):
    """Таз замирает на своих ключах после этого кадра, движение до него не меняется"""
    uncycle(obj, pb, frame)
    for p in pose_paths(pb):
        name = 'pose.bones["%s"].%s' % (pb.name, p)
        curves = [c for c in obj.animation_data.action.fcurves if c.data_path == name]
        if not curves:
            pb.keyframe_insert(p, frame=frame, group=pb.name)
            curves = [c for c in obj.animation_data.action.fcurves if c.data_path == name]
        for c in curves:
            keys = c.keyframe_points
            before = [k for k in keys if k.co.x < frame + 0.5]
            if not before or before[-1].interpolation != 'CONSTANT' and before[-1].co.x < frame - 0.5:
                # отдельный ключ, а не Constant на прежнем: иначе Constant получали бы и ключи, поставленные между ними
                v = c.evaluate(frame)
                for k in keys:
                    k.handle_left_type = k.handle_right_type = 'FREE'
                if before and len(before) == len(keys) and c.extrapolation == 'CONSTANT':
                    x, y = before[-1].co
                    before[-1].handle_right = (x + (frame - x) / 3.0, y)
                keys.insert(frame, v)
                before = [k for k in keys if k.co.x < frame + 0.5]
            before[-1].interpolation = 'CONSTANT'
            c.update()


def key_pose(obj, pb, frame):
    """Новый ключ Blender делает того же типа, что и предыдущий, а перед ним стоит Constant из hold_pose. Без замены на Bezier
    Constant перешёл бы и на все ключи, которые поставят дальше. Тип ключа, который уже был на этом кадре, не меняется"""
    names = ['pose.bones["%s"].%s' % (pb.name, p) for p in pose_paths(pb)]

    def keys():
        return {(c.data_path, c.array_index): k for c in obj.animation_data.action.fcurves if c.data_path in names
                for k in c.keyframe_points if abs(k.co.x - frame) < 0.01}

    was = set(keys())
    for p in pose_paths(pb):
        pb.keyframe_insert(p, frame=frame, group=pb.name)
    for name, k in keys().items():
        if name not in was:
            k.interpolation = 'BEZIER'


def refresh(scene, frame):
    scene.frame_set(frame)
    bpy.context.view_layer.update()


def carrier(obj, frame):
    """Соединение, которое действует на этом кадре"""
    return next((c for c in tower(obj) if c.target and value(obj, c, frame) > 0.5), None)


def release(scene, cow):
    """Корова движется сама с текущего кадра. Возвращает True, если что-то изменилось"""
    f = scene.frame_current
    first = [c for c in tower(cow) if starts(cow, c, f)]
    for c in first:
        drop(cow, c)

    pb = cow.pose.bones[MOVE_BONE]
    con = carrier(cow, f - 1)
    if con is None:
        refresh(scene, f)
        return bool(first)

    if value(cow, con, f) < 0.5:            # уже снята на этом кадре, пересчитать стык
        refresh(scene, f - 1)
        basis = pb.matrix_basis.copy()
        refresh(scene, f)
        pb.matrix_basis = basis
        con.influence = 1.0
        bpy.context.view_layer.update()
        world = pb.matrix.copy()
    else:
        refresh(scene, f)
        world = pb.matrix.copy()
        refresh(scene, f - 1)
        hold_pose(cow, pb, f - 1)
        refresh(scene, f)

    key_influence(cow, con, f, 0.0)
    refresh(scene, f)
    pb.matrix = world
    key_pose(cow, pb, f)
    refresh(scene, f)
    return True


def why_not(scene, cow, lower):
    """Почему cow нельзя посадить на lower. None, если можно"""
    f = scene.frame_current
    if cow == lower:
        return "Корова не может сидеть сама на себе"
    # Встречная посадка с этого же кадра не мешает: она заменится. С другого кадра Blender не разрешит даже по очереди
    for c in tower(lower):
        if dead(lower, c):
            continue
        if c.target == cow and not starts(lower, c, f):
            return "%s сидит на %s в другой части анимации: сначала убери ту посадку" % (lower.name, cow.name)
        if c.target != cow and rides(c.target, cow):
            return "%s сидит на %s через %s" % (lower.name, cow.name, c.target.name)
    return None


def seat(scene, cow, lower, bone):
    """Сажает cow на lower с текущего кадра. Возвращает текст ошибки или None"""
    f = scene.frame_current
    error = why_not(scene, cow, lower)
    if error:
        return error
    for o in cows(scene):
        for c in [c for c in tower(o) if dead(o, c)]:
            drop(o, c)
    for c in [c for c in tower(lower) if c.target == cow]:
        drop(lower, c)
    for c in [c for c in tower(cow) if starts(cow, c, f) and not curve(cow, c)]:
        drop(cow, c)                        # ключи удалили, а влияние осталось: сделать заново

    con = next((c for c in tower(cow) if starts(cow, c, f)), None)
    if con is None:
        now = carrier(cow, f)
        if now and now.target == lower and now.subtarget == bone:
            return "%s уже сидит на %s, кость %s" % (cow.name, lower.name, bone)
        if carrier(cow, f - 1):             # пересаживается с другой коровы или кости
            release(scene, cow)
        con = cow.pose.bones[MOVE_BONE].constraints.new('CHILD_OF')
        con.name = "%s%s %d" % (PREFIX, lower.name, f)
        con.target_space = 'WORLD'
        con.owner_space = 'WORLD'           # по умолчанию у костей другое, корова прыгнула бы в сторону
        key_influence(cow, con, f - 1, 0.0)
        key_influence(cow, con, f, 1.0)
    elif carrier(cow, f - 1) not in (None, con):    # на этом кадре уже была пересадка: пересчитать, где корова стоит
        key_influence(cow, con, f, 0.0)
        release(scene, cow)
        key_influence(cow, con, f, 1.0)
    con.target = lower
    con.subtarget = bone
    refresh(scene, f)
    con.inverse_matrix = (lower.matrix_world @ lower.pose.bones[bone].matrix).inverted()
    refresh(scene, f)
    return None


def cows(scene):
    return sorted((o for o in scene.objects if o.type == 'ARMATURE' and MOVE_BONE in o.pose.bones
                   and COW_BONE in o.pose.bones), key=lambda o: o.name)


def tree(scene):
    """[(корова, глубина, соединение)] на текущем кадре: сидящие идут сразу под той, на ком сидят"""
    f = scene.frame_current
    links = {o: carrier(o, f) for o in cows(scene)}
    out = []

    def add(o, depth):
        out.append((o, depth, links[o]))
        for r in links:
            if links[r] and links[r].target == o:
                add(r, depth + 1)

    for o in links:
        if not links[o] or links[o].target not in links:
            add(o, 0)
    return out


def spans(obj):
    """[(первый кадр, последний или None, соединение)]"""
    out = []
    for con in tower(obj):
        c = curve(obj, con)
        if dead(obj, con):
            continue
        if not c:                           # ключей нет, действует всегда
            out.append((bpy.context.scene.frame_start, None, con))
            continue
        start = None
        for k in c.keyframe_points:
            if k.co.y > 0.5 and start is None:
                start = round(k.co.x)
            elif k.co.y < 0.5 and start is not None:
                out.append((start, round(k.co.x) - 1, con))
                start = None
        if start is not None:
            out.append((start, None, con))
    return sorted(out, key=lambda s: s[0])


# ---------------------------------------------------------------- вставка анимации из другого файла

CHANNELS = (("location", 3, 0.0), ("rotation_quaternion", 4, None), ("scale", 3, 1.0))


def folder():
    return os.path.dirname(bpy.data.filepath)


def read_clips(file):
    """{имя коровы: клип}. Файл подключается только на время чтения.
    Клип: first, last, bones[кость][канал] = [кривая на каждую ось], кривая: [(x, y, левая ручка, правая, интерполяция, типы ручек)]"""
    with bpy.data.libraries.load(os.path.join(folder(), file), link=True) as (src, dst):
        dst.scenes = src.scenes[:1]
    scene = dst.scenes[0]
    lib = scene.library
    try:
        return {o.name: read_clip(scene, o) for o in cows(scene)}
    finally:
        bpy.data.libraries.remove(lib)


def read_clip(scene, cow):
    first, last = scene.frame_start, scene.frame_end
    ad = cow.animation_data
    curves = {(c.data_path, c.array_index): c for c in ad.action.fcurves} if ad and ad.action else {}
    bones = {}
    for pb in cow.pose.bones:
        if pb.rotation_mode != 'QUATERNION':
            raise RuntimeError("%s: у кости %s вращение не в кватернионах" % (cow.name, pb.name))
        bones[pb.name] = {}
        for ch, n, _ in CHANNELS:
            bones[pb.name][ch] = [read_curve(curves.get(('pose.bones["%s"].%s' % (pb.name, ch), i)),
                                             getattr(pb, ch)[i], first, last) for i in range(n)]
    return {"first": first, "last": last, "bones": bones}


def flat(x, y, mode='BEZIER'):
    return (x, y, (x - 1.0, y), (x + 1.0, y), mode, ('FREE', 'FREE'))


def read_curve(c, still, first, last):
    if c is None or not len(c.keyframe_points):
        return [flat(first, still)]
    keys = [(k.co.x, k.co.y, tuple(k.handle_left), tuple(k.handle_right), k.interpolation,
             (k.handle_left_type, k.handle_right_type)) for k in c.keyframe_points if first <= k.co.x <= last]
    if len(c.keyframe_points) == 1:
        return [flat(first, c.keyframe_points[0].co.y)]
    looped = any(m.type == 'CYCLES' and not m.mute for m in c.modifiers)
    begin, end = c.keyframe_points[0].co.x, c.keyframe_points[-1].co.x
    if looped and (begin > first or end < last):        # цикл короче клипа: дальше по ключу на кадр
        return [flat(f, c.evaluate(f), 'LINEAR') for f in range(first, last + 1)]
    if not keys or keys[0][0] > first:
        keys.insert(0, flat(first, c.evaluate(first)))
    if keys[-1][0] < last:
        keys.append(flat(last, c.evaluate(last)))
    return keys


def moves(axes):
    return any(max(k[1] for k in a) - min(k[1] for k in a) > 1e-5 for a in axes)


class Evaluator:
    """Считает кости клипа по кадрам через временный Action, чтобы получить ровно то же, что в файле"""

    def __init__(self, clip, names):
        self.action = bpy.data.actions.new("cow_paste_temp")
        self.curves = {}
        for n in names:
            for ch, count, _ in CHANNELS:
                for i in range(count):
                    c = self.action.fcurves.new('pose.bones["%s"].%s' % (n, ch), index=i)
                    put(c, clip["bones"][n][ch][i])
                    self.curves[n, ch, i] = c

    def basis(self, name, f):
        v = {ch: [self.curves[name, ch, i].evaluate(f) for i in range(n)] for ch, n, _ in CHANNELS}
        return Matrix.LocRotScale(Vector(v["location"]), Quaternion(v["rotation_quaternion"]).normalized(), Vector(v["scale"]))

    def close(self):
        bpy.data.actions.remove(self.action)


def put(c, keys):
    for x, y, hl, hr, mode, types in keys:
        k = c.keyframe_points.insert(x, y, options={'FAST'})
        k.interpolation = mode
        k.handle_left_type, k.handle_right_type = types
        k.handle_left, k.handle_right = hl, hr
    c.update()
    # Автоматические ручки Blender считает по всей кривой, рядом с чужими ключами они выходят другими. Тогда закрепляем
    at = {round(k.co.x, 3): k for k in c.keyframe_points}
    if any(abs(a - b) > 1e-5 for x, _, hl, hr, _, _ in keys for a, b in
           zip((*at[round(x, 3)].handle_left, *at[round(x, 3)].handle_right), (*hl, *hr))):
        for x, y, hl, hr, mode, types in keys:
            k = at[round(x, 3)]
            k.handle_left_type = k.handle_right_type = 'FREE'
            k.handle_left, k.handle_right = hl, hr
        c.update()


def moved(axes, m):
    """Линейно преобразует кривые канала вместе с ручками. None, если ключи осей стоят на разных кадрах"""
    n = len(axes)
    if len({len(a) for a in axes}) > 1 or any(abs(a[j][0] - axes[0][j][0]) > 1e-4 for a in axes for j in range(len(axes[0]))):
        return None
    out = [[] for _ in range(n)]
    for j in range(len(axes[0])):
        ks = [a[j] for a in axes]
        if len({k[4] for k in ks}) > 1 or any(abs(k[s][0] - ks[0][s][0]) > 0.02 for k in ks for s in (2, 3)):
            return None
        y, hl, hr = m([k[1] for k in ks]), m([k[2][1] for k in ks]), m([k[3][1] for k in ks])
        for i in range(n):
            out[i].append((ks[i][0], y[i], (ks[i][2][0], hl[i]), (ks[i][3][0], hr[i]), ks[i][4], ('FREE', 'FREE')))
    return out


def carried(clip, name, left, varies):
    """Кривые кости name, умноженной слева на left(кадр). varies: left меняется по кадрам"""
    src = clip["bones"][name]
    if not varies:
        m = left(clip["first"])
        q, loc = m.to_quaternion(), m.to_translation()
        a = moved(src["location"], lambda v: q @ Vector(v) + loc)
        b = moved(src["rotation_quaternion"], lambda v: q @ Quaternion(v))
        if a and b:
            return {"location": a, "rotation_quaternion": b, "scale": src["scale"]}
    ev = Evaluator(clip, [name])
    out = {ch: [[] for _ in range(n)] for ch, n, _ in CHANNELS}
    prev = None
    for f in range(clip["first"], clip["last"] + 1):
        loc, q, sc = (left(f) @ ev.basis(name, f)).decompose()
        if prev and prev.dot(q) < 0.0:
            q.negate()
        prev = q.copy()
        for ch, v in (("location", loc), ("rotation_quaternion", q), ("scale", sc)):
            for i, x in enumerate(v):
                out[ch][i].append(flat(f, x, 'LINEAR'))
    ev.close()
    return out


def switches(cow):
    """Кадры, где корова садится или её снимают"""
    out = set()
    for start, end, _ in spans(cow):
        out.add(start)
        if end is not None:
            out.add(end + 1)
    return out


def paste(scene, cow, clip, bones, blend, here, stay):
    """Вставляет клип с текущего кадра. Возвращает (последний кадр, замечания)"""
    f = scene.frame_current
    shift = f - clip["first"]
    end = clip["last"] + shift
    notes = []
    refresh(scene, f)
    if not cow.animation_data:
        cow.animation_data_create()
    if not cow.animation_data.action:
        cow.animation_data.action = bpy.data.actions.new(cow.name)

    data = {n: clip["bones"][n] for n in bones if n in clip["bones"]}
    seated = carrier(cow, f)
    root = cow.data.bones[MOVE_BONE].parent
    rest = root.matrix_local
    rel = rest.inverted() @ cow.data.bones[MOVE_BONE].matrix_local
    ev = Evaluator(clip, [root.name, MOVE_BONE])
    first = rest @ ev.basis(root.name, clip["first"]) @ rel @ ev.basis(MOVE_BONE, clip["first"])
    if seated:
        data.pop(root.name, None)
        if MOVE_BONE in data:
            seat_pose = cow.pose.bones[MOVE_BONE].matrix_basis.copy()
            back = seat_pose @ first.inverted() @ rest
            still = not any(moves(clip["bones"][root.name][ch]) for ch, _, _ in CHANNELS)
            data[MOVE_BONE] = carried(clip, MOVE_BONE, lambda x: back @ ev.basis(root.name, x) @ rel, not still)
            if stay:
                data[MOVE_BONE]["location"] = [[flat(clip["first"], v)] for v in seat_pose.to_translation()]
    elif here and root.name in data:
        now = cow.pose.bones[MOVE_BONE].matrix
        spine = cow.data.bones[MOVE_BONE].matrix_local.inverted().to_3x3() @ Vector((0.0, -1.0, 0.0))
        a, b = first.to_3x3() @ spine, now.to_3x3() @ spine
        turn = Matrix.Rotation(b.to_2d().angle_signed(a.to_2d(), 0.0), 4, 'Z')
        move = now.translation - turn @ first.translation
        move.z = 0.0
        place = rest.inverted() @ Matrix.Translation(move) @ turn @ rest
        data[root.name] = carried(clip, root.name, lambda x: place, False)
    ev.close()

    edges = switches(cow)
    stop = min((x for x in edges if f < x <= end), default=None)
    if stop is not None and (MOVE_BONE in data or root.name in data):
        notes.append("на кадре %d меняется посадка, таз вставлен только до него" % stop)

    action = cow.animation_data.action
    for name, channels in data.items():
        pb = cow.pose.bones[name]
        body = name in (MOVE_BONE, root.name)
        hold = max(1, blend)
        if body and (seated or any(f - hold < x <= f for x in edges)):
            hold = 1
        until = stop - 1 if body and stop is not None else end
        uncycle(cow, pb, f)
        for ch, n, default in CHANNELS:
            path = 'pose.bones["%s"].%s' % (name, ch)
            cs = [action.fcurves.find(path, index=i) or action.fcurves.new(path, index=i, action_group=name) for i in range(n)]
            old = [c.evaluate(f - hold) if len(c.keyframe_points) else None for c in cs]
            keys = channels[ch]
            if ch == "rotation_quaternion" and None not in old:
                if sum(a * k[0][1] for a, k in zip(old, keys)) < 0.0:       # иначе переход пошёл бы длинным путём
                    keys = [[(x, -y, (l[0], -l[1]), (h[0], -h[1]), m, t) for x, y, l, h, m, t in axis] for axis in keys]
            for c, axis, was in zip(cs, keys, old):
                write(c, axis, shift, f, until, end, hold, was, scene.frame_start, body and hold == 1)

    refresh(scene, f)
    late = sorted({x for o in cows(scene) if o != cow and rides(o, cow) for x in switches(o) if f < x})
    if late:
        notes.append("проверь стыки у тех, кто сидит выше, на кадрах " + ", ".join(map(str, late)))
    return end, notes


def write(c, keys, shift, f, until, end, hold, was, start, freeze):
    """Кладёт ключи клипа в кривую с кадра f. До кадра f - hold прежнее движение не меняется"""
    points = c.keyframe_points
    if was is not None and f > start:
        for k in points:
            k.handle_left_type = k.handle_right_type = 'FREE'
        k = points.insert(f - hold, was)
        k.handle_left_type = k.handle_right_type = 'FREE'
    for k in reversed([k for k in points if f - hold + 0.01 < k.co.x < until + 0.99]):
        points.remove(k, fast=True)
    c.update()
    new = [(x + shift, y, (l[0] + shift, l[1]), (h[0] + shift, h[1]), m, t) for x, y, l, h, m, t in keys]
    if until < end:                         # клип обрывается на смене посадки
        temp = bpy.data.actions.new("cow_paste_temp")
        cut = temp.fcurves.new("x")
        put(cut, new)
        new = [k for k in new if k[0] < until] + [flat(until, cut.evaluate(until))]
        bpy.data.actions.remove(temp)
    if new[-1][0] < until and any(k.co.x > until for k in points):      # дальше есть старые ключи
        new.append(flat(until, new[-1][1]))
    x, y, l, h, m, t = new[0]
    new[0] = (x, y, (x - hold / 3.0, y), h, m, ('FREE', t[1] if t[1] == 'VECTOR' else 'FREE'))
    x, y, l, h, m, t = new[-1]
    new[-1] = (x, y, l, (x + 1.0, y), 'CONSTANT' if until < end else m, ('FREE', 'FREE'))
    put(c, new)
    if was is not None and f > start:
        k = next(k for k in points if abs(k.co.x - (f - hold)) < 0.01)
        k.interpolation = 'CONSTANT' if freeze else 'BEZIER'
        k.handle_right = (f - hold + hold / 3.0, was)
        c.update()


class CowOperator:
    bl_options = {'REGISTER', 'UNDO'}
    cow: bpy.props.StringProperty(options={'HIDDEN', 'SKIP_SAVE'})

    def find(self, context, name):
        return next((o for o in cows(context.scene) if o.name == name), None)


class COW_OT_pick(CowOperator, bpy.types.Operator):
    bl_idname = "cow.tower_pick"
    bl_label = "Пересадить"
    bl_description = "Выбрать эту корову, потом нажать на ту, на кого её посадить. Повторное нажатие отменяет"
    bl_options = {'INTERNAL'}

    def execute(self, context):
        wm = context.window_manager
        wm.cow_tower_pick = "" if wm.cow_tower_pick == self.cow else self.cow
        return {'FINISHED'}


class COW_OT_seat(CowOperator, bpy.types.Operator):
    bl_idname = "cow.tower_seat"
    bl_label = "Посадить сюда"
    lower: bpy.props.StringProperty(options={'HIDDEN', 'SKIP_SAVE'})

    @classmethod
    def description(cls, context, p):
        cow, lower = context.scene.objects.get(p.cow), context.scene.objects.get(p.lower)
        error = why_not(context.scene, cow, lower) if cow and lower else None
        return "Нельзя: " + error if error else "%s сядет на %s с кадра %d" % (p.cow, p.lower, context.scene.frame_current)

    def execute(self, context):
        cow, lower = self.find(context, self.cow), self.find(context, self.lower)
        if not cow or not lower:
            return {'CANCELLED'}
        error = seat(context.scene, cow, lower, context.scene.cow_tower_seat)
        if error:
            self.report({'ERROR'}, error)
            return {'CANCELLED'}
        context.window_manager.cow_tower_pick = ""
        self.report({'INFO'}, "%s сидит на %s с кадра %d" % (cow.name, lower.name, context.scene.frame_current))
        return {'FINISHED'}


class COW_OT_release(CowOperator, bpy.types.Operator):
    bl_idname = "cow.tower_release"
    bl_label = "Снять"

    @classmethod
    def description(cls, context, p):
        return "%s движется сама с кадра %d" % (p.cow, context.scene.frame_current)

    def execute(self, context):
        cow = self.find(context, self.cow)
        if not cow:
            return {'CANCELLED'}
        context.window_manager.cow_tower_pick = ""
        if not release(context.scene, cow):
            self.report({'INFO'}, "%s и так движется сама" % cow.name)
            return {'CANCELLED'}
        self.report({'INFO'}, "%s движется сама с кадра %d" % (cow.name, context.scene.frame_current))
        return {'FINISHED'}


class COW_OT_frame(bpy.types.Operator):
    bl_idname = "cow.tower_frame"
    bl_label = "Перейти к кадру"
    bl_description = "Перейти к кадру, где начинается эта посадка"
    bl_options = {'INTERNAL'}
    frame: bpy.props.IntProperty(options={'HIDDEN', 'SKIP_SAVE'})

    def execute(self, context):
        context.scene.frame_set(self.frame)
        return {'FINISHED'}


KEPT = {}


def items(names, empty="", ask=False):
    """Пункты списка. Blender не хранит их строки сам, поэтому один и тот же список живёт до закрытия"""
    key = (ask, *names)
    if key not in KEPT:
        first = [('NONE', empty, "", 0)] if ask or not names else []
        KEPT[key] = first + [(n, n[:-6] if n.endswith(".blend") else n, "", i) for i, n in enumerate(names, len(first))]
    return KEPT[key]


def file_items(self, context):
    here = os.path.basename(bpy.data.filepath)
    names = sorted(n for n in os.listdir(folder()) if n.endswith(".blend") and n != here) if folder() else []
    return items(names, "выбери файл", ask=True)


def cow_items(self, context):
    return items([o.name for o in cows(context.scene)], "нет коров")


def from_items(self, context):
    return items([n for n in context.window_manager.cow_paste_names.split("\n") if n], "нет коров")


def file_chosen(self, context):
    """Запоминает, какие коровы есть в выбранном файле"""
    names = []
    if self.cow_paste_file != 'NONE':
        try:
            names = list(read_clips(self.cow_paste_file))
        except (OSError, RuntimeError) as e:
            print("Башня из коров:", e)     # ошибку покажет кнопка "Вставить"
    context.window_manager.cow_paste_names = "\n".join(names)
    if names:
        self.cow_paste_from = names[0]


def chosen(cow, mode):
    names = [b.name for b in cow.data.bones]
    if mode == 'NOLEGS':
        return [n for n in names if not any(p in n for p in LEGS)]
    if mode == 'SELECTED':
        return [n for n in names if cow.data.bones[n].select]
    return names


class COW_OT_paste(bpy.types.Operator):
    bl_idname = "cow.tower_paste"
    bl_label = "Вставить"
    bl_description = "Вставить анимацию из выбранного файла в выбранную корову с текущего кадра"
    bl_options = {'REGISTER', 'UNDO'}
    @classmethod
    def poll(cls, context):
        return bool(folder()) and 'NONE' not in (context.scene.cow_paste_file, context.scene.cow_paste_to)

    def execute(self, context):
        s = context.scene
        cow = s.objects.get(s.cow_paste_to)
        bones = chosen(cow, s.cow_paste_bones)
        if not bones:
            self.report({'ERROR'}, "У %s не выделено ни одной кости: выдели их в Pose Mode" % cow.name)
            return {'CANCELLED'}
        try:
            clips = read_clips(s.cow_paste_file)
        except (OSError, RuntimeError) as e:
            self.report({'ERROR'}, str(e))
            return {'CANCELLED'}
        if not clips:
            self.report({'ERROR'}, "В файле %s нет коровы" % s.cow_paste_file)
            return {'CANCELLED'}
        known = context.window_manager.cow_paste_names.split("\n")
        if len(clips) > 1 and known != list(clips):     # после открытия сцены или если файл пересохранили
            file_chosen(s, context)
            self.report({'ERROR'}, "В файле несколько коров: выбери, из какой взять")
            return {'CANCELLED'}
        name = s.cow_paste_from if len(clips) > 1 else next(iter(clips))
        clip = clips[name]
        first = s.frame_current
        last, notes = paste(s, cow, clip, bones, s.cow_paste_blend, s.cow_paste_here, s.cow_paste_stay)
        self.report({'WARNING'} if notes else {'INFO'}, "; ".join(
            ["%s: %s на кадрах %d–%d" % (cow.name, s.cow_paste_file[:-6], first, last)] + notes))
        return {'FINISHED'}


class CowPanel:
    bl_space_type = 'VIEW_3D'
    bl_region_type = 'UI'
    bl_category = "Коровы"


class COW_PT_tower(CowPanel, bpy.types.Panel):
    bl_label = "Башня из коров"

    def draw(self, context):
        layout, scene = self.layout, context.scene
        rows = tree(scene)
        pick = context.window_manager.cow_tower_pick
        picked = next((o for o, _, _ in rows if o.name == pick), None)

        if picked:
            layout.label(text="На кого посадить %s?" % picked.name, icon='QUESTION')
        else:
            layout.label(text="Кадр %d: кто на ком" % scene.frame_current, icon='OUTLINER')

        col = layout.box().column(align=True)
        col.scale_y = 1.3
        if not rows:
            col.label(text="В сцене нет коров")
        for o, depth, link in rows:
            row = col.row(align=True)
            if depth:
                gap = row.row()
                gap.ui_units_x = 1.1 * depth
                gap.alignment = 'RIGHT'
                gap.label(text="└")
            text = "%s → %s" % (o.name, link.target.name) if link else o.name
            if picked and o != picked:
                row.enabled = why_not(scene, picked, o) is None
                p = row.operator("cow.tower_seat", text="Посадить на %s" % o.name, icon='IMPORT')
                p.cow, p.lower = picked.name, o.name
                continue
            p = row.operator("cow.tower_pick", text=text, icon='LINKED' if link else 'ARMATURE_DATA', depress=o == picked)
            p.cow = o.name
            if link and not picked:
                p = row.operator("cow.tower_release", text="", icon='X')
                p.cow = o.name

        if picked:
            layout.prop(scene, "cow_tower_seat")
            row = layout.row(align=True)
            if carrier(picked, scene.frame_current):
                p = row.operator("cow.tower_release", text="Снять", icon='UNLINKED')
                p.cow = picked.name
            p = row.operator("cow.tower_pick", text="Отмена", icon='X')
            p.cow = picked.name
        elif rows:
            layout.label(text="Нажми, чтобы пересадить")


class COW_PT_spans(CowPanel, bpy.types.Panel):
    bl_label = "По кадрам"
    bl_parent_id = "COW_PT_tower"

    def draw(self, context):
        col = self.layout.column(align=True)
        f = context.scene.frame_current
        empty = True
        for o in cows(context.scene):
            for start, end, con in spans(o):
                empty = False
                when = "с %d" % start if end is None else "%d–%d" % (start, end)
                p = col.operator("cow.tower_frame", text="%s:  %s на %s, %s" % (when, o.name, con.target.name, con.subtarget),
                                 depress=start <= f and (end is None or f <= end))
                p.frame = start
        if empty:
            col.label(text="Посадок пока нет")


class COW_PT_paste(CowPanel, bpy.types.Panel):
    bl_label = "Вставить анимацию"

    def draw(self, context):
        layout, s = self.layout, context.scene
        if not folder():
            layout.label(text="Сначала сохрани файл")
            return
        layout.prop(s, "cow_paste_file")
        if "\n" in context.window_manager.cow_paste_names:
            row = layout.row(align=True)
            row.label(text="Из:")
            row.prop(s, "cow_paste_from", expand=True)
        row = layout.row(align=True)
        row.label(text="Куда:")
        row.prop(s, "cow_paste_to", expand=True)
        layout.prop(s, "cow_paste_bones")
        layout.prop(s, "cow_paste_blend")
        cow = s.objects.get(s.cow_paste_to)
        if cow:
            layout.prop(s, "cow_paste_stay" if carrier(cow, s.frame_current) else "cow_paste_here")
        row = layout.row()
        row.scale_y = 1.3
        row.operator("cow.tower_paste", text="Вставить с кадра %d" % s.frame_current, icon='PASTEDOWN')


CLASSES = (COW_OT_pick, COW_OT_seat, COW_OT_release, COW_OT_frame, COW_OT_paste, COW_PT_tower, COW_PT_spans, COW_PT_paste)
OLD = ("COW_PT_paste", "COW_PT_spans", "COW_PT_tower", "COW_OT_attach", "COW_OT_detach") + tuple(c.__name__ for c in CLASSES[:5])


def register():
    for n in OLD:                           # прошлый запуск этого скрипта, в том числе старой версии
        old = getattr(bpy.types, n, None)
        if old:
            bpy.utils.unregister_class(old)
    for c in CLASSES:
        bpy.utils.register_class(c)
    bpy.types.Scene.cow_tower_seat = bpy.props.EnumProperty(
        name="Кость", description="За какой костью нижней коровы едет верхняя", items=[(s, s, "") for s in SEATS])
    scene = bpy.types.Scene
    scene.cow_paste_file = bpy.props.EnumProperty(name="Файл", description="Сохранённый .blend из папки этого файла",
                                                items=file_items, update=file_chosen)
    bpy.types.WindowManager.cow_paste_names = bpy.props.StringProperty(options={'SKIP_SAVE'})
    scene.cow_paste_from = bpy.props.EnumProperty(name="Из", items=from_items)
    scene.cow_paste_to = bpy.props.EnumProperty(name="Куда", items=cow_items)
    scene.cow_paste_bones = bpy.props.EnumProperty(name="Кости", items=[
        ('ALL', "Всё тело", ""), ('NOLEGS', "Без ног", "Ноги остаются как есть"),
        ('SELECTED', "Выделенные", "Только кости, выделенные у этой коровы в Pose Mode")])
    scene.cow_paste_blend = bpy.props.IntProperty(
        name="Переход, кадров", default=5, min=1, max=60,
        description="За сколько кадров до вставки корова переходит из старой позы в первую позу анимации")
    scene.cow_paste_here = bpy.props.BoolProperty(
        name="С текущего места", description="Начать там, где корова стоит сейчас, а не там, где она стоит в файле")
    scene.cow_paste_stay = bpy.props.BoolProperty(
        name="Таз на месте", default=True,
        description="Сидящая корова не съезжает с нижней: таз только поворачивается, без сдвигов из файла")
    bpy.types.WindowManager.cow_tower_pick = bpy.props.StringProperty(options={'SKIP_SAVE'})


if __name__ == "__main__":
    register()
