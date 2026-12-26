# Показывает в Blender зону удара коровы и даёт цифры для REDkit.
#
# Запуск: сцена с коровой -> вкладка Scripting -> Open -> этот файл -> Run Script.
# Потом в окне сцены: клавиша N -> вкладка "Зона удара".
# После перезапуска Blender скрипт нужно запустить снова, цифры при этом сохраняются в сцене.
#
# Скрипт ничего не добавляет в сцену и не меняет анимацию: зона только рисуется поверх.
# Зона движется по полу и поворачивается вместе с костью Root, как в игре. Высота и наклоны Root на неё не влияют.

import math

import bpy
import gpu
from gpu_extras.batch import batch_for_shader
from mathutils import Euler, Matrix, Quaternion, Vector

KEY = "cow_attack_zone_draw"
SEGMENTS = 24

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


def root_at(cow, frame):
    """Матрица Root в пространстве скелета на любом кадре, по ключам, без перемотки сцены."""
    root = cow.pose.bones["Root"]
    action = cow.animation_data.action if cow.animation_data else None

    def value(prop, now):
        now = list(now)
        if action:
            for i in range(len(now)):
                c = action.fcurves.find('pose.bones["Root"].' + prop, index=i)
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
    return root.bone.matrix_local @ Matrix.LocRotScale(Vector(loc), rot, Vector(scale))


def place(cow, scene, m):
    """Где в сцене стоит корова из игры: тот же расчёт, что в export_path.py."""
    base = root_at(cow, scene.frame_start)
    q = m.to_quaternion() @ base.to_quaternion().inverted()
    turn = Matrix.Rotation(2.0 * math.atan2(q.z, q.w), 4, 'Z')
    shift = m.translation - turn @ base.translation
    shift.z = 0.0
    return cow.matrix_world @ Matrix.Translation(shift) @ turn


# ---------------------------------------------------------------- зона

def current_zone(scene):
    """Матрица зоны, состояние и попадает ли в неё Геральт. None, если коровы нет."""
    cow = find_cow(scene)
    if cow is None:
        return None
    z = scene.cow_zone
    frame = scene.frame_current
    if frame > z.event_end:
        state = 'AFTER'
        m = place(cow, scene, root_at(cow, z.event_end))
    else:
        state = 'EVENT' if frame >= z.event_start else 'BEFORE'
        m = place(cow, scene, cow.pose.bones["Root"].matrix)

    inside, dist = None, None
    geralt = find_geralt(scene)
    if geralt:
        p = m.inverted() @ geralt.matrix_world.translation
        p = Vector((p.x - z.position[0], p.y - z.position[1]))
        dist = p.length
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


def shape(z, m):
    """Линии и заливка нижней стороны в координатах сцены."""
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
    lines, tris = shape(z, m)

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
    range_max: bpy.props.FloatProperty(name="rangeMax", default=1.6, min=0.1, max=20.0, step=5, precision=2, update=redraw)
    range_angle: bpy.props.FloatProperty(name="rangeAngle", default=60.0, min=1.0, max=360.0, step=100, precision=0, update=redraw)
    height: bpy.props.FloatProperty(name="height", default=0.9, min=0.1, max=10.0, step=5, precision=2, update=redraw)
    position: bpy.props.FloatVectorProperty(name="position", size=3, default=(0.0, 0.0, 1.15), step=5, precision=2, update=redraw)
    event_start: bpy.props.IntProperty(name="Начало, кадр", default=20, update=redraw)
    event_end: bpy.props.IntProperty(name="Удар, кадр", default=27, update=redraw)


def times(scene):
    z = scene.cow_zone
    fps = scene.render.fps / scene.render.fps_base
    return (z.event_start - scene.frame_start) / fps, (z.event_end - z.event_start) / fps


def numbers(scene):
    z = scene.cow_zone
    start, duration = times(scene)
    return "\n".join([
        "rangeMax %.2f" % z.range_max, "rangeAngle %.0f" % z.range_angle, "height %.2f" % z.height,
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

        box = ui.box()
        box.label(text="Зона, поля в cow_base.w2ent")
        col = box.column(align=True)
        col.prop(z, "range_max")
        col.prop(z, "range_angle")
        col.prop(z, "height")
        col = box.column(align=True)
        col.label(text="position")
        for i, text in enumerate(("X, вправо", "Y, вперёд", "Z, вверх")):
            col.prop(z, "position", index=i, text=text)

        box = ui.box()
        box.label(text="Событие атаки в анимации")
        col = box.column(align=True)
        col.prop(z, "event_start")
        col.prop(z, "event_end")
        start, duration = times(scene)
        box.label(text="startTime  %.3f" % start)
        box.label(text="duration  %.3f" % duration)
        if duration <= 0:
            box.label(text="Удар должен быть позже начала", icon='ERROR')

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


# ---------------------------------------------------------------- запуск

CLASSES = (CowZoneSettings, CowZoneCopy, VIEW3D_PT_cow_zone)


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
    space[KEY] = bpy.types.SpaceView3D.draw_handler_add(draw, (), 'WINDOW', 'POST_VIEW')

    for window in bpy.context.window_manager.windows:
        for area in window.screen.areas:
            if area.type == 'VIEW_3D':
                area.spaces.active.show_region_ui = True
    redraw(None, None)


register()
