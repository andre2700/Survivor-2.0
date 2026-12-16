extends Node3D
class_name VeilEnemy
const A=preload("res://art.gd")
var kind:=0
var hp:=18.0
var max_hp:=18.0
var speed:=2.0
var damage:=10.
var hit_lock:=0.
var phase:=0.
var alive:=true
var serial:=0
var root: Node3D
var limb1: Node3D
var limb2: Node3D
var eyes: Color
var elite:=false
var windup:=0.
var attack_cd:=2.5
var boss_marker: MeshInstance3D
var axis:=Vector3.ZERO
func setup(t: int, difficulty: float) -> void:
	kind=t
	serial+=1
	alive=true
	visible=true
	hit_lock=0.
	windup=0.
	attack_cd=2.8
	hp=[23.,41.,76.,2450.][kind]*difficulty
	max_hp=hp
	speed=[2.15,1.7,1.25,1.4][kind]
	damage=[8.,12.,18.,27.][kind]
	phase=randf()*TAU
	eyes=Color("#f4a65d") if kind==0 else Color("#65dfcf") if kind==1 else Color("#c057ec") if kind==2 else Color("#ff643e")
	if is_instance_valid(root):
		root.scale=Vector3.ONE
		return
	root=A.group(self)
	var colors=[Color("#506c61"),Color("#ab9c82"),Color("#4c5268"),Color("#392b3b")]
	var c: Color=colors[kind]
	if kind==0:
		# bog imp: small, broad-eared, hunched
		A.sphere(root,Vector3(0,.56,0),Vector3(.32,.37,.26),c)
		A.sphere(root,Vector3(0,.99,.07),Vector3(.33,.28,.28),c.lightened(.12))
		for s in [-1,1]:
			A.link(root,Vector3(.25*s,.99,.04),Vector3(.57*s,1.15,-.02),.14,c,.01)
			A.sphere(root,Vector3(.13*s,1.02,.32),Vector3(.046,.042,.035),eyes,0,1.4)
		limb1=A.group(root,Vector3(-.19,.42,0))
		limb2=A.group(root,Vector3(.19,.42,0))
		for g in [limb1,limb2]:
			A.cylinder(g,Vector3(0,-.15,0),.11,.08,.27,c,7)
			A.sphere(g,Vector3(0,-.30,.08),Vector3(.13,.08,.17),c.darkened(.2))
		A.link(root,Vector3(.24,.70,0),Vector3(.40,.24,.20),.11,c,.07)
		A.link(root,Vector3(-.24,.70,0),Vector3(-.40,.24,.20),.11,c,.07)
	elif kind==1:
		A.sphere(root,Vector3(0,.90,.035),Vector3(.25,.23,.22),c)
		A.box(root,Vector3(0,.78,.12),Vector3(.25,.12,.18),c.darkened(.12))
		A.box(root,Vector3(0,.93,.242),Vector3(.30,.085,.035),Color("#292a2e"))
		for s in [-1,1]: A.sphere(root,Vector3(.075*s,.93,.265),Vector3(.037,.035,.03),eyes,0,1.7)
		A.link(root,Vector3(0,.50,0),Vector3(0,.76,0),.075,c)
		for j in range(3):
			A.sphere(root,Vector3(0,.56+j*.085,0),Vector3(.24-j*.018,.045,.16),c.darkened(.07))
		limb1=A.group(root,Vector3(-.12,.43,0))
		limb2=A.group(root,Vector3(.12,.43,0))
		for g in [limb1,limb2]:
			A.link(g,Vector3.ZERO,Vector3(0,-.35,.02),.068,c,.052)
			A.box(g,Vector3(0,-.39,.08),Vector3(.15,.085,.22),c)
		for s in [-1,1]:
			A.link(root,Vector3(.22*s,.69,0),Vector3(.30*s,.35,.16),.075,c,.06)
		A.link(root,Vector3(.34,.34,.12),Vector3(.50,.85,.35),.055,Color("#73616a"),.012,.4)
	else:
		var b:=1.0 if kind==2 else 1.2
		A.sphere(root,Vector3(0,.76,0),Vector3(.40,.52,.35)*b,c)
		A.sphere(root,Vector3(0,1.27*b,.04),Vector3(.32,.28,.29)*b,c.lightened(.14))
		A.prism(root,Vector3(0,.88,.32),PackedVector2Array([Vector2(-.31,.22),Vector2(.31,.22),Vector2(.24,-.26),Vector2(-.24,-.26)]),.07,c.lightened(.23),.25)
		for s in [-1,1]:
			A.sphere(root,Vector3(.13*s,1.29*b,.31*b),Vector3(.058,.045,.033),eyes,0,1.3)
			A.link(root,Vector3(.24*s,1.39*b,0),Vector3(.45*s,1.70*b,-.06),.10,c.lightened(.35),.005)
			A.sphere(root,Vector3(.44*s,.95*b,0),Vector3(.21,.25,.24)*b,c.lightened(.12))
			A.link(root,Vector3(.45*s,.87*b,0),Vector3(.57*s,.39*b,.1),.15,c,.12)
			A.sphere(root,Vector3(.57*s,.36*b,.13),Vector3(.17,.18,.18)*b,c.lightened(.10))
		limb1=A.group(root,Vector3(-.22,.52,0))
		limb2=A.group(root,Vector3(.22,.52,0))
		for g in [limb1,limb2]:
			A.cylinder(g,Vector3(0,-.20,0),.16,.13,.36,c,7)
			A.sphere(g,Vector3(0,-.42,.095),Vector3(.17,.11,.23),c.darkened(.1))
		A.prism(root,Vector3(0,.91,.375),PackedVector2Array([Vector2(0,.16),Vector2(.14,0),Vector2(0,-.16),Vector2(-.14,0)]),.06,eyes,.1,.95)
	if kind==3:
		scale=Vector3.ONE*1.50
		boss_marker=A.ring(self,Vector3(0,.035,0),1.15,.025,Color(1,.22,.09,.7),.5)
	attack_cd=2.8
func tick(dt:float, target: Vector3) -> void:
	if not alive: return
	hit_lock=maxf(0.,hit_lock-dt)
	phase+=dt*(7.5 if kind<2 else 5.)
	var v=target-position
	v.y=0.
	var distance=v.length()
	var d=v.normalized()
	if distance>.1:
		rotation.y=lerp_angle(rotation.y,atan2(d.x,d.z),dt*8)
	if windup<=0 and distance>(1.15 if kind==3 else .63):
		axis=d
		position+=d*speed*dt
	if is_instance_valid(limb1):
		limb1.rotation.x=sin(phase)*.53
		limb2.rotation.x=-sin(phase)*.53
	root.position.y=absf(sin(phase))*.042
	root.rotation.z=sin(phase)*.04
