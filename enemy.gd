extends Node3D
class_name VeilEnemy
const A=preload("res://art.gd")
var kind:=0
var hp:=18.
var max_hp:=18.
var speed:=2.
var damage:=10.
var hit_lock:=0.
var phase:=0.
var alive:=true
var serial:=0
var root:Node3D
var limb1:Node3D
var limb2:Node3D
var arms:Array[Node3D]=[]
var skull:Node3D
var eyes:Color
var elite:=false
var windup:=0.
var attack_cd:=2.5
var boss_marker:MeshInstance3D
var axis:=Vector3.ZERO
var hit_flash:=0.
func setup(t:int,difficulty:float)->void:
	kind=t;serial+=1;alive=true;visible=true;hit_lock=0.;windup=0.;attack_cd=2.8
	hp=[23.,41.,76.,2450.][kind]*difficulty;max_hp=hp
	speed=[2.15,1.7,1.25,1.4][kind];damage=[8.,12.,18.,27.][kind]
	phase=randf()*TAU
	eyes=[Color("#ff934d"),Color("#9bffcf"),Color("#e4a0ff"),Color("#ff7240")][kind]
	hit_flash=0.
	if is_instance_valid(root):
		root.scale=Vector3.ONE;return
	root=A.group(self)
	if kind==0:build_beast()
	elif kind==1:build_revenant()
	else:build_dread()
	A.batch_parts(root)
	if kind==3:
		scale=Vector3.ONE*1.52
		boss_marker=A.ring(self,Vector3(0,.035,0),1.15,.028,Color(1,.23,.08,.70),.35)
		boss_marker.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func build_beast()->void:
	# Thornback: predatory, hunched silhouette; bone ridges, split jaw and long claws.
	var skin=Color("#715245");var belly=Color("#382c30");var bone=Color("#b4a38b");var ridge=Color("#8d6b54")
	A.loft(root,Vector3(0,.51,0),[[-.20,.17,.21,-.12],[-.02,.27,.38,-.04],[.17,.32,.35,.02],[.35,.23,.20,.06]],skin,0.,12)
	A.sphere(root,Vector3(0,.69,-.16),Vector3(.29,.28,.34),ridge,0.,0.,12)
	for j in range(5):
		var z=.20-j*.14
		A.horn(root,[Vector3(0,.77+sin(j*.65)*.14,z),Vector3(0,.98+sin(j*.65)*.15,z-.11),Vector3(0,1.02+sin(j*.65)*.12,z-.20)],.065,bone)
	for s in [-1,1]:
		for j in range(3):
			A.plate(root,Vector3(.20*s,.58+j*.07,.09-j*.13),[[-.10,.08],[.07,.13],[.10,-.06],[-.03,-.09]],.06,ridge,.0,.15,.025).rotation.y=.85*s
	skull=A.group(root,Vector3(0,.76,.26))
	A.loft(skull,Vector3.ZERO,[[-.16,.19,.20,.12],[-.05,.23,.28,.05],[.07,.28,.22,0],[.19,.21,.18,-.03]],skin,0.,12)
	A.sphere(skull,Vector3(0,-.085,.22),Vector3(.18,.10,.24),belly)
	A.sphere(skull,Vector3(0,-.14,.22),Vector3(.15,.045,.18),ridge)
	A.plate(skull,Vector3(0,.08,.17),[[-.22,.08],[-.12,.12],[0,.06],[.12,.12],[.22,.08],[.12,-.10],[0,-.13],[-.12,-.10]],.08,bone,0.,.16,.04)
	for s in [-1,1]:
		A.sphere(skull,Vector3(.14*s,.055,.275),Vector3(.054,.041,.033),eyes,0.,1.9,8)
		A.horn(skull,[Vector3(.20*s,.11,-.02),Vector3(.34*s,.21,-.06),Vector3(.41*s,.30,-.17)],.068,bone)
		for j in range(3):
			A.horn(skull,[Vector3((.065+j*.048)*s,-.095,.36-j*.027),Vector3((.07+j*.049)*s,-.19,.36-j*.027)],.023,bone)
		var g=A.group(root,Vector3(.25*s,.59,-.015))
		var fore=Vector3(.15*s,-.24,.10)
		A.loft(g,Vector3(.07*s,-.14,.025),[[-.14,.075,.09,.03],[-.01,.14,.14,0],[.13,.12,.12,0]],skin,0.,10)
		A.link(g,fore,Vector3(.18*s,-.49,.21),.105,ridge,.074)
		A.sphere(g,Vector3(.18*s,-.49,.24),Vector3(.11,.075,.15),belly)
		for j in range(3):
			var v=Vector3(.18*s+(j-1)*.063,-.50,.29)
			A.horn(g,[v,v+Vector3(0,-.035,.15),v+Vector3(0,-.075,.20)],.027,bone)
		arms.append(g)
		var l=A.group(root,Vector3(.15*s,.40,-.21))
		A.sphere(l,Vector3(.035*s,-.08,0),Vector3(.16,.18,.16),skin)
		A.link(l,Vector3(.04*s,-.14,-.04),Vector3(.07*s,-.32,.035),.085,ridge,.06)
		A.sphere(l,Vector3(.07*s,-.33,.11),Vector3(.11,.055,.15),belly)
		if s<0:limb1=l
		else:limb2=l
	A.horn(root,[Vector3(0,.62,-.37),Vector3(0,.47,-.58),Vector3(.08,.40,-.82),Vector3(.15,.52,-.94)],.105,ridge)
func build_revenant()->void:
	# Hollow: gaunt skeletal priest, ragged robe, floating acid-green soul lantern.
	var bone=Color("#b6b8a0");var dark=Color("#202e2d");var robe=Color("#294c49");var rust=Color("#717f78")
	A.loft(root,Vector3.ZERO,[[.22,.27,.24,0],[.50,.18,.14,0],[.80,.17,.15,0],[.97,.22,.17,0]],robe,0.,12)
	A.cloth(root,Vector3(0,.91,-.19),.23,.92,robe,.55,3.)
	for s in [-1,1]:
		var cloth=A.cloth(root,Vector3(.13*s,.68,.08),.12,.52,dark,.45,3.)
		cloth.rotation.y=.16*s
		A.plate(root,Vector3(.19*s,.91,.02),[[-.105,.07],[.09,.09],[.13,-.03],[-.06,-.12]],.11,rust,.3,.15,.035)
		for j in range(3):A.sphere(root,Vector3(.085*s,.69+j*.075,.145),Vector3(.095,.031,.058),bone)
		var arm=A.group(root,Vector3(.21*s,.91,0))
		A.link(arm,Vector3.ZERO,Vector3(.12*s,-.31,.02),.047,bone,.042)
		A.sphere(arm,Vector3(.12*s,-.31,.02),Vector3(.053,.06,.059),bone)
		A.link(arm,Vector3(.12*s,-.31,.02),Vector3(.16*s,-.58,.15),.038,bone,.034)
		A.sphere(arm,Vector3(.16*s,-.57,.15),Vector3(.06,.075,.06),bone)
		for j in range(3):A.link(arm,Vector3(.16*s+(j-1)*.032,-.59,.15),Vector3(.16*s+(j-1)*.032,-.67,.20),.012,bone,.006)
		arms.append(arm)
		var leg=A.group(root,Vector3(.115*s,.48,0))
		A.link(leg,Vector3.ZERO,Vector3(.01*s,-.36,0),.043,bone,.035)
		A.sphere(leg,Vector3(0,-.39,.07),Vector3(.075,.04,.125),bone)
		if s<0:limb1=leg
		else:limb2=leg
	skull=A.group(root,Vector3(0,1.12,.02))
	A.loft(skull,Vector3.ZERO,[[-.18,.11,.10,.07],[-.07,.16,.14,.03],[.045,.21,.17,-.015],[.20,.15,.14,-.025],[.27,.03,.03,-.035]],bone,0.,14)
	A.sphere(skull,Vector3(0,-.11,.13),Vector3(.115,.076,.082),dark)
	for s in [-1,1]:
		A.sphere(skull,Vector3(.095*s,.035,.145),Vector3(.079,.060,.042),dark)
		A.sphere(skull,Vector3(.095*s,.037,.177),Vector3(.034,.027,.024),eyes,0.,2.7,8)
		A.plate(skull,Vector3(.105*s,-.07,.14),[[-.062,.035],[.065,.04],[.015,-.07],[-.048,-.04]],.04,bone,0.,.2,.025)
	A.plate(skull,Vector3(0,.005,.174),[[0,.06],[.028,-.04],[-.03,-.04]],.018,dark,0.,.16,.005)
	for j in range(5):A.box(skull,Vector3((j-2)*.034,-.13,.191),Vector3(.025,.048,.035),bone)
	A.horn(skull,[Vector3(-.18,.07,-.07),Vector3(-.21,.20,-.06),Vector3(-.11,.34,-.08),Vector3(0,.39,-.11)],.055,robe)
	A.horn(skull,[Vector3(.18,.07,-.07),Vector3(.21,.20,-.06),Vector3(.11,.34,-.08),Vector3(0,.39,-.11)],.055,robe)
	var staff=A.group(arms[1],Vector3(.17,-.55,.13))
	A.link(staff,Vector3(0,-.49,0),Vector3(0,.87,0),.039,rust,.034,.25)
	A.plate(staff,Vector3(.13,.83,0),[[-.14,.08],[.03,.25],[.31,.22],[.47,.06],[.32,-.03],[.10,.04],[-.10,-.12]],.07,bone,.2,.13,.03)
	A.sphere(staff,Vector3(0,.87,0),Vector3(.075,.09,.075),eyes,0.,2.4)
func build_dread()->void:
	# Corrupted knight / boss: sculpted basalt armor, crown of horns and a molten fissure.
	var boss=kind==3
	var b=1.13 if boss else .82
	root.scale=Vector3.ONE
	var skin=Color("#483039") if boss else Color("#4b435d")
	var armor=Color("#523a37") if boss else Color("#4b4b64")
	var trim=Color("#b58b65") if boss else Color("#908aa5")
	var dark=Color("#201d26")
	A.loft(root,Vector3(0,.85*b,0),[[-.32,.21*b,.22*b,0],[-.1,.30*b,.27*b,0],[.2,.48*b,.30*b,0],[.43,.48*b,.245*b,0],[.51,.23*b,.18*b,0]],skin,0.,14)
	A.plate(root,Vector3(0,.95*b,.26*b),[[-.43*b,.22*b],[-.3*b,.37*b],[0,.24*b],[.3*b,.37*b],[.43*b,.22*b],[.31*b,-.17*b],[0,-.26*b],[-.31*b,-.17*b]],.13,trim,.45,.1,.07)
	A.plate(root,Vector3(0,.95*b,.34*b),[[-.36*b,.17*b],[-.25*b,.30*b],[0,.18*b],[.25*b,.30*b],[.36*b,.17*b],[.24*b,-.16*b],[0,-.22*b],[-.24*b,-.16*b]],.10,armor,.45,.16,.065)
	A.plate(root,Vector3(0,.99*b,.44*b),[[0,.24*b],[.07*b,.06*b],[.03*b,-.05*b],[.10*b,-.20*b],[0,-.16*b],[-.03*b,-.04*b],[-.09*b,.05*b]],.022,eyes,0.,.06,.007).material_override=A.mat(eyes,0.,2.8)
	for s in [-1,1]:
		for j in range(3):
			A.plate(root,Vector3(.22*s*b,.62*b-j*.09,.21*b),[[-.13,.06],[.13,.06],[.16,-.11],[0,-.13],[-.15,-.11]],.11,armor,.45,.12,.03).rotation.y=.4*s
		var a=A.group(root,Vector3(.43*s*b,1.09*b,0))
		A.sphere(a,Vector3(.06*s,0,0),Vector3(.25,.27,.26)*b,armor,.36)
		for i in range(2):
			var p=A.plate(a,Vector3(.10*s,.09-i*.13,.08),[[-.21,.08],[0,.19],[.22,.07],[.19,-.13],[-.16,-.12]],.23,trim if i==0 else armor,.45,.14,.07)
			p.rotation.y=.25*s
		A.horn(a,[Vector3(.08*s,.15,-.02),Vector3(.23*s,.31,-.06),Vector3(.35*s,.52,-.12)],.11*b,trim,.15)
		A.loft(a,Vector3(.095*s,-.28,0),[[-.18,.105,.12,0],[-.02,.18,.17,0],[.13,.16,.16,0]],skin,0.,12)
		A.plate(a,Vector3(.13*s,-.32,.12),[[-.15,.15],[.15,.15],[.16,-.15],[0,-.21],[-.16,-.15]],.15,armor,.4,.12,.055)
		A.sphere(a,Vector3(.13*s,-.52,.075),Vector3(.16,.155,.16)*b,skin)
		for j in range(3):
			var p=Vector3(.13*s+(j-1)*.085,-.57,.11)
			A.horn(a,[p,p+Vector3(.02*s,-.13,.07),p+Vector3(.03*s,-.18,.13)],.04*b,trim)
		arms.append(a)
		var leg=A.group(root,Vector3(.20*s*b,.58*b,0))
		A.loft(leg,Vector3.ZERO,[[-.46*b,.13*b,.16*b,.05],[-.27*b,.17*b,.16*b,0],[-.05,.19*b,.17*b,0]],armor,.45,10)
		A.plate(leg,Vector3(0,-.19,.15),[[0,.14],[.14,.07],[.11,-.12],[0,-.16],[-.11,-.12],[-.14,.07]],.07,trim,.45,.13,.035)
		A.sphere(leg,Vector3(0,-.48*b,.08),Vector3(.17,.09,.24)*b,armor,.4)
		if s<0:limb1=leg
		else:limb2=leg
	skull=A.group(root,Vector3(0,1.38*b,0))
	A.loft(skull,Vector3.ZERO,[[-.21,.13,.13,.05],[-.065,.24,.21,.03],[.11,.27,.21,.0],[.26,.18,.16,-.04],[.30,.08,.07,-.055]],skin,.15,14)
	A.plate(skull,Vector3(0,.01,.19),[[-.26,.14],[0,.22],[.26,.14],[.20,-.075],[.09,-.24],[-.09,-.24],[-.2,-.075]],.11,armor,.48,.13,.07)
	for s in [-1,1]:
		var eye=A.plate(skull,Vector3(.11*s,.065,.285),[[-.088,.01],[.082,.052],[.07,-.01],[-.08,-.042]],.022,eyes,0.,.06,.003)
		eye.rotation.z=.10*s;eye.material_override=A.mat(eyes,0.,3.)
		A.horn(skull,[Vector3(.20*s,.15,-.03),Vector3(.34*s,.26,-.045),Vector3(.43*s,.42,-.12),Vector3((.48 if boss else .4)*s,.57,-.18)],.10,trim,.14)
		if boss:A.horn(skull,[Vector3(.23*s,0,-.06),Vector3(.42*s,.07,-.15),Vector3(.52*s,.16,-.27)],.069,trim)
		A.horn(skull,[Vector3(.11*s,-.09,.25),Vector3(.12*s,-.19,.20),Vector3(.08*s,-.23,.27)],.035,trim)
	if boss:
		for j in range(4):
			A.horn(root,[Vector3(0,1.13*b-j*.15,-.25),Vector3(0,1.26*b-j*.12,-.48),Vector3(0,1.34*b-j*.11,-.60)],.08,trim)
func tick(dt:float,target:Vector3)->void:
	if not alive:return
	hit_lock=maxf(0.,hit_lock-dt)
	phase+=dt*(9.4 if kind==0 else 6.4 if kind==1 else 4.6)
	var v=target-position;v.y=0.
	var distance=v.length();var d=v.normalized()
	if distance>.1:rotation.y=lerp_angle(rotation.y,atan2(d.x,d.z),minf(1.,dt*8.))
	var moving=windup<=0. and distance>(1.15 if kind==3 else .63)
	if moving:axis=d;position+=d*speed*dt
	var stride=sin(phase)*(.59 if moving else .12)
	if is_instance_valid(limb1):
		limb1.rotation.x=stride;limb2.rotation.x=-stride
	if arms.size()>=2:
		arms[0].rotation.x=-stride*.68-.10;arms[1].rotation.x=stride*.68-.10
		if windup>0.:
			arms[0].rotation.x=-.8;arms[1].rotation.x=-.8
			arms[0].rotation.z=-.5;arms[1].rotation.z=.5
		else:
			arms[0].rotation.z=0.;arms[1].rotation.z=0.
	root.position.y=absf(sin(phase))*(.055 if kind==0 else .026)+(sin(phase*.5)*.08+.09 if kind==1 else 0.)
	root.rotation.z=sin(phase)*.04
	if is_instance_valid(skull):skull.rotation.x=.06*sin(phase)
	if hit_flash>0.:
		hit_flash=maxf(0.,hit_flash-dt)
		root.rotation.x=-hit_flash*.85
	else:root.rotation.x=lerpf(root.rotation.x,0.,minf(1.,dt*12.))
