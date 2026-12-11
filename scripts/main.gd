extends Node2D

const Board = preload("res://scripts/board.gd")
const Battle = preload("res://scripts/battle.gd")
const CustomAssets = preload("res://scripts/custom_assets.gd")
const AssetPanel = preload("res://scripts/asset_panel.gd")
var custom_assets=CustomAssets.new()
var asset_panel=AssetPanel.new()
var sound_players: Dictionary = {}
var last_swap_sound: float = -1.0
var battle = Battle.new()
var battle_age = 10.0
const ORIGIN = Vector2(24,365)
const CELL = 82.0
const LIMIT = 5.0
const COLORS = [Color("#48a5da"),Color("#ed7956"),Color("#67b89a"),Color("#e3c46b"),Color("#987ad2"),Color("#e58db7")]
const GEM_ART = [
	preload("res://assets/visual/water.png"),
	preload("res://assets/visual/fire.png"),
	preload("res://assets/visual/wood.png"),
	preload("res://assets/visual/light.png"),
	preload("res://assets/visual/dark.png"),
	preload("res://assets/visual/heal.png")
]
const HERO_ART = {
	"W001":preload("res://assets/visual/W001.jpg"),
	"F001":preload("res://assets/visual/F001.jpg"),
	"G001":preload("res://assets/visual/G001.jpg"),
	"L001":preload("res://assets/visual/L001.jpg"),
	"D001":preload("res://assets/visual/D001.jpg"),
	"W002":preload("res://assets/visual/W002.jpg")
}
const ARENA_ART=preload("res://assets/visual/arena.jpg")
const ENEMY_ART=preload("res://assets/visual/enemy.jpg")
const UI_FONT=preload("res://assets/visual/astral_ui.otf")
const GOLD=Color("#d9b97c")
const ELEMENT_NAMES=["水","火","木","光","暗","心"]
const BG = Color("#10201e")
var model = Board.new()
var selected = -1
var pointer = -2
var last_pos = Vector2.ZERO
var visual_pos = Vector2.ZERO
var elapsed = 0.0
var moved = false
var resolving = false
var combo = 0
var total_score = 0
var turns = 0
var counts: Array[int] = [0,0,0,0,0,0]
var flash = {}
var status = "按住符石，自由拖曳"
var db_count = 0
const SWAP_SECONDS = 0.085
const MATCH_SECONDS = 0.19
var motions = {}
var drops = {}
var match_age = 0.0
var combo_age = 10.0
var touch_trail: Array[Vector2] = []
var time_clock = 0.0
var panel_cache: Dictionary = {}

func _ready() -> void:
	asset_panel.assets=custom_assets
	add_child(asset_panel)
	model.reset()
	if FileAccess.file_exists("res://data/cards.json"):
		var raw = JSON.parse_string(FileAccess.get_file_as_string("res://data/cards.json"))
		if raw is Dictionary and raw.has("cards") and raw.cards is Array:
			db_count = raw.cards.size()
			battle.setup(raw.cards)
	queue_redraw()

func _process(delta: float) -> void:
	time_clock += delta
	battle_age += delta
	match_age += delta
	combo_age += delta
	for i in motions.keys():
		if time_clock >= motions[i].start + motions[i].duration:
			motions.erase(i)
	for i in drops.keys():
		if time_clock >= drops[i].start + drops[i].duration:
			drops.erase(i)
	if selected>=0 and moved:
		elapsed += delta
		if elapsed>=LIMIT:
			_finish_drag()
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and selected>=0:
		_finish_drag()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and not event.canceled:
			_press(event.position,event.index)
		elif pointer==event.index:
			_finish_drag()
	elif event is InputEventScreenDrag:
		if pointer==event.index:
			_move(event.position)
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:
			_press(event.position,-1)
		elif pointer==-1:
			_finish_drag()
	elif event is InputEventMouseMotion and pointer==-1:
		_move(event.position)

func _cell_at(pos: Vector2) -> int:
	var xy = (pos-ORIGIN)/CELL
	if xy.x<0 or xy.y<0 or xy.x>=Board.W or xy.y>=Board.H:
		return -1
	return floori(xy.y)*Board.W+floori(xy.x)

func _press(pos: Vector2, id: int) -> void:
	if resolving or selected>=0 or asset_panel.opened:
		return
	if Rect2(398,12,118,37).has_point(pos):
		asset_panel.show_panel()
		return
	if Rect2(24,832,492,55).has_point(pos):
		model.reset()
		battle.reset()
		battle_age=10.0
		motions.clear()
		drops.clear()
		touch_trail.clear()
		combo=0
		counts=[0,0,0,0,0,0]
		total_score=0
		turns=0
		status="開始新挑戰"
		return
	if battle.outcome!="active":
		return
	var index = _cell_at(pos)
	if index>=0:
		selected=index
		play_asset_sound("pick")
		pointer=id
		last_pos=pos
		visual_pos=pos
		motions.erase(index)
		touch_trail.clear()
		touch_trail.append(pos)
		moved=false
		elapsed=0.0

func _move(pos: Vector2) -> void:
	if selected<0 or resolving:
		return
	var end = pos.clamp(ORIGIN+Vector2(1,1),ORIGIN+Vector2(Board.W*CELL-1,Board.H*CELL-1))
	var distance = last_pos.distance_to(end)
	var steps = maxi(1,ceili(distance/(CELL*0.2)))
	for s in range(1,steps+1):
		var sample = last_pos.lerp(end,float(s)/steps)
		var tile = _cell_at(sample)
		if tile>=0 and tile!=selected:
			var previous = selected
			var displaced_pos = _orb_position(tile)
			if model.swap(previous,tile):
				motions.erase(tile)
				motions[previous]={"from":displaced_pos,"start":time_clock,"duration":SWAP_SECONDS}
				selected=tile
				if time_clock-last_swap_sound>=0.055:
					play_asset_sound("swap")
					last_swap_sound=time_clock
				moved=true
				status="移動符石，連成三顆"
	if touch_trail.is_empty() or touch_trail[-1].distance_to(end)>8.0:
		touch_trail.append(end)
		if touch_trail.size()>7:
			touch_trail.pop_front()
	visual_pos=end
	last_pos=end

func _finish_drag() -> void:
	if selected<0:
		return
	var landing = selected
	selected=-1
	pointer=-2
	touch_trail.clear()
	motions[landing]={"from":visual_pos,"start":time_clock,"duration":SWAP_SECONDS}
	if not moved:
		status="按住符石，自由拖曳"
		return
	moved=false
	_resolve()

func _center(i: int) -> Vector2:
	return ORIGIN+Vector2(i%Board.W,i/Board.W)*CELL+Vector2(CELL/2.0,CELL/2.0)

func _orb_position(i: int) -> Vector2:
	var target = _center(i)
	if motions.has(i):
		var m: Dictionary = motions[i]
		var t = clampf((time_clock-m.start)/m.duration,0,1)
		return m.from.lerp(target,1.0-pow(1.0-t,3))
	if drops.has(i):
		var d: Dictionary = drops[i]
		var t = clampf((time_clock-d.start)/d.duration,0,1)
		if t<0.83:
			var f = t/0.83
			return d.from.lerp(target,f*f)
		# A small landing rebound, with no overshoot through other cells.
		return target-Vector2(0,sin((t-0.83)/0.17*PI)*4.0)
	return target

func _start_falls(origins: Dictionary) -> float:
	drops.clear()
	var latest = 0.0
	for i in origins:
		var from_row: int = origins[i]
		var to_row: int = i/Board.W
		if from_row==to_row:
			continue
		var distance = to_row-from_row
		var delay = float(i%Board.W)*0.012
		var duration = clampf(0.16+sqrt(float(distance))*0.12,0.25,0.48)
		var source = ORIGIN+Vector2(i%Board.W,from_row)*CELL+Vector2(CELL/2.0,CELL/2.0)
		drops[i]={"from":source,"start":time_clock+delay,"duration":duration}
		latest=maxf(latest,delay+duration)
	return latest

func _resolve() -> void:
	resolving=true
	combo=0
	counts=[0,0,0,0,0,0]
	turns+=1
	status="結算連擊中"
	var turn_groups: Array = []
	# Finish the last swap before displaying any match result.
	await get_tree().create_timer(SWAP_SECONDS).timeout
	motions.clear()
	var cascades=0
	while cascades<64:
		var groups = model.matches()
		if groups.is_empty():
			break
		cascades+=1
		for group in groups:
			turn_groups.append({"type":model.cells[group[0]],"size":group.size()})
			combo+=1
			play_asset_sound("match",minf(1.5,1.0+0.06*(combo-1)))
			combo_age=0.0
			match_age=0.0
			flash.clear()
			for i in group:
				counts[model.cells[i]]+=1
				flash[i]=true
				total_score+=10
			await get_tree().create_timer(MATCH_SECONDS).timeout
			model.clear_groups([group])
			flash.clear()
		# All groups belong to the same wave. Apply one gravity pass.
		var origins = model.refill()
		var duration = _start_falls(origins)
		play_asset_sound("drop")
		await get_tree().create_timer(duration+0.035).timeout
		drops.clear()
	if not model.matches().is_empty():
		model.reset()
	battle.resolve(turn_groups)
	if battle.last.get("damage",0)>0:
		play_asset_sound("attack")
	if battle.last.get("heal",0)>0:
		play_asset_sound("heal")
	if battle.last.get("received",0)>0:
		play_asset_sound("hurt")
	if battle.outcome=="won":
		play_asset_sound("victory")
	elif battle.outcome=="lost":
		play_asset_sound("defeat")
	battle_age=0.0
	if battle.outcome=="won":
		status="勝利！已擊敗守衛"
	elif battle.outcome=="lost":
		status="戰敗！再次挑戰"
	else:
		status="準備下一回合" if combo>0 else "未消除符石，敵方回合推進"
	resolving=false
	elapsed=0.0

func _text(s: String, x: float, y: float, sz: int, col: Color=Color.WHITE) -> void:
	draw_string(UI_FONT,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)

func _center_text(s: String, center: Vector2, sz: int, col: Color=Color.WHITE) -> void:
	var width=UI_FONT.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	_text(s,center.x-width/2,center.y,sz,col)

func _panel(rect: Rect2, fill: Color, edge: Color=Color("#796348"), radius: int=9) -> void:
	var key=[fill,edge,radius]
	if not panel_cache.has(key):
		var style=StyleBoxFlat.new()
		style.bg_color=fill
		style.border_color=edge
		style.set_border_width_all(1)
		style.set_corner_radius_all(radius)
		panel_cache[key]=style
	draw_style_box(panel_cache[key],rect)

func _crop_texture(tex: Texture2D, rect: Rect2, tint: Color=Color.WHITE) -> void:
	var dim=tex.get_size()
	var aspect=rect.size.x/rect.size.y
	var source=dim
	if dim.x/dim.y>aspect:
		source.x=dim.y*aspect
	else:
		source.y=dim.x/aspect
	draw_texture_rect_region(tex,rect,Rect2((dim-source)/2,source),tint)

func _orb(center: Vector2, typ: int, r: float, bright: bool=false) -> void:
	var tex: Texture2D=GEM_ART[typ]
	var size=tex.get_size()
	size*=r*2.0/maxf(size.x,size.y)
	draw_circle(center+Vector2(0,4),r*0.76,Color(0.03,0.05,0.06,0.58))
	if bright:
		draw_circle(center,r*1.08,Color(COLORS[typ],0.24))
		draw_arc(center,r*1.08,0,TAU,48,GOLD,2.0,true)
	draw_texture_rect(tex,Rect2(center-size/2,size),false)
	if bright:
		draw_arc(center,r*0.98,0,TAU,48,Color(1,1,1,0.65),1.5,true)

func _draw() -> void:
	draw_rect(Rect2(0,0,540,960),BG)
	_draw_battle()
	# The original board geometry and state machine are unchanged.
	_panel(Rect2(16,357,508,426),Color("#0a1515"),Color("#98815a"),8)
	for i in range(model.cells.size()):
		var rect=Rect2(ORIGIN+Vector2(i%Board.W,(i/Board.W))*CELL+Vector2(2,2),Vector2(CELL-4,CELL-4))
		_panel(rect,Color("#253a36") if (i%Board.W+i/Board.W)%2==0 else Color("#1c302e"),Color("#354941"),8)
	for i in range(model.cells.size()):
		if model.cells[i]<0 or i==selected:
			continue
		var pos = _orb_position(i)
		var radius = 34.0
		if drops.has(i):
			radius=minf(radius,pos.y-ORIGIN.y)
			if radius<4.0:
				continue
		if flash.has(i):
			var p=clampf(match_age/MATCH_SECONDS,0,1)
			radius*=1.0-p*0.75
			if p<0.8:
				draw_arc(pos,33.0+p*12.0,0,TAU,32,Color(1,0.9,0.65,1.0-p),2.5,true)
				for j in range(6):
					var angle = j*TAU/6.0
					var v=Vector2(cos(angle),sin(angle))
					draw_line(pos+v*(24.0+p*16.0),pos+v*(31.0+p*21.0),Color(1,0.95,0.78,1.0-p),2.0,true)
		if radius>4.0:
			_orb(pos,model.cells[i],radius,flash.has(i))
	if selected>=0:
		var marker = _center(selected)
		draw_arc(marker,37,0,TAU,40,Color(1,0.87,0.55,0.66),3,true)
		for j in range(1,touch_trail.size()):
			draw_line(touch_trail[j-1],touch_trail[j],Color(1,0.88,0.6,float(j)/touch_trail.size()*0.24),4,true)
		_orb(visual_pos,model.cells[selected],36,true)
	for i in range(6):
		_orb(Vector2(45+i*82,800),i,13)
		_text(str(counts[i]),63+i*82,805,14,Color("#e2dfcf"))
	_center_text(status,Vector2(270,826),15,Color("#d7dcbf"))
	_panel(Rect2(24,832,492,55),Color("#2e4437"),GOLD)
	_center_text("重新挑戰" if battle.outcome=="active" else "再次出發",Vector2(270,867),22,GOLD)
	_center_text("長按拖曳  /  三顆連線  /  放手攻擊",Vector2(270,926),16,Color("#aab5a6"))

func _health_bar(rect: Rect2, value: int, maximum: int, color: Color) -> void:
	_panel(rect,Color("#101613"),Color("#5d6a58"),3)
	var inner=rect.grow(-2)
	inner.size.x*=clampf(float(value)/maxi(1,maximum),0,1)
	if inner.size.x>0:
		draw_rect(inner,color)
		draw_rect(Rect2(inner.position,Vector2(inner.size.x,2)),color.lightened(0.32))

func _draw_battle() -> void:
	# A standalone fantasy encounter composition, designed for this project.
	draw_rect(Rect2(0,0,540,62),Color("#152c27"))
	_text("星痕祕境",24,35,27,GOLD)
	_text("ASTRAL RELICS",158,34,12,Color("#b5c8b5"))
	_panel(Rect2(398,12,118,37),Color("#213a31"),GOLD,6)
	_center_text("素材："+("開" if custom_assets.enabled else "關"),Vector2(457,36),15)
	_crop_texture(ARENA_ART,Rect2(16,62,508,183))
	draw_rect(Rect2(16,62,508,183),Color(0.025,0.06,0.05,0.16))
	draw_rect(Rect2(16,62,508,183),Color("#6d795d"),false,2)
	# Enemy artwork is a portrait vignette framed by original UI.
	var enemy_rect=Rect2(193,75,154,150)
	_panel(enemy_rect.grow(4),Color("#17221e"),Color("#aa805b"),12)
	var tint=Color(1.4,1.12,1.1) if battle_age<0.22 and battle.last.get("damage",0)>0 else Color.WHITE
	_crop_texture(ENEMY_ART,enemy_rect,tint)
	_panel(Rect2(28,76,146,51),Color(0.07,0.13,0.11,0.91),Color("#8e8e65"),5)
	_text("灰岩之境",39,95,14,GOLD)
	_text("第 %d 回合" % (turns+1),39,115,13,Color("#c1d0ba"))
	_panel(Rect2(367,76,137,58),Color(0.07,0.13,0.11,0.93),Color("#917159"),5)
	_text("敵方攻擊倒數",378,96,12,Color("#e2c38e"))
	_center_text(str(battle.cooldown) if battle.outcome=="active" else "—",Vector2(435,122),25,Color("#f1b67b"))
	_panel(Rect2(28,150,146,67),Color(0.07,0.13,0.11,0.93),Color("#807054"),5)
	_text("連擊",40,169,13,GOLD)
	var pulse_size=39+roundi(9.0*maxf(0.0,1.0-combo_age*5.0))
	_text(str(combo),42,205,pulse_size,Color("#f4d797"))
	_panel(Rect2(367,150,137,67),Color(0.07,0.13,0.11,0.93),Color("#807054"),5)
	_text("本回合傷害",378,169,13,Color("#c8d4bd"))
	_center_text(str(battle.last.get("damage",0)),Vector2(435,202),27,Color("#f5c988"))
	_panel(Rect2(16,223,508,28),Color("#162520"),Color("#826643"),4)
	_text("焰角守衛",26,242,13,GOLD)
	_health_bar(Rect2(127,230,235,13),battle.enemy_hp,Battle.ENEMY_MAX,Color("#c96040"))
	_text("%d / %d" % [battle.enemy_hp,Battle.ENEMY_MAX],376,242,13)
	# Six actual team members, each with independent element and hit value.
	for i in range(battle.team.size()):
		var card: Dictionary=battle.team[i]
		var typ: int=card.element
		var x=24+i*82
		var rect=Rect2(x,257,76,70)
		var tex=custom_assets.texture_for(card.id)
		if tex==null:
			tex=HERO_ART.get(card.id)
		_panel(rect,Color("#132621"),COLORS[typ],5)
		if tex!=null:
			_crop_texture(tex,rect.grow(-3))
		var hits: Array=battle.last.get("member_hits",[])
		var hit: int=hits[i] if i<hits.size() else 0
		if battle_age<0.65 and hit>0:
			draw_rect(rect.grow(-1),GOLD,false,3)
		_panel(Rect2(x+2,259,20,20),Color("#0d1818"),COLORS[typ],3)
		_center_text(ELEMENT_NAMES[typ],Vector2(x+12,274),13,Color.WHITE)
		draw_rect(Rect2(x+3,307,70,17),Color(0.02,0.05,0.05,0.78))
		_center_text(str(hit) if hit>0 else str(card.name),Vector2(x+38,320),11,Color("#f6e6c4"))
	_text("隊伍生命",24,345,13,Color("#b5dec0"))
	_health_bar(Rect2(103,333,267,13),battle.hp,battle.max_hp,Color("#5fae70"))
	_text("%d/%d" % [battle.hp,battle.max_hp],380,345,13)
	draw_rect(Rect2(24,350,492,5),Color("#34423b"))
	var remaining=clampf(1.0-elapsed/LIMIT,0,1)
	draw_rect(Rect2(24,350,492*remaining,5),GOLD.lerp(Color("#e36b4e"),1.0-remaining))

func play_asset_sound(event: String, pitch: float=1.0) -> void:
	var stream=custom_assets.sound_for(event)
	if stream==null:
		return
	if not sound_players.has(event):
		var player=AudioStreamPlayer.new()
		player.volume_db=-10
		add_child(player)
		sound_players[event]=player
	var player: AudioStreamPlayer=sound_players[event]
	player.stream=stream
	player.pitch_scale=pitch
	player.play()

func stop_asset_sounds() -> void:
	for player in sound_players.values():
		player.stop()
		player.stream=null
