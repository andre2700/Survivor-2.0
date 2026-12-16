extends Node3D
class_name VeilArena
const A=preload("res://art.gd")
var rng=RandomNumberGenerator.new()
var obstacles:Array[Vector3]=[]
func _ready() -> void:
	rng.seed=5082
	build()
func build() -> void:
	var ground=MeshInstance3D.new()
	var plane=PlaneMesh.new()
	plane.size=Vector2(90,90)
	ground.mesh=plane
	add_child(ground)
	var shader=Shader.new()
	shader.code="""shader_type spatial;
render_mode diffuse_burley;
varying vec3 wpos;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise2(vec2 uv){vec2 i=floor(uv);vec2 f=fract(uv);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void vertex(){wpos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 p=wpos.xz;
	float n=noise2(p*.48)*.6+noise2(p*3.7)*.4;
	vec3 grass=mix(vec3(.035,.09,.095),vec3(.16,.25,.20),n);
	float path=1.-smoothstep(.7,2.8,abs(p.x+sin(p.y*.3)*1.1));
	vec3 dirt=mix(vec3(.10,.12,.13),vec3(.26,.25,.19),n);
	float circle=1.-smoothstep(3.2,4.1,length(p));
	ALBEDO=mix(mix(grass,dirt,path*.55),dirt,circle*.85);
	ROUGHNESS=.94;
}
"""
	var m=ShaderMaterial.new()
	m.shader=shader
	ground.material_override=m
	# cracked ritual circle; broad slate stones in two concentric rings
	var stone=Color("#405451")
	var trim=Color("#a18d61")
	for i in range(32):
		var angle=TAU*i/32.0
		var r=3.48
		A.box(self,Vector3(cos(angle)*r,.035,sin(angle)*r),Vector3(.62,.07,.51),stone.lerp(Color("#678077"),rng.randf()*.35),Vector3(0,-angle+PI/2,0))
		if i%4==0:
			A.box(self,Vector3(cos(angle)*r,.08,sin(angle)*r),Vector3(.13,.035,.37),trim,Vector3(0,-angle+PI/2,0),.18)
	A.ring(self,Vector3(0,.075,0),3.08,.018,Color("#609a8c"),.10)
	A.ring(self,Vector3(0,.079,0),1.1,.026,Color("#a7986d"),.15)
	for i in range(8):
		var ang=TAU*i/8
		var p=Vector3(cos(ang)*2.04,.025,sin(ang)*2.04)
		A.box(self,p,Vector3(.11,.045,.60),trim,Vector3(0,-ang+PI/2,0))
	# tile fragments with varied shape, central paving
	for row in range(-5,6):
		for col in range(-5,6):
			var x=col*.56+(.14 if row%2 else 0.)
			var z=row*.56
			if Vector2(x,z).length()>2.93:continue
			A.box(self,Vector3(x,.033,z),Vector3(rng.randf_range(.43,.51),.055,rng.randf_range(.43,.51)),stone.darkened(rng.randf_range(0.,.21)),Vector3(0,rng.randf_range(-.04,.04),0))
	# perimeter architecture. Broken gateways frame the playfield without obstructing movement.
	for p in [Vector3(-6.8,0,-6.3),Vector3(6.8,0,-6.3),Vector3(-7.7,0,4.6),Vector3(7.7,0,4.6)]:
		pillar(p, rng.randf_range(1.55,2.75))
	for p in [Vector3(-2.9,0,-10.5),Vector3(2.9,0,-10.5)]:
		pillar(p,3.05)
	for i in range(7):
		var a=PI*i/6.
		var p=Vector3(cos(a)*2.9,2.96+sin(a)*2.9,-10.5)
		var block=A.box(self,p,Vector3(1.34,.62,.83),stone,Vector3(0,0,a-PI/2))
		A.box(block,Vector3(0,.34,0),Vector3(1.18,.1,.91),stone.lightened(.18))
	for p in [Vector3(-5.8,0,-2.4),Vector3(5.8,0,-2.4),Vector3(-6.2,0,5.5),Vector3(6.2,0,5.5)]:
		brazier(p)
	# wilderness outside arena. Use simple faceted mesh family and varied silhouettes.
	for i in range(42):
		var angle=TAU*i/42+rng.randf_range(-.07,.07)
		var r=rng.randf_range(13.2,20.)
		tree(Vector3(cos(angle)*r,0,sin(angle)*r),rng.randf_range(.72,1.45))
	for i in range(80):
		var angle=rng.randf()*TAU
		var r=rng.randf_range(5.2,21.)
		var p=Vector3(cos(angle)*r,0,sin(angle)*r)
		var sc=rng.randf_range(.10,.47)
		var s=A.sphere(self,p+Vector3(0,sc*.32,0),Vector3(sc,sc*.65,sc*.80),Color("#435b56").lerp(Color("#6a7a67"),rng.randf()*.5),0,0,7)
		s.rotation=Vector3(rng.randf(),rng.randf()*TAU,rng.randf())
	for i in range(105):
		var angle=rng.randf()*TAU
		var r=rng.randf_range(4.4,18.)
		var p=Vector3(cos(angle)*r,0,sin(angle)*r)
		var c=Color("#457c67").lerp(Color("#86a16f"),rng.randf()*.4)
		for j in range(3):
			var v=Vector3(rng.randf_range(-.14,.14),rng.randf_range(.12,.31),rng.randf_range(-.14,.14))
			var g=A.link(self,p,p+v,.026,c,.001)
			g.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Low decorative ferns, toadstools and creeping moss give the ancient ring a natural border.
	for i in range(64):
		var a=TAU*i/64.+rng.randf_range(-.07,.07)
		var rad=rng.randf_range(4.0,9.5)
		var p=Vector3(cos(a)*rad,0,sin(a)*rad)
		var g=A.group(self,p)
		g.rotation.y=rng.randf()*TAU
		var leaf_color=Color("#3c8976").lerp(Color("#8ea56d"),rng.randf()*.45)
		for j in range(5):
			var angle=TAU*j/5.
			var leaf=A.prism(g,Vector3(cos(angle)*.12,.12,sin(angle)*.12),PackedVector2Array([Vector2(0,-.09),Vector2(.045,.025),Vector2(.0,.25),Vector2(-.045,.025)]),.016,leaf_color)
			leaf.rotation=Vector3(.55,angle,.55)
			leaf.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if i%5==0:
			for j in range(3):
				var q=Vector3((j-1)*.16,.0,.16*sin(j*2))
				A.cylinder(g,q+Vector3(0,.14,0),.027,.035,.28,Color("#b5a58b"),6)
				A.sphere(g,q+Vector3(0,.27,0),Vector3(.115,.060,.115),Color("#bf795e").lerp(Color("#f3b77f"),j*.12),0,0,8)
	for p in [Vector3(-8.8,0,0),Vector3(8.6,0,0),Vector3(-4.1,0,8.5),Vector3(4.5,0,-8.7)]:
		for i in range(4):
			var c=A.cylinder(self,p+Vector3(rng.randf_range(-.5,.5),.36,rng.randf_range(-.35,.35)),0,rng.randf_range(.10,.21),rng.randf_range(.52,1.1),Color("#52a4a5"),5,Vector3(0,0,rng.randf_range(-.25,.25)),.1,.32)
			c.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func pillar(p:Vector3,h:float) -> void:
	obstacles.append(Vector3(p.x,.56,p.z))
	var c=Color("#536969")
	A.box(self,p+Vector3(0,.10,0),Vector3(1.10,.2,1.10),c.darkened(.16))
	A.box(self,p+Vector3(0,.28,0),Vector3(.90,.18,.90),c.lightened(.1))
	for i in range(int(h/.43)):
		var a=.04*sin(i*12.)
		A.box(self,p+Vector3(a,.48+i*.43,0),Vector3(.65,.405,.65),c.lerp(Color("#899580"),rng.randf()*.22),Vector3(0,.02*i,0))
		A.box(self,p+Vector3(a,.48+i*.43,.337),Vector3(.045,.30,.035),c.darkened(.18),Vector3(0,0,.06*i))
	A.box(self,p+Vector3(0,h+.10,0),Vector3(.85,.17,.85),c.lightened(.12),Vector3(0,.07,0))
func brazier(p:Vector3) -> void:
	obstacles.append(Vector3(p.x,.38,p.z))
	A.cylinder(self,p+Vector3(0,.18,0),.28,.38,.36,Color("#3c514e"),8)
	A.cylinder(self,p+Vector3(0,.70,0),.16,.20,.76,Color("#3b504c"),8)
	A.cylinder(self,p+Vector3(0,1.10,0),.37,.20,.22,Color("#ad8b62"),8,Vector3.ZERO,.4)
	A.sphere(self,p+Vector3(0,1.23,0),Vector3(.24,.15,.24),Color("#394945"))
	var fire=A.group(self,p+Vector3(0,1.23,0))
	for i in range(3):
		A.cylinder(fire,Vector3((i-1)*.10,.20,0),0,.105,.54-i*.07,Color("#ff984d") if i==1 else Color("#f5cf75"),6,Vector3(0,0,.23*(i-1)),0,1.45)
	var light=OmniLight3D.new()
	light.light_color=Color("#ffd18a")
	light.light_energy=1.6
	light.omni_range=3.5
	add_child(light)
	light.position=p+Vector3(0,1.5,0)
func tree(p:Vector3,sc:float) -> void:
	var g=A.group(self,p)
	g.scale=Vector3.ONE*sc
	var c=Color("#384a49")
	A.cylinder(g,Vector3(0,1.40,0),.18,.34,2.8,c,7,Vector3(0,0,.10))
	for s in [-1,1]:
		A.link(g,Vector3(0,1.56,0),Vector3(.75*s,2.65,.20),.18,c,.055)
		A.link(g,Vector3(0,.18,0),Vector3(.65*s,.06,.23),.16,c,.035)
	for i in range(4):
		var pos=Vector3((i-1.5)*.49,2.55+sin(i*2)*.25,cos(i*2)*.32)
		A.sphere(g,pos,Vector3(.86,.72,.80),Color("#1c4c48").lerp(Color("#527665"),rng.randf()*.60),0,0,8)
	A.sphere(g,Vector3(.0,3.18,0),Vector3(.85,.65,.84),Color("#345c51"),0,0,8)


func resolve(pos:Vector3,radius:float)->Vector3:
	for o in obstacles:
		var delta=Vector2(pos.x-o.x,pos.z-o.z)
		var min_dist=o.y+radius
		if delta.length_squared()<min_dist*min_dist:
			var d=delta.normalized() if delta.length_squared()>.00001 else Vector2.RIGHT
			pos.x=o.x+d.x*min_dist
			pos.z=o.z+d.y*min_dist
	return pos
