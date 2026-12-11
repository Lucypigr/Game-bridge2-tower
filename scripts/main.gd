extends Node2D

const Board = preload("res://scripts/board.gd")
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

func _ready() -> void:
	model.reset()
	if FileAccess.file_exists("res://data/cards.json"):
		var raw = JSON.parse_string(FileAccess.get_file_as_string("res://data/cards.json"))
		if raw is Dictionary and raw.has("cards") and raw.cards is Array:
			db_count = raw.cards.size()
	queue_redraw()

func _process(delta: float) -> void:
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
	if resolving or selected>=0:
		return
	if Rect2(24,815,492,64).has_point(pos):
		model.reset()
		combo=0
		counts=[0,0,0,0,0,0]
		total_score=0
		turns=0
		status="New board"
		return
	var index = _cell_at(pos)
	if index>=0:
		selected=index
		pointer=id
		last_pos=pos
		visual_pos=pos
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
		if tile>=0 and tile!=selected and model.swap(selected,tile):
			selected=tile
			moved=true
			status="Arrange matching relics"
	visual_pos=end
	last_pos=end

func _finish_drag() -> void:
	if selected<0:
		return
	selected=-1
	pointer=-2
	if not moved:
		status="Hold and drag a relic"
		return
	moved=false
	_resolve()

func _resolve() -> void:
	resolving=true
	combo=0
	counts=[0,0,0,0,0,0]
	turns+=1
	status="Resolving..."
	var cascades=0
	while cascades<64:
		var groups = model.matches()
		if groups.is_empty():
			break
		cascades+=1
		flash.clear()
		for group in groups:
			combo+=1
			for i in group:
				counts[model.cells[i]]+=1
				flash[i]=true
				total_score+=10
		await get_tree().create_timer(0.16).timeout
		model.clear_groups(groups)
		flash.clear()
		await get_tree().create_timer(0.1).timeout
		model.refill()
		await get_tree().create_timer(0.16).timeout
	if not model.matches().is_empty():
		model.reset()
	status="Ready for your next move" if combo>0 else "No match - try a new path"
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
	var width = f.get_string_size(SYMBOLS[typ],HORIZONTAL_ALIGNMENT_LEFT,-1,24).x
	draw_string(f,center+Vector2(-width/2,8),SYMBOLS[typ],HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color("#172338"))

func _draw() -> void:
	draw_rect(Rect2(0,0,540,960),BG)
	_text("ASTRAL RELICS",24,64,32,Color("#e6c97e"))
	_text("PUZZLE LAB  /  PHASE 01",24,99,16,Color("#91a2ba"))
	draw_rect(Rect2(24,135,492,163),Color("#203149"))
	_text("COMBO",44,170,18,Color("#a2b3cb"))
	_text(str(combo),44,235,54,Color("#f1ce78"))
	_text("SCORE",280,170,18,Color("#a2b3cb"))
	_text(str(total_score),280,218,32)
	_text("TURN "+str(turns)+"  |  CARDS "+str(db_count),280,258,16,Color("#a2b3cb"))
	_text(status,24,326,19)
	draw_rect(Rect2(24,338,492,9),Color("#374760"))
	var remaining = clampf(1.0-elapsed/LIMIT,0,1)
	draw_rect(Rect2(24,338,492*remaining,9),Color("#dfbd71"))
	for i in range(model.cells.size()):
		var rect = Rect2(ORIGIN+Vector2(i%Board.W,(i/Board.W))*CELL+Vector2(2,2),Vector2(CELL-4,CELL-4))
		draw_rect(rect,Color("#293952") if (i%Board.W+i/Board.W)%2==0 else Color("#24344a"))
		if model.cells[i]>=0 and i!=selected:
			_orb(rect.get_center(),model.cells[i],32,flash.has(i))
	if selected>=0:
		_orb(visual_pos,model.cells[selected],34,true)
	for i in range(6):
		_orb(Vector2(58+i*84,799),i,13)
		_text(str(counts[i]),73+i*84,805,17)
	draw_rect(Rect2(24,832,492,55),Color("#314962"))
	_text("RESET BOARD",183,867,22)
	_text("Drag freely  •  Release to match",24,928,18,Color("#91a2ba"))
