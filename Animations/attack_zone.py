# Показывает в Blender зону удара коровы и даёт цифры для REDkit.
#
# Запуск: сцена с коровой -> вкладка Scripting -> Open -> этот файл -> Run Script.
# Потом в окне сцены: клавиша N -> вкладка "Зона удара".
# После перезапуска Blender скрипт нужно запустить снова, цифры при этом сохраняются в сцене.
#
# Скрипт ничего не добавляет в сцену и не меняет анимацию: зона только рисуется поверх.
# Зона движется по полу и поворачивается как корова в игре. Высота и наклоны костей на неё не влияют.
# Какая кость ведёт корову по полу, выбирается на панели: она должна совпадать с MOVE_BONE в export_path.py.
#
# Бокс в игре (CBoxAttackRange): rangeMax - длина вперёд от position, rangeWidth - вся ширина, поровну влево и вправо,
# height - вся высота, поровну вверх и вниз от position. Для попадания Геральту достаточно коснуться бокса краем.
#
# Сфера (контратака): сидит на кости udders и растёт вместе с выменем. Бьёт в момент касания, один раз за событие.
# Её цифры идут не в REDkit, а в config.csv: CounterSphereRadius и CounterSphereOffset.

import math

import bpy
import gpu
from gpu_extras.batch import batch_for_shader
from mathutils import Euler, Matrix, Quaternion, Vector

KEY = "cow_attack_zone_draw"
SEGMENTS = 24
GERALT_RADIUS = 0.4     # примерный размер Геральта в игре, м
GERALT_HEIGHT = 1.8

GREY = (0.6, 0.6, 0.6)
YELLOW = (1.0, 0.85, 0.0)
RED = (1.0, 0.05, 0.05)
WHITE = (1.0, 1.0, 1.0)


# ---------------------------------------------------------------- корова и Геральт

def find_cow(scene):
    return next((o for o in scene.objects if o.type == 'ARMATURE'
                 and 'udders' in o.data.bones and 'Root' in o.data.bones), None)


def find_geralt(scene):
    col = bpy.data.collections.get("Geralt")
    return next((o for o in col.objects if o.type == 'ARMATURE'), None) if col else None


def bone_at(cow, name, frame):
    """Матрица кости в пространстве скелета на любом кадре, по ключам, без перемотки сцены."""
    root = cow.pose.bones[name]
    action = cow.animation_data.action if cow.animation_data else None

    def value(prop, now):
        now = list(now)
        if action:
            for i in range(len(now)):
                c = action.fcurves.find('pose.bones["%s"].' % name + prop, index=i)
                if c:
                    now[i] = c.evaluate(frame)
        return now

    loc = value("location", root.location)
    scale = value("scale", root.scale)
    if root.rotation_mode == 'QUATERNION':
        rot = Quaternion(value("rotation_quaternion", root.rotation_quaternion)).normalized()
    elif root.rotation_mode == 'AXIS_ANGLE':
        a = value("rotation_axis_angle", root.rotation_axis_angle)
        rot = Quaternion(a[1:], a[0])
    else:
        rot = Euler(value("rotation_euler", root.rotation_euler), root.rotation_mode).to_quaternion()
    basis = Matrix.LocRotScale(Vector(loc), rot, Vector(scale))
    if root.parent is None:
        return root.bone.matrix_local @ basis
    rest = root.parent.bone.matrix_local.inverted() @ root.bone.matrix_local
    return bone_at(cow, root.parent.name, frame) @ rest @ basis


def place(cow, scene, m, lead):
    """Где в сцене стоит корова из игры: тот же расчёт, что в export_path.py.
    m - матрица Root, от неё берётся поворот; lead - матрица кости, которая ведёт корову по полу."""
    base = bone_at(cow, "Root", scene.frame_start)
    base_lead = bone_at(cow, scene.cow_zone.move_bone, scene.frame_start)
    q = m.to_quaternion() @ base.to_quaternion().inverted()
    turn = Matrix.Rotation(2.0 * math.atan2(q.z, q.w), 4, 'Z')
    shift = lead.translation - turn @ base_lead.translation
    shift.z = 0.0
    return cow.matrix_world @ Matrix.Translation(shift) @ turn


# ---------------------------------------------------------------- сфера на вымени

def sphere_at(cow, z, frame=None):
    """Центр и радиус сферы в сцене. Без кадра берётся поза, которая сейчас на экране."""
    m = cow.pose.bones["udders"].matrix if frame is None else bone_at(cow, "udders", frame)
    m = cow.matrix_world @ m
    size = m.to_scale()
    # ось X кости в игре это Y кости в Blender, она направлена вдоль вымени
    return m @ Vector((0.0, z.sphere_offset, 0.0)), z.sphere_radius * (abs(size.x) + abs(size.y) + abs(size.z)) / 3


def touches(geralt, center, radius):
    p = geralt.matrix_world.translation.copy()
    p.z = max(p.z + GERALT_RADIUS, min(center.z, p.z + GERALT_HEIGHT - GERALT_RADIUS))
    return (center - p).length <= radius + GERALT_RADIUS


def first_touch(scene, cow, geralt):
    """Первый кадр события, в котором сфера касается Геральта."""
    z = scene.cow_zone
    for f in range(z.event_start, min(z.event_end, z.event_start + 300) + 1):
        if touches(geralt, *sphere_at(cow, z, f)):
            return f
    return None


def sphere_shape(center, radius):
    n, rings = 24, 8
    lines, tris = [], []

    def point(i, k):
        a, b = 2 * math.pi * i / n, math.pi * k / rings - math.pi / 2
        return center + Vector((math.cos(a) * math.cos(b), math.sin(a) * math.cos(b), math.sin(b))) * radius

    for k in range(rings):
        for i in range(n):
            a, b, c, d = point(i, k), point(i + 1, k), point(i + 1, k + 1), point(i, k + 1)
            tris += [a, b, c, a, c, d]
            if k and k % 2 == 0:
                lines += [a, b]
            if i % 4 == 0:
                lines += [a, d]
    return lines, tris


# ---------------------------------------------------------------- зона

def current_zone(scene):
    """Матрица зоны, состояние и попадает ли в неё Геральт. None, если коровы нет."""
    cow = find_cow(scene)
    if cow is None:
        return None
    z = scene.cow_zone
    frame = scene.frame_current
    if z.kind == 'SPHERE':
        state = 'AFTER' if frame > z.event_end else 'EVENT' if frame >= z.event_start else 'BEFORE'
        ball = sphere_at(cow, z)        # всегда на вымени; вне события она серая или белая и не бьёт
        geralt = find_geralt(scene)
        if geralt is None:
            return ball, state, None, None
        return ball, state, touches(geralt, *ball), (geralt.matrix_world.translation - ball[0]).to_2d().length
    if frame > z.event_end:
        state = 'AFTER'
        m = place(cow, scene, bone_at(cow, "Root", z.event_end), bone_at(cow, z.move_bone, z.event_end))
    else:
        state = 'EVENT' if frame >= z.event_start else 'BEFORE'
        m = place(cow, scene, cow.pose.bones["Root"].matrix, cow.pose.bones[z.move_bone].matrix)

    inside, dist = None, None
    geralt = find_geralt(scene)
    if geralt:
        p = m.inverted() @ geralt.matrix_world.translation
        up = p.z - z.position[2]
        p = Vector((p.x - z.position[0], p.y - z.position[1]))
        dist = p.length
        if z.kind == 'BOX':
            near = Vector((max(-z.range_width / 2, min(p.x, z.range_width / 2)), max(0.0, min(p.y, z.range_max))))
            inside = ((p - near).length <= GERALT_RADIUS
                      and up <= z.height / 2 and up + GERALT_HEIGHT >= -z.height / 2)
            return m, state, inside, dist
        angle = abs(math.degrees(math.atan2(p.x, p.y)))
        inside = dist <= z.range_max and angle <= z.range_angle / 2 + 1e-4
    return m, state, inside, dist


def sector(z):
    """Точки дуги в осях коровы: X вправо, Y вперёд."""
    out = []
    for i in range(SEGMENTS + 1):
        a = math.radians(z.range_angle * (i / SEGMENTS - 0.5))
        out.append(Vector((math.sin(a) * z.range_max, math.cos(a) * z.range_max, 0.0)))
    return out


def box_shape(z, m):
    """То же для бокса: от position вперёд на rangeMax."""
    x, y, h = z.range_width / 2, z.range_max, z.height / 2
    p = Vector(z.position)
    low = [p + Vector(v) for v in ((-x, 0.0, -h), (x, 0.0, -h), (x, y, -h), (-x, y, -h))]
    high = [v + Vector((0.0, 0.0, 2 * h)) for v in low]
    lines = []
    for i in range(4):
        k = (i + 1) % 4
        lines += [low[i], low[k], high[i], high[k], low[i], high[i]]
    tris = [low[0], low[1], low[2], low[0], low[2], low[3]]
    return [m @ v for v in lines], [m @ v for v in tris]


def shape(z, m):
    """Линии и заливка нижней стороны в координатах сцены."""
    if z.kind == 'BOX':
        return box_shape(z, m)
    center = Vector(z.position)
    half = Vector((0.0, 0.0, z.height / 2))
    arc = sector(z)
    full = z.range_angle >= 359.9
    lines, tris = [], []
    for level in (center - half, center + half):
        for a, b in zip(arc, arc[1:]):
            lines += [level + a, level + b]
        if not full:
            lines += [level, level + arc[0], level, level + arc[-1]]
    if not full:
        lines += [center - half, center + half]
    for i in range(0, SEGMENTS + 1, SEGMENTS // 4):
        lines += [center - half + arc[i], center + half + arc[i]]
    for a, b in zip(arc, arc[1:]):
        tris += [center - half, center - half + a, center - half + b]
    return [m @ p for p in lines], [m @ p for p in tris]


def draw():
    scene = bpy.context.scene
    z = getattr(scene, "cow_zone", None)
    if z is None or not z.show:
        return
    zone = current_zone(scene)
    if zone is None:
        return
    m, state, inside, dist = zone
    if state == 'BEFORE' and not z.show_before:
        return
    color = {'BEFORE': GREY, 'AFTER': WHITE}.get(state) or (RED if inside else YELLOW)
    lines, tris = sphere_shape(*m) if z.kind == 'SPHERE' else shape(z, m)

    gpu.state.blend_set('ALPHA')
    gpu.state.depth_test_set('NONE')
    shader = gpu.shader.from_builtin('UNIFORM_COLOR')
    shader.bind()
    shader.uniform_float("color", (*color, 0.2))
    batch_for_shader(shader, 'TRIS', {"pos": tris}).draw(shader)

    shader = gpu.shader.from_builtin('POLYLINE_UNIFORM_COLOR')
    shader.bind()
    shader.uniform_float("viewportSize", gpu.state.viewport_get()[2:])
    shader.uniform_float("lineWidth", 2.5)
    shader.uniform_float("color", (*color, 1.0))
    batch_for_shader(shader, 'LINES', {"pos": lines}).draw(shader)
    gpu.state.blend_set('NONE')


# ---------------------------------------------------------------- панель

def redraw(self, context):
    for window in bpy.context.window_manager.windows:
        for area in window.screen.areas:
            if area.type == 'VIEW_3D':
                area.tag_redraw()


class CowZoneSettings(bpy.types.PropertyGroup):
    show: bpy.props.BoolProperty(name="Показывать зону", default=True, update=redraw)
    show_before: bpy.props.BoolProperty(name="И до начала события", default=True, update=redraw)
    kind: bpy.props.EnumProperty(name="Форма", items=(
        ('CONE', "Конус", "CConeAttackRange"), ('BOX', "Бокс", "CBoxAttackRange"),
        ('SPHERE', "Сфера", "Сфера на вымени, для контратаки")), default='CONE', update=redraw)
    move_bone: bpy.props.EnumProperty(name="Ведёт корову", items=(
        ('Root', "Root", 'Как MOVE_BONE = "Root" в export_path.py'),
        ('pelvis', "pelvis", 'Как MOVE_BONE = "pelvis" в export_path.py')), default='Root', update=redraw)
    range_width: bpy.props.FloatProperty(name="rangeWidth", default=1.0, min=0.05, max=20.0, step=5, precision=2, update=redraw)
    range_max: bpy.props.FloatProperty(name="rangeMax", default=1.6, min=0.1, max=20.0, step=5, precision=2, update=redraw)
    range_angle: bpy.props.FloatProperty(name="rangeAngle", default=60.0, min=1.0, max=360.0, step=100, precision=0, update=redraw)
    height: bpy.props.FloatProperty(name="height", default=0.9, min=0.1, max=10.0, step=5, precision=2, update=redraw)
    position: bpy.props.FloatVectorProperty(name="position", size=3, default=(0.0, 0.0, 1.15), step=5, precision=2, update=redraw)
    sphere_radius: bpy.props.FloatProperty(name="CounterSphereRadius", default=0.17, min=0.01, max=5.0, step=1, precision=3, update=redraw)
    sphere_offset: bpy.props.FloatProperty(name="CounterSphereOffset", default=0.13, min=-5.0, max=5.0, step=1, precision=3, update=redraw)
    event_start: bpy.props.IntProperty(name="Начало, кадр", default=20, update=redraw)
    event_end: bpy.props.IntProperty(name="Удар, кадр", default=27, update=redraw)


def times(scene):
    z = scene.cow_zone
    fps = scene.render.fps / scene.render.fps_base
    return (z.event_start - scene.frame_start) / fps, (z.event_end - z.event_start) / fps


def numbers(scene):
    z = scene.cow_zone
    start, duration = times(scene)
    if z.kind == 'SPHERE':
        return "\n".join(["CounterSphereRadius=%.3f" % z.sphere_radius, "CounterSphereOffset=%.3f" % z.sphere_offset])
    return "\n".join([
        "rangeMax %.2f" % z.range_max,
        "rangeWidth %.2f" % z.range_width if z.kind == 'BOX' else "rangeAngle %.0f" % z.range_angle, "height %.2f" % z.height,
        "position X %.2f  Y %.2f  Z %.2f" % tuple(z.position),
        "startTime %.3f" % start, "duration %.3f" % duration])


class CowZoneCopy(bpy.types.Operator):
    bl_idname = "cow_zone.copy"
    bl_label = "Скопировать цифры"
    bl_description = "Копирует все цифры в буфер обмена"

    def execute(self, context):
        context.window_manager.clipboard = numbers(context.scene)
        self.report({'INFO'}, "Цифры скопированы")
        return {'FINISHED'}


class VIEW3D_PT_cow_zone(bpy.types.Panel):
    bl_label = "Зона удара"
    bl_category = "Зона удара"
    bl_space_type = 'VIEW_3D'
    bl_region_type = 'UI'

    def draw(self, context):
        scene = context.scene
        z = scene.cow_zone
        ui = self.layout
        ui.prop(z, "show")
        ui.prop(z, "show_before")
        row = ui.row()
        row.prop(z, "kind", expand=True)
        box = ui.box()
        if z.kind == 'SPHERE':
            box.label(text="Сфера, параметры в config.csv")
            col = box.column(align=True)
            col.prop(z, "sphere_radius")
            col.prop(z, "sphere_offset")
            box.label(text="Это размер обычного вымени, растёт само")
        else:
            box.label(text="Кость, которая ведёт корову:")
            row = box.row()
            row.prop(z, "move_bone", expand=True)
            box.label(text="Зона, поля в cow_base.w2ent")
            col = box.column(align=True)
            col.prop(z, "range_max")
            col.prop(z, "range_width" if z.kind == 'BOX' else "range_angle")
            col.prop(z, "height")
            col = box.column(align=True)
            col.label(text="position")
            for i, text in enumerate(("X, вправо", "Y, вперёд", "Z, вверх")):
                col.prop(z, "position", index=i, text=text)

        box = ui.box()
        box.label(text="Событие атаки в анимации")
        col = box.column(align=True)
        col.prop(z, "event_start")
        col.prop(z, "event_end", text="Конец, кадр" if z.kind == 'SPHERE' else "Удар, кадр")
        start, duration = times(scene)
        box.label(text="startTime  %.3f" % start)
        box.label(text="duration  %.3f" % duration)
        if duration <= 0:
            box.label(text="Конец должен быть позже начала", icon='ERROR')

        ui.operator("cow_zone.copy", icon='COPYDOWN')

        zone = current_zone(scene)
        if zone is None:
            ui.label(text="В сцене нет скелета коровы", icon='ERROR')
        elif zone[2] is None:
            ui.label(text="В сцене нет Геральта")
        else:
            ui.label(text="Геральт в зоне" if zone[2] else "Геральт вне зоны",
                     icon='CHECKMARK' if zone[2] else 'X')
            ui.label(text="До него: %.2f м" % zone[3])
            if z.kind == 'SPHERE':
                f = first_touch(scene, find_cow(scene), find_geralt(scene))
                ui.label(text="Касания в событии нет" if f is None else "Удар придётся на кадр %d" % f)


# ---------------------------------------------------------------- запуск

CLASSES = (CowZoneSettings, CowZoneCopy, VIEW3D_PT_cow_zone)


def first_values(scene):
    """В сцене контратаки, пока там ничего не настроено: бокс с цифрами нового CBoxAttackRange из REDkit."""
    z = scene.cow_zone
    if "cow_counter" not in bpy.path.basename(bpy.data.filepath) or z.is_property_set("kind"):
        return
    fps = scene.render.fps / scene.render.fps_base
    z.kind, z.move_bone = 'BOX', 'pelvis'
    z.range_max, z.range_width, z.height, z.position = 2.5, 1.0, 4.0, (0.0, 0.0, 0.0)
    z.event_start = scene.frame_start + round(0.843 * fps)
    z.event_end = scene.frame_start + round(1.057 * fps)


def register():
    space = bpy.app.driver_namespace
    if KEY in space:
        bpy.types.SpaceView3D.draw_handler_remove(space.pop(KEY), 'WINDOW')
    if hasattr(bpy.types.Scene, "cow_zone"):
        del bpy.types.Scene.cow_zone
    for c in CLASSES:
        old = space.get("cow_zone_" + c.__name__)
        if old:
            try:
                bpy.utils.unregister_class(old)
            except RuntimeError:
                pass
        bpy.utils.register_class(c)
        space["cow_zone_" + c.__name__] = c
    bpy.types.Scene.cow_zone = bpy.props.PointerProperty(type=CowZoneSettings)
    first_values(bpy.context.scene)
    space[KEY] = bpy.types.SpaceView3D.draw_handler_add(draw, (), 'WINDOW', 'POST_VIEW')

    for window in bpy.context.window_manager.windows:
        for area in window.screen.areas:
            if area.type == 'VIEW_3D':
                area.spaces.active.show_region_ui = True
    redraw(None, None)


register()
