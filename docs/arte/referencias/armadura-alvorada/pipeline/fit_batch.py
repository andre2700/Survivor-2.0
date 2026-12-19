"""Fit six Tripo source meshes onto the existing Alvorada armature.
Usage: blender -b -t 6 --python fit_batch.py -- body.glb chest.glb raw_dir output_dir
No rigging service or new animations required.
"""
import bpy,sys,json,math
from mathutils import Vector
from pathlib import Path
hero,chest,raw,out=map(Path,sys.argv[sys.argv.index('--')+1:])
out.mkdir(parents=True,exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene; scene.render.fps=30
bpy.ops.import_scene.gltf(filepath=str(hero.resolve()))
rig=next(o for o in scene.objects if o.type=='ARMATURE')
actions={a.name:a for a in bpy.data.actions}
for tr in rig.animation_data.nla_tracks:tr.mute=True
rig.animation_data.action=None
for b in rig.pose.bones:b.matrix_basis.identity()
bpy.context.view_layer.update()
def bounds(o):return [(min(v.co[i] for v in o.data.vertices),max(v.co[i] for v in o.data.vertices)) for i in range(3)]
def tris(o):
 o.data.calc_loop_triangles();return len(o.data.loop_triangles)
def import_mesh(path,name):
 before=set(scene.objects);bpy.ops.import_scene.gltf(filepath=str(path.resolve()))
 added=[o for o in scene.objects if o not in before];meshes=[o for o in added if o.type=='MESH']
 assert meshes
 bpy.ops.object.select_all(action='DESELECT')
 for o in meshes:o.select_set(True)
 bpy.context.view_layer.objects.active=meshes[0];bpy.ops.object.convert(target='MESH');bpy.ops.object.join()
 o=bpy.context.object;world=o.matrix_world.copy();o.parent=None;o.matrix_world=world
 bpy.ops.object.transform_apply(location=True,rotation=True,scale=True);o.name=name
 for n in added:
  if n!=o and n.name in bpy.data.objects:bpy.data.objects.remove(n,do_unlink=True)
 return o
pieces=[];report={}
def fit(name,source,size,center,budget,weight,orient=None):
 o=import_mesh(raw/(source+'.glb'),name)
 if orient:
  for v in o.data.vertices:v.co=Vector(orient(v.co))
 b=bounds(o);scale=[size[i]/max(1e-6,b[i][1]-b[i][0]) for i in range(3)];mid=[sum(x)/2 for x in b]
 for v in o.data.vertices:v.co=Vector([(v.co[i]-mid[i])*scale[i]+center[i] for i in range(3)])
 n=tris(o)
 if n>budget:
  m=o.modifiers.new('Mobile optimization','DECIMATE');m.ratio=budget/n
  bpy.context.view_layer.objects.active=o;bpy.ops.object.modifier_apply(modifier=m.name)
 o.data.update();report[name]={'original_triangles':n,'mobile_triangles':tris(o),'bounds':bounds(o)}
 bind(o,weight);pieces.append(o);return o
def bind(o,weight):
 o.vertex_groups.clear();groups={}
 for v in o.data.vertices:
  for bone,w in weight(v.co).items():
   if w<1e-5:continue
   assert rig.data.bones.get(bone),bone
   if bone not in groups:groups[bone]=o.vertex_groups.new(name=bone)
   groups[bone].add([v.index],w,'REPLACE')
 o.parent=rig;mod=o.modifiers.new('Alvorada skin','ARMATURE');mod.object=rig
def rigid(b):return lambda v:{b:1.}
def smooth(t):t=min(1,max(0,t));return t*t*(3-2*t)
def leg(s):return lambda v:{'Shin_'+s:smooth((v.z-.045)/.065),'Foot_'+s:1-smooth((v.z-.045)/.065)}
def waist(v):
 t=.75*smooth((.465-v.z)/.10);side='R' if v.x>0 else 'L'
 return {'Pelvis':1-t,'Thigh_'+side:t}
def mirror(src,name,weight):
 o=src.copy();o.data=src.data.copy();scene.collection.objects.link(o);o.name=name
 for v in o.data.vertices:v.co.x=-v.co.x
 o.data.flip_normals();o.data.update()
 for m in list(o.modifiers):o.modifiers.remove(m)
 bind(o,weight);pieces.append(o);report[name]={'mobile_triangles':tris(o),'bounds':bounds(o),'mirrored_from':src.name}
 return o
print('BONES',[(b.name,tuple(round(x,3) for x in b.head_local),tuple(round(x,3) for x in b.tail_local)) for b in rig.data.bones],flush=True)
r=lambda b:rig.data.bones[b].head_local
p=r('UpperArm_R');s=fit('Ombreira_R','Ombreira',(.135,.140,.115),(p.x+.039,p.y,p.z),2600,rigid('UpperArm_R'))
mirror(s,'Ombreira_L',rigid('UpperArm_L'))
p=r('Forearm_R');s=fit('Bracadeira_R','Bracadeira',(.117,.104,.100),(p.x+.064,p.y,p.z),1800,rigid('Forearm_R'),lambda v:(v.z,v.y,-v.x))
mirror(s,'Bracadeira_L',rigid('Forearm_L'))
s=fit('Perneira_R','Perneira',(.128,.196,.310),(.073,-.016,.145),3300,leg('R'))
mirror(s,'Perneira_L',leg('L'))
fit('Cinto_Tabardo','Cinto_Tabardo',(.230,.185,.200),(0,-.005,.440),3600,waist)
fit('Espada','Espada',(.135,.035,.600),(-.396,-.025,.870),1700,rigid('Hand_L'),lambda v:(-v.x,v.y,-v.z))
fit('Escudo','Escudo',(.214,.040,.290),(.290,-.068,.700),2200,rigid('Forearm_R'))
bpy.ops.object.select_all(action='DESELECT');rig.select_set(True)
for o in pieces:o.select_set(True)
bpy.context.view_layer.objects.active=rig
bpy.ops.export_scene.gltf(filepath=str(out/'Traje_Alvorada_Lote01.glb'),export_format='GLB',use_selection=True,export_animations=False,export_skins=True,export_tangents=True)
(out/'report.json').write_text(json.dumps(report,indent=2))
# Existing peitoral: import and bind to the same rig for preview.
before=set(scene.objects);bpy.ops.import_scene.gltf(filepath=str(chest.resolve()))
added=[o for o in scene.objects if o not in before]
armor=next(o for o in added if o.type=='MESH')
armor.parent=rig
for m in armor.modifiers:
 if m.type=='ARMATURE':m.object=rig
for o in added:
 if o!=armor and o.name in bpy.data.objects:bpy.data.objects.remove(o,do_unlink=True)
scene.render.engine='CYCLES';scene.cycles.samples=8;scene.cycles.use_denoising=False;scene.cycles.device='CPU'
scene.render.resolution_x=460;scene.render.resolution_y=500;scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG';scene.view_settings.view_transform='AgX';scene.view_settings.look='AgX - Medium High Contrast';scene.view_settings.exposure=-.65
scene.world=bpy.data.worlds.new('StageWorld');scene.world.color=(.23,.23,.23)
center=Vector((0,0,.49))
def aim(o,target):o.rotation_euler=(target-o.location).to_track_quat('-Z','Y').to_euler()
def area(n,l,e,s):
 d=bpy.data.lights.new(n,'AREA');d.energy=e;d.shape='DISK';d.size=s
 o=bpy.data.objects.new(n,d);scene.collection.objects.link(o);o.location=Vector(l);aim(o,center)
area('Key',(-1.4,-2,2.5),550,2.2);area('Fill',(2,1,1.4),400,2.5);area('Rim',(0,2,2.4),550,1.8);area('Front',(0,-3,1.1),180,2.8)
data=bpy.data.cameras.new('Camera');cam=bpy.data.objects.new('Camera',data);scene.collection.objects.link(cam);scene.camera=cam
data.type='ORTHO';data.ortho_scale=1.44
bpy.ops.mesh.primitive_plane_add(size=100,location=(0,0,-.008));ground=bpy.context.object
mat=bpy.data.materials.new('Stage');mat.diffuse_color=(.075,.086,.11,1.);mat.use_nodes=True;mat.node_tree.nodes.get('Principled BSDF').inputs['Base Color'].default_value=(.075,.086,.11,1.);mat.node_tree.nodes.get('Principled BSDF').inputs['Roughness'].default_value=.9;ground.data.materials.append(mat)
for name,clip,t,pos in [('Frente','Idle',1.0,(.2,-3.4,1.02)),('Costas','Idle',1.0,(.4,3.4,1.02)),('Corrida','Run',.23,(2.3,-3,1.25)),('Ataque','Strike',.60,(2.3,-3,1.25)),('Repouso',None,0,(0,-3.4,.49))]:
 if clip:
  act=next(ac for an,ac in actions.items() if an.startswith(clip));rig.animation_data.action=act
  frame=act.frame_range[0]+t*30;scene.frame_set(int(frame),subframe=frame%1)
 else:
  rig.animation_data.action=None
  for b in rig.pose.bones:b.matrix_basis.identity()
 bpy.context.view_layer.update();cam.location=pos;aim(cam,center)
 scene.render.filepath=str(out/(name+'.png'));bpy.ops.render.render(write_still=True)
print('FITTED',json.dumps(report),flush=True)
