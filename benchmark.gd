extends Node3D
## Capacity test: actual textured 3D geometry, instanced crowds, bounded spatial grid,
## automatic movement and combat. No per-enemy Node, Skeleton or physics body.
const HERO = preload("res://hero.gd")
const ARENA = preload("res://arena.gd")
const UI = preload("res://ui.gd")
const NEAR_MODEL = preload("res://assets/HordeNear.glb")
const FAR_MODEL = preload("res://assets/HordeFar.glb")
const ALBEDO = preload("res://assets/Guardian_Mobile_Veilfall_Guardian_Tripo_basecolor.jpg")
const STAGES = [100,250,500,1000,2000]
const CAP = 2000
const GRID = 72
const CELL = 0.70
const HALF = GRID * CELL * 0.5
const WARMUP = 3.0
const WINDOW = 12.0
const BOLTS = 144
const SPARKS = 600
const RINGS = 14

var hero:VeilHero
var arena:VeilArena
var cam:Camera3D
var ui:VeilUI
var rng=RandomNumberGenerator.new()
var near_mesh:MultiMesh
var far_mesh:MultiMesh
var bolt_mesh:MultiMesh
var spark_mesh:MultiMesh
var ring_mesh:MultiMesh
var near_buf=PackedFloat32Array()
var far_buf=PackedFloat32Array()
var bolt_buf=PackedFloat32Array()
var spark_buf=PackedFloat32Array()
var ring_buf=PackedFloat32Array()
var positions=PackedVector2Array()
var headings=PackedFloat32Array()
var phases=PackedFloat32Array()
var lives=PackedFloat32Array()
var flashes=PackedFloat32Array()
var scales=PackedFloat32Array()
var types=PackedInt32Array()
var heads=PackedInt32Array()
var links=PackedInt32Array()
var bolt_pos=PackedVector2Array()
var bolt_vel=PackedVector2Array()
var bolt_life=PackedFloat32Array()
var spark_pos=PackedVector3Array()
var spark_vel=PackedVector3Array()
var spark_life=PackedFloat32Array()
var ring_pos=PackedVector2Array()
var ring_life=PackedFloat32Array()
var ring_size=PackedFloat32Array()
var bolt_cursor=0
var spark_cursor=0
var ring_cursor=0
var stage=0
var count=0
var running=false
var auto_test=true
var combat=true
var elapsed=0.0
var total_time=0.0
var samples=PackedFloat32Array()
var results:Array[Dictionary]=[]
var last_frame=0
var frame_serial=0
var hud_cd=0.0
var fire_cd=0.0
var nova_cd=0.0
var kills=0
var contacts=0
var hits=0
var near_count=0
var far_count=0
var visible_count=0
var live_bolts=0
var live_sparks=0
var near_tri=0
var far_tri=0
var joystick=Vector2.ZERO
var joy_origin=Vector2.ZERO
var finger=-1
var mouse_held=false
var stat_fps:Label
var stat_enemy:Label
var stat_frame:Label
var stat_fx:Label
var stat_foot:Label
var stat_stage:Label
var stat_progress:ColorRect
var stage_buttons:Array[Button]=[]
var fx_btn:Button
var start_btn:Button
var summary:Label
var result_panel:Panel

func _ready()->void:
	rng.seed=419237
	setup_world()
	setup_crowd()
	setup_fx()
	setup_arrays()
	setup_ui()
	last_frame=Time.get_ticks_usec()
	set_stage(0)
	running=false
	update_hud()
	if "--benchmark-test" in OS.get_cmdline_user_args():
		call_deferred("self_test")

func setup_world()->void:
	var env=WorldEnvironment.new()
	var e=Environment.new()
	e.background_mode=Environment.BG_COLOR
	e.background_color=Color("#17262f")
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color=Color("#a7b8d3")
	e.ambient_light_energy=.65
	env.environment=e
	add_child(env)
	var sun=DirectionalLight3D.new()
	sun.light_color=Color("#ffe1b4")
	sun.light_energy=1.9
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=22
	sun.rotation_degrees=Vector3(-57,-37,0)
	add_child(sun)
	var rim=DirectionalLight3D.new()
	rim.light_color=Color("#74c9d7")
	rim.light_energy=.6
	rim.rotation_degrees=Vector3(-38,132,0)
	add_child(rim)
	arena=ARENA.new()
	add_child(arena)
	hero=HERO.new()
	add_child(hero)
	cam=Camera3D.new()
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=36
	cam.near=.08
	cam.far=100
	add_child(cam)
	cam.position=Vector3(0,26,19)
	cam.look_at(Vector3.ZERO)
	cam.current=true

func model_mesh(scene:PackedScene)->Mesh:
	var instance=scene.instantiate()
	var m=(instance.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D).mesh
	instance.free()
	return m

func triangle_count(mesh:Mesh)->int:
	var n=0
	for surface in range(mesh.get_surface_count()):
		var arr=mesh.surface_get_arrays(surface)
		n+=int((arr[Mesh.ARRAY_INDEX].size() if arr[Mesh.ARRAY_INDEX]!=null else arr[Mesh.ARRAY_VERTEX].size())/3)
	return n

func make_batch(mesh:Mesh,capacity:int,mat:Material)->MultiMesh:
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.use_custom_data=true
	mm.mesh=mesh
	mm.instance_count=capacity
	mm.visible_instance_count=0
	mm.custom_aabb=AABB(Vector3(-40,-2,-40),Vector3(80,12,80))
	var mi=MultiMeshInstance3D.new()
	mi.multimesh=mm
	mi.material_override=mat
	mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mm

func setup_crowd()->void:
	var mat=ShaderMaterial.new()
	var sh=Shader.new()
	sh.code="""shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D armor_tex : source_color, filter_linear_mipmap, repeat_enable;
varying vec4 tint;
varying float flash;
void vertex(){
	float p=TIME*8.5+INSTANCE_CUSTOM.x*6.28318;
	float y=VERTEX.y;
	float side=sign(VERTEX.x);
	float legs=1.0-smoothstep(.22,.57,y);
	float arms=smoothstep(.11,.23,abs(VERTEX.x))*smoothstep(.35,.60,y);
	VERTEX.z+=sin(p)*side*(legs*.13-arms*.065);
	VERTEX.y+=abs(sin(p))*.022;
	tint=COLOR;
	flash=INSTANCE_CUSTOM.y;
}
void fragment(){
	vec3 t=texture(armor_tex,UV).rgb;
	ALBEDO=t*tint.rgb+vec3(.055,.035,.025);
	ROUGHNESS=.74;
	METALLIC=.19;
	EMISSION=vec3(.85,.29,.09)*flash*.9;
}
"""
	mat.shader=sh
	mat.set_shader_parameter("armor_tex",ALBEDO)
	var nm=model_mesh(NEAR_MODEL)
	var fm=model_mesh(FAR_MODEL)
	near_tri=triangle_count(nm)
	far_tri=triangle_count(fm)
	near_mesh=make_batch(nm,CAP,mat)
	far_mesh=make_batch(fm,CAP,mat)
	near_buf.resize(CAP*20)
	far_buf.resize(CAP*20)

func setup_fx()->void:
	var fx=ShaderMaterial.new()
	var sh=Shader.new()
	sh.code="""shader_type spatial;
render_mode unshaded,shadows_disabled;
varying vec4 tint;
void vertex(){tint=COLOR;}
void fragment(){ALBEDO=tint.rgb;EMISSION=tint.rgb*1.8;}
"""
	fx.shader=sh
	var sphere=SphereMesh.new()
	sphere.radius=.075
	sphere.height=.15
	sphere.radial_segments=7
	sphere.rings=3
	bolt_mesh=make_batch(sphere,BOLTS,fx)
	var spark=BoxMesh.new()
	spark.size=Vector3(.065,.065,.065)
	spark_mesh=make_batch(spark,SPARKS,fx)
	# Transparent additive rings: narrow bands limit fragment overdraw.
	var rm=ShaderMaterial.new()
	var rsh=Shader.new()
	rsh.code="""shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never,cull_disabled,shadows_disabled;
varying vec4 tint;
void vertex(){tint=COLOR;}
void fragment(){
	float d=length(UV*2.-1.);
	float band=(1.-smoothstep(.025,.095,abs(d-.82)));
	float arc=.65+.35*sin(atan(UV.y-.5,UV.x-.5)*13.+TIME*5.);
	ALBEDO=tint.rgb;
	ALPHA=band*arc*tint.a;
}
"""
	rm.shader=rsh
	var plane=PlaneMesh.new()
	plane.size=Vector2(2,2)
	ring_mesh=make_batch(plane,RINGS,rm)
	bolt_buf.resize(BOLTS*20)
	spark_buf.resize(SPARKS*20)
	ring_buf.resize(RINGS*20)

func setup_arrays()->void:
	positions.resize(CAP)
	headings.resize(CAP)
	phases.resize(CAP)
	lives.resize(CAP)
	flashes.resize(CAP)
	scales.resize(CAP)
	types.resize(CAP)
	heads.resize(GRID*GRID)
	links.resize(CAP)
	bolt_pos.resize(BOLTS)
	bolt_vel.resize(BOLTS)
	bolt_life.resize(BOLTS)
	spark_pos.resize(SPARKS)
	spark_vel.resize(SPARKS)
	spark_life.resize(SPARKS)
	ring_pos.resize(RINGS)
	ring_life.resize(RINGS)
	ring_size.resize(RINGS)

func spawn(i:int,initial:bool=false)->void:
	var center=Vector2(hero.position.x,hero.position.z)
	var angle=rng.randf()*TAU
	var extent=Vector2(cam.size*.273,cam.size*.49)
	var offset=Vector2(rng.randf_range(-extent.x,extent.x),rng.randf_range(-extent.y,extent.y))
	if not initial:
		# Spawn at the border of the same playfield, not hundreds of meters off-screen.
		if rng.randf()<.5:offset.x=extent.x*(1.0 if offset.x>=0. else -1.0)
		else:offset.y=extent.y*(1.0 if offset.y>=0. else -1.0)
	if offset.length_squared()<5.0:offset=Vector2.from_angle(angle)*2.5
	var p=center+offset
	positions[i]=p.clamp(Vector2(-HALF+1,-HALF+1),Vector2(HALF-1,HALF-1))
	headings[i]=atan2(center.x-p.x,center.y-p.y)
	phases[i]=rng.randf()
	lives[i]=24.0+float(i%3)*11.0
	flashes[i]=0.0
	scales[i]=rng.randf_range(1.38,1.78)
	types[i]=i%3

func set_stage(index:int)->void:
	stage=clampi(index,0,4)
	count=STAGES[stage]
	hero.position=Vector3.ZERO
	rng.seed=419237+stage
	kills=0
	hits=0
	contacts=0
	elapsed=0
	total_time=0
	samples.clear()
	fire_cd=.1
	nova_cd=.3
	bolt_cursor=0
	spark_cursor=0
	ring_cursor=0
	bolt_life.fill(0.)
	spark_life.fill(0.)
	ring_life.fill(0.)
	for i in range(count):spawn(i,true)
	draw_crowd()
	draw_fx()
	for i in range(stage_buttons.size()):
		stage_buttons[i].disabled=false
	if is_instance_valid(result_panel):result_panel.visible=false
	update_hud()

func start_auto()->void:
	auto_test=true
	running=true
	combat=true
	results.clear()
	set_stage(0)

func select_stage(i:int)->void:
	auto_test=false
	running=true
	results.clear()
	set_stage(i)

func toggle_combat()->void:
	combat=not combat
	auto_test=false
	running=true
	results.clear()
	set_stage(stage)

func cell_index(p:Vector2)->int:
	var x=clampi(floori((p.x+HALF)/CELL),0,GRID-1)
	var y=clampi(floori((p.y+HALF)/CELL),0,GRID-1)
	return x+y*GRID

func rebuild_grid()->void:
	heads.fill(-1)
	for i in range(count):
		var cell=cell_index(positions[i])
		links[i]=heads[cell]
		heads[cell]=i

func move_crowd(dt:float,target:Vector2)->void:
	rebuild_grid()
	for i in range(count):
		var pos=positions[i]
		var towards=target-pos
		var dist2=towards.length_squared()
		var dir=towards.normalized()
		var push=Vector2.ZERO
		var cell=cell_index(pos)
		var cx=cell%GRID
		var cy=int(cell/GRID)
		# Spatial hash with bounded work even when hundreds pile into one cell.
		var checked=0
		for yy in range(maxi(0,cy-1),mini(GRID,cy+2)):
			for xx in range(maxi(0,cx-1),mini(GRID,cx+2)):
				var j=heads[xx+yy*GRID]
				var local_checks=0
				while j>=0 and local_checks<4 and checked<20:
					if j!=i:
						var diff=pos-positions[j]
						var d=diff.length_squared()
						if d<.18 and d>.00001:push+=diff*(.18-d)/maxf(.012,d)
					local_checks+=1
					checked+=1
					j=links[j]
		var velocity=dir*(1.55+float(types[i])*.31) if dist2>.68 else Vector2.ZERO
		velocity+=push.limit_length(1.2)*2.0
		positions[i]=(pos+velocity*dt).clamp(Vector2(-HALF+.5,-HALF+.5),Vector2(HALF-.5,HALF-.5))
		if dist2>.12:headings[i]=atan2(dir.x,dir.y)
		flashes[i]=maxf(0.,flashes[i]-dt*4.0)
		if dist2<.85 and (frame_serial+i)%45==0:contacts+=1

func hit_enemy(i:int,damage:float)->void:
	if i<0 or i>=count:return
	lives[i]-=damage
	flashes[i]=1
	hits+=1
	if lives[i]<=0:
		kills+=1
		var p=positions[i]
		for k in range(4):emit_spark(p)
		spawn(i)

func emit_spark(p:Vector2)->void:
	var k=spark_cursor
	spark_cursor=(spark_cursor+1)%SPARKS
	spark_pos[k]=Vector3(p.x,.5,p.y)
	spark_vel[k]=Vector3(rng.randf_range(-2.5,2.5),rng.randf_range(.7,3.5),rng.randf_range(-2.5,2.5))
	spark_life[k]=rng.randf_range(.22,.50)

func emit_ring(p:Vector2,r:float)->void:
	ring_pos[ring_cursor]=p
	ring_size[ring_cursor]=r
	ring_life[ring_cursor]=.48
	ring_cursor=(ring_cursor+1)%RINGS

func fire(target:Vector2)->void:
	hero.strike()
	# 24 radial projectiles per volley; reuse a fixed-size pool.
	for j in range(24):
		var a=TAU*j/24.0+total_time
		var v=Vector2(cos(a),sin(a))
		bolt_pos[bolt_cursor]=target+v*.75
		bolt_vel[bolt_cursor]=v*12.5
		bolt_life[bolt_cursor]=1.1
		bolt_cursor=(bolt_cursor+1)%BOLTS
	emit_ring(target,2.2)

func combat_step(dt:float,target:Vector2)->void:
	if combat:
		fire_cd-=dt
		nova_cd-=dt
		if fire_cd<=0:
			fire_cd=.24
			fire(target)
		if nova_cd<=0:
			nova_cd=.85
			emit_ring(target,6.4)
			for i in range(count):
				if positions[i].distance_squared_to(target)<6.4*6.4:hit_enemy(i,17.)
		for k in range(16):
			if (frame_serial+k)%4==0:emit_spark(target+Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(.3,3.0))
		for i in range(BOLTS):
			if bolt_life[i]<=0:continue
			bolt_life[i]-=dt
			bolt_pos[i]+=bolt_vel[i]*dt
			var cell=cell_index(bolt_pos[i])
			var cx=cell%GRID
			var cy=int(cell/GRID)
			var victim=-1
			for yy in range(maxi(0,cy-1),mini(GRID,cy+2)):
				for xx in range(maxi(0,cx-1),mini(GRID,cx+2)):
					var j=heads[xx+yy*GRID]
					var n=0
					while j>=0 and n<5:
						if bolt_pos[i].distance_squared_to(positions[j])<.29:
							victim=j
							break
						j=links[j]
						n+=1
					if victim>=0:break
				if victim>=0:break
			if victim>=0:
				hit_enemy(victim,14.)
				emit_spark(bolt_pos[i])
				bolt_life[i]=0
	for i in range(SPARKS):
		if spark_life[i]>0:
			spark_life[i]-=dt
			spark_pos[i]+=spark_vel[i]*dt
			spark_vel[i].y-=dt*7.5
	for i in range(RINGS):ring_life[i]=maxf(0.,ring_life[i]-dt)

# MultiMesh buffer layout: row-major 3x4 transform, RGBA, four custom floats.
func put(buf:PackedFloat32Array,i:int,p:Vector3,yaw:float,s:float,h:float,c:Color,phase:float=0.,flash:float=0.)->void:
	var o=i*20
	var cs=cos(yaw)*s
	var sn=sin(yaw)*s
	buf[o]=cs;buf[o+1]=0;buf[o+2]=sn;buf[o+3]=p.x
	buf[o+4]=0;buf[o+5]=h;buf[o+6]=0;buf[o+7]=p.y
	buf[o+8]=-sn;buf[o+9]=0;buf[o+10]=cs;buf[o+11]=p.z
	buf[o+12]=c.r;buf[o+13]=c.g;buf[o+14]=c.b;buf[o+15]=c.a
	buf[o+16]=phase;buf[o+17]=flash;buf[o+18]=0;buf[o+19]=0

func draw_crowd()->void:
	var np=0
	var fp=0
	var vc=0
	var target=Vector2(hero.position.x,hero.position.z)
	var palette=[Color(.80,.47,.36),Color(.48,.75,.64),Color(.64,.56,.83)]
	for i in range(count):
		var p=positions[i]
		var pos=Vector3(p.x,0,p.y)
		var s=scales[i]
		var color:Color=palette[types[i]]
		# Cull outside camera and use low LOD farther from the hero.
		# A generous view margin prevents popping at screen edges.
		var rel=p-target
		if absf(rel.x)>cam.size*.36+2.0 or absf(rel.y)>cam.size*.69+2.0:continue
		vc+=1
		if rel.length_squared()<64.0:
			put(near_buf,np,pos,headings[i],s,s,color,phases[i],flashes[i])
			np+=1
		else:
			put(far_buf,fp,pos,headings[i],s,s,color,phases[i],flashes[i])
			fp+=1
	near_mesh.buffer=near_buf
	far_mesh.buffer=far_buf
	near_mesh.visible_instance_count=np
	far_mesh.visible_instance_count=fp
	near_count=np
	far_count=fp
	visible_count=vc

func draw_fx()->void:
	var n=0
	for i in range(BOLTS):
		if bolt_life[i]<=0:continue
		var p=bolt_pos[i]
		put(bolt_buf,n,Vector3(p.x,.54,p.y),0.,1.35,1.35,Color(.25,.94,.82))
		n+=1
	bolt_mesh.buffer=bolt_buf
	bolt_mesh.visible_instance_count=n
	live_bolts=n
	n=0
	for i in range(SPARKS):
		if spark_life[i]<=0:continue
		var s=clampf(spark_life[i]*4.,.18,1.0)
		put(spark_buf,n,spark_pos[i],0.,s,s,Color(1.,.60,.17))
		n+=1
	spark_mesh.buffer=spark_buf
	spark_mesh.visible_instance_count=n
	live_sparks=n
	n=0
	for i in range(RINGS):
		if ring_life[i]<=0:continue
		var p=ring_pos[i]
		var r=ring_size[i]*(1.-ring_life[i]/.65)
		put(ring_buf,n,Vector3(p.x,.08,p.y),0.,r,1.,Color(.22,.83,.92,ring_life[i]*1.65))
		n+=1
	ring_mesh.buffer=ring_buf
	ring_mesh.visible_instance_count=n

func drive()->Vector2:
	var v=joystick
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):v.x-=1
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):v.x+=1
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):v.y-=1
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):v.y+=1
	if v.length_squared()>.01:return v.limit_length(1.)
	# Automatic repeatable route for hands-free measurements.
	var target=Vector2(sin(total_time*.62)*3.2,cos(total_time*.51)*2.7)
	return (target-Vector2(hero.position.x,hero.position.z)).limit_length(1.)

func simulation(dt:float)->void:
	total_time+=dt
	frame_serial+=1
	var move=drive()
	hero.position+=Vector3(move.x,0,move.y)*dt*4.4
	var p=Vector2(hero.position.x,hero.position.z).limit_length(8.)
	hero.position=arena.resolve(Vector3(p.x,0,p.y),.34)
	hero.animate(dt,true,move)
	# Arena animation is handled by its own _process.
	var target=Vector2(hero.position.x,hero.position.z)
	move_crowd(dt,target)
	combat_step(dt,target)
	cam.position=hero.position+Vector3(0,26,19)
	cam.look_at(hero.position)
	draw_crowd()
	draw_fx()

func _process(delta:float)->void:
	var now=Time.get_ticks_usec()
	var wall=float(now-last_frame)/1000000.
	last_frame=now
	if running:
		if wall>2.0:return
		var dt=minf(delta,.08)
		simulation(dt)
		elapsed+=wall
		if elapsed>WARMUP and wall>0.:samples.append(wall*1000.)
		if elapsed>=WARMUP+WINDOW:finish_stage()
	else:
		hero.animate(minf(delta,.05),false,Vector2.ZERO)
	hud_cd-=delta
	if hud_cd<=0:
		hud_cd=.25
		update_hud()

func _unhandled_input(e:InputEvent)->void:
	if e is InputEventScreenTouch:
		if e.pressed and finger==-1:finger=e.index;joy_origin=e.position;joystick=Vector2.ZERO
		elif not e.pressed and finger==e.index:finger=-1;joystick=Vector2.ZERO
	elif e is InputEventScreenDrag and e.index==finger:
		joystick=(e.position-joy_origin).limit_length(95.)/95.
	elif e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and finger==-1:
		mouse_held=e.pressed;joy_origin=e.position;joystick=Vector2.ZERO
	elif e is InputEventMouseMotion and mouse_held:
		joystick=(e.position-joy_origin).limit_length(95.)/95.

func sample_stats()->Dictionary:
	if samples.is_empty():return {"fps":0.0,"p95":0.0,"low":0.0}
	var sum=0.0
	for ms in samples:sum+=ms
	var sorted=samples.duplicate()
	sorted.sort()
	return {"fps":1000.*samples.size()/maxf(sum,.001),"p95":sorted[clampi(ceili(sorted.size()*.95)-1,0,sorted.size()-1)],"low":1000./maxf(sorted[clampi(ceili(sorted.size()*.99)-1,0,sorted.size()-1)],.001)}

func finish_stage()->void:
	var stats=sample_stats()
	stats["count"]=count
	stats["combat"]=combat
	stats["kills"]=kills
	stats["hits"]=hits
	stats["drawn"]=visible_count
	results.append(stats)
	if auto_test and stage<4:
		set_stage(stage+1)
	else:
		running=false
		show_results()

func setup_ui()->void:
	ui=UI.new()
	add_child(ui)
	ui.shade(0,0,720,330,Color(.015,.04,.055,.98),Color(.015,.04,.055,.0))
	ui.shade(0,1010,720,270,Color(.015,.04,.055,0),Color(.015,.04,.055,.98))
	ui.panel(20,16,680,248,Color(.042,.075,.095,.96),Color("#4d726e"),15)
	ui.txt("VEILFALL  /  TESTE DE HORDA",38,25,500,36,21,UI.GOLD,UI.BOLD)
	ui.btn("SAIR",565,25,113,48,func():get_tree().change_scene_to_file("res://main.tscn"),false,null,true)
	stat_fps=ui.txt("— FPS",38,68,225,73,48,UI.MINT,UI.BOLD)
	stat_enemy=ui.txt("100 ATIVOS",292,75,386,59,36,UI.PALE,UI.BOLD,HORIZONTAL_ALIGNMENT_RIGHT)
	stat_frame=ui.txt("P95 — ms",40,147,638,34,22,UI.PALE,UI.BODY)
	stat_fx=ui.txt("",40,181,638,34,20,UI.MUTED,UI.BODY)
	ui.panel(39,223,642,14,Color("#20383d"),Color("#466b69"),6)
	stat_progress=ui.rect(40,224,0,12,UI.MINT)
	stat_stage=ui.txt("",30,271,660,35,22,UI.GOLD,UI.BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	ui.panel(20,1059,680,198,Color(.037,.07,.09,.97),Color("#4d726e"),16)
	ui.txt("ESCOLHA A CARGA OU TESTE TODOS",36,1066,650,35,17,UI.GOLD,UI.BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(5):
		stage_buttons.append(ui.btn(str(STAGES[i]),32+i*132,1108,126,53,select_stage.bind(i),false,null,true))
	start_btn=ui.btn("TESTE AUTOMÁTICO",32,1171,350,64,start_auto,true,null,true)
	fx_btn=ui.btn("COMBATE: ON",393,1171,295,64,toggle_combat,false,null,true)
	stat_foot=ui.txt("Arraste para mover  •  Auto: 5 níveis / 75 s",14,1016,692,33,17,UI.PALE,UI.BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	result_panel=ui.panel(26,374,668,567,Color(.035,.067,.09,.985),Color("#b6a06f"),18)
	ui.txt("RESULTADO",22,15,624,64,39,UI.GOLD,UI.TITLE,HORIZONTAL_ALIGNMENT_CENTER,result_panel)
	ui.txt("Ativos  /  FPS médio  /  P95  /  1% baixo",20,82,628,35,20,UI.MUTED,UI.BODY,HORIZONTAL_ALIGNMENT_CENTER,result_panel)
	summary=ui.txt("",37,124,592,329,26,UI.PALE,UI.BOLD,HORIZONTAL_ALIGNMENT_LEFT,result_panel)
	ui.btn("FECHAR",40,478,588,62,func():result_panel.visible=false,false,result_panel,true)
	result_panel.visible=false

func update_hud()->void:
	if not is_instance_valid(stat_fps):return
	var m=sample_stats()
	var fps:float=float(Engine.get_frames_per_second())
	stat_fps.text="%d FPS"%roundi(fps)
	stat_fps.add_theme_color_override("font_color",UI.MINT if fps>=55 else (UI.GOLD if fps>=30 else Color("#ff9078")))
	stat_enemy.text="%d ATIVOS"%count
	stat_frame.text="%d instâncias desenhadas  •  %.1f ms P95"%[visible_count,m["p95"]]
	stat_fx.text="%d proj.  •  %d partículas  •  %d abates"%[live_bolts,live_sparks,kills]
	stat_stage.text=("AQUECENDO" if elapsed<WARMUP else "MEDINDO") + "  •  %d/%d  •  %ds"%[stage+1,5,maxi(0,ceili(WARMUP+WINDOW-elapsed))] if running else "PRONTO  •  SELECIONE UMA CARGA"
	stat_progress.size.x=640*clampf(elapsed/(WARMUP+WINDOW),0.,1.)
	fx_btn.text="COMBATE: ON" if combat else "COMBATE: OFF"

func show_results()->void:
	var lines=PackedStringArray()
	for r in results:
		lines.append("%4d  |  %5.1f FPS  |  %5.1f ms  |  %4.0f"%[r["count"],r["fps"],r["p95"],r["low"]])
	lines.append("")
	lines.append("Combate: "+("ATIVO" if combat else "DESATIVADO"))
	lines.append("Envie um print para comparar os níveis.")
	summary.text="\n".join(lines)
	result_panel.visible=true
	for b in stage_buttons:b.disabled=false

func self_test()->void:
	set_process(false)
	assert(near_tri>=1000 and near_tri<=1250)
	assert(far_tri>=250 and far_tri<=350)
	for i in range(5):
		set_stage(i)
		for j in range(16):simulation(.033)
		assert(count==STAGES[i])
		assert(near_count+far_count==visible_count and visible_count>0)
		assert(near_buf[0]!=0. or far_buf[0]!=0.)
		assert(hits>0)
		assert(bolt_cursor>0 and live_sparks>0)
		print("HORDE BENCH stage ",count," near ",near_count," far ",far_count," hit ",hits," triangles ",near_tri,"/",far_tri)
	samples=PackedFloat32Array([16.6,16.6,16.6,33.3])
	assert(sample_stats()["fps"]>45. and sample_stats()["p95"]>30.)
	print("HORDE BENCH SELF TEST: PASS")
	get_tree().quit()
