extends Node3D
const ART=preload("res://art.gd")
const HERO=preload("res://hero.gd")
const ENEMY=preload("res://enemy.gd")
const ARENA=preload("res://arena.gd")
const UI=preload("res://ui.gd")
const SFX={ "strike":preload("res://audio/strike.wav"),"hit":preload("res://audio/hit.wav"),"gem":preload("res://audio/gem.wav"),"level":preload("res://audio/level.wav"),"dash":preload("res://audio/dash.wav") }
const UPGRADES=[
	{"id":"damage","symbol":"✦","name":"Aço da Alvorada","desc":"+35% de dano de todas as armas"},
	{"id":"haste","symbol":"»","name":"Ritmo da Tempestade","desc":"+25% de cadência de ataques"},
	{"id":"nova","symbol":"○","name":"Nova do Véu","desc":"Libera ou fortalece pulsos de energia"},
	{"id":"vigor","symbol":"+","name":"Coração de Jade","desc":"+25 de vida máxima e recupera 35"},
	{"id":"magnet","symbol":"◇","name":"Chamado das Almas","desc":"+35% de alcance de coleta e movimento"},
	{"id":"range","symbol":"◎","name":"Fronteira Arcana","desc":"+25% de alcance e área de ataques"}
]
var ui: VeilUI
var hero: VeilHero
var camera: Camera3D
var world: Node3D
var arena: VeilArena
var enemies: Array[VeilEnemy]=[]
var enemy_pool=[[],[],[],[]]
var loot: Array[Dictionary]=[]
var effects: Array[Dictionary]=[]
var projectiles: Array[Dictionary]=[]
var sounds: Array[AudioStreamPlayer]=[]
var music:AudioStreamPlayer
var rng=RandomNumberGenerator.new()
var state="menu"
var clock=0.
var hp=100.
var max_hp=100.
var xp=0.
var level=1
var kill_count=0
var time_to_spawn=.35
var hit_cd=0.
var attack_cd=.45
var dodge_cd=0.
var dodge_time=0.
var dodge_dir=Vector2.ZERO
var facing=Vector2(0,1)
var damage_multiplier=1.
var attack_rate=1.
var area=1.
var run_speed=4.1
var magnet=2.4
var nova_level=0
var nova_cd=2.5
var current_options:Array=[]
var boss: VeilEnemy
var boss_spawned=false
var event_text=""
var event_timer=0.
var hud_timer=0.
var joystick=Vector2.ZERO
var joy_origin=Vector2.ZERO
var touch_index=-1
var mouse_drag=false
var testing=false
var test_passed=false
var last_result=false
var shake=0.
var rng_seed=91510
var ring_shader:Shader
var slash_shader:Shader
func _ready()->void:
	rng.seed=rng_seed
	world=Node3D.new()
	world.name="World"
	add_child(world)
	setup_light()
	arena=ARENA.new()
	world.add_child(arena)
	hero=HERO.new()
	hero.name="ModularHero"
	world.add_child(hero)
	camera=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=4.55
	camera.near=.08
	camera.far=70.
	add_child(camera)
	camera.position=Vector3(0,3.1,7.8)
	camera.look_at(Vector3(0,.80,0))
	camera.current=true
	for i in range(7):
		var s=AudioStreamPlayer.new()
		add_child(s)
		s.volume_db=-16
		sounds.append(s)
	music=AudioStreamPlayer.new()
	var song:AudioStreamOggVorbis=preload("res://audio/ambience.ogg").duplicate()
	song.loop=true
	music.stream=song
	music.volume_db=-22
	add_child(music)
	ui=UI.new()
	ui.game=self
	add_child(ui)
	ui.show_menu()
	if "--self-test" in OS.get_cmdline_user_args():
		testing=true
		call_deferred("self_test")
	elif "--export-preview" in OS.get_cmdline_user_args():
		testing=true
		call_deferred("export_preview")
	elif "--balance-test" in OS.get_cmdline_user_args():
		testing=true
		call_deferred("balance_test")
func setup_light()->void:
	var env=WorldEnvironment.new()
	var e=Environment.new()
	e.background_mode=Environment.BG_COLOR
	e.background_color=Color("#101f29")
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color=Color("#a2b4de")
	e.ambient_light_energy=.60
	e.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	e.fog_enabled=true
	e.fog_light_color=Color("#263747")
	e.fog_density=.020
	env.environment=e
	add_child(env)
	var sun=DirectionalLight3D.new()
	sun.light_color=Color("#ffe2b4")
	sun.light_energy=2.10
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=18 if OS.has_feature("web") else 34
	sun.rotation_degrees=Vector3(-52,-40,0)
	add_child(sun)
	var rim=DirectionalLight3D.new()
	rim.light_color=Color("#6cb1d8")
	rim.light_energy=.95
	rim.rotation_degrees=Vector3(-33,146,0)
	add_child(rim)
func notify(message:String,duration:=2.6)->void:
	event_text=message
	event_timer=duration
func play_sound(id:String,vol:float=-17.)->void:
	if testing:return
	for s in sounds:
		if not s.playing:
			s.stream=SFX[id]
			s.volume_db=vol
			s.play()
			return
func toggle_hero_visual()->void:
	hero.cycle_visual()
	ui.refresh_gear()
func cycle_gear(index:int)->void:
	var lo=hero.loadout.duplicate()
	lo[index]=(lo[index]+1)%3
	hero.outfit(lo[0],lo[1],lo[2])
	ui.refresh_gear()
	play_sound("gem",-20.)
func clear_run()->void:
	for e in enemies:
		if is_instance_valid(e):e.queue_free()
	enemies.clear()
	for bucket in enemy_pool:
		for item in bucket:
			if is_instance_valid(item):item.queue_free()
		bucket.clear()
	for list in [loot,effects,projectiles]:
		for item in list:
			if is_instance_valid(item["node"]): item["node"].queue_free()
		list.clear()
	boss=null
	boss_spawned=false
	joystick=Vector2.ZERO
	touch_index=-1
	mouse_drag=false
func return_menu()->void:
	clear_run()
	hero.reset_motion()
	state="menu"
	hero.position=Vector3.ZERO
	hero.rotation.y=0
	ui.show_menu()
	music.stop()
func start_run()->void:
	clear_run()
	hero.reset_motion()
	clock=0; max_hp=100.+hero.loadout[0]*10.;hp=max_hp; xp=0; level=1; kill_count=0
	time_to_spawn=.40; hit_cd=0; attack_cd=.45; dodge_cd=0; dodge_time=0
	damage_multiplier=1.12 if hero.loadout[2]==1 else 1.; attack_rate=1.; area=1.; run_speed=4.4 if hero.loadout[2]==0 else 4.1; magnet=2.4; nova_level=0; nova_cd=2.
	hero.position=Vector3.ZERO
	state="run"
	camera.position=Vector3(0,13.6,12.2)
	camera.look_at(Vector3.ZERO)
	camera.size=21.5
	notify("O VÉU ESTÁ ENFRAQUECENDO",3.)
	ui.show_hud()
	if not testing and not music.playing:music.play()
func pause_run()->void:
	if state!="run":return
	state="pause"
	joystick=Vector2.ZERO
	touch_index=-1
	mouse_drag=false
	ui.show_pause()
func resume_run()->void:
	if state!="pause":return
	state="run"
	ui.show_hud()
func movement()->Vector2:
	var v=Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):v.x-=1
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):v.x+=1
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):v.y-=1
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):v.y+=1
	if v.length_squared()>.0:return v.normalized()
	return joystick
func _unhandled_input(e:InputEvent)->void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_ESCAPE:
			if state=="run":pause_run()
			elif state=="pause":resume_run()
			elif state=="result":return_menu()
		elif e.keycode==KEY_SPACE and state=="run":dash()
		elif state=="level" and e.keycode in [KEY_1,KEY_2,KEY_3]:select_upgrade(e.keycode-KEY_1)
		elif state=="menu" and e.keycode==KEY_ENTER:start_run()
	if state!="run":return
	if e is InputEventScreenTouch:
		if e.pressed and touch_index==-1:
			touch_index=e.index;joy_origin=e.position;joystick=Vector2.ZERO
		elif not e.pressed and e.index==touch_index:
			touch_index=-1;joystick=Vector2.ZERO
	elif e is InputEventScreenDrag and e.index==touch_index:
		joystick=(e.position-joy_origin).limit_length(76.)/76.
	elif e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and touch_index==-1:
		mouse_drag=e.pressed;joy_origin=e.position;joystick=Vector2.ZERO
	elif e is InputEventMouseMotion and mouse_drag:
		joystick=(e.position-joy_origin).limit_length(76.)/76.
func dash()->void:
	if state!="run" or dodge_cd>0:return
	var v=movement()
	dodge_dir=v.normalized() if v.length_squared()>.01 else facing.normalized()
	dodge_cd=3.2 if hero.loadout[2]==2 else 4.
	dodge_time=.24
	hero.dodge(dodge_dir)
	hit_cd=maxf(hit_cd,.36)
	pulse(hero.position,Color(0.34,.90,.84,.58),1.65,.42)
	play_sound("dash")
func _process(delta:float)->void:
	if testing:return
	if state=="menu":
		hero.animate(delta,false,Vector2.ZERO,true)
		camera.size=lerpf(camera.size,4.55,delta*4.)
		camera.position=camera.position.lerp(Vector3(0,3.1,7.8),delta*4.)
		camera.look_at(Vector3(0,.80,0))
	elif state=="run":
		tick(minf(delta,.05),movement())
	elif state=="result" and result_delay>0.:
		hero.animate(delta,false,Vector2.ZERO)
		result_delay=maxf(0.,result_delay-delta)
		if result_delay<=0.:ui.show_result(last_result,kill_count,clock,level)
func tick(dt:float,move:Vector2)->void:
	if state!="run":return
	clock+=dt
	hit_cd=maxf(0.,hit_cd-dt);attack_cd-=dt;dodge_cd=maxf(0.,dodge_cd-dt)
	event_timer-=dt
	if event_timer<=0:event_text=""
	if move.length_squared()>.04:facing=move.normalized()
	var v=move
	var speed=run_speed
	if dodge_time>0:
		dodge_time=maxf(0.,dodge_time-dt)
		v=dodge_dir;speed=run_speed*3.65
	hero.position+=Vector3(v.x,0,v.y)*speed*dt
	var plane=Vector2(hero.position.x,hero.position.z).limit_length(11.0)
	hero.position=arena.resolve(Vector3(plane.x,0,plane.y),.33)
	hp=minf(max_hp,hp+dt*.24)
	hero.animate(dt,v.length_squared()>.04,v)
	shake=maxf(0.,shake-dt*4.)
	var desired=hero.position+Vector3(0,13.6,12.2)*.91+Vector3(sin(clock*63)*shake*.07,cos(clock*53)*shake*.055,0)
	camera.position=camera.position.lerp(desired,dt*5.)
	camera.look_at(hero.position+Vector3(0,.25,-.9))
	camera.size=lerpf(camera.size,21.5,dt*3.)
	time_to_spawn-=dt
	if time_to_spawn<=0:
		var target_count:int=16 if boss_spawned else mini(72,11+int(clock*.47))
		if enemies.size()<target_count:
			for k in range(mini(4,target_count-enemies.size())):
				var kind=0
				var roll=rng.randf()
				if clock>35 and roll>.82:kind=2
				elif clock>12 and roll>.51:kind=1
				spawn_enemy(kind)
		time_to_spawn=maxf(.18,1.05-clock*.005)
	if clock>=110 and not boss_spawned:
		boss_spawned=true
		spawn_boss()
	if attack_cd<=0:auto_attack()
	update_projectiles(dt)
	if nova_level>0:
		nova_cd-=dt
		if nova_cd<=0:
			nova_cd=maxf(2.2,5.4-nova_level*.45)
			var radius=3.8*area
			pulse(hero.position,Color(.32,.94,.80,.66),radius,.48)
			for e in enemies.duplicate():
				if e.alive and e.position.distance_to(hero.position)<radius:damage_enemy(e,(14+10*nova_level)*damage_multiplier)
	# Update actor logic; separation with a small spatial hash instead of physics bodies.
	var grid:Dictionary={}
	for e in enemies:
		if not e.alive:continue
		var cell=Vector2i(floori(e.position.x),floori(e.position.z))
		if not grid.has(cell):grid[cell]=[]
		grid[cell].append(e)
	for e in enemies.duplicate():
		if not e.alive:continue
		e.tick(dt,hero.position)
		if e.kind!=3:
			var cell=Vector2i(floori(e.position.x),floori(e.position.z))
			var push=Vector3.ZERO
			for xx in [-1,0,1]:
				for zz in [-1,0,1]:
					for other in grid.get(cell+Vector2i(xx,zz),[]):
						if other==e:continue
						var diff=e.position-other.position
						var dd=diff.length_squared()
						if dd>0.0001 and dd<.22:push+=diff.normalized()*(.46-sqrt(dd))
			e.position+=push.limit_length(.45)*dt*4.8
		e.position=arena.resolve(e.position,.35 if e.kind!=3 else .70)
		var dist=e.position.distance_to(hero.position)
		if e.kind==3:
			boss_ai(e,dt,dist)
		elif dist<.74 and hit_cd<=0.:
			damage_hero(e.damage)
	update_loot(dt)
	update_effects(dt)
	if state!="run":return
	if boss_spawned and not is_instance_valid(boss):
		finish(true);return
	if hp<=0:finish(false);return
	if clock>=180:
		finish(false);return
	hud_timer-=dt
	if hud_timer<=0:
		hud_timer=.08
		update_hud()
		ui.update_joy(joystick,touch_index!=-1 or mouse_drag)
func update_hud()->void:
	var need=need_xp()
	ui.set_hud({"time":clock,"kills":kill_count,"level":level,"hp":hp,"max_hp":max_hp,"xp":xp,"need":need,"event":event_text,"gear":(["ESPADA","MACHADO","CAJADO"][hero.loadout[1]])+"  /  "+str(int(damage_multiplier*100))+"% PODER","dash":dodge_cd,"boss":is_instance_valid(boss),"boss_hp":boss.hp/boss.max_hp if is_instance_valid(boss) else 0.})
func spawn_enemy(kind:int,position_override:Variant=null)->VeilEnemy:
	var e:VeilEnemy
	if enemy_pool[kind].is_empty():
		e=ENEMY.new()
		world.add_child(e)
	else:e=enemy_pool[kind].pop_back()
	e.setup(kind,1.+clock*.006)
	var a=rng.randf()*TAU
	var p=hero.position+Vector3(cos(a),0,sin(a))*rng.randf_range(8.2,10.7)
	if Vector2(p.x,p.z).length()>14.5:
		var p2=Vector2(p.x,p.z).limit_length(14.5)
		p=Vector3(p2.x,0,p2.y)
	e.position=p if position_override==null else position_override
	enemies.append(e)
	return e
func spawn_boss()->void:
	# Clear the immediate area; create a fair and legible boss entrance.
	for e in enemies.duplicate():
		if e.position.distance_to(hero.position)<5.0:
			var away=(e.position-hero.position).normalized()
			e.position=hero.position+away*6.5
	hp=minf(max_hp,hp+35.)
	hit_cd=1.45
	time_to_spawn=8.0
	boss=spawn_enemy(3,hero.position+Vector3(0,0,-7.5))
	boss.hp=1150.+level*72.
	boss.max_hp=boss.hp
	notify("O DEVORADOR DESPERTOU",4.)
	pulse(boss.position,Color(1,.27,.12,.65),3.3,.95)
	play_sound("level",-14.)
func boss_ai(e:VeilEnemy,dt:float,dist:float)->void:
	e.attack_cd-=dt
	if e.windup>0:
		e.windup=maxf(0.,e.windup-dt)
		e.root.scale=Vector3.ONE*(1.+.12*sin(e.windup*16))
		if e.windup<=0:
			e.root.scale=Vector3.ONE
			pulse(e.position,Color(1,.34,.18,.8),3.0,.45)
			if dist<3.0 and hit_cd<=0:damage_hero(26)
			e.attack_cd=3.3
	elif e.attack_cd<=0 and dist<4.2:
		e.windup=.85
		pulse(e.position,Color(1,.30,.14,.51),3.0,.85,true)
	elif dist<1.15 and hit_cd<=0:damage_hero(e.damage*.7)
func damage_hero(amount:float)->void:
	hp=maxf(0,hp-amount)
	if hp>0:hero.react_hit()
	shake=.9
	hit_cd=.62
	pulse(hero.position,Color(1,.19,.13,.65),1.3,.25)
	play_sound("hit",-17.)
func closest()->VeilEnemy:
	var best:VeilEnemy=null
	var best_distance=999.
	for e in enemies:
		if not e.alive:continue
		var dist=e.position.distance_squared_to(hero.position)
		if dist<best_distance:best_distance=dist;best=e
	return best
func auto_attack()->void:
	var e=closest()
	var weapon:int=hero.loadout[1]
	var radius:float=[3.0,3.6,8.7][weapon]*area
	if is_instance_valid(boss) and boss.alive and boss.position.distance_to(hero.position)<radius:e=boss
	if not is_instance_valid(e) or e.position.distance_to(hero.position)>radius:
		attack_cd=.09
		return
	attack_cd=[.55,.82,.47][weapon]/attack_rate
	hero.strike()
	play_sound("strike",-22.)
	var delta=e.position-hero.position
	if hero.dodge_anim_time<=0.:hero.rotation.y=atan2(delta.x,delta.z)
	var c=hero.energy
	if weapon==2:
		fire_bolt(e,24.*damage_multiplier)
		return
	var base:float=[25.,33.][weapon]
	var dir=Vector2(delta.x,delta.z).normalized()
	slash(hero.position,atan2(dir.x,dir.y),radius,c,weapon==1)
	for target in enemies.duplicate():
		if not target.alive:continue
		var d=target.position-hero.position
		if d.length()<radius and (weapon==1 or Vector2(d.x,d.z).normalized().dot(dir)>-.28):
			damage_enemy(target,base*damage_multiplier)
func fire_bolt(e:VeilEnemy,amount:float)->void:
	var pos=hero.position+Vector3(0,.9,0)
	var n=ART.group(world,pos)
	ART.sphere(n,Vector3.ZERO,Vector3(.14,.14,.14),hero.energy,0.,2.)
	ART.halo(n,Vector3.ZERO,1.00,Color(hero.energy,.9))
	ART.halo(n,Vector3.ZERO,.36,Color(1.,1.,.86,1.))
	projectiles.append({"node":n,"target":e,"serial":e.serial,"damage":amount,"life":1.6})
func update_projectiles(dt:float)->void:
	for i in range(projectiles.size()-1,-1,-1):
		var p=projectiles[i]
		var e=p["target"]
		p["life"]-=dt
		if not is_instance_valid(e) or not e.alive or e.serial!=p["serial"] or p["life"]<=0:
			p["node"].queue_free();projectiles.remove_at(i);continue
		var dst=e.position+Vector3(0,.7,0)
		var d=dst-p["node"].position
		if d.length()<dt*15+.22:
			damage_enemy(e,p["damage"])
			pulse(e.position,Color(hero.energy,.45),.75,.28)
			p["node"].queue_free();projectiles.remove_at(i)
		else:p["node"].position+=d.normalized()*dt*15
func damage_enemy(e:VeilEnemy,amount:float)->void:
	if not is_instance_valid(e) or not e.alive:return
	e.hp-=amount
	e.hit_flash=.16
	if not testing:damage_number(e.position+Vector3.UP*(1.7 if e.kind<3 else 2.5),amount)
	if effects.size()<72:burst(e.position+Vector3.UP*.70,hero.energy,2)
	if e.kind==3:shake=maxf(shake,.3)
	if e.hp<=0:
		e.alive=false
		kill_count+=1
		drop_gem(e.position,7. if e.kind==0 else 12. if e.kind==1 else 18. if e.kind==2 else 90.)
		if kill_count%12==0:drop_gem(e.position+Vector3(.34,0,.22),0.,true)
		pulse(e.position,Color(.48,.80,.69,.56),.55,.30)
		burst(e.position+Vector3.UP*.5,hero.energy,7)
		enemies.erase(e)
		if e==boss:
			boss=null
			boss_spawned=true
		e.visible=false
		enemy_pool[e.kind].append(e)
	else:
		if e.kind!=3:
			var d=e.position-hero.position
			e.position+=d.normalized()*.27
func drop_gem(p:Vector3,amount:float,healing:=false)->void:
	if loot.size()>=110:
		# consolidate if at the pickup budget
		if not healing:loot[0]["value"]+=amount
		return
	var g=ART.group(world,p+Vector3(0,.18,0))
	if healing:
		ART.sphere(g,Vector3.ZERO,Vector3(.18,.18,.18),Color("#dc7a70"),0,.95)
		ART.box(g,Vector3.ZERO,Vector3(.08,.31,.08),Color("#ffd9b5"),Vector3.ZERO,0,.6)
		ART.box(g,Vector3.ZERO,Vector3(.31,.08,.08),Color("#ffd9b5"),Vector3.ZERO,0,.6)
	else:
		ART.cylinder(g,Vector3(0,.08,0),0,.12,.18,Color("#79ecd7"),4,Vector3.ZERO,.18,.85)
		ART.cylinder(g,Vector3(0,-.08,0),.12,0,.18,Color("#4bbba9"),4,Vector3.ZERO,.18,.50)
		ART.halo(g,Vector3.ZERO,.52,Color(.22,1.,.77,.43))
	loot.append({"node":g,"value":amount,"phase":rng.randf()*TAU,"heal":healing})
func update_loot(dt:float)->void:
	for i in range(loot.size()-1,-1,-1):
		var l=loot[i]
		var g:Node3D=l["node"]
		g.rotation.y+=dt*1.3
		g.position.y=.18+.035*sin(clock*3+l["phase"])
		var diff=hero.position-g.position
		diff.y=0
		var dist=diff.length()
		if dist<.6:
			if l["heal"]:hp=minf(max_hp,hp+15.)
			else:xp+=l["value"]
			g.queue_free()
			loot.remove_at(i)
			play_sound("gem",-26.)
		elif dist<magnet:
			g.position+=diff.normalized()*dt*(6.+(magnet-dist)*3)
	if xp>=need_xp() and state=="run":level_up()
func need_xp()->float:return 46.+float(level-1)*34.
func level_up()->void:
	xp-=need_xp()
	level+=1
	state="level"
	touch_index=-1;mouse_drag=false;joystick=Vector2.ZERO
	current_options=[]
	var all=UPGRADES.duplicate()
	for j in range(all.size()-1,0,-1):
		var k=rng.randi_range(0,j)
		var temp=all[j]
		all[j]=all[k]
		all[k]=temp
	# first choice guarantees an ability to showcase
	if level==2:
		current_options.append(UPGRADES[2])
		all.erase(UPGRADES[2])
		current_options.append_array(all.slice(0,2))
	else:current_options=all.slice(0,3)
	ui.show_level(current_options)
	play_sound("level",-14.)
func select_upgrade(i:int)->void:
	if state!="level" or i<0 or i>=current_options.size():return
	match current_options[i]["id"]:
		"damage":damage_multiplier*=1.35
		"haste":attack_rate*=1.25
		"nova":nova_level+=1;nova_cd=.1
		"vigor":max_hp+=25;hp=minf(max_hp,hp+35)
		"magnet":magnet*=1.35;run_speed*=1.12
		"range":area*=1.25
	notify(current_options[i]["name"].to_upper(),2.4)
	state="run"
	ui.show_hud()
func damage_number(p:Vector3,amount:float)->void:
	if effects.size()>85:return
	var lbl=Label3D.new()
	lbl.text=str(roundi(amount))
	lbl.font=UI.BOLD
	lbl.font_size=44
	lbl.pixel_size=.0075
	lbl.outline_size=8
	lbl.outline_modulate=Color("#182630")
	lbl.modulate=Color("#ffe1a6")
	lbl.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	lbl.no_depth_test=false
	world.add_child(lbl)
	lbl.position=p
	effects.append({"node":lbl,"life":.57,"total":.57,"type":"number"})

func pulse(p:Vector3,c:Color,r:float,lifetime:float,telegraph:=false)->void:
	var node=ART.group(world,p+Vector3(0,.09,0))
	if not ring_shader:
		ring_shader=Shader.new()
		ring_shader.code="""shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
uniform vec4 tint:source_color;
uniform float progress=0.;
uniform bool warning=false;
void fragment(){
	vec2 p=UV-.5;float r=length(p)*2.;
	float line=exp(-pow((r-.80)*27.,2.));
	float glow=exp(-pow((r-.80)*8.,2.))*.48;
	float ring=exp(-pow((r-.64)*40.,2.))*.48;
	float a=(line+glow+ring)*(1.-progress*.88);
	if(warning) a=max(a, (1.-smoothstep(.76,.82,r))*.16*(.45+.55*sin(progress*22.)*sin(progress*22.)));
	float angle=atan(p.y,p.x);
	a+=step(.90,cos(angle*12.))*exp(-pow((r-.71)*19.,2.))*.5*(1.-progress);
	ALBEDO=mix(tint.rgb,vec3(1.,.92,.73),line*.5);
	ALPHA=min(1.,a)*tint.a;
}"""
	var mesh=PlaneMesh.new()
	mesh.size=Vector2.ONE*r*2.45
	var fx=MeshInstance3D.new();fx.mesh=mesh
	var mat=ShaderMaterial.new();mat.shader=ring_shader;mat.set_shader_parameter("tint",c);mat.set_shader_parameter("warning",telegraph)
	fx.material_override=mat;fx.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;node.add_child(fx)
	node.scale=Vector3.ONE*(1. if telegraph else .32)
	effects.append({"node":node,"life":lifetime,"total":lifetime,"type":"telegraph" if telegraph else "pulse","mat":mat})
func slash(p:Vector3,yaw:float,r:float,c:Color,wide:bool)->void:
	var node=ART.group(world,p+Vector3(0,.62,0))
	node.rotation.y=yaw
	var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var arc=PI*1.92 if wide else PI*1.22
	var n=40
	for i in range(n):
		var t0=i/float(n);var t1=(i+1)/float(n)
		var a=-arc/2+arc*t0;var b=-arc/2+arc*t1
		var width0=sin(t0*PI)*.52+.06;var width1=sin(t1*PI)*.52+.06
		var outer=r*.98
		var pts=[Vector3(sin(a)*outer*(1.-width0),-.12,cos(a)*outer*(1.-width0)),Vector3(sin(a)*outer,.11,cos(a)*outer),Vector3(sin(b)*outer,.11,cos(b)*outer),Vector3(sin(b)*outer*(1.-width1),-.12,cos(b)*outer*(1.-width1))]
		var uvs=[Vector2(t0,0),Vector2(t0,1),Vector2(t1,1),Vector2(t1,0)]
		for j in [0,1,2,0,2,3]:
			st.set_uv(uvs[j]);st.add_vertex(pts[j])
	st.generate_normals()
	if not slash_shader:
		slash_shader=Shader.new()
		slash_shader.code="""shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform vec4 tint:source_color;
uniform float progress=0.;
void fragment(){
	float tip=smoothstep(0.,.12,UV.x)*(1.-smoothstep(.87,1.,UV.x));
	float edge=exp(-pow((UV.y-.88)*11.,2.));
	float trail=pow(UV.y,1.25)*(1.-smoothstep(.94,1.,UV.y));
	float filaments=pow(max(0.,sin(UV.x*55.+UV.y*13.)),8.)*.22*trail;
	ALBEDO=mix(tint.rgb,vec3(1.,.94,.80),edge*.92);
	ALPHA=min(1.,edge*.9+trail*.66+filaments)*tip*(1.-progress);
}"""
	var mesh=st.commit();var fx=MeshInstance3D.new();fx.mesh=mesh
	var mat=ShaderMaterial.new();mat.shader=slash_shader;mat.set_shader_parameter("tint",Color(c,1.))
	fx.material_override=mat;fx.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;node.add_child(fx)
	node.scale=Vector3.ONE*.67
	effects.append({"node":node,"life":.29,"total":.29,"type":"slash","mat":mat})
	for i in range(4):
		var a=yaw-arc*.40+arc*.8*i/3.
		burst(p+Vector3(sin(a)*r*.8,.58,cos(a)*r*.8),c,1)

func burst(p:Vector3,c:Color,count:int)->void:
	if effects.size()>95:return
	for i in range(count):
		var a=rng.randf()*TAU
		var n=ART.group(world,p)
		ART.sphere(n,Vector3.ZERO,Vector3(.045,.045,.095),c,0.,1.8,6)
		ART.halo(n,Vector3.ZERO,.30,Color(c,.72))
		effects.append({"node":n,"life":.28,"total":.28,"type":"spark","velocity":Vector3(cos(a)*2.3,1.7,sin(a)*2.3)})
func update_effects(dt:float)->void:
	for i in range(effects.size()-1,-1,-1):
		var f=effects[i]
		f["life"]-=dt
		if f["life"]<=0:
			f["node"].queue_free();effects.remove_at(i);continue
		var ratio=1.-f["life"]/f["total"]
		if f.has("mat"):f["mat"].set_shader_parameter("progress",ratio)
		if f["type"]=="pulse":f["node"].scale=Vector3.ONE*(.32+.76*ratio)
		elif f["type"]=="slash":f["node"].scale=Vector3.ONE*(.67+ratio*.51)
		elif f["type"]=="number":
			f["node"].position.y+=dt*.85
			f["node"].modulate.a=1.-ratio
		elif f["type"]=="spark":
			f["node"].position+=f["velocity"]*dt
			f["velocity"].y-=7.*dt
			f["node"].scale=Vector3.ONE*(1.-ratio)
var result_delay:=0.
func finish(won:bool)->void:
	if state=="result":return
	state="result"
	last_result=won
	joystick=Vector2.ZERO
	if not won:hero.die()
	result_delay=1.55 if not won and hero.generated_visual and not hero.legacy_guardian and not testing else 0.
	if result_delay<=0.:ui.show_result(won,kill_count,clock,level)
	if not testing:music.stop()
func self_test()->void:
	assert(hero.generated_visual and hero.guardian_skeleton.get_bone_count()==25)
	assert(is_instance_valid(hero.torso_equipment))
	assert(hero.modular_equipment.size()==9)
	for name in ["Ombreira_R","Ombreira_L","Bracadeira_R","Bracadeira_L","Perneira_R","Perneira_L","Cinto_Tabardo","Espada","Escudo"]:
		assert(hero.modular_equipment.has(name))
		var part=hero.modular_equipment[name]
		assert(part.skin!=null and part.get_node(part.skeleton)==hero.guardian_skeleton)
	assert(hero.modular_equipment["Espada"].visible)
	assert(hero.torso_equipment.get_node(hero.torso_equipment.skeleton)==hero.guardian_skeleton)
	assert(hero.guardian_scene.find_children("*","Skeleton3D",true,false).size()==1)
	hero.equip_torso(null)
	assert(hero.torso_equipment==null and not hero.guardian_skeleton.has_node("TorsoEquipment"))
	hero.equip_torso(hero.PEITORAL_ALVORADA)
	assert(is_instance_valid(hero.torso_equipment))
	assert(hero.guardian_player.has_animation("Idle") and hero.guardian_player.has_animation("Run") and hero.guardian_player.has_animation("Strike"))
	hero.animate(.12,true,Vector2(0,1))
	assert(hero.guardian_clip=="Run")
	for clip in ["Idle","Run","Strike","Dash","Hit","Death"]:
		assert(hero.guardian_player.has_animation(clip))
	hero.dodge(Vector2(0,1))
	assert(hero.guardian_clip=="Dash")
	hero.animate(.51,true,Vector2(0,1))
	hero.react_hit()
	assert(hero.guardian_clip=="Hit")
	hero.animate(.30,false,Vector2.ZERO)
	hero.strike()
	assert(hero.guardian_clip=="Strike")
	var weapon_socket=hero.guardian_skeleton.get_node("WeaponSocket") as BoneAttachment3D
	var shield_socket=hero.guardian_skeleton.get_node("ShieldSocket") as BoneAttachment3D
	assert(weapon_socket.bone_name=="Hand_L")
	assert(shield_socket.bone_name=="Forearm_R")
	# Mid-swing: the weapon hand advances, the shield arm retracts.
	hero.guardian_player.seek(.767,true)
	hero.guardian_skeleton.force_update_all_bone_transforms()
	var weapon_hand=hero.guardian_skeleton.get_bone_global_pose(hero.guardian_skeleton.find_bone("Hand_L")).origin
	var shield_hand=hero.guardian_skeleton.get_bone_global_pose(hero.guardian_skeleton.find_bone("Hand_R")).origin
	assert(weapon_hand.z>shield_hand.z+.3)
	hero.die()
	assert(hero.guardian_clip=="Death")
	hero.reset_motion()
	hero.cycle_visual()
	assert(hero.legacy_guardian and hero.guardian_skeleton.get_bone_count()==19)
	assert(hero.modular_equipment.is_empty())
	assert(hero.guardian_skeleton.get_node("WeaponSocket").bone_name=="Hand_R")
	hero.select_visual(false)
	assert(not hero.generated_visual and is_instance_valid(hero.leg_l))
	hero.select_visual(true)
	# deterministic integration checks: arsenal, combat, loot, upgrade and boss victory path.
	for i in range(3):hero.outfit(i,i,i)
	assert(hero.loadout==[2,2,2])
	assert(not hero.modular_equipment["Espada"].visible)
	assert(is_instance_valid(hero.wing_l))
	hero.outfit(0,0,0)
	assert(hero.modular_equipment["Espada"].visible)
	assert(is_instance_valid(hero.cape))
	start_run()
	var target=spawn_enemy(0,Vector3(0,0,2))
	var old_hp=target.hp
	auto_attack()
	assert(not target.alive or target.hp<old_hp)
	for x in range(180):
		if state=="level":select_upgrade(0)
		if state=="result":break
		tick(.05,Vector2(sin(x*.08),cos(x*.08))*.45)
	assert(clock>3.)
	xp=need_xp()
	if state=="run":level_up()
	assert(state=="level")
	select_upgrade(0)
	assert(state=="run")
	clock=111.
	tick(.05,Vector2.ZERO)
	assert(boss_spawned and is_instance_valid(boss))
	damage_enemy(boss,999999.)
	tick(.05,Vector2.ZERO)
	if state=="level":select_upgrade(0);tick(.05,Vector2.ZERO)
	assert(state=="result" and last_result)
	return_menu()
	assert(state=="menu")
	print("VEILFALL SELF TEST: PASS")
	get_tree().quit(0)


func export_preview()->void:
	for i in range(3):
		hero.outfit(i,i,i)
		var doc=GLTFDocument.new()
		var gltf_state=GLTFState.new()
		var code=doc.append_from_scene(hero,gltf_state)
		assert(code==OK)
		code=doc.write_to_filesystem(gltf_state,"/tmp/veilhero%d.glb"%i)
		assert(code==OK)
	hero.outfit(2,0,2)
	hero.rotation.y=.35
	# Studio preview stage: same arena, models and spell geometry from the demo.
	for i in range(14):
		var ang=TAU*i/14.
		var r=3.0+float(i%3)*.85
		var imp=spawn_enemy(i%3,Vector3(cos(ang)*r,0,sin(ang)*r))
		imp.rotation.y=atan2(-imp.position.x,-imp.position.z)
	var demo_boss=spawn_enemy(3,Vector3(0,0,-5.5))
	demo_boss.rotation.y=.4
	hero.strike()
	hero.animate(.12,true,Vector2(1,1))
	pulse(hero.position,Color(.24,.95,.78,.50),2.3,1.)
	slash(hero.position,.7,3.1,hero.energy,false)
	# Export static terrain with an approximated non-shader material for the Blender preview.
	var standalone=GLTFDocument.new()
	var sc_state=GLTFState.new()
	var stage_arena=world.get_child(0)
	if stage_arena.get_child_count()>0 and stage_arena.get_child(0) is MeshInstance3D:
		var preview_mat=StandardMaterial3D.new()
		preview_mat.albedo_texture=preload("res://assets/sanctuary_stone.jpg")
		preview_mat.uv1_scale=Vector3(26.,26.,1.)
		preview_mat.roughness=.89
		stage_arena.get_child(0).material_override=preview_mat
	assert(standalone.append_from_scene(world,sc_state)==OK)
	assert(standalone.write_to_filesystem(sc_state,"/tmp/veilstage.glb")==OK)
	print("Preview models exported")
	get_tree().quit()
func balance_test()->void:
	hero.outfit(1,2,2)
	start_run()
	var run_steps=0
	while run_steps<3600 and state!="result":
		if state=="level":
			var choice=0
			for i in range(3):
				if current_options[i]["id"]=="nova" or current_options[i]["id"]=="damage":
					choice=i
					break
			select_upgrade(choice)
		var aim=Vector3(sin(clock*.44)*4.6,0,cos(clock*.44)*4.6)
		if is_instance_valid(boss):
			var diff=hero.position-boss.position
			if diff.length()<4.1:
				aim=hero.position+diff.normalized()*5.
				if dodge_cd<=0.:
					facing=Vector2(diff.x,diff.z).normalized()
					dash()
			elif diff.length()>7.5:aim=boss.position
		var d=aim-hero.position
		tick(.05,Vector2(d.x,d.z).limit_length(1.))
		run_steps+=1
		if run_steps%20==0: await get_tree().process_frame
		if run_steps%600==0: print("BALANCE t=",clock," hp=",hp," kills=",kill_count," lv=",level)
	print("BALANCE END t=",clock," hp=",hp," kills=",kill_count," lv=",level," state=",state," won=",last_result)
	get_tree().quit()
