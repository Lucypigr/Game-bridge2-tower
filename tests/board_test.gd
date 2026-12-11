extends SceneTree
const Board=preload("res://scripts/board.gd")
func _initialize() -> void:
	var b=Board.new()
	for seed_value in range(100):
		b.reset(seed_value)
		assert(b.cells.size()==30)
		assert(b.matches().is_empty())
		assert(b.swap(0,7))
		assert(not b.swap(0,29))
		var n=0
		while not b.matches().is_empty() and n<64:
			b.clear_groups(b.matches())
			b.refill()
			n+=1
		assert(not b.cells.has(-1))
		assert(b.cells.size()==30)
	b.reset(22)
	b.cells.assign([0,0,0,1,2,3,0,1,2,3,4,5,0,2,3,4,5,1,1,2,3,4,5,2,2,3,4,5,1,4])
	var groups=b.matches()
	assert(groups.size()==1)
	assert(groups[0].size()==5)
	print("PASS: 100 seeded boards, adjacency, gravity/refill and intersecting group")
	quit()
