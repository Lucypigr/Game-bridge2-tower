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
const SYMBOLS = ["W","F","N","L","D","+"]
const BG = Color("#101b2d")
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
var status = "Hold and drag a relic"
var db_count = 0
const SWAP_SECONDS = 0.085
const MATCH_SECONDS = 0.19
var motions = {}
var drops = {}
var match_age = 0.0
var combo_age = 10.0
var touch_trail: Array[Vector2] = []
var time_clock = 0.0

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
		status="New encounter"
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
				status="Arrange matching relics"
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
		status="Hold and drag a relic"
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
	status="Resolving..."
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
		status="VICTORY - guardian defeated!"
	elif battle.outcome=="lost":
		status="DEFEAT - try again"
	else:
		status="Ready for your next move" if combo>0 else "No match - enemy advances"
	resolving=false
	elapsed=0.0

func _text(s: String, x: float, y: float, sz: int, col: Color=Color.WHITE) -> void:
	draw_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)

func _orb(center: Vector2, typ: int, r: float, bright: bool=false) -> void:
	var c: Color = COLORS[typ]
	draw_circle(center+Vector2(0,4),r,Color("#081321"))
	draw_circle(center,r,c.darkened(0.28))
	draw_circle(center-Vector2(0,2),r-4,c)
	draw_arc(center,r-1,-PI,PI,48,c.lightened(0.35),2,true)
	draw_circle(center-Vector2(r*0.28,r*0.36),r*0.18,Color(1,1,1,0.35))
	if bright:
		draw_arc(center,r+3,0,TAU,48,Color.WHITE,3,true)
	var f = ThemeDB.fallback_font
	var font_size = maxi(8,roundi(r*0.72))
	var width = f.get_string_size(SYMBOLS[typ],HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
	draw_string(f,center+Vector2(-width/2,font_size*0.32),SYMBOLS[typ],HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color("#172338"))

func _draw() -> void:
	draw_rect(Rect2(0,0,540,960),BG)
	_text("ASTRAL RELICS",24,44,26,Color("#e6c97e"))
	draw_rect(Rect2(398,12,118,37),Color("#314962"))
	_text("ASSETS "+("ON" if custom_assets.enabled else "OFF"),405,35,14)
	_text("BATTLE  /  EMBER VAULT",24,70,13,Color("#91a2ba"))
	_text("SCORE "+str(total_score),390,65,13,Color("#a2b3cb"))
	_draw_battle()
	_text(status,24,326,19)
	draw_rect(Rect2(24,338,492,9),Color("#374760"))
	var remaining = clampf(1.0-elapsed/LIMIT,0,1)
	draw_rect(Rect2(24,338,492*remaining,9),Color("#dfbd71").lerp(Color("#f36c58"),1.0-remaining))
	for i in range(model.cells.size()):
		var rect = Rect2(ORIGIN+Vector2(i%Board.W,(i/Board.W))*CELL+Vector2(2,2),Vector2(CELL-4,CELL-4))
		draw_rect(rect,Color("#293952") if (i%Board.W+i/Board.W)%2==0 else Color("#24344a"))
	# Draw the grid first, then animations above it so tiles do not cover each other.
	for i in range(model.cells.size()):
		if model.cells[i]<0 or i==selected:
			continue
		var pos = _orb_position(i)
		var radius = 32.0
		if drops.has(i):
			# Enter the board from its upper edge, without drawing over the HUD.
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
		draw_arc(marker,36,0,TAU,40,Color(1,0.87,0.55,0.66),3,true)
		for j in range(1,touch_trail.size()):
			draw_line(touch_trail[j-1],touch_trail[j],Color(1,0.88,0.6,float(j)/touch_trail.size()*0.24),4,true)
		_orb(visual_pos,model.cells[selected],36,true)
	for i in range(6):
		_orb(Vector2(58+i*84,799),i,13)
		_text(str(counts[i]),73+i*84,805,17)
	draw_rect(Rect2(24,832,492,55),Color("#314962"))
	_text("NEW ENCOUNTER" if battle.outcome=="active" else "PLAY AGAIN",156,867,22)
	_text("Drag freely  /  Release to attack",24,928,18,Color("#91a2ba"))



func _health_bar(rect: Rect2, value: int, maximum: int, color: Color) -> void:
	draw_rect(rect,Color("#0a1423"))
	draw_rect(Rect2(rect.position,Vector2(rect.size.x*clampf(float(value)/maxi(1,maximum),0,1),rect.size.y)),color)

func _draw_battle() -> void:
	draw_rect(Rect2(24,84,492,132),Color("#203149"))
	# Original geometric guardian, no third-party assets.
	var center=Vector2(100,147)
	var hit=1.0 if battle_age<0.22 and battle.last.get("damage",0)>0 else 0.0
	var guard_color=Color("#ed7956").lerp(Color.WHITE,hit)
	draw_circle(center,50,Color("#131e2e"))
	draw_arc(center,43,0,TAU,48,guard_color.darkened(0.45),2,true)
	for side in [-1,1]:
		var v=float(side)
		draw_colored_polygon(PackedVector2Array([center+Vector2(v*14,-18),center+Vector2(v*45,-32),center+Vector2(v*33,12),center+Vector2(v*12,30)]),guard_color.darkened(0.25))
	draw_colored_polygon(PackedVector2Array([center+Vector2(0,-42),center+Vector2(22,0),center+Vector2(0,40),center+Vector2(-22,0)]),guard_color)
	draw_circle(center,8,Color("#ffedbc") if battle.enemy_hp>0 else Color("#3c4656"))
	_text("EMBER GUARDIAN",169,106,15,guard_color)
	_text("HP  %d / %d" % [battle.enemy_hp,Battle.ENEMY_MAX],169,130,15)
	_health_bar(Rect2(169,137,320,10),battle.enemy_hp,Battle.ENEMY_MAX,Color("#e27a54"))
	_text("Attack in %d turns" % battle.cooldown if battle.outcome=="active" else ("Guardian defeated" if battle.outcome=="won" else "Team defeated"),169,169,15,Color("#e6c97e"))
	_text("Hit %d   /   Taken %d" % [battle.last.get("damage",0),battle.last.get("received",0)],169,196,15,Color("#aabbd0"))
	# Flash each active team member once, with a readable last-turn hit total.
	for i in range(battle.team.size()):
		var c=Vector2(47+i*52,248)
		var attacks: Array=battle.last.get("attacks",[0,0,0,0,0])
		var tex=custom_assets.texture_for(battle.team[i].id)
		if tex==null:
			_orb(c,i,19,battle_age<0.65 and attacks[i]>0)
		else:
			draw_rect(Rect2(c-Vector2(21,21),Vector2(42,42)),COLORS[i])
			var dim=tex.get_size()
			var side=minf(dim.x,dim.y)
			draw_texture_rect_region(tex,Rect2(c-Vector2(19,19),Vector2(38,38)),Rect2((dim-Vector2(side,side))/2.0,Vector2(side,side)))
			if battle_age<0.65 and attacks[i]>0:
				draw_rect(Rect2(c-Vector2(21,21),Vector2(42,42)),Color.WHITE,false,2.0)
		_text(str(attacks[i]),c.x-12,278,12,Color("#b7c5d6"))
	_text("COMBO",344,237,12,Color("#a2b3cb"))
	var pulse_size=34+roundi(8.0*maxf(0.0,1.0-combo_age*5.0))
	_text(str(combo),344,275,pulse_size,Color("#f1ce78"))
	_text("TURN "+str(turns),422,270,15,Color("#a2b3cb"))
	_text("TEAM HP %d/%d" % [battle.hp,battle.max_hp],24,302,15)
	_health_bar(Rect2(244,289,183,13),battle.hp,battle.max_hp,Color("#67b89a"))
	_text("+%d" % battle.last.get("heal",0),442,302,15,Color("#67b89a"))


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
