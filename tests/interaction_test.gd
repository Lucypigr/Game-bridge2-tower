extends SceneTree
const MainScene=preload("res://main.tscn")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var scene=MainScene.instantiate()
	root.add_child(scene)
	assert(scene.db_count==15)
	assert(scene.battle.team.size()==6)
	assert(scene.GEM_ART.size()==6 and scene.HERO_ART.size()==6)
	for tex in scene.GEM_ART:
		assert(tex.get_width()>64)
	for card in scene.battle.team:
		assert(scene.HERO_ART.has(card.id))
	assert(scene.ARENA_ART.get_width()>500)
	assert(scene.UI_FONT.has_char(0x661f))
	scene.model.reset(42)
	var before=scene.model.cells.duplicate()
	scene._press(scene._center(0),0)
	scene._move(scene._center(5))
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
	scene._press(scene._center(0),0)
	scene._finish_drag()
	assert(scene.turns==1)
	assert(scene.battle.cooldown==1)
	# Force a deterministic intersecting match, then observe real fall animations.
	scene.model.cells.assign([0,0,0,1,2,3,0,1,2,3,4,5,0,2,3,4,5,1,1,2,3,4,5,2,2,3,4,5,1,4])
	scene._resolve()
	var waits=0
	while scene.drops.is_empty() and waits<40:
		await create_timer(0.025).timeout
		waits+=1
	assert(not scene.drops.is_empty())
	assert(scene.combo>=1)
	assert(scene.resolving)
	var falling: int=scene.drops.keys()[0]
	assert(scene._orb_position(falling).y < scene._center(falling).y)
	scene._press(scene._center(0),0)
	assert(scene.selected==-1)
	while scene.resolving and waits<400:
		await create_timer(0.025).timeout
		waits+=1
	assert(not scene.resolving)
	assert(scene.drops.is_empty())
	assert(not scene.model.cells.has(-1))
	assert(scene.model.matches().is_empty())
	assert(scene.battle.last.damage>0)
	scene.battle.enemy_hp=1
	scene.model.cells.assign([0,0,0,1,2,3,0,1,2,3,4,5,0,2,3,4,5,1,1,2,3,4,5,2,2,3,4,5,1,4])
	scene._resolve()
	waits=0
	while scene.resolving and waits<400:
		await create_timer(0.025).timeout
		waits+=1
	assert(scene.battle.outcome=="won")
	scene._press(scene._center(0),0)
	assert(scene.selected==-1)
	scene._press(scene.RESET_RECT.get_center(),0)
	assert(scene.battle.outcome=="active" and scene.turns==0 and scene.battle.hp==scene.battle.max_hp)
	print("PASS: resolved combat, victory input lock, encounter reset")
	print("PASS: forced match, moving fall coordinates, input lock, stable board")
	print("PASS: card data load, rapid drag across five swaps, release, settlement, tap")
	quit()

