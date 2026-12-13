extends RefCounted

const W = 6
const H = 5
const TYPES = 6
var cells: Array[int] = []
enum Mark { NORMAL, ENHANCED, LOCKED, FROZEN, BURNING }
var marks: Array[int]=[]
var burn_touches=0
const RACES=["","human","god","demon","dragon","beast","spirit","construct"]
const RACE_NAMES=["","人","神","魔","龍","獸","靈","械"]
var races: Array[int]=[]
enum Terrain { NONE, RIFT, STAR }
var terrain: Array[int]=[]
var law_route: Array[int]=[]
var law_notice=""
func ensure_layers() -> void:
	if races.size()!=W*H:
		races.resize(W*H)
		races.fill(0)
	if terrain.size()!=W*H:
		terrain.resize(W*H)
		terrain.fill(0)
func race_at(i: int) -> int:
	return races[i] if i>=0 and i<races.size() else 0
func terrain_at(i: int) -> int:
	return terrain[i] if i>=0 and i<terrain.size() else 0
func group_record(group: Array,wave: int) -> Dictionary:
	var r={"type":cells[group[0]],"size":group.size(),"enhanced":0,"wave":wave,"cells":group.duplicate(),"races":[],"rifts":[],"stars":[]}
	for i in group:
		r.enhanced+=int(mark_at(i)==Mark.ENHANCED)
		r.races.append(race_at(i))
		if terrain_at(i)==Terrain.RIFT: r.rifts.append(i)
		if terrain_at(i)==Terrain.STAR: r.stars.append(i)
	return r

func mark_at(i: int) -> int:
	return marks[i] if i>=0 and i<marks.size() else Mark.NORMAL

func set_mark(i: int, kind: int) -> void:
	if i>=0 and i<marks.size():
		marks[i]=kind

func can_convert(i: int) -> bool:
	return mark_at(i)!=Mark.LOCKED and mark_at(i)!=Mark.FROZEN

func add_marks(kind: int, count: int) -> Array[int]:
	var changed: Array[int]=[]
	var choices: Array[int]=[]
	for i in range(cells.size()):
		if mark_at(i)==Mark.NORMAL:
			choices.append(i)
	for j in range(mini(count,choices.size())):
		var i: int=choices.pop_at(rng.randi_range(0,choices.size()-1))
		set_mark(i,kind)
		changed.append(i)
	return changed

func thaw() -> void:
	for i in range(marks.size()):
		if marks[i]==Mark.FROZEN:
			marks[i]=Mark.NORMAL

var rng = RandomNumberGenerator.new()

func reset(seed_value: int = -1) -> void:
	if seed_value < 0:
		rng.randomize()
	else:
		rng.seed = seed_value
	cells.clear()
	races.clear()
	terrain.clear()
	ensure_layers()
	law_route.clear()
	law_notice=""
	marks.resize(W*H)
	marks.fill(Mark.NORMAL)
	burn_touches=0
	for y in range(H):
		for x in range(W):
			var choices: Array[int] = [0,1,2,3,4,5]
			if x >= 2 and cells[y*W+x-1] == cells[y*W+x-2]:
				choices.erase(cells[y*W+x-1])
			if y >= 2 and cells[(y-1)*W+x] == cells[(y-2)*W+x]:
				choices.erase(cells[(y-1)*W+x])
			cells.append(choices[rng.randi_range(0,choices.size()-1)])

func swap(a: int, b: int) -> bool:
	if a < 0 or b < 0 or a >= W*H or b >= W*H or a == b:
		return false
	if absi(a%W-b%W)>1 or absi(a/W-b/W)>1:
		return false
	if mark_at(a)==Mark.FROZEN or mark_at(b)==Mark.FROZEN:
		return false
	if mark_at(b)==Mark.BURNING:
		burn_touches+=1
	ensure_layers()
	var old_race=races[a]
	races[a]=races[b]
	races[b]=old_race
	var old_mark=marks[a]
	marks[a]=marks[b]
	marks[b]=old_mark
	var temp = cells[a]
	cells[a] = cells[b]
	cells[b] = temp
	return true

func matches() -> Array:
	var marked = {}
	for y in range(H):
		for x in range(W-2):
			var i = y*W+x
			if cells[i]>=0 and cells[i]==cells[i+1] and cells[i]==cells[i+2]:
				for j in range(3):
					marked[i+j]=true
	for x in range(W):
		for y in range(H-2):
			var i = y*W+x
			if cells[i]>=0 and cells[i]==cells[i+W] and cells[i]==cells[i+2*W]:
				for j in range(3):
					marked[i+j*W]=true
	var groups = []
	while not marked.is_empty():
		var first: int = marked.keys()[0]
		marked.erase(first)
		var group: Array[int] = [first]
		var scan = 0
		while scan < group.size():
			var i: int = group[scan]
			scan += 1
			for step in [Vector2i(-1,0),Vector2i(1,0),Vector2i(0,-1),Vector2i(0,1)]:
				var nx: int = i%W+step.x
				var ny: int = i/W+step.y
				var n: int = ny*W+nx
				if nx>=0 and nx<W and ny>=0 and ny<H and marked.has(n) and cells[n]==cells[first]:
					marked.erase(n)
					group.append(n)
		groups.append(group)
	return groups

func clear_groups(groups: Array) -> void:
	ensure_layers()
	for group in groups:
		for i in group:
			cells[i]=-1
			marks[i]=Mark.NORMAL
			races[i]=0

# Destination -> original row, including virtual rows above the board.
# The mapping is presentation data; cells still settle atomically.
func _spawn_type(weights: Array) -> int:
	if weights.size()!=TYPES:
		return rng.randi_range(0,TYPES-1)
	var total=0.0
	for weight in weights:
		total+=maxf(0.0,float(weight))
	if total<=0.0:
		return rng.randi_range(0,TYPES-1)
	var roll=rng.randf()*total
	for i in range(TYPES):
		roll-=maxf(0.0,float(weights[i]))
		if roll<0.0:
			return i
	return TYPES-1

func is_full() -> bool:
	if cells.size()!=W*H or marks.size()!=W*H:
		return false
	for value in cells:
		if value<0 or value>=TYPES:
			return false
	return true

func refill(weights: Array=[]) -> Dictionary:
	ensure_layers()
	var origins = {}
	# Build a fresh board so gravity never reads from a partially rewritten column.
	var next_cells: Array[int]=[]
	var next_marks: Array[int]=[]
	var next_races: Array[int]=[]
	next_races.resize(W*H)
	next_races.fill(0)
	next_cells.resize(W*H)
	next_cells.fill(-1)
	next_marks.resize(W*H)
	next_marks.fill(Mark.NORMAL)
	for x in range(W):
		var write: int=H-1
		for y in range(H-1,-1,-1):
			var source: int=y*W+x
			var v: int=cells[source]
			if v>=0 and v<TYPES:
				var destination: int=write*W+x
				next_cells[destination]=v
				next_marks[destination]=mark_at(source)
				next_races[destination]=race_at(source)
				origins[destination]=y
				write-=1
		var spawn_row: int=-1
		while write>=0:
			var destination: int=write*W+x
			next_cells[destination]=_spawn_type(weights)
			origins[destination]=spawn_row
			spawn_row-=1
			write-=1
	cells.assign(next_cells)
	marks.assign(next_marks)
	races.assign(next_races)
	return origins

func repair_empty() -> Dictionary:
	if cells.size()!=W*H:
		reset()
		return {}
	if is_full():
		return {}
	return refill()
