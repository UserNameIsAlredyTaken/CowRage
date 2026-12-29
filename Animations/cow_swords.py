# Даёт меч каждой корове в сцене, у которой его нет: копирует меч той коровы, у которой он есть, в ту же руку.
# Открой в Blender на вкладке Scripting и нажми Run Script. Повторный запуск лишних мечей не добавит.
import bpy


def main():
    objects = bpy.context.scene.objects
    cows = [o for o in objects if o.type == 'ARMATURE' and 'udders' in o.data.bones]
    swords = {o.parent: o for o in objects if o.type == 'MESH' and o.name.startswith("cow_sword") and o.parent in cows}
    if not swords:
        raise RuntimeError("В сцене нет меча: нужен объект cow_sword хотя бы у одной коровы")

    source = next(iter(swords.values()))
    for cow in cows:
        if cow in swords:
            continue
        sword = source.copy()                   # меш общий с исходным мечом
        sword.animation_data_clear()            # у меча только один ключ, он стоит в руке неподвижно
        for collection in source.users_collection:
            collection.objects.link(sword)
        sword.parent = cow
        sword.parent_type = source.parent_type
        sword.parent_bone = source.parent_bone
        sword.matrix_parent_inverse = source.matrix_parent_inverse.copy()   # смена родителя её сбрасывает
        sword.select_set(False)
        print("%s: %s" % (cow.name, sword.name))
    bpy.ops.ed.undo_push(message="Мечи коровам")


main()
