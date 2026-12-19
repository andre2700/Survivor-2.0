extends Node3D
class_name VeilHero
const A=preload("res://art.gd")
const ALVORADA=preload("res://assets/Alvorada_Mobile.glb")
const PEITORAL_ALVORADA=preload("res://assets/Peitoral_Alvorada.glb")
const TRAJE_ALVORADA=preload("res://assets/Traje_Alvorada_Lote01.glb")
const GUARDIAN=preload("res://assets/Guardian_Mobile.glb")
var generated_visual:=true
var legacy_guardian:=false
var dodge_anim_time:=0.
var hit_anim_time:=0.
var fallen:=false
var guardian_scene:Node3D
var guardian_skeleton:Skeleton3D
var guardian_player:AnimationPlayer
var guardian_clip:=""
var torso_equipment:MeshInstance3D
var modular_equipment:Dictionary={}
var rig:Node3D
var torso:Node3D
var arm_l:Node3D
var arm_r:Node3D
var elbow_l:Node3D
var elbow_r:Node3D
var leg_l:Node3D
var leg_r:Node3D
var knee_l:Node3D
var knee_r:Node3D
var head:Node3D
var grip:Node3D
var cape:Node3D
var cape_end:Node3D
var wing_l:Node3D
var wing_r:Node3D
var loadout:=[0,0,0]
var walk_phase:=0.
var attack_time:=0.
var time:=0.
var energy:=Color("#64e5db")
var cloth_color:=Color("#176b6e")
var steel:Color
var steel_dark:Color
var trim:Color
var black:=Color("#141d27")
var leather:=Color("#44313a")
var runebright:Color
func _ready()->void:build()
func build()->void:
	if is_instance_valid(rig):
		remove_child(rig);rig.queue_free()
	var tier:=int(loadout[0])
	steel=[Color("#354858"),Color("#245758"),Color("#493444")][tier]
	steel_dark=steel.darkened(.42)
	trim=[Color("#b69456"),Color("#8ac5b8"),Color("#d09c57")][tier]
	energy=[Color("#66edda"),Color("#55f0b5"),Color("#ffad58")][tier]
	runebright=energy.lightened(.32)
	cloth_color=Color("#155c64") if loadout[2]==0 else Color("#873342")
	rig=A.group(self)
	if generated_visual:
		build_generated(tier)
		return
	# Real articulated character proportions, sculpted individual armor parts.
	torso=A.group(rig,Vector3(0,1.05,0))
	A.loft(torso,Vector3.ZERO,[[-.20,.21,.16,0.],[-.05,.265,.20,0.],[.14,.27,.17,0.],[.37,.38,.22,0.],[.47,.32,.18,0.],[.55,.17,.13,0.]],black,0.,16)
	A.loft(torso,Vector3.ZERO,[[-.02,.215,.18,.005],[.10,.22,.20,.015],[.27,.34,.245,.005],[.39,.36,.205,0],[.47,.22,.15,-.02]],steel,.53,16)
	# Central cuirass with overlapping leaf plates, gilded ridge and carved flare.
	A.plate(torso,Vector3(0,.24,.208),[[-.32,.18],[-.22,.26],[0,.19],[.22,.26],[.32,.18],[.24,-.09],[0,-.22],[-.24,-.09]],.115,trim,.55,.12,.035)
	A.plate(torso,Vector3(0,.24,.275),[[-.27,.16],[-.18,.21],[0,.14],[.18,.21],[.27,.16],[.20,-.09],[0,-.18],[-.20,-.09]],.085,steel,.55,.12,.075)
	A.plate(torso,Vector3(0,.25,.376),[[0,.135],[.077,.04],[.055,-.06],[0,-.125],[-.055,-.06],[-.077,.04]],.038,trim,.55,.20,.04)
	A.sphere(torso,Vector3(0,.273,.433),Vector3(.048,.064,.048),energy,0.,2.3,12)
	for s in [-1,1]:
		A.edge_path(torso,[Vector3(.05*s,.43,.355),Vector3(.18*s,.44,.31),Vector3(.26*s,.35,.32),Vector3(.21*s,.24,.35),Vector3(.10*s,.17,.38)],.014,trim,.5)
		A.edge_path(torso,[Vector3(.055*s,.265,.405),Vector3(.145*s,.30,.378),Vector3(.19*s,.36,.337)],.010,trim,.5)
		for j in range(3):
			A.sphere(torso,Vector3((.135+j*.033)*s,.17+j*.065,.36-j*.018),Vector3(.018,.018,.012),trim,.6)
		for j in range(3):
			A.plate(torso,Vector3(.15*s,-.015-j*.074,.18),[[-.14,.055],[.14,.055],[.11,-.06],[-.10,-.06]],.06,steel_dark.lerp(steel,j*.22),.50,.10,.015)
	# Waist cinch, sculpted buckle, tassets and ornamental cloth.
	A.loft(torso,Vector3(0,-.13,0),[[-.045,.26,.20,0.],[.045,.27,.21,0.]],leather,0.,16)
	A.plate(torso,Vector3(0,-.14,.232),[[-.12,.063],[.12,.063],[.105,-.065],[-.105,-.065]],.08,trim,.6,.24,.035)
	A.plate(torso,Vector3(0,-.14,.291),[[0,.05],[.045,0],[0,-.05],[-.045,0]],.02,steel_dark,.45,.12,.01)
	for s in [-1,1]:
		for j in range(3):
			var p=A.plate(torso,Vector3(.255*s,-.17-j*.095,.115),[[-.11,.065],[.11,.065],[.14,-.095],[0,-.134],[-.14,-.095]],.10,trim if j==0 else steel,.52,.16,.025)
			p.rotation.y=.48*s
			p.rotation.z=.14*s
		var inner=A.plate(torso,Vector3(.09*s,-.35,.295),[[-.08,.18],[.08,.18],[.10,-.25],[0,-.32],[-.1,-.25]],.035,cloth_color,0.,.08,.01)
		inner.rotation.z=-s*.045
		A.edge_path(torso,[Vector3(.02*s,-.24,.317),Vector3(.015*s,-.57,.317),Vector3(.09*s,-.655,.317),Vector3(.18*s,-.57,.317),Vector3(.16*s,-.23,.317)],.012,trim,.4)
	# Tall angular helmet, slit visor, sculpted faceguard and embossed brow.
	head=A.group(torso,Vector3(0,.70,0))
	head.scale=Vector3(.80,.86,.80)
	A.loft(head,Vector3.ZERO,[[-.24,.15,.13,.03],[-.15,.218,.175,.022],[.055,.247,.205,.005],[.21,.202,.185,-.015],[.30,.13,.126,-.035],[.34,.045,.057,-.05]],steel,.50,16)
	A.plate(head,Vector3(0,.065,.17),[[-.238,.14],[-.15,.19],[0,.135],[.15,.19],[.238,.14],[.215,-.035],[.095,-.16],[0,-.21],[-.095,-.16],[-.215,-.035]],.11,trim,.52,.115,.025)
	A.plate(head,Vector3(0,.065,.24),[[-.21,.10],[-.14,.145],[0,.09],[.14,.145],[.21,.10],[.18,-.039],[.085,-.145],[0,-.19],[-.085,-.145],[-.18,-.039]],.075,steel_dark,.38,.11,.021)
	for s in [-1,1]:
		A.plate(head,Vector3(.105*s,.085,.297),[[-.085,-.015],[.075,.04],[.075,-.006],[-.085,-.05]],.025,black,.05,.06,.003).rotation.z=-.10*s
		var eye=A.plate(head,Vector3(.104*s,.082,.319),[[-.079,-.01],[.071,.031],[.071,.009],[-.079,-.034]],.014,runebright,0.,.04,.001)
		eye.rotation.z=-.10*s
		eye.material_override=A.mat(runebright,0.,2.2)
		A.plate(head,Vector3(.122*s,-.087,.29),[[-.085,.083],[.095,.085],[.045,-.108],[-.005,-.13],[-.07,-.07]],.065,steel,.63,.12,.026)
		A.edge_path(head,[Vector3(.045*s,-.07,.345),Vector3(.09*s,-.145,.335),Vector3(.18*s,-.065,.301)],.014,trim,.56)
		A.sphere(head,Vector3(.232*s,.025,.012),Vector3(.038,.058,.05),trim,.6)
		A.edge_path(head,[Vector3(.19*s,.16,.18),Vector3(.16*s,.245,.11),Vector3(.10*s,.30,-.03)],.019,trim,.5)
		if tier>=1:
			A.horn(head,[Vector3(.20*s,.19,-.01),Vector3(.27*s,.29,-.025),Vector3(.33*s,.38,-.07),Vector3((.42 if tier==2 else .30)*s,.48,-.13)],.065,trim,.58)
	A.plate(head,Vector3(0,.178,.20),[[0,.14],[.06,.024],[0,-.115],[-.06,.024]],.055,trim,.62,.18,.035)
	A.plate(head,Vector3(0,-.095,.328),[[0,.085],[.026,.04],[.031,-.12],[-.031,-.12],[-.026,.04]],.036,trim,.65,.16,.02)
	arm_l=create_arm(-1);arm_r=create_arm(1)
	for arm in [arm_l,arm_r]:arm.scale=Vector3(.88,1.,.89)
	elbow_l=arm_l.get_node("Elbow");elbow_r=arm_r.get_node("Elbow")
	grip=A.group(elbow_r,Vector3(0,-.29,.08))
	grip.rotation=Vector3(.27,0,-.15)
	forge_weapon(grip,int(loadout[1]),tier)
	var shield=A.group(elbow_l,Vector3(-.065,-.14,.17))
	shield.rotation=Vector3(-.05,-.15,-.10)
	var she=[[-.26,.32],[0,.40],[.26,.32],[.27,-.04],[.16,-.26],[0,-.42],[-.16,-.26],[-.27,-.04]]
	A.plate(shield,Vector3.ZERO,she,.13,trim,.61,.10,.045)
	A.plate(shield,Vector3(0,0,.105),[[-.22,.28],[0,.35],[.22,.28],[.23,-.03],[.13,-.22],[0,-.35],[-.13,-.22],[-.23,-.03]],.08,steel_dark,.55,.17,.075)
	for s in [-1,1]:
		A.edge_path(shield,[Vector3(.02*s,.26,.19),Vector3(.15*s,.19,.20),Vector3(.12*s,-.11,.22),Vector3(0,-.26,.20)],.015,trim,.65)
	A.plate(shield,Vector3(0,.035,.225),[[0,.15],[.075,0],[0,-.15],[-.075,0]],.04,trim,.5,.15,.035)
	A.sphere(shield,Vector3(0,.034,.278),Vector3(.046,.079,.026),energy,0.,1.8)
	leg_l=create_leg(-1);leg_r=create_leg(1)
	knee_l=leg_l.get_node("Knee");knee_r=leg_r.get_node("Knee")
	cape=null;cape_end=null;wing_l=null;wing_r=null
	if loadout[2]<2:
		cape=A.group(torso,Vector3(0,.42,-.23))
		cape.rotation.x=-.12
		A.cloth(cape,Vector3.ZERO,.29,.52,cloth_color,.25,4.)
		cape_end=A.group(cape,Vector3(0,-.49,-.14))
		A.cloth(cape_end,Vector3.ZERO,.36,.76,cloth_color,.50,4.)
		for s in [-1,1]:
			A.edge_path(cape_end,[Vector3(.34*s,0,-.023),Vector3(.40*s,-.3,-.095),Vector3(.48*s,-.60,-.17),Vector3(.51*s,-.71,-.21)],.014,trim,.1)
			A.sphere(torso,Vector3(.27*s,.43,.06),Vector3(.085,.07,.085),trim,.55)
	else:
		wing_l=make_wing(-1);wing_r=make_wing(1)
		wing_l.scale=Vector3.ONE*.86;wing_r.scale=Vector3.ONE*.86
	A.batch_parts(rig)
func create_arm(s:int)->Node3D:
	var arm=A.group(torso,Vector3(.335*s,.355,0))
	A.loft(arm,Vector3.ZERO,[[-.32,.105,.11,0],[-.21,.12,.12,0],[0,.16,.17,0],[.115,.14,.15,0]],black,0.,12)
	# Multi-layer raised pauldrons on a rounded shoulder base.
	A.sphere(arm,Vector3(.07*s,.055,0),Vector3(.235,.17,.215),steel_dark,.55,0.,16)
	for j in range(3):
		var p=A.plate(arm,Vector3((.085+j*.025)*s,.105-j*.102,.085),[[-.18,.03],[-.12,.13],[.10,.12],[.20,.015],[.15,-.105],[-.14,-.09]],.21,trim if j==0 else steel,.58,.12,.06)
		p.rotation=Vector3(-.18,.36*s,.16*s)
	if loadout[0]>=1:A.horn(arm,[Vector3(.13*s,.15,-.03),Vector3(.24*s,.23,-.03),Vector3(.33*s,.31,-.08)],.085,trim,.55)
	var e=A.group(arm,Vector3(.018*s,-.30,0));e.name="Elbow"
	A.sphere(e,Vector3.ZERO,Vector3(.125,.12,.13),trim,.52)
	A.loft(e,Vector3.ZERO,[[-.29,.092,.095,.035],[-.19,.125,.12,.025],[-.06,.14,.13,.01],[.03,.11,.11,0]],steel_dark,.35,12)
	A.plate(e,Vector3(0,-.13,.102),[[-.125,.12],[.125,.12],[.092,-.16],[0,-.175],[-.092,-.16]],.075,trim,.5,.13,.018)
	A.plate(e,Vector3(0,-.13,.16),[[-.095,.09],[.095,.09],[.066,-.13],[-.066,-.13]],.052,steel,.6,.14,.055)
	A.sphere(e,Vector3(0,-.28,.043),Vector3(.10,.093,.11),leather,0.)
	for j in range(4):
		A.sphere(e,Vector3((j-1.5)*.042,-.29,.116),Vector3(.024,.055,.026),steel,.45)
	return arm
func create_leg(s:int)->Node3D:
	var leg=A.group(rig,Vector3(.165*s,.92,0))
	A.loft(leg,Vector3.ZERO,[[-.44,.115,.115,0],[-.27,.138,.13,0],[-.08,.15,.16,0],[.03,.15,.14,0]],black,0.,12)
	A.plate(leg,Vector3(0,-.15,.115),[[-.13,.14],[.13,.14],[.11,-.15],[0,-.20],[-.11,-.15]],.10,steel,.51,.12,.04)
	var k=A.group(leg,Vector3(0,-.43,0));k.name="Knee"
	A.sphere(k,Vector3(0,0,.035),Vector3(.13,.12,.13),steel,.5)
	A.plate(k,Vector3(0,.006,.135),[[0,.14],[.12,.04],[.09,-.095],[0,-.14],[-.09,-.095],[-.12,.04]],.06,trim,.65,.16,.04)
	A.loft(k,Vector3.ZERO,[[-.41,.103,.10,.02],[-.30,.12,.13,0],[-.13,.14,.115,0],[-.055,.11,.105,0]],steel,.55,12)
	A.plate(k,Vector3(0,-.22,.12),[[0,.12],[.10,.07],[.077,-.17],[0,-.22],[-.077,-.17],[-.10,.07]],.08,steel_dark,.50,.14,.045)
	A.edge_path(k,[Vector3(0,-.10,.213),Vector3(0,-.35,.193)],.016,trim,.6)
	A.loft(k,Vector3(0,-.41,.065),[[-.075,.13,.22,.04],[-.025,.145,.235,.04],[.04,.122,.205,.03],[.09,.09,.12,-.02]],steel_dark,.48,12)
	for j in range(3):A.plate(k,Vector3(0,-.37,.115+j*.050),[[-.115,.03],[.115,.03],[.12,-.03],[-.12,-.03]],.054,steel,.6,.12,.015).rotation.x=PI/2.
	return leg
func make_wing(s:int)->Node3D:
	var w=A.group(torso,Vector3(.20*s,.43,-.24))
	var bone=Color("#957c62");var feather=Color("#c7e3d5")
	A.horn(w,[Vector3.ZERO,Vector3(.39*s,.32,-.12),Vector3(.78*s,.75,-.23),Vector3(1.25*s,.97,-.31)],.08,trim,.38)
	for i in range(7):
		var p=Vector3((.26+i*.137)*s,.20+i*.091,-.16-i*.02)
		var f=A.plate(w,p,[[-.07,.24],[.08,.24],[.13,-.03],[.08,-.24],[0,-.68-i*.015],[-.085,-.26],[-.12,-.02]],.045,feather.lerp(energy,float(i)*.055),.12,.13,.035)
		f.rotation=Vector3(.24,.04*s,s*(.20+i*.105))
		A.edge_path(f,[Vector3(0,.16,.047),Vector3(0,-.45,.055)],.010,bone,.35)
	return w
func forge_weapon(g:Node3D,kind:int,tier:int)->void:
	var metal=Color("#b9ced2").lerp(trim,.28)
	var grip_length=.43 if kind==0 else .76
	A.link(g,Vector3(0,-.24,0),Vector3(0,grip_length,0),.055,leather,.055)
	for i in range(7):
		A.cylinder(g,Vector3(0,-.19+i*.082,0),.066,.066,.023,trim,8,Vector3.ZERO,.4)
	A.sphere(g,Vector3(0,-.25,0),Vector3(.083,.075,.083),trim,.65)
	if kind==0:
		for s in [-1,1]:
			A.horn(g,[Vector3(0,.25,0),Vector3(.17*s,.27,0),Vector3(.28*s,.37,0),Vector3(.34*s,.44,.01)],.06,trim,.6)
		A.plate(g,Vector3(0,.76,0),[[-.115,-.43],[-.16,-.26],[-.105,.30],[0,.61],[.105,.30],[.16,-.26],[.115,-.43]],.09,metal,.67,.13,.095)
		A.plate(g,Vector3(0,.79,.112),[[-.026,-.36],[.026,-.36],[.018,.32],[0,.46],[-.018,.32]],.014,energy,.30,.10,.025).material_override=A.mat(energy,.2,1.5)
		A.sphere(g,Vector3.ZERO+Vector3(0,.29,.10),Vector3(.075,.075,.055),energy,0.,1.6)
	elif kind==1:
		A.plate(g,Vector3(.1,.88,0),[[-.19,.15],[.01,.22],[.5,.47],[.61,.23],[.56,-.23],[.31,-.33],[.01,-.10],[-.19,-.12]],.13,trim,.55,.10,.06)
		A.plate(g,Vector3(.17,.88,.03),[[-.17,.11],[.03,.18],[.46,.39],[.53,.20],[.46,-.21],[.25,-.24],[.03,-.07],[-.17,-.08]],.10,metal,.65,.12,.05)
		A.plate(g,Vector3(.10,.9,.125),[[0,.125],[.07,0],[0,-.125],[-.07,0]],.035,energy,.2,.14,.01).material_override=A.mat(energy,.15,1.6)
	else:
		for s in [-1,1]:
			A.horn(g,[Vector3(0,.53,0),Vector3(.17*s,.81,0),Vector3(.29*s,1.13,0),Vector3(.15*s,1.39,0)],.055,trim,.52)
		A.loft(g,Vector3(0,1.04,0),[[-.27,.01,.01,0],[-.12,.125,.12,0],[.1,.15,.135,0],[.32,0.01,0.01,0]],energy,.15,6,2.)
		A.halo(g,Vector3(0,1.1,0),.85,Color(energy,.50))
func select_visual(use_generated:bool)->void:
	generated_visual=use_generated
	legacy_guardian=false
	build()
func cycle_visual()->void:
	if generated_visual and not legacy_guardian:
		legacy_guardian=true
	elif legacy_guardian:
		generated_visual=false
		legacy_guardian=false
	else:
		generated_visual=true
	build()
func attach_generated(slot:String,bone:String,origin:Vector3,scale_factor:float)->Node3D:
	var idx=guardian_skeleton.find_bone(bone)
	assert(idx>=0)
	var socket=BoneAttachment3D.new()
	socket.name=slot
	socket.bone_name=bone
	guardian_skeleton.add_child(socket)
	var mount=Node3D.new()
	mount.name="Mount"
	socket.add_child(mount)
	mount.transform=guardian_skeleton.get_bone_global_rest(idx).affine_inverse()*Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*scale_factor),origin)
	return mount
# Independent skinned equipment, sharing the active body skeleton.
func equip_torso(piece:PackedScene)->void:
	if is_instance_valid(torso_equipment):
		torso_equipment.get_parent().remove_child(torso_equipment)
		torso_equipment.queue_free()
	torso_equipment=null
	if piece==null:return
	var source=piece.instantiate()
	var donor=source.find_children("*","Skeleton3D",true,false)[0] as Skeleton3D
	var mesh=source.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
	assert(mesh.skin!=null and donor.get_bone_count()==guardian_skeleton.get_bone_count())
	for i in range(donor.get_bone_count()):
		var idx=guardian_skeleton.find_bone(donor.get_bone_name(i))
		assert(idx>=0 and donor.get_bone_global_rest(i).is_equal_approx(guardian_skeleton.get_bone_global_rest(idx)))
	mesh.owner=null
	mesh.get_parent().remove_child(mesh)
	guardian_skeleton.add_child(mesh)
	mesh.name="TorsoEquipment"
	mesh.skeleton=mesh.get_path_to(guardian_skeleton)
	torso_equipment=mesh
	source.free()
# Load separately authored pieces once and rebind them to the hero's existing skeleton.
# Both mirrored sides stay independently addressable for later inventory/equipment.
func equip_kit(piece:PackedScene)->void:
	for part in modular_equipment.values():
		if is_instance_valid(part):
			part.get_parent().remove_child(part)
			part.queue_free()
	modular_equipment.clear()
	if piece==null:return
	var source=piece.instantiate()
	var donor=source.find_children("*","Skeleton3D",true,false)[0] as Skeleton3D
	assert(donor.get_bone_count()==guardian_skeleton.get_bone_count())
	for i in range(donor.get_bone_count()):
		var idx=guardian_skeleton.find_bone(donor.get_bone_name(i))
		assert(idx>=0 and donor.get_bone_global_rest(i).is_equal_approx(guardian_skeleton.get_bone_global_rest(idx)))
	for mesh in source.find_children("*","MeshInstance3D",true,false):
		assert(mesh.skin!=null)
		mesh.owner=null
		mesh.get_parent().remove_child(mesh)
		guardian_skeleton.add_child(mesh)
		mesh.skeleton=mesh.get_path_to(guardian_skeleton)
		modular_equipment[String(mesh.name)]=mesh
	source.free()
func build_generated(tier:int)->void:
	guardian_scene=(GUARDIAN if legacy_guardian else ALVORADA).instantiate() as Node3D
	rig.add_child(guardian_scene)
	guardian_scene.scale=Vector3.ONE*2.0
	guardian_skeleton=guardian_scene.find_child("Skeleton3D",true,false) as Skeleton3D
	if guardian_skeleton==null:
		guardian_skeleton=guardian_scene.find_children("*","Skeleton3D",true,false)[0] as Skeleton3D
	guardian_player=guardian_scene.find_children("*","AnimationPlayer",true,false)[0] as AnimationPlayer
	guardian_clip=""
	reset_motion()
	guardian_player.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for clip in ["Idle","Run"]:
		guardian_player.get_animation(clip).loop_mode=Animation.LOOP_LINEAR
	var armor_mesh=guardian_scene.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
	var armor_mat=armor_mesh.get_active_material(0).duplicate() as StandardMaterial3D
	armor_mat.albedo_color=[Color.WHITE,Color("#8edfd2"),Color("#e5b681")][tier]
	armor_mesh.set_surface_override_material(0,armor_mat)
	torso_equipment=null
	modular_equipment.clear()
	if not legacy_guardian:
		equip_torso(PEITORAL_ALVORADA)
		equip_kit(TRAJE_ALVORADA)
		modular_equipment["Espada"].visible=int(loadout[1])==0
		if loadout[2]==0:cloth_color=Color("#354f36")
	# Alvorada uses side names from the rig's +X/-X convention, not anatomical laterality.
	# Quaternius Sword_Attack swings Hand_L. Keep the older Guardian's own attachments.
	grip=attach_generated("WeaponSocket","Hand_R" if legacy_guardian else "Hand_L",Vector3(.240,.515,.014) if legacy_guardian else Vector3(-.396,.700,-.025),.36)
	# The new sword is skinned to Hand_L directly; other weapon choices retain their socket.
	if legacy_guardian or int(loadout[1])!=0:forge_weapon(grip,int(loadout[1]),tier)
	var shield=attach_generated("ShieldSocket","Forearm_L" if legacy_guardian else "Forearm_R",Vector3(-.221,.588,.080) if legacy_guardian else Vector3(.290,.700,.045),.30)
	shield.rotation.z=-.1 if legacy_guardian else .1
	if legacy_guardian:
		A.plate(shield,Vector3.ZERO,[[-.22,.28],[0,.35],[.22,.28],[.23,-.03],[.13,-.22],[0,-.35],[-.13,-.22],[-.23,-.03]],.11,trim,.60,.15,.025)
		A.plate(shield,Vector3(0,0,.09),[[-.18,.24],[0,.3],[.18,.24],[.19,-.02],[.11,-.19],[0,-.30],[-.11,-.19],[-.19,-.02]],.08,steel_dark,.55,.17,.04)
		A.sphere(shield,Vector3(0,.03,.18),Vector3(.044,.07,.03),energy,0.,1.8)
	cape=null;cape_end=null;wing_l=null;wing_r=null
	torso=attach_generated("BackSocket","Chest",Vector3(0,.78,-.09) if legacy_guardian else Vector3(0,.690,-.080),.46)
	if loadout[2]<2:
		cape=A.group(torso,Vector3.ZERO)
		if not legacy_guardian:cape.scale=Vector3.ONE*.75
		A.cloth(cape,Vector3.ZERO,.29,.52,cloth_color,.25,4.)
		cape_end=A.group(cape,Vector3(0,-.49,-.14))
		A.cloth(cape_end,Vector3.ZERO,.36,.76,cloth_color,.50,4.)
	else:
		# The original independent wings are now attached to the new skeleton.
		var wing_root=torso
		torso=A.group(wing_root,Vector3(0,-.43,.24))
		wing_l=make_wing(-1);wing_r=make_wing(1)
		wing_l.scale=Vector3.ONE*.72;wing_r.scale=Vector3.ONE*.72
	A.batch_parts(grip);A.batch_parts(shield);A.batch_parts(torso)
	guardian_player.play("Idle")
	guardian_player.advance(0.)
	guardian_clip="Idle"
func animate_generated(dt:float,moving:bool,direction:Vector2,preview:bool)->void:
	time+=dt
	if direction.length_squared()>.02 and not preview and attack_time<=0. and dodge_anim_time<=0. and not fallen:
		rotation.y=lerp_angle(rotation.y,atan2(direction.x,direction.y),minf(1.,dt*15.))
	if preview:rotation.y=lerp_angle(rotation.y,sin(time*.55)*.75,dt*2.)
	var desired="Strike" if attack_time>0. else ("Run" if moving else "Idle")
	if not legacy_guardian:
		if fallen:desired="Death"
		elif dodge_anim_time>0.:desired="Dash"
		elif hit_anim_time>0.:desired="Hit"
	if guardian_clip!=desired:
		play_motion(desired,.075)
	guardian_player.advance(dt)
	attack_time=maxf(0.,attack_time-dt)
	dodge_anim_time=maxf(0.,dodge_anim_time-dt)
	hit_anim_time=maxf(0.,hit_anim_time-dt)
	if is_instance_valid(cape):
		cape.rotation.x=-.13-sin(time*4)*.075-(.49 if moving else 0.)
		cape_end.rotation.x=sin(time*5+.55)*.13-(.17 if moving else 0.)
	if is_instance_valid(wing_l):
		wing_l.rotation.y=-.25+sin(time*3.4)*.2
		wing_r.rotation.y=.25-sin(time*3.4)*.2
		wing_l.rotation.z=sin(time*3.4)*.1
		wing_r.rotation.z=-sin(time*3.4)*.1
func outfit(armor:int,weapon:int,back:int)->void:
	loadout=[armor,weapon,back];build()
func reset_motion()->void:
	attack_time=0.
	hit_anim_time=0.
	dodge_anim_time=0.
	fallen=false
	guardian_clip=""
func play_motion(clip:String,blend:float=0.06)->void:
	if not is_instance_valid(guardian_player) or not guardian_player.has_animation(clip):return
	var duration:float={"Strike":.46,"Dash":.50,"Hit":.29,"Death":1.55}.get(clip,0.)
	if legacy_guardian and clip=="Strike":duration=.36
	var speed:=guardian_player.get_animation(clip).length/duration if duration>0. else 1.
	guardian_clip=clip
	guardian_player.play(clip,blend,speed)
func strike()->void:
	if fallen or dodge_anim_time>0. or hit_anim_time>0.:return
	attack_time=.46 if generated_visual and not legacy_guardian else .36
	if generated_visual and is_instance_valid(guardian_player):
		guardian_player.stop(true)
		play_motion("Strike",.055)
func dodge(direction:Vector2)->void:
	if not generated_visual or legacy_guardian or fallen:return
	rotation.y=atan2(direction.x,direction.y)
	dodge_anim_time=.50
	attack_time=0.
	hit_anim_time=0.
	play_motion("Dash",.04)
func react_hit()->void:
	if not generated_visual or legacy_guardian or fallen or dodge_anim_time>0.:return
	attack_time=0.
	hit_anim_time=.29
	play_motion("Hit",.04)
func die()->void:
	fallen=true
	attack_time=0.
	if generated_visual and not legacy_guardian:play_motion("Death",.08)
func animate(dt:float,moving:bool,direction:Vector2,preview:=false)->void:
	if generated_visual:
		animate_generated(dt,moving,direction,preview)
		return
	time+=dt;walk_phase+=dt*(10.25 if moving else 2.2)
	if direction.length_squared()>.02 and not preview:rotation.y=lerp_angle(rotation.y,atan2(direction.x,direction.y),minf(1.,dt*15.))
	if preview:rotation.y=lerp_angle(rotation.y,sin(time*.55)*.68,dt*2.)
	var motion:=1. if moving else .025
	var stride=sin(walk_phase)*.59*motion
	rig.position.y=.037*absf(sin(walk_phase))*motion+.009*sin(time*2.4)
	leg_l.rotation.x=stride;leg_r.rotation.x=-stride
	knee_l.rotation.x=maxf(0.,-stride)*1.10;knee_r.rotation.x=maxf(0.,stride)*1.10
	torso.rotation.z=sin(walk_phase)*.045*motion
	torso.rotation.x=.07*motion
	head.rotation.y=sin(time*.8)*.06
	arm_l.rotation.x=-stride*.36-.13;arm_l.rotation.z=-.16
	arm_r.rotation.x=stride*.32-.10;arm_r.rotation.z=.20
	elbow_l.rotation.x=-.32;elbow_r.rotation.x=-.22
	if attack_time>0.:
		attack_time=maxf(0.,attack_time-dt)
		var p=1.-attack_time/.34
		arm_r.rotation.x=-.95*sin(p*PI)
		arm_r.rotation.z=.20+sin(p*PI)*1.24
		elbow_r.rotation.x=-.38-sin(p*PI)*.32
		torso.rotation.y=-.62*sin(TAU*p)
	else:torso.rotation.y=lerpf(torso.rotation.y,0.,dt*12.)
	if is_instance_valid(cape):
		cape.rotation.x=-.12-sin(time*4)*.065-(.49 if moving else 0.)
		cape_end.rotation.x=sin(time*5+.55)*.13-(.17 if moving else 0.)
	if is_instance_valid(wing_l):
		wing_l.rotation.y=-.25+sin(time*3.4)*.20
		wing_r.rotation.y=.25-sin(time*3.4)*.20
		wing_l.rotation.z=sin(time*3.4)*.11
		wing_r.rotation.z=-sin(time*3.4)*.11
