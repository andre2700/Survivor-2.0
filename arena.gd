extends Node3D
class_name VeilArena
const A=preload("res://art.gd")
var rng=RandomNumberGenerator.new()
var obstacles:Array[Vector3]=[]
var flames:Array[Node3D]=[]
var ember_time:=0.
const STONE_TEXTURE=preload("res://assets/sanctuary_stone.jpg")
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
uniform sampler2D stone_tex : source_color, filter_linear_mipmap, repeat_enable;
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
	vec3 stone=texture(stone_tex,p*.29).rgb;
	vec3 surface=mix(stone*vec3(.82,.98,1.05),stone*vec3(.60,.72,.64),smoothstep(3.3,9.5,length(p)));
	ALBEDO=mix(surface,surface*vec3(.77,.92,.88),noise2(p*.16)*.40);
	ROUGHNESS=.88;
}
"""
	var m=ShaderMaterial.new()
	m.shader=shader
	m.set_shader_parameter("stone_tex",STONE_TEXTURE)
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
	# Engraved bronze inlay laid flush on the weathered flagstone texture.
	for r in [1.22,2.59,3.27]:
		A.ring(self,Vector3(0,.045,0),r,.022,Color("#a29a75"),.10)
	for i in range(12):
		var a0=TAU*i/12.
		var loc=Vector3(cos(a0)*2.8,.055,sin(a0)*2.8)
		var mark=A.group(self,loc);mark.rotation.y=-a0+PI/2
		A.box(mark,Vector3.ZERO,Vector3(.034,.012,.22),Color("#95c7b6"),Vector3.ZERO,0.,.5)
		A.box(mark,Vector3(.07,0,-.04),Vector3(.025,.012,.13),Color("#95c7b6"),Vector3(0,.55,0),0.,.4)
		A.box(mark,Vector3(-.07,0,-.04),Vector3(.025,.012,.13),Color("#95c7b6"),Vector3(0,-.55,0),0.,.4)
	for j in range(6):
		var a0=TAU*j/6.
		var a1=TAU*(j+2)/6.
		A.link(self,Vector3(cos(a0)*2.55,.055,sin(a0)*2.55),Vector3(cos(a1)*2.55,.055,sin(a1)*2.55),.013,Color("#91cab5"),.013,0.,.3)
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
	for i in range(30):
		var angle=TAU*i/30+rng.randf_range(-.07,.07)
		var r=rng.randf_range(13.2,20.)
		tree(Vector3(cos(angle)*r,0,sin(angle)*r),rng.randf_range(.72,1.45))
	for i in range(80):
		var angle=rng.randf()*TAU
		var r=rng.randf_range(5.2,21.)
		var p=Vector3(cos(angle)*r,0,sin(angle)*r)
		var sc=rng.randf_range(.10,.47)
		var s=A.sphere(self,p+Vector3(0,sc*.32,0),Vector3(sc,sc*.65,sc*.80),Color("#435b56").lerp(Color("#6a7a67"),rng.randf()*.5),0,0,7)
		s.rotation=Vector3(rng.randf(),rng.randf()*TAU,rng.randf())
	for i in range(72):
		var angle=rng.randf()*TAU
		var r=rng.randf_range(4.4,18.)
		var p=Vector3(cos(angle)*r,0,sin(angle)*r)
		var c=Color("#457c67").lerp(Color("#86a16f"),rng.randf()*.4)
		for j in range(3):
			var v=Vector3(rng.randf_range(-.14,.14),rng.randf_range(.12,.31),rng.randf_range(-.14,.14))
			var g=A.link(self,p,p+v,.026,c,.001)
			g.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Low decorative ferns, toadstools and creeping moss give the ancient ring a natural border.
	for i in range(38):
		var a=TAU*i/38.+rng.randf_range(-.07,.07)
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
	# Burial niches and fragments give the shrine a sense of scale and history.
	for side in [-1,1]:
		for j in range(4):
			var z=-6.5+j*3.7
			var loc=Vector3(side*(8.1+sin(j)*.6),0,z)
			var g=A.group(self,loc)
			g.rotation.y=side*.23
			A.box(g,Vector3(0,.10,0),Vector3(.97,.2,1.30),Color("#4b5459"))
			A.box(g,Vector3(0,.27,0),Vector3(.77,.22,1.09),Color("#616b70"))
			A.plate(g,Vector3(0,.58,-.44),[[-.36,-.23],[-.36,.21],[0,.50],[.36,.21],[.36,-.23]],.21,Color("#56616a"),.05,.15,.035)
			A.plate(g,Vector3(0,.57,-.29),[[-.27,-.18],[-.27,.17],[0,.36],[.27,.17],[.27,-.18]],.07,Color("#313d46"),.02,.12,.025)
			A.edge_path(g,[Vector3(0,.80,-.21),Vector3(0,.48,-.21)],.017,Color("#9d9378"),.1)
			A.edge_path(g,[Vector3(-.09,.68,-.21),Vector3(.09,.68,-.21)],.017,Color("#9d9378"),.1)
	# Low-lying broken masonry, instead of a field of rectangular blocks.
	for i in range(36):
		var a0=rng.randf()*TAU
		var rad=rng.randf_range(5.1,12.9)
		var loc=Vector3(cos(a0)*rad,.1,sin(a0)*rad)
		var rock=A.loft(self,loc,[[0,.34,.29,0],[.12,.40,.31,.04],[.29,.26,.21,-.04],[.37,.16,.13,-.08]],Color("#495961").lerp(Color("#778078"),rng.randf()*.4),.02,6)
		rock.rotation=Vector3(rng.randf_range(-.35,.35),a0,rng.randf_range(-.32,.32))
	# Merge the direct opaque geometry into batches, preserving lights & moving flame nodes.
	A.batch_parts(self,true)

func _process(dt:float)->void:
	ember_time+=dt
	for i in range(flames.size()):
		var f=flames[i]
		if is_instance_valid(f):
			f.scale=Vector3(1.+.065*sin(ember_time*8+i),1.+.19*sin(ember_time*9.8+i),1.+.06*cos(ember_time*7+i))
			f.rotation.y+=dt*.50
func pillar(p:Vector3,h:float) -> void:
	obstacles.append(Vector3(p.x,.56,p.z))
	var c=Color("#657178")
	A.box(self,p+Vector3(0,.10,0),Vector3(1.10,.2,1.10),c.darkened(.16))
	A.box(self,p+Vector3(0,.28,0),Vector3(.90,.18,.90),c.lightened(.1))
	for i in range(int(h/.43)):
		var a=.04*sin(i*12.)
		A.box(self,p+Vector3(a,.48+i*.43,0),Vector3(.65,.405,.65),c.lerp(Color("#899580"),rng.randf()*.22),Vector3(0,.02*i,0))
		A.box(self,p+Vector3(a,.48+i*.43,.337),Vector3(.045,.30,.035),c.darkened(.18),Vector3(0,0,.06*i))
	A.box(self,p+Vector3(0,h+.10,0),Vector3(.85,.17,.85),c.lightened(.12),Vector3(0,.07,0))
	for side in [-1,1]:
		A.link(self,p+Vector3(.29*side,.37,.325),p+Vector3(.29*side,h-.08,.325),.05,c.lightened(.16),.037)
		A.box(self,p+Vector3(.30*side,.4,.34),Vector3(.14,.14,.14),c.darkened(.20))
	for y in [.46,h-.13]:
		A.box(self,p+Vector3(0,y,0),Vector3(.80,.14,.80),c.lightened(.10))
func brazier(p:Vector3) -> void:
	obstacles.append(Vector3(p.x,.38,p.z))
	A.cylinder(self,p+Vector3(0,.18,0),.28,.38,.36,Color("#3c514e"),8)
	A.cylinder(self,p+Vector3(0,.70,0),.16,.20,.76,Color("#3b504c"),8)
	A.cylinder(self,p+Vector3(0,1.10,0),.37,.20,.22,Color("#ad8b62"),8,Vector3.ZERO,.4)
	A.sphere(self,p+Vector3(0,1.23,0),Vector3(.24,.15,.24),Color("#394945"))
	var fire=A.group(self,p+Vector3(0,1.23,0))
	flames.append(fire)
	for i in range(4):
		var flame=A.loft(fire,Vector3((i-1.5)*.075,0,.027*cos(i)),[[0,.09,.09,0],[.18,.115,.09,0],[.38,.053,.049,.02],[.62-i*.065,.004,.004,.065]],Color("#ff9a44") if i%2 else Color("#ffe098"),0.,7,1.9)
		flame.rotation.z=.15*(i-1.5)
	A.halo(fire,Vector3(0,.22,0),1.8,Color(1.,.38,.07,.53))
	A.halo(fire,Vector3(0,.24,0),.75,Color(1.,.85,.38,.65))
	var light=OmniLight3D.new()
	light.light_color=Color("#ffd18a")
	light.light_energy=3.0
	light.omni_range=4.4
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
