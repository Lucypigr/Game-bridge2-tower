extends RefCounted

const W = 6
const H = 5
const TYPES = 6
var cells: Array[int] = []
var rng = RandomNumberGenerator.new()

func reset(seed_value: int = -1) -> void:
	if seed_value < 0:
		rng.randomize()
	else:
		rng.seed = seed_value
	cells.clear()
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
	for group in groups:
		for i in group:
			cells[i]=-1

# Destination -> original row, including virtual rows above the board.
# The mapping is presentation data; cells still settle atomically.
func refill() -> Dictionary:
	var origins = {}
	for x in range(W):
		var write = H-1
		for y in range(H-1,-1,-1):
			var v = cells[y*W+x]
			if v >= 0:
				cells[write*W+x]=v
				origins[write*W+x]=y
				write-=1
		var spawn_row = -1
		while write>=0:
			cells[write*W+x]=rng.randi_range(0,TYPES-1)
			origins[write*W+x]=spawn_row
			spawn_row-=1
			write-=1
	return origins
