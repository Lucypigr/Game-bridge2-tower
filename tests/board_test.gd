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
	battle.setup(raw.cards,Battle.STARTERS,[Battle.ENCOUNTERS[0]])
	assert(battle.team.size()==6)
	assert(battle.max_hp==1360)
	assert(is_equal_approx(Battle.affinity(0,1),1.5))
	assert(is_equal_approx(Battle.affinity(2,1),0.75))
	assert(is_equal_approx(Battle.affinity(3,4),1.5))
	var result=battle.resolve([{"type":0,"size":3}])
	assert(result.member_hits.size()==6 and result.member_hits[5]==244)
	assert(result.damage==441 and battle.enemy_hp==1059 and battle.cooldown==1)
	result=battle.resolve([])
	assert(result.received==260 and battle.hp==1100 and battle.cooldown==2)
	result=battle.resolve([{"type":5,"size":5}])
	assert(result.heal==260 and battle.hp==1360)
	battle.enemy_hp=1
	battle.cooldown=1
	result=battle.resolve([{"type":0,"size":3},{"type":1,"size":3}])
	assert(result.damage==679 and result.received==0 and battle.outcome=="won")
	assert(battle.resolve([]).is_empty())
	battle.reset()
	battle.hp=1
	battle.cooldown=1
	result=battle.resolve([])
	assert(battle.hp==0 and battle.outcome=="lost" and result.received==1)
	battle.reset()
	assert(battle.hp==1360 and battle.enemy_hp==Battle.ENEMY_MAX and battle.outcome=="active")
	print("PASS: card stats, affinity, combo damage, healing cap, enemy countdown, win/loss, reset")
	# The initial encounter has charged skills; each successful cast recharges by completed turn.
	assert(battle.skill_cd==[0,0,0,0,0,0])
	b.reset(77)
	b.cells.assign([1,1,1,1,1,1,1,2,2,2,2,2,4,4,4,4,4,3,3,3,3,3,3,5,5,5,5,5,0,0])
	var skill_result=battle.cast_skill(0,b)
	assert(skill_result.changed.size()==5 and b.cells.count(1)==2 and b.cells.count(0)==7)
	assert(battle.skill_cd[0]==5 and battle.cast_skill(0,b).is_empty())
	assert(battle.cooldown==2 and battle.enemy_hp==Battle.ENEMY_MAX)
	assert(battle.cast_skill(1,b).changed.size()==5)
	assert(battle.cast_skill(3,b).changed.size()==5)
	assert(battle.cast_skill(4,b).changed.size()==5)
	assert(battle.cast_skill(2,b).is_empty() and battle.skill_cd[2]==0)
	battle.hp=1000
	assert(battle.cast_skill(2,b).heal==299 and battle.hp==1299)
	assert(battle.cast_skill(5,b).shield==2)
	assert(battle.resolve([]).received==0 and battle.skill_cd[0]==4 and battle.shield_turns==1)
	assert(battle.resolve([]).received==169 and battle.shield_turns==0 and battle.shield_fraction==0)
	assert(battle.resolve([]).received==0)
	assert(battle.resolve([]).received==260)
	battle.resolve([])
	assert(battle.skill_cd[0]==0)
	battle.reset()
	b.cells.fill(0)
	assert(battle.cast_skill(0,b).is_empty() and battle.skill_cd[0]==0)
	assert(battle.cast_skill(-1,b).is_empty())
	print("PASS: starter active skills, no-target and full HP rejection, cooldown, shield expiry and reset")
	# Leader selection is locked after a successful skill or completed turn.
	battle.reset()
	assert(battle.leader_index==0 and battle.set_leader(1))
	result=battle.resolve([{"type":1,"size":3},{"type":0,"size":3}])
	assert(result.member_hits[1]==188 and result.member_hits[0]==189)
	assert(not battle.set_leader(2))
	battle.reset()
	assert(battle.leader_index==1 and battle.set_leader(2))
	assert(battle.recovery==380)
	battle.hp=500
	assert(battle.resolve([{"type":5,"size":3}]).heal==380)
	battle.reset()
	assert(battle.set_leader(5) and battle.recovery==364)
	assert(battle.cast_skill(5,b).shield==2 and not battle.set_leader(0))
	# Additional catalog effects are ready for the later team-building stage.
	var advanced=Battle.new()
	advanced.setup(raw.cards,["G002","W003","F002","G003","D002","D003"])
	assert(advanced.max_hp==2264)
	assert(advanced.set_leader(1))
	var matched: Array[int]=[3,0,0,0,0,0]
	assert(is_equal_approx(advanced.attack_multiplier(advanced.team[1],matched,4),1.0))
	assert(is_equal_approx(advanced.attack_multiplier(advanced.team[1],matched,5),1.8))
	assert(advanced.set_leader(2))
	matched=[3,6,0,0,0,0]
	assert(is_equal_approx(advanced.attack_multiplier(advanced.team[0],matched,2),1.5))
	assert(advanced.set_leader(3))
	matched=[3,3,3,0,0,0]
	assert(is_equal_approx(advanced.attack_multiplier(advanced.team[0],matched,3),1.65))
	assert(advanced.set_leader(4))
	assert(is_equal_approx(advanced.attack_multiplier(advanced.team[0],matched,3),1.0))
	advanced.hp=advanced.max_hp/2
	assert(is_equal_approx(advanced.attack_multiplier(advanced.team[0],matched,3),1.55))
	advanced.reset()
	assert(advanced.set_leader(5))
	assert(is_equal_approx(advanced.attack_multiplier(advanced.team[5],matched,3),1.5))
	assert(advanced.max_hp==2181)
	print("PASS: leader selection, element and team modifiers, stat recalculation, conditional bonuses and battle lock")
	# Full encounter progression: no counter when defeated, no free heal/recharge on transition.
	var dungeon=Battle.new()
	dungeon.setup(raw.cards)
	assert(dungeon.encounters.size()==3 and dungeon.floor_index==0)
	dungeon.hp=1000
	dungeon.skill_cd[0]=4
	assert(dungeon.cast_skill(5,b).shield==2)
	dungeon.enemy_hp=1
	dungeon.cooldown=1
	result=dungeon.resolve([{"type":0,"size":3}])
	assert(result.received==0 and dungeon.outcome=="floor_clear" and dungeon.hp==1000)
	assert(dungeon.skill_cd[0]==3 and dungeon.shield_turns==1)
	assert(dungeon.resolve([]).is_empty() and dungeon.advance_floor())
	assert(dungeon.enemy.id=="thorn_sentinel" and dungeon.enemy_hp==1100 and dungeon.hp==1000)
	assert(dungeon.skill_cd[0]==3 and dungeon.shield_turns==1 and not dungeon.set_leader(1))
	assert(not dungeon.advance_floor())
	b.cells.fill(5)
	dungeon.cooldown=1
	result=dungeon.resolve([])
	assert(result.received==150 and result.enemy_skill)
	var corrupted=dungeon.apply_enemy_skill(b)
	assert(corrupted.size()==3 and b.cells.count(2)==3 and dungeon.apply_enemy_skill(b).is_empty())
	dungeon.enemy_hp=1
	result=dungeon.resolve([{"type":1,"size":3}])
	assert(result.member_hits[1]==188 and dungeon.outcome=="floor_clear")
	assert(dungeon.advance_floor() and dungeon.enemy.boss and dungeon.enemy_hp==1800)
	dungeon.enemy_hp=900
	dungeon.cooldown=1
	result=dungeon.resolve([])
	assert(result.newly_enraged and dungeon.enraged and result.received==450)
	dungeon.enemy_hp=1
	dungeon.cooldown=1
	result=dungeon.resolve([{"type":3,"size":3}])
	assert(result.member_hits[3]==170 and result.received==0 and dungeon.outcome=="won")
	assert(not dungeon.advance_floor())
	dungeon.reset()
	assert(dungeon.floor_index==0 and dungeon.enemy_hp==1500 and not dungeon.enraged and dungeon.hp==dungeon.max_hp)
	dungeon.hp=1
	dungeon.cooldown=1
	assert(dungeon.resolve([]).received==1 and dungeon.outcome=="lost" and not dungeon.advance_floor())
	print("PASS: multi-floor progression, carried HP/CD/shield, elemental enemy, corruption, enrage, final victory and defeat")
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

