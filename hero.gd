extends Node3D
class_name VeilHero
const A = preload("res://art.gd")
var rig: Node3D
var torso: Node3D
var arm_l: Node3D
var arm_r: Node3D
var leg_l: Node3D
var leg_r: Node3D
var head: Node3D
var grip: Node3D
var cape: Node3D
var cape_end: Node3D
var wing_l: Node3D
var wing_r: Node3D
var loadout := [0,0,0]
var walk_phase := 0.0
var attack_time := 0.0
var time := 0.0
var pose_dir := Vector2(0,1)
var hero_name := "GUARDIÃO DO VÉU"
var energy := Color("#67e5d8")
func _ready() -> void:
	build()
func build() -> void:
	if is_instance_valid(rig):
		remove_child(rig)
		rig.queue_free()
	var tier: int = loadout[0]
	var metal = [Color("#526a75"),Color("#457d87"),Color("#6b536a")][tier]
	var edge = [Color("#a8bdba"),Color("#bfeae5"),Color("#f1c181")][tier]
	var leather = Color("#26313a")
	var skin = Color("#d3a786")
	var dark = Color("#192530")
	var gold = Color("#c9a06d")
	energy = Color("#ffac62") if tier == 2 else Color("#67e5d8")
	rig = A.group(self)
	torso = A.group(rig,Vector3(0,.79,0))
	# articulated waist, under-tunic, chest plate and shaped metallic rim
	A.sphere(torso,Vector3(0,.19,0),Vector3(.33,.40,.22),leather)
	var shape = PackedVector2Array([Vector2(-.32,.26),Vector2(-.21,-.22),Vector2(.21,-.22),Vector2(.32,.26),Vector2(.21,.40),Vector2(-.21,.40)])
	A.prism(torso,Vector3(0,.19,.08),shape,.27,metal,.42)
	A.prism(torso,Vector3(0,.20,.238),PackedVector2Array([Vector2(-.23,.23),Vector2(-.14,-.12),Vector2(0,-.20),Vector2(.14,-.12),Vector2(.23,.23),Vector2(0,.30)]),.045,edge,.48)
	A.prism(torso,Vector3(0,.27,.268),PackedVector2Array([Vector2(0,.16),Vector2(-.095,0),Vector2(0,-.12),Vector2(.095,0)]),.028,energy,.2,.7 if tier else .15)
	A.box(torso,Vector3(0,-.05,.03),Vector3(.56,.105,.43),dark)
	A.box(torso,Vector3(0,-.05,.26),Vector3(.17,.125,.065),gold,Vector3.ZERO,.65)
	for side in [-1,1]:
		A.link(torso,Vector3(.19*side,.46,.20),Vector3(.29*side,.12,.215),.023,gold,.015,.65)
		for i in range(3):
			A.sphere(torso,Vector3((.11+i*.045)*side,.05-i*.047,.275),Vector3(.025,.025,.016),gold,.65)
		var cloth=Color("#27686f") if tier<2 else Color("#743c4c")
		A.prism(torso,Vector3(.10*side,-.19,.305),PackedVector2Array([Vector2(-.087,.15),Vector2(.087,.15),Vector2(.10,-.30),Vector2(0,-.36),Vector2(-.10,-.30)]),.025,cloth)
		A.box(torso,Vector3(.10*side,-.43,.33),Vector3(.14,.022,.02),gold,Vector3.ZERO,.4)
	for s in [-1,1]:
		A.prism(torso,Vector3(.17*s,-.15,.1),PackedVector2Array([Vector2(-.13,.11),Vector2(.13,.11),Vector2(.16,-.19),Vector2(-.15,-.19)]),.23,metal,.38)
		A.box(torso,Vector3(.17*s,-.28,.24),Vector3(.26,.056,.06),edge,Vector3.ZERO,.45)
	# Additional plate families change silhouette, not only material.
	if tier>=1:
		for side in [-1,1]:
			A.prism(torso,Vector3(.24*side,.14,.251),PackedVector2Array([Vector2(-.08,.18),Vector2(.08,.18),Vector2(.12,-.07),Vector2(0,-.15),Vector2(-.12,-.07)]),.038,edge,.56)
			A.prism(torso,Vector3(.28*side,-.19,.125),PackedVector2Array([Vector2(-.095,.16),Vector2(.095,.16),Vector2(.15,-.23),Vector2(-.15,-.23)]),.08,metal,.55)
	if tier==2:
		A.prism(torso,Vector3(0,.27,.285),PackedVector2Array([Vector2(-.17,.12),Vector2(0,.18),Vector2(.17,.12),Vector2(.09,-.01),Vector2(0,-.20),Vector2(-.09,-.01)]),.03,gold,.6)
		A.sphere(torso,Vector3(0,.30,.318),Vector3(.075,.075,.03),energy,.3,1.25)
	# helmet, knight's visor and two separate eye holes
	head = A.group(torso,Vector3(0,.71,0))
	A.sphere(head,Vector3(0,.015,0),Vector3(.29,.30,.255),metal,.50,0,16)
	A.sphere(head,Vector3(0,-.06,.135),Vector3(.235,.195,.174),metal.darkened(.12),.42,0,16)
	A.prism(head,Vector3(0,.01,.235),PackedVector2Array([Vector2(-.26,.13),Vector2(.26,.13),Vector2(.23,-.02),Vector2(.13,-.14),Vector2(-.13,-.14),Vector2(-.23,-.02)]),.065,edge,.65)
	A.box(head,Vector3(0,.055,.275),Vector3(.39,.075,.024),dark)
	A.prism(head,Vector3(0,-.11,.245),PackedVector2Array([Vector2(-.22,.075),Vector2(.22,.075),Vector2(.19,-.11),Vector2(.10,-.19),Vector2(-.10,-.19),Vector2(-.19,-.11)]),.10,metal,.52)
	A.box(head,Vector3(0,-.105,.302),Vector3(.032,.15,.021),edge,Vector3.ZERO,.62)
	for i in [-2,-1,1,2]:
		A.box(head,Vector3(i*.043,-.14,.302),Vector3(.015,.042,.018),dark,Vector3(0,0,i*.06))
	A.link(head,Vector3(-.18,.17,.212),Vector3(.18,.17,.212),.023,gold,.023,.55)
	for s in [-1,1]:
		A.box(head,Vector3(.109*s,.054,.293),Vector3(.115,.035,.018),energy,Vector3.ZERO,0,.9)
		A.sphere(head,Vector3(.26*s,.005,.025),Vector3(.045,.065,.060),gold,.7)
		A.box(head,Vector3(.207*s,-.135,.164),Vector3(.05,.09,.08),metal,Vector3(0,0,.2*s),.45)
	A.box(head,Vector3(0,.264,0),Vector3(.10,.055,.29),gold,Vector3.ZERO,.6)
	if tier==2:
		for s in [-1,1]:
			A.link(head,Vector3(.22*s,.15,0),Vector3(.42*s,.43,-.07),.085,edge,.005,.45)
	elif tier==1:
		A.prism(head,Vector3(0,.33,0),PackedVector2Array([Vector2(-.09,-.06),Vector2(.09,-.06),Vector2(.05,.22),Vector2(-.035,.18)]),.10,energy,.35,.4)
	# shoulder / forearm joint hierarchy
	arm_l = create_arm(-1,metal,edge,leather,gold)
	arm_r = create_arm(1,metal,edge,leather,gold)
	if tier>=1:
		for arm in [arm_l,arm_r]:
			var direction = -1 if arm==arm_l else 1
			A.prism(arm,Vector3(.12*direction,.045,.015),PackedVector2Array([Vector2(-.15,-.09),Vector2(.15,-.09),Vector2(.18,.15),Vector2(0,.23),Vector2(-.18,.15)]),.26,edge,.48)
			if tier==2:
				A.link(arm,Vector3(.05*direction,.11,0),Vector3(.20*direction,.37,-.03),.10,gold,.007,.7)
	grip = A.group(arm_r,Vector3(0,-.61,.07))
	grip.rotation.x = .36 if loadout[1]<2 else .13
	grip.rotation.z = -.15
	A.blade(grip,loadout[1],tier)
	var shield = A.group(arm_l,Vector3(-.10,-.44,.12))
	shield.rotation.z = -.08
	var outline = PackedVector2Array([Vector2(-.23,.26),Vector2(.23,.26),Vector2(.23,-.08),Vector2(0,-.32),Vector2(-.23,-.08)])
	A.prism(shield,Vector3.ZERO,outline,.085,gold,.65)
	var inside = PackedVector2Array([Vector2(-.18,.20),Vector2(.18,.20),Vector2(.18,-.06),Vector2(0,-.24),Vector2(-.18,-.06)])
	A.prism(shield,Vector3(0,0,.065),inside,.06,metal,.65)
	A.prism(shield,Vector3(0,.015,.11),PackedVector2Array([Vector2(0,.13),Vector2(.086,0),Vector2(0,-.13),Vector2(-.086,0)]),.04,energy,.35,.3)
	leg_l=create_leg(-1,metal,edge,leather)
	leg_r=create_leg(1,metal,edge,leather)
	cape=null
	cape_end=null
	wing_l=null
	wing_r=null
	if loadout[2] < 2:
		cape = A.group(torso,Vector3(0,.48,-.225))
		cape.rotation.x = -.20
		var fabric = Color("#1c6b70") if loadout[2]==0 else Color("#8e343d")
		A.prism(cape,Vector3(0,-.16,-.035),PackedVector2Array([Vector2(-.25,.16),Vector2(.25,.16),Vector2(.34,-.36),Vector2(-.34,-.36)]),.04,fabric)
		cape_end = A.group(cape,Vector3(0,-.48,-.035))
		A.prism(cape_end,Vector3.ZERO,PackedVector2Array([Vector2(-.34,.13),Vector2(.34,.13),Vector2(.40,-.31),Vector2(.13,-.35),Vector2(0,-.26),Vector2(-.13,-.35),Vector2(-.40,-.31)]),.035,fabric)
		A.box(cape_end,Vector3(0,-.26,-.045),Vector3(.61,.045,.025),gold)
		for s in [-1,1]: A.sphere(torso,Vector3(.27*s,.52,.02),Vector3(.08,.08,.08),gold,.7)
	else:
		wing_l=make_wing(-1)
		wing_r=make_wing(1)

func create_arm(s: int, metal: Color, edge: Color, leather: Color, gold: Color) -> Node3D:
	var arm = A.group(torso,Vector3(.365*s,.43,0))
	A.sphere(arm,Vector3(.025*s,-.035,0),Vector3(.215,.185,.23),metal,.52)
	A.sphere(arm,Vector3(.065*s,.02,.03),Vector3(.16,.115,.18),edge,.62)
	for i in range(2):
		A.prism(arm,Vector3(.095*s,-.06-i*.105,.105),PackedVector2Array([Vector2(-.145,.07),Vector2(.145,.07),Vector2(.12,-.09),Vector2(-.12,-.09)]),.085,metal,.62)
		A.box(arm,Vector3(.095*s,-.12-i*.105,.153),Vector3(.24,.035,.029),edge,Vector3.ZERO,.55)
	A.cylinder(arm,Vector3(.055*s,-.20,0),.115,.115,.28,leather,8)
	A.sphere(arm,Vector3(.055*s,-.34,0),Vector3(.13,.12,.12),gold,.45)
	A.prism(arm,Vector3(.035*s,-.46,.01),PackedVector2Array([Vector2(-.13,.13),Vector2(.13,.13),Vector2(.105,-.15),Vector2(-.105,-.15)]),.19,metal,.55)
	A.box(arm,Vector3(.035*s,-.52,.117),Vector3(.14,.065,.045),edge,Vector3.ZERO,.5)
	A.sphere(arm,Vector3(0,-.61,.065),Vector3(.115,.10,.115),leather)
	return arm
func create_leg(s: int, metal: Color, edge: Color, leather: Color) -> Node3D:
	var leg = A.group(rig,Vector3(.17*s,.68,0))
	A.cylinder(leg,Vector3(0,-.18,0),.145,.115,.31,leather,10)
	A.prism(leg,Vector3(0,-.33,.098),PackedVector2Array([Vector2(0,.12),Vector2(.12,0),Vector2(.08,-.12),Vector2(-.08,-.12),Vector2(-.12,0)]),.09,edge,.60)
	A.box(leg,Vector3(0,-.48,.129),Vector3(.05,.24,.035),edge,Vector3.ZERO,.55)
	A.cylinder(leg,Vector3(0,-.48,0),.12,.142,.28,metal,10,Vector3.ZERO,.42)
	A.sphere(leg,Vector3(0,-.60,.085),Vector3(.145,.079,.218),metal,.54)
	A.box(leg,Vector3(0,-.655,.08),Vector3(.28,.05,.33),Color("#18252d"))
	return leg
func make_wing(s: int) -> Node3D:
	var w = A.group(torso,Vector3(.22*s,.45,-.22))
	var bone=Color("#846c64")
	var light=Color("#ead2a0")
	A.link(w,Vector3.ZERO,Vector3(.5*s,.52,-.10),.055,bone,.032)
	A.link(w,Vector3(.5*s,.52,-.10),Vector3(1.05*s,.82,-.16),.035,light,.01)
	for i in range(5):
		var x=(.30+i*.155)*s
		var tip=Vector3(x+.28*s,.16-i*.065,-.13)
		var f=A.prism(w,Vector3(x,.24+i*.085,-.12),PackedVector2Array([Vector2(-.085,.22),Vector2(.085,.22),Vector2(.13,-.06),Vector2(0,-.42-i*.03),Vector2(-.13,-.06)]),.045,light.lerp(Color("#63cfc2"),float(i)*.08),.20,.12)
		f.rotation.z=-s*(.25+i*.09)
		A.link(w,Vector3(x,.28+i*.085,-.11),Vector3(x+.12*s,.03+i*.035,-.10),.018,bone,.009)
	return w

func outfit(armor: int, weapon: int, back: int) -> void:
	loadout = [armor,weapon,back]
	build()
func strike() -> void: attack_time=.32
func animate(dt: float, moving: bool, direction: Vector2, preview := false) -> void:
	time+=dt
	walk_phase+=dt*(10.8 if moving else 2.0)
	if direction.length_squared()>.02 and not preview:
		var angle=atan2(direction.x,direction.y)
		rotation.y=lerp_angle(rotation.y,angle,minf(1.0,dt*14.0))
	if preview: rotation.y=lerp_angle(rotation.y,sin(time*.55)*.45,dt*2.0)
	rig.position.y= .032*sin(walk_phase*2) if moving else .012*sin(time*2.5)
	var stride=sin(walk_phase)*(.65 if moving else .02)
	leg_l.rotation.x=stride
	leg_r.rotation.x=-stride
	torso.rotation.z=sin(walk_phase)*(.045 if moving else .012)
	head.rotation.y=sin(time*.8)*.07
	arm_l.rotation.x=-stride*.42-.13
	arm_l.rotation.z=-.11
	arm_r.rotation.x=stride*.35-.12
	arm_r.rotation.z=.18
	if attack_time>0:
		attack_time=maxf(0.0,attack_time-dt)
		var p=1.0-attack_time/.32
		arm_r.rotation.x=-.8*sin(p*PI)
		arm_r.rotation.z=.30+sin(p*PI)*1.15
		torso.rotation.y=-.45*sin(TAU*p)
	else: torso.rotation.y=lerpf(torso.rotation.y,0.,dt*12)
	if is_instance_valid(cape):
		cape.rotation.x=-.20-sin(time*4)*.08-(.42 if moving else 0.)
		cape_end.rotation.x=sin(time*5+.55)*.12-(.16 if moving else 0.)
	if is_instance_valid(wing_l):
		wing_l.rotation.y=-.25+sin(time*3.4)*.20
		wing_r.rotation.y=.25-sin(time*3.4)*.20
		wing_l.rotation.z=sin(time*3.4)*.11
		wing_r.rotation.z=-sin(time*3.4)*.11
