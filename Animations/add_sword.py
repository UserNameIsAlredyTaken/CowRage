# Показывает в Blender меч там, где он будет у коровы в игре (слот r_weapon).
#
# Запуск: открой свою сцену с коровой -> вкладка Scripting -> Open -> этот файл -> Run Script.
# Анимацию скрипт не меняет. Повторный запуск заменяет старый меч новым.
#
# Location и Rotation меча в панели N - это transform слота r_weapon в cow_base.w2ent.

# ---------------------------------------------------------------- настройки

OBJ = r"C:\Projects\CowRage\Animations\cow_sword.obj"
BONE = "r_finger1"          # boneName слота r_weapon

# ----------------------------------------------------------------

import math
import os

import bpy
from mathutils import Matrix, Quaternion

NAME = "cow_sword"

# Поворот костей в исходной позе игры (cow_base.w2rig): w, x, y, z
GAME_REST = {
    'Root': (1.0, 0.0, 0.0, 0.0),
    'Trajectory': (1.0, 0.0004, 0.0008, 0.0),
    'pelvis': (0.70767, 0.00028, -0.70654, -0.00028),
    'spine1': (0.48396, -0.51549, -0.48319, 0.51631),
    'spine2': (0.49072, -0.50908, -0.48994, 0.50989),
    'spine3': (0.52045, -0.47874, -0.51962, 0.47951),
    'neck1': (0.60087, -0.37324, -0.59991, 0.37384),
    'neck2': (0.6107, -0.35698, -0.60973, 0.35755),
    'head': (0.67487, -0.21262, -0.6738, 0.21295),
    'jaw': (0.37562, -0.5988, -0.37502, 0.59976),
    'l_ear': (0.00422, -0.04802, 0.08666, 0.99507),
    'r_ear': (0.08665, 0.99499, 0.00436, -0.0496),
    'l_shoulder': (0.16171, -0.43781, 0.04453, 0.88329),
    'l_bicep': (0.11244, 0.71449, 0.00165, -0.69055),
    'l_forearm': (0.08394, 0.71465, 0.03108, -0.69373),
    'l_hand': (0.00775, -0.70252, -0.12491, 0.70058),
    'l_finger1': (0.10768, -0.67862, -0.22329, 0.69139),
    'l_finger2': (0.26474, -0.60853, -0.37427, 0.64771),
    'r_shoulder': (0.04427, 0.88259, 0.16178, -0.43921),
    'r_bicep': (0.00147, -0.68941, 0.11244, 0.71559),
    'r_forearm': (0.03095, -0.69259, 0.08399, 0.71576),
    'r_hand': (0.12492, -0.69946, -0.00756, 0.70363),
    'r_finger1': (0.22347, -0.6903, -0.10733, 0.67972),
    'r_finger2': (0.37469, -0.64674, -0.26415, 0.60956),
    'tail1': (0.70632, 0.01795, 0.70744, 0.01792),
    'tail2': (0.70632, 0.01795, 0.70744, 0.01792),
    'tail3': (0.70653, -0.00383, 0.70766, -0.00382),
    'tail4': (0.70653, -0.00383, 0.70766, -0.00382),
    'l_thigh': (0.70039, -0.12016, 0.7006, 0.06452),
    'l_shin': (0.69161, -0.30582, 0.64169, -0.12801),
    'l_horse': (0.69628, -0.08489, 0.70575, 0.09955),
    'l_toe1': (0.67902, 0.06653, 0.71204, 0.16587),
    'l_toe2': (0.55287, 0.35035, 0.62344, 0.42768),
    'r_thigh': (0.69949, 0.06432, 0.70151, -0.12027),
    'r_shin': (0.64058, -0.1285, 0.69263, -0.30561),
    'r_horse': (0.70464, 0.09941, 0.6974, -0.08505),
    'r_toe1': (0.71096, 0.16597, 0.68015, 0.06627),
    'r_toe2': (0.62256, 0.42823, 0.55387, 0.34967),
    'udders': (0.02072, 0.70624, -0.0207, -0.70737)
}


def add_sword():
    if not os.path.isfile(OBJ):
        raise RuntimeError("Нет файла: " + OBJ)
    arm = next((o for o in bpy.context.scene.objects
                if o.type == 'ARMATURE' and BONE in o.data.bones), None)
    if arm is None or BONE not in GAME_REST:
        raise RuntimeError("Не найден скелет с костью " + BONE)

    active = bpy.context.view_layer.objects.active
    mode = active.mode if active else 'OBJECT'
    if mode != 'OBJECT':
        bpy.ops.object.mode_set(mode='OBJECT')
    selected = list(bpy.context.selected_objects)

    # положение и поворот, которые ты уже подобрал, сохраняются
    basis = Matrix()
    old = bpy.data.objects.get(NAME)
    if old:
        basis = old.matrix_basis.copy()
        bpy.data.objects.remove(old)

    before = set(bpy.data.objects)
    bpy.ops.wm.obj_import(filepath=OBJ, forward_axis='Y', up_axis='Z')
    sword = next(o for o in bpy.data.objects if o not in before)
    sword.name = NAME
    sword.rotation_mode = 'YXZ'

    # Модель игры стоит в сцене с разворотом на 180 градусов вокруг Z
    bone = arm.data.bones[BONE]
    turn = Matrix.Rotation(math.pi, 4, 'Z')
    rest = arm.matrix_world.normalized() @ bone.matrix_local
    slot = (Matrix.Translation(rest.to_translation())
            @ (turn @ Quaternion(GAME_REST[BONE]).to_matrix().to_4x4()))
    sword.parent = arm
    sword.parent_type = 'BONE'
    sword.parent_bone = BONE
    # Blender привязывает к концу кости, а игра - к началу
    sword.matrix_parent_inverse = (Matrix.Translation((0, -bone.length, 0))
                                   @ rest.inverted() @ slot)
    sword.matrix_basis = basis

    bpy.ops.object.select_all(action='DESELECT')
    for o in selected:
        if o.name in bpy.data.objects:
            o.select_set(True)
    if active:
        bpy.context.view_layer.objects.active = active
        if mode != 'OBJECT':
            bpy.ops.object.mode_set(mode=mode)
    print("Меч прикреплён к кости", BONE)


add_sword()
