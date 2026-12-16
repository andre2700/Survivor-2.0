import bpy, sys, math, bmesh
from pathlib import Path
from mathutils import Matrix
out = Path(sys.argv[sys.argv.index('--')+1])
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(out/'assets/Guardian_Mobile.glb'))
orig=next(o for o in bpy.context.scene.objects if o.type=='MESH')
for target,name in [(1200,'HordeNear'),(320,'HordeFar')]:
    obj=orig.copy(); obj.data=orig.data.copy(); bpy.context.collection.objects.link(obj)
    mat=obj.matrix_world.copy(); obj.parent=None; obj.matrix_world=mat
    obj.animation_data_clear()
    for m in list(obj.modifiers): obj.modifiers.remove(m)
    obj.vertex_groups.clear()
    obj.data.materials.clear()
    bpy.ops.object.select_all(action='DESELECT'); obj.select_set(True); bpy.context.view_layer.objects.active=obj
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.remove_doubles(threshold=.00002); bpy.ops.object.mode_set(mode='OBJECT')
    if target < 500:
        # Repair the fused surface before collapse; transfer UV from the original after decimation.
        obj.data.remesh_voxel_size=.014
        bpy.ops.object.voxel_remesh()
    obj.data.calc_loop_triangles()
    mod=obj.modifiers.new('LOD','DECIMATE'); mod.ratio=target/len(obj.data.loop_triangles)
    bpy.ops.object.modifier_apply(modifier=mod.name)
    if target < 500:
        if not obj.data.uv_layers:obj.data.uv_layers.new(name="UVMap")
        transfer=obj.modifiers.new('Transfer texture UV','DATA_TRANSFER');transfer.object=orig
        transfer.use_loop_data=True;transfer.data_types_loops={'UV'};transfer.loop_mapping='POLYINTERP_NEAREST'
        bpy.ops.object.modifier_apply(modifier=transfer.name)
    obj.data.calc_loop_triangles()
    print(name,len(obj.data.loop_triangles),'triangles',flush=True)
    obj.name=name
    bpy.ops.export_scene.gltf(filepath=str(out/'assets'/f'{name}.glb'),export_format='GLB',use_selection=True,export_animations=False,export_skins=False,export_materials='NONE')
    bpy.data.objects.remove(obj,do_unlink=True)
