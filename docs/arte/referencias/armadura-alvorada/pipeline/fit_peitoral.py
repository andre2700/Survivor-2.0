import bpy,sys,json,math
from mathutils import Vector
from pathlib import Path
a=sys.argv[sys.argv.index('--')+1:]
hero,raw,out=map(Path,a[:3])
params=list(map(float,a[3:])) or [.244,.181,.512,.744,.013,0.]
width,depth,zlo,zhi,ycenter,flip=params
out.mkdir(parents=True,exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.render.fps=30
bpy.ops.import_scene.gltf(filepath=str(hero.resolve()))
rig=next(o for o in scene.objects if o.type=='ARMATURE')
body=next(o for o in scene.objects if o.type=='MESH' and o.parent==rig)
actions={a.name:a for a in bpy.data.actions}
for tr in rig.animation_data.nla_tracks:tr.mute=True
rig.animation_data.action=None
for b in rig.pose.bones:b.matrix_basis.identity()
bpy.context.view_layer.update()
before=set(scene.objects)
bpy.ops.import_scene.gltf(filepath=str(raw.resolve()))
added=[o for o in scene.objects if o not in before]
meshes=[o for o in added if o.type=='MESH']
assert meshes,'No imported armor mesh'
# Convert raw object transforms into geometry, preserving UV and material.
bpy.ops.object.select_all(action='DESELECT')
for o in meshes:o.select_set(True)
bpy.context.view_layer.objects.active=meshes[0]
bpy.ops.object.convert(target='MESH')
bpy.ops.object.join()
armor=bpy.context.object
armor.parent=None
bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
armor.name='Peitoral_Alvorada'
for o in added:
 if o!=armor and o.name in bpy.data.objects:bpy.data.objects.remove(o,do_unlink=True)
if flip:
 for v in armor.data.vertices:v.co.x,v.co.y=-v.co.x,-v.co.y
def bounds(obj):
 return [(min(v.co[i] for v in obj.data.vertices),max(v.co[i] for v in obj.data.vertices)) for i in range(3)]
b=bounds(armor); sx=width/(b[0][1]-b[0][0]);sy=depth/(b[1][1]-b[1][0]);sz=(zhi-zlo)/(b[2][1]-b[2][0]); cx=sum(b[0])/2;cy=sum(b[1])/2
for v in armor.data.vertices:
 x,y,z=v.co
 zz=(z-b[2][0])*sz+zlo
 upper=max(0,min(1,(zz-.625)/.095))
 v.co=Vector(((x-cx)*sx,(y-cy)*sy*(1.+.28*upper)+ycenter-.006*upper,zz))
armor.data.update()
def triangles(obj):
 obj.data.calc_loop_triangles()
 return len(obj.data.loop_triangles)
nraw=triangles(armor)
if nraw>8000:
 m=armor.modifiers.new('Mobile optimization','DECIMATE');m.ratio=8000/nraw
 bpy.context.view_layer.objects.active=armor;bpy.ops.object.modifier_apply(modifier=m.name)
# Reuse the body skin's vertical progression, keeping armholes independent of arms.
def smooth(t):
 t=max(0,min(1,t));return t*t*(3-2*t)
groups={name:armor.vertex_groups.new(name=name) for name in ['Pelvis','Spine','Chest']}
for v in armor.data.vertices:
 z=v.co.z
 if z<.565:
  t=smooth((z-.495)/(.565-.495));w={'Pelvis':1-t,'Spine':t}
 elif z<.654:
  t=smooth((z-.578)/(.654-.578));w={'Spine':1-t,'Chest':t}
 else:w={'Chest':1.}
 for name,val in w.items():
  if val>1e-5:groups[name].add([v.index],val,'REPLACE')
armor.parent=rig
mod=armor.modifiers.new('Alvorada skin','ARMATURE');mod.object=rig
# Export standalone piece: skeleton rest transforms match existing hero.
bpy.ops.object.select_all(action='DESELECT');rig.select_set(True);armor.select_set(True);bpy.context.view_layer.objects.active=rig
bpy.ops.export_scene.gltf(filepath=str(out/'Peitoral_Alvorada.glb'),export_format='GLB',use_selection=True,export_animations=False,export_skins=True,export_tangents=True)
(out/'fit.json').write_text(json.dumps({'raw_bounds':b,'fitted_bounds':bounds(armor),'raw_triangles':nraw,'mobile_triangles':triangles(armor),'fit_parameters':params,'bones':['Pelvis','Spine','Chest'],'actions':list(actions)},indent=2))
# The fitted body and armor remain separate in this editable preview.
scene.render.engine='CYCLES';scene.cycles.samples=8;scene.cycles.use_denoising=False;scene.cycles.device='CPU'
scene.render.resolution_x=360;scene.render.resolution_y=415;scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG';scene.view_settings.view_transform='AgX';scene.view_settings.look='AgX - Medium High Contrast';scene.view_settings.exposure=-.65
scene.world=bpy.data.worlds.new('StageWorld');scene.world.color=(.23,.23,.23)
center=Vector((0,0,.46))
def aim(obj,target):obj.rotation_euler=(target-obj.location).to_track_quat('-Z','Y').to_euler()
def area(n,l,e,s):
 d=bpy.data.lights.new(n,'AREA');d.energy=e;d.shape='DISK';d.size=s
 o=bpy.data.objects.new(n,d);scene.collection.objects.link(o);o.location=Vector(l);aim(o,center)
area('Key',(-1.4,-2,2.5),550,2.2);area('Fill',(2,1,1.4),400,2.5);area('Rim',(0,2,2.4),550,1.8);area('Front',(0,-3,1.1),180,2.8)
data=bpy.data.cameras.new('Camera');cam=bpy.data.objects.new('Camera',data);scene.collection.objects.link(cam);scene.camera=cam
data.type='ORTHO';data.ortho_scale=1.12
bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.006));ground=bpy.context.object
mat=bpy.data.materials.new('Stage');mat.diffuse_color=(.075,.086,.11,1.);mat.use_nodes=True;mat.node_tree.nodes.get('Principled BSDF').inputs['Base Color'].default_value=(.075,.086,.11,1.);mat.node_tree.nodes.get('Principled BSDF').inputs['Roughness'].default_value=.9
ground.data.materials.append(mat)
for name,clip,t,campos in [('Frente','Idle',1.0,(.2,-3.4,1.02)),('Costas','Idle',1.0,(.4,3.4,1.02)),('Corrida','Run',.23,(2.3,-3,1.25)),('Ataque','Strike',.60,(2.3,-3,1.25))]:
 act=next(ac for an,ac in actions.items() if an.startswith(clip))
 rig.animation_data.action=act
 frame=act.frame_range[0]+t*30
 scene.frame_set(int(frame),subframe=frame%1);bpy.context.view_layer.update()
 cam.location=campos;aim(cam,center)
 scene.render.filepath=str(out/(name+'.png'))
 bpy.ops.render.render(write_still=True)
print('FITTED',json.dumps({'raw_triangles':nraw,'mobile_triangles':triangles(armor),'bounds':bounds(armor)}),flush=True)
