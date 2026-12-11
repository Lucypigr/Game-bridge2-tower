extends SceneTree
const Board=preload("res://scripts/board.gd")
const Battle=preload("res://scripts/battle.gd")
const Assets=preload("res://scripts/custom_assets.gd")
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
	var before=b.cells.duplicate()
	b.clear_groups([[24,25,26,27,28,29]])
	var origins=b.refill()
	assert(origins.size()==30)
	for x in range(6):
		assert(origins[24+x]==3)
		assert(b.cells[24+x]==before[18+x])
		assert(origins[x]==-1)
		assert(b.cells[x]>=0)
	print("PASS: gravity origin mapping")
	print("PASS: 100 seeded boards, adjacency, gravity/refill and intersecting group")
	var battle=Battle.new()
	var raw=JSON.parse_string(FileAccess.get_file_as_string("res://data/cards.json"))
	battle.setup(raw.cards)
	assert(battle.team.size()==6)
	assert(battle.max_hp==1360)
	assert(is_equal_approx(Battle.affinity(0,1),1.5))
	assert(is_equal_approx(Battle.affinity(2,1),0.75))
	assert(is_equal_approx(Battle.affinity(3,4),1.5))
	var result=battle.resolve([{"type":0,"size":3}])
	assert(result.member_hits.size()==6 and result.member_hits[5]==195)
	assert(result.damage==353 and battle.enemy_hp==1147 and battle.cooldown==1)
	result=battle.resolve([])
	assert(result.received==260 and battle.hp==1100 and battle.cooldown==2)
	result=battle.resolve([{"type":5,"size":5}])
	assert(result.heal==260 and battle.hp==1360)
	battle.enemy_hp=1
	battle.cooldown=1
	result=battle.resolve([{"type":0,"size":3},{"type":1,"size":3}])
	assert(result.damage==573 and result.received==0 and battle.outcome=="won")
	assert(battle.resolve([]).is_empty())
	battle.reset()
	battle.hp=1
	battle.cooldown=1
	result=battle.resolve([])
	assert(battle.hp==0 and battle.outcome=="lost" and result.received==1)
	battle.reset()
	assert(battle.hp==1360 and battle.enemy_hp==Battle.ENEMY_MAX and battle.outcome=="active")
	print("PASS: card stats, affinity, combo damage, healing cap, enemy countdown, win/loss, reset")
	var assets=Assets.new()
	var img=Image.create(12,16,false,Image.FORMAT_RGBA8)
	img.fill(Color.RED)
	var png=img.save_png_to_buffer()
	assert(assets.import_one("portrait","W001","png",png))
	assert(not assets.enabled and assets.texture_for("W001")==null)
	assets.enabled=true
	assert(assets.texture_for("W001").get_size()==Vector2(12,16))
	assert(not assets.import_one("portrait","invalid","png",png))
	# Valid JSON pack can provide a separate icon without changing card stats.
	var pack={"version":1,"cards":[{"id":"W001","name":"Test card","icon":{"format":"png","data":Marshalls.raw_to_base64(png)}}]}
	assert(assets.import_pack(JSON.stringify(pack).to_utf8_buffer()))
	assert(assets.icons.has("W001") and assets.names.W001=="Test card")
	var bad={"version":1,"cards":[{"id":"F001","name":"Not committed"},{"id":"bad"}]}
	assert(not assets.import_pack(JSON.stringify(bad).to_utf8_buffer()))
	assert(not assets.names.has("F001"))
	var wav=PackedByteArray([82,73,70,70,38,0,0,0,87,65,86,69,102,109,116,32,16,0,0,0,1,0,1,0,64,31,0,0,128,62,0,0,2,0,16,0,100,97,116,97,2,0,0,0,0,0])
	assert(assets.import_one("sound","match","wav",wav))
	assert(assets.sound_for("match")!=null)
	assets.enabled=false
	assert(assets.sound_for("match")==null and assets.texture_for("W001")==null)
	assets.clear()
	assert(assets.portraits.is_empty() and assets.sounds.is_empty() and assets.names.is_empty())
	print("PASS: local asset opt-in, PNG/WAV import, JSON atomicity, disable, clear")
	quit()

