extends CanvasLayer
class_name VeilUI
const TITLE=preload("res://fonts/Title.ttf")
const BODY=preload("res://fonts/Body.ttf")
const BOLD=preload("res://fonts/Bold.ttf")
const BG=Color("#111b24")
const GOLD=Color("#edc78c")
const MINT=Color("#75dfd4")
const PALE=Color("#e5e7e5")
const MUTED=Color("#9baeb4")
var root: Control
var game: Node3D
var time_text: Label
var kill_text: Label
var level_text: Label
var health_bar: ColorRect
var xp_bar: ColorRect
var hp_text:Label
var boss_panel:Panel
var boss_bar:ColorRect
var boss_text:Label
var event_text:Label
var gear_text:Label
var dash_button:Button
var choice_buttons:Array[Button]=[]
var joy_outer:Panel
var joy_inner:Panel
var current_screen=""
var objective:Label
var menu_gear:Array[Button]=[]
var menu_desc:Label
var visual_btn:Button
var hero_title:Label
func _ready()->void:
	root=Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(root)
func reset()->void:
	for c in root.get_children():
		root.remove_child(c); c.queue_free()
	choice_buttons.clear()
	menu_gear.clear()
func place(c:Control,x:float,y:float,w:float,h:float,p:Control=null)->Control:
	if p==null:p=root
	p.add_child(c)
	c.position=Vector2(x,y)
	c.size=Vector2(w,h)
	return c
func style(fill:Color,border:Color=Color.TRANSPARENT,r:=12,width:=1)->StyleBoxFlat:
	var s=StyleBoxFlat.new()
	s.bg_color=fill
	s.border_color=border
	s.set_border_width_all(width)
	s.set_corner_radius_all(r)
	s.content_margin_left=10
	s.content_margin_right=10
	return s
func panel(x:float,y:float,w:float,h:float, fill:Color=BG,border:Color=Color("#345150"),r:=16,p:Control=null)->Panel:
	var c=Panel.new()
	c.add_theme_stylebox_override("panel",style(fill,border,r,1))
	c.mouse_filter=Control.MOUSE_FILTER_IGNORE
	place(c,x,y,w,h,p)
	return c
func rect(x:float,y:float,w:float,h:float,c:Color,p:Control=null)->ColorRect:
	var q=ColorRect.new()
	q.color=c
	q.mouse_filter=Control.MOUSE_FILTER_IGNORE
	place(q,x,y,w,h,p)
	return q
func txt(t:String,x:float,y:float,w:float,h:float,s:=24,c:Color=PALE,f:Font=BODY,align:=HORIZONTAL_ALIGNMENT_LEFT,p:Control=null)->Label:
	var l=Label.new()
	l.text=t
	l.add_theme_color_override("font_color",c)
	l.add_theme_font_override("font",f)
	l.add_theme_font_size_override("font_size",s)
	l.horizontal_alignment=align
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	l.clip_text=false
	place(l,x,y,w,h,p)
	return l
func btn(t:String,x:float,y:float,w:float,h:float,cb:Callable,primary:=false,p:Control=null,small:=false)->Button:
	var b=Button.new()
	b.text=t
	b.focus_mode=Control.FOCUS_NONE
	b.add_theme_font_override("font",BOLD)
	b.add_theme_font_size_override("font_size",20 if small else 24)
	var fill=Color("#c8a368") if primary else Color("#17232c")
	var edge=GOLD if primary else Color("#597276")
	b.add_theme_stylebox_override("normal",style(fill,edge,11,1))
	b.add_theme_stylebox_override("hover",style(fill.lightened(.12),edge.lightened(.15),11,2))
	b.add_theme_stylebox_override("pressed",style(fill.darkened(.18),edge,11,2))
	b.add_theme_stylebox_override("disabled",style(Color("#18232b"),Color("#2c3e44"),11,1))
	b.add_theme_color_override("font_color",Color("#131b20") if primary else PALE)
	b.add_theme_color_override("font_hover_color",Color("#11191c") if primary else MINT)
	b.pressed.connect(cb)
	place(b,x,y,w,h,p)
	return b
func shade(x:float,y:float,w:float,h:float,top:Color,bottom:Color)->void:
	var grad=Gradient.new()
	grad.colors=PackedColorArray([top,bottom])
	var tex=GradientTexture2D.new()
	tex.gradient=grad
	tex.width=4
	tex.height=256
	tex.fill_from=Vector2(0,0)
	tex.fill_to=Vector2(0,1)
	var tr=TextureRect.new()
	tr.texture=tex
	tr.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	tr.mouse_filter=Control.MOUSE_FILTER_IGNORE
	place(tr,x,y,w,h)
func show_menu()->void:
	reset()
	current_screen="menu"
	shade(0,0,720,350,Color(0.025,.05,.075,.98),Color(0.025,.05,.07,0))
	shade(0,710,720,570,Color(0.03,.05,.07,0),Color(.025,.04,.06,1))
	txt("O ÚLTIMO SANTUÁRIO",0,28,720,36,19,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	txt("VEILFALL",0,72,720,130,83,GOLD,TITLE,HORIZONTAL_ALIGNMENT_CENTER)
	rect(180,203,360,1,Color("#ba9765"))
	txt("A noite avança.",35,212,650,45,23,PALE,TITLE,HORIZONTAL_ALIGNMENT_CENTER)
	hero_title=txt("AVENTUREIRO DA ALVORADA",30,695,660,51,28,PALE,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	txt("ARSENAL",36,752,240,35,17,GOLD,BOLD)
	visual_btn=btn("",287,745,397,43,func():game.toggle_hero_visual(),false,root,true)
	panel(28,798,664,262,Color(.055,.10,.13,.95),Color("#59665d"),16)
	var names=["ARMADURA","ARMA","ACESSÓRIO"]
	for i in range(3):
		var y=811+i*77
		txt(names[i],48,y+7,215,36,17,MUTED,BOLD)
		var index=i
		var b=btn("",249,y,422,63,func():game.cycle_gear(index),false,root,true)
		menu_gear.append(b)
		if i<2: rect(45,y+71,628,1,Color("#35464c"))
	btn("ENTRAR NO SANTUÁRIO",28,1074,664,76,func():game.start_run(),true)
	btn("TESTE DE HORDA  •  ATÉ 2.000",28,1160,664,61,func():get_tree().change_scene_to_file("res://benchmark.tscn"),false,root,true)
	txt("Arraste para mover   ·   Toque em esquiva",18,1233,684,35,17,MUTED,BODY,HORIZONTAL_ALIGNMENT_CENTER)
	refresh_gear()
func refresh_gear()->void:
	if menu_gear.is_empty(): return
	if is_instance_valid(visual_btn):visual_btn.text="ALVORADA  •  COMPARAR" if game.hero.generated_visual and not game.hero.legacy_guardian else ("GUARDIÃO  •  COMPARAR" if game.hero.legacy_guardian else "ORIGINAL  •  COMPARAR")
	if is_instance_valid(hero_title):hero_title.text="AVENTUREIRO DA ALVORADA" if game.hero.generated_visual and not game.hero.legacy_guardian else "GUARDIÃO DO VÉU"
	var choices=[["Aço lunar","Jade do Véu","Ouro crepuscular"],["Espada rúnica","Machado da guarda","Cajado de cristal"],["Capa esmeralda","Manto carmesim","Asas aurorais"]]
	for i in range(3): menu_gear[i].text=choices[i][game.hero.loadout[i]]+"    ›"
func show_hud()->void:
	reset()
	current_screen="hud"
	shade(0,0,720,235,Color(.02,.04,.065,.95),Color(.02,.04,.06,0))
	panel(23,22,674,154,Color(.045,.08,.11,.93),Color("#5a6d67"),19)
	txt("SANTUÁRIO ESQUECIDO",43,32,410,35,18,GOLD,BOLD)
	time_text=txt("00:00",490,28,186,47,35,PALE,TITLE,HORIZONTAL_ALIGNMENT_RIGHT)
	health_bar=rect(46,84,420,14,Color("#d77968"))
	panel(44,82,424,18,Color("#223139"),Color("#687677"),7)
	# redraw bar over its track
	root.move_child(health_bar,root.get_child_count()-1)
	hp_text=txt("100 / 100",46,105,200,28,17,PALE,BOLD)
	kill_text=txt("0 ABATES",473,89,201,35,20,PALE,BOLD,HORIZONTAL_ALIGNMENT_RIGHT)
	level_text=txt("NÍVEL 1",270,108,180,26,17,MINT,BOLD,HORIZONTAL_ALIGNMENT_RIGHT)
	panel(44,141,632,13,Color("#20383d"),Color("#466b69"),5)
	xp_bar=rect(46,143,628,9,MINT)
	objective=txt("O VÉU SE ROMPE  •  SOBREVIVA",23,179,674,42,17,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	event_text=txt("",25,223,670,40,18,MINT,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	boss_panel=panel(32,267,656,75,Color(.10,.07,.10,.93),Color("#ab6956"),12)
	boss_text=txt("O DEVORADOR DO VÉU",15,2,626,32,17,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER,boss_panel)
	panel(18,43,620,14,Color("#42303a"),Color("#a96d62"),5,boss_panel)
	boss_bar=rect(20,45,616,10,Color("#ed795b"),boss_panel)
	boss_panel.visible=false
	shade(0,1046,720,234,Color(.02,.04,.06,0),Color(.02,.04,.06,.84))
	gear_text=txt("",30,1050,660,29,18,MINT,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	# persistent joystick hint, moves with finger while pressed
	joy_outer=panel(65,1100,149,149,Color(.03,.09,.12,.55),Color(.45,.68,.65,.60),75)
	joy_inner=panel(49,49,51,51,Color(.27,.61,.59,.7),Color(.7,.91,.85,.8),26,joy_outer)
	txt("MOVER",54,1248,170,25,14,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	dash_button=btn("ESQUIVA",510,1131,181,83,func():game.dash(),false,root,true)
	txt("ESPAÇO / TOQUE",510,1217,181,26,14,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	btn("II",23,350,55,54,func():game.pause_run(),false,root,true)
func set_hud(data:Dictionary)->void:
	if current_screen!="hud":return
	var t=int(data["time"])
	time_text.text="%02d:%02d"%[t/60,t%60]
	kill_text.text="%d ABATES"%data["kills"]
	level_text.text="NÍVEL %d"%data["level"]
	hp_text.text="%d / %d"%[ceili(data["hp"]),int(data["max_hp"])]
	health_bar.size.x=420*clampf(data["hp"]/data["max_hp"],0.,1.)
	xp_bar.size.x=628*clampf(data["xp"]/data["need"],0.,1.)
	event_text.text=data["event"]
	gear_text.text=data["gear"]
	objective.text="DERROTE O DEVORADOR" if data["boss"] else ("CHEFE EM %ds"%maxi(0,110-t))
	boss_panel.visible=data["boss"]
	if data["boss"]:boss_bar.size.x=616*data["boss_hp"]
	dash_button.text="ESQUIVA" if data["dash"]<=0.01 else "%.1fs"%data["dash"]
	dash_button.disabled=data["dash"]>0.01
func update_joy(v:Vector2,active:bool)->void:
	if current_screen=="hud" and is_instance_valid(joy_inner):
		joy_inner.position=Vector2(49,49)+v*43 if active else Vector2(49,49)
func overlay(heading:String,subtitle:String)->void:
	reset()
	shade(0,0,720,1280,Color(.015,.03,.05,.83),Color(.015,.03,.045,.97))
	txt(heading,32,105,656,104,54,GOLD,TITLE,HORIZONTAL_ALIGNMENT_CENTER)
	txt(subtitle,36,207,648,75,21,PALE,BODY,HORIZONTAL_ALIGNMENT_CENTER)
func show_level(options:Array)->void:
	overlay("Ascensão","O Véu lhe concede uma nova bênção.")
	current_screen="level"
	for i in range(3):
		var d:Dictionary=options[i]
		var y=323+i*211
		panel(31,y,658,182,Color("#13242c"),Color("#806b51"),18)
		txt(d["symbol"],49,y+30,94,100,54,MINT,TITLE,HORIZONTAL_ALIGNMENT_CENTER)
		txt(d["name"],157,y+20,505,55,31,GOLD,BOLD)
		txt(d["desc"],157,y+79,500,46,20,PALE,BODY)
		var idx=i
		var b=btn("ESCOLHER   %d"%(i+1),157,y+132,505,40,func():game.select_upgrade(idx),false,root,true)
		choice_buttons.append(b)
	txt("Escolha uma bênção para continuar.",0,1040,720,46,20,MUTED,BODY,HORIZONTAL_ALIGNMENT_CENTER)
func show_pause()->void:
	overlay("Em repouso","O tempo aguarda sua decisão.")
	current_screen="pause"
	btn("CONTINUAR",43,390,634,91,func():game.resume_run(),true)
	btn("REINICIAR",43,512,634,82,func():game.start_run())
	btn("VOLTAR AO ARSENAL",43,623,634,82,func():game.return_menu())
	txt("Esc  •  Pausar/continuar",0,785,720,50,20,MUTED,BODY,HORIZONTAL_ALIGNMENT_CENTER)
func show_result(won:bool,kills:int,time:float,level:int)->void:
	overlay("Véu restaurado" if won else "A chama se apaga","O santuário resiste à escuridão." if won else "O guardião cairá, mas o Véu ainda o chama.")
	current_screen="result"
	var t=int(time)
	panel(32,331,656,316,Color("#15252e"),Color("#8e7552"),17)
	for i in range(3):
		var labels=["TEMPO SOBREVIVIDO","INIMIGOS DERROTADOS","NÍVEL ALCANÇADO"]
		var values=["%02d:%02d"%[t/60,t%60],str(kills),str(level)]
		txt(labels[i],56,350+i*95,358,65,19,MUTED,BOLD)
		txt(values[i],419,350+i*95,242,65,38,GOLD,TITLE,HORIZONTAL_ALIGNMENT_RIGHT)
	btn("JOGAR NOVAMENTE",32,716,656,91,func():game.start_run(),true)
	btn("VOLTAR AO ARSENAL",32,829,656,85,func():game.return_menu())
	txt("VEILFALL  /  DEMONSTRAÇÃO",0,1050,720,44,17,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
