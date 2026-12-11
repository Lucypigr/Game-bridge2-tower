extends SceneTree
const MainScene=preload("res://main.tscn")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var scene=MainScene.instantiate()
	root.add_child(scene)
	assert(scene.db_count==15)
	var before=scene.model.cells.duplicate()
	scene._press(Vector2(65,406),0)
	scene._move(Vector2(475,406))
	assert(scene.selected==5)
	assert(scene.model.cells[5]==before[0])
	for i in range(5):
		assert(scene.model.cells[i]==before[i+1])
	scene._finish_drag()
	assert(scene.turns==1)
	var elapsed=0
	while scene.resolving and elapsed<200:
		await create_timer(0.05).timeout
		elapsed+=1
	assert(not scene.resolving)
	assert(scene.model.cells.size()==30)
	assert(not scene.model.cells.has(-1))
	assert(scene.model.matches().is_empty())
	scene._press(Vector2(65,406),0)
	scene._finish_drag()
	assert(scene.turns==1)
	print("PASS: card data load, rapid drag across five swaps, release, settlement, tap")
	quit()
