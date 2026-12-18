import bpy,sys,math,json
from mathutils import Matrix,Vector,Quaternion
from pathlib import Path
a=sys.argv[sys.argv.index('--')+1:];target_path,source_path,out=map(Path,a)
bpy.ops.wm.open_mainfile(filepath=str(target_path.resolve()))
scene=bpy.context.scene;scene.render.fps=30
target=next(o for o in scene.objects if o.type=='ARMATURE')
body=next(o for o in scene.objects if o.type=='MESH' and o.parent==target)
scene_objs=set(scene.objects)
bpy.ops.import_scene.gltf(filepath=str(source_path.resolve()))
added=[o for o in scene.objects if o not in scene_objs]
source=next(o for o in added if o.type=='ARMATURE')
source_meshes=[o for o in added if o.type=='MESH' and not o.hide_render]
clips={'Idle':'Idle_Loop','Run':'Jog_Fwd_Loop','Strike':'Sword_Attack','Dash':'Roll','Hit':'Hit_Chest','Death':'Death01'}
source_actions={name:next(a for a in bpy.data.actions if a.name.startswith(src)) for name,src in clips.items()}
for track in source.animation_data.nla_tracks:track.mute=True
for track in list(target.animation_data.nla_tracks):target.animation_data.nla_tracks.remove(track)
target.animation_data.action=None
def update():bpy.context.view_layer.update()
mp={'Pelvis':'DEF-hips','Spine':'DEF-spine.001','Chest':'DEF-spine.003','Neck':'DEF-neck','Head':'DEF-head'}
for s,q in [('R','L'),('L','R')]:
 for t,ss in [('Clavicle','shoulder'),('UpperArm','upper_arm'),('Forearm','forearm'),('Hand','hand'),('Fingers','f_middle.01'),('Fingers2','f_middle.02'),('Thumb','thumb.01'),('Thigh','thigh'),('Shin','shin'),('Foot','foot')]:mp[t+'_'+s]='DEF-'+ss+'.'+q
# Both source and target use a T-pose, front -Y, and equivalent spatial side mapping.
dst_rest={n:(target.matrix_world@target.data.bones[n].matrix_local).to_quaternion() for n in mp}
src_rest={s:(source.matrix_world@source.data.bones[s].matrix_local).to_quaternion() for s in mp.values()}
tar_inv=target.matrix_world.to_quaternion().inverted()
scale=target.data.bones['Thigh_R'].length+target.data.bones['Shin_R'].length
scale/=source.data.bones['DEF-thigh.L'].length+source.data.bones['DEF-shin.L'].length
actions=[]
report={}
for name,source_action in source_actions.items():
 source.animation_data.action=source_action
 act=bpy.data.actions.new(name);act.use_fake_user=True
 target.animation_data.action=act
 start,end=map(round,source_action.frame_range);last={}
 floors=[]
 for f in range(start,end+1):
  scene.frame_set(f)
  for pb in target.pose.bones:pb.rotation_mode='QUATERNION';pb.rotation_quaternion=Quaternion();pb.location=(0,0,0);pb.scale=(1,1,1)
  update()
  # Transfer rotation deltas in world space, independent of bone roll and local axes.
  for n,s in mp.items():
   sb=source.pose.bones[s];db=target.pose.bones[n]
   delta=(source.matrix_world@sb.matrix).to_quaternion()@src_rest[s].inverted()
   q=tar_inv@delta@dst_rest[n]
   db.matrix=Matrix.Translation(db.head)@q.to_matrix().to_4x4();update()
  # Retain in-place motion: only vertical hip translation, adjusted for target proportions.
  sh=source.pose.bones['DEF-hips'];sr=source.data.bones['DEF-hips']
  dz=((source.matrix_world@sh.head).z-(source.matrix_world@sr.head_local).z)*scale
  pelvis=target.pose.bones['Pelvis'];pelvis.location=pelvis.bone.matrix_local.to_quaternion().inverted()@Vector((0,0,dz));update()
  # Match floor clearance to the source animation (preserve flight and avoid penetration).
  dg=bpy.context.evaluated_depsgraph_get()
  def minz(o):
   o=o.evaluated_get(dg);m=o.to_mesh();z=min((o.matrix_world@v.co).z for v in m.vertices);o.to_mesh_clear();return z
  floor=minz(body)
  source_floor=min((minz(o) for o in source_meshes),default=0.0)
  desired=max(0.,source_floor*scale)
  correction=max(-.06,min(.06,desired-floor)) if name in ('Idle','Run','Strike','Hit') else -floor
  pelvis.location+=pelvis.bone.matrix_local.to_quaternion().inverted()@Vector((0,0,correction));update()
  floors.append((f,round(source_floor,4),round(floor+correction,4)))
  for b in target.pose.bones:
   q=b.rotation_quaternion.copy()
   if b.name in last and q.dot(last[b.name])<0:q.negate();b.rotation_quaternion=q
   last[b.name]=q.copy()
   b.keyframe_insert(data_path='rotation_quaternion',frame=f-start+1,group=b.name)
   if b.name=='Pelvis':b.keyframe_insert(data_path='location',frame=f-start+1,group=b.name)
 for fc in act.fcurves:
  for kp in fc.keyframe_points:kp.interpolation='LINEAR'
 actions.append(act)
 report[name]={'source':clips[name],'frames':[start,end],'floor_samples':floors}
 print('RETARGETED',name,start,end,flush=True)
# Remove source preview assets before export. Preserve just this retargeted test.
for obj in added:
 if obj.name in bpy.data.objects:bpy.data.objects.remove(obj,do_unlink=True)
for ac in list(bpy.data.actions):
 if ac not in actions:bpy.data.actions.remove(ac)
for name,act in zip(clips,actions):act.name=name
target.animation_data.action=None
for act in actions:
 track=target.animation_data.nla_tracks.new();track.name=act.name;track.strips.new(act.name,1,act);track.mute=True
scene.frame_start=1;scene.frame_end=max(round(ac.frame_range[1]) for ac in actions);scene.frame_set(1)
bpy.ops.object.select_all(action='DESELECT');target.select_set(True);body.select_set(True);bpy.context.view_layer.objects.active=target
out.mkdir(parents=True,exist_ok=True)
bpy.ops.export_scene.gltf(filepath=str(out/'Alvorada_Mobile.glb'),export_format='GLB',use_selection=True,export_animation_mode='ACTIONS',export_animations=True,export_anim_slide_to_zero=True,export_frame_range=False,export_tangents=True,export_skins=True)
(out/'retarget.json').write_text(json.dumps({'source':'Quaternius UAL Standard / CC0','clips':report,'scale':scale},indent=2))
