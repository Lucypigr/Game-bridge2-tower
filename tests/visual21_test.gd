extends SceneTree
const MainScene=preload("res://main.tscn")
const Visual21=preload("res://scripts/visual21.gd")
var checks=0
func _initialize() -> void:
	call_deferred("_run")
func _check(condition: bool,message: String) -> void:
	assert(condition,message)
	checks+=1
func _run() -> void:
	var scene=MainScene.instantiate()
	scene.save_enabled=false
	root.add_child(scene)
	await process_frame
	_check(scene.catalog_cards.size()==120,"120 card catalog")
	_check(scene.model.cells.size()==30,"6x5 board")
	_check(scene.profile.presets.size()==5,"five presets preserved")
	# New shortcuts are genuinely connected and do not consume resources.
	scene._press(scene.HOME_LEGACY.get_center(),0)
	_check(scene.adventure_open and scene.adventure_category==4,"legacy shortcut")
	scene._press(scene.ADV_BACK.get_center(),0)
	scene._press(scene.HOME_LAW.get_center(),0)
	_check(scene.adventure_open and scene.adventure_category==8,"law shortcut")
	scene._press(scene.ADV_BACK.get_center(),0)
	var old_snapshot=scene.profile.snapshot()
	scene.profile.gold=1000
	scene._press(scene.HOME_SUMMON.get_center(),0)
	scene.summon_pool=0
	_check(scene._ten_cost("全部")==900,"first free draw retained")
	var before=scene.profile.owned.size()
	scene._press(scene.SUMMON_TEN.get_center(),0)
	_check(scene.summon_batch.size()==10,"ten result cards")
	_check(scene.profile.owned.size()==before+10,"ten actual unique acquisitions")
	_check(scene.profile.gold==100,"same single-draw total")
	_check(scene.profile.free_summon_used,"free draw consumed")
	var seen={}
	for id in scene.summon_batch:
		_check(not seen.has(id),"unique batch card")
		seen[id]=true
		_check(not scene.profile.catalog[id].get("black_gold",false),"black gold excluded")
	var count=scene.profile.owned.size()
	scene._press(scene.SUMMON_TEN.get_center(),0)
	_check(scene.profile.owned.size()==count,"reveal input lock")
	scene._press(scene.SUMMON_SKIP.get_center(),0)
	_check(scene.summon_reveal_until==0.0,"reveal skip")
	scene._press(scene._batch_rect(0).get_center(),0)
	_check(scene.detail_card==scene.summon_batch[0],"batch detail connected")
	scene._press(Vector2(125,190),0)
	_check(scene.detail_gallery,"full art gallery")
	scene._press(Vector2(270,890),0)
	_check(not scene.detail_gallery,"close gallery")
	scene._press(scene.DETAIL_CLOSE.get_center(),0)
	_check(scene.detail_card.is_empty(),"detail back")
	scene._press(scene.SUMMON_TEN.get_center(),0)
	_check(scene.profile.owned.size()==count and scene.profile.gold==100,"insufficient funds no mutation")
	_check(scene.profile.restore(old_snapshot),"old save restores")
	for key in Visual21.SCENES:
		var tex=Visual21.background(key)
		_check(tex!=null and tex.get_width()>400,"scene resource "+key)
	_check(Visual21.background("forest")!=Visual21.background("ruins"),"distinct chapter artwork")
	var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/card_art_manifest.json"))
	_check(manifest.cards.size()==120,"per-card art manifest")
	for c in manifest.cards:
		_check(ResourceLoader.exists(c.thumbnail),"thumbnail "+str(c.id))
		_check(ResourceLoader.exists(c.portrait),"portrait "+str(c.id))
		_check(not str(c.source).is_empty(),"source "+str(c.id))
	_check(scene.profile.snapshot().version==old_snapshot.version,"no schema change")
	print("V1.21 presentation checks: ",checks," PASS")
	quit(0)
