extends Node2D

const Board = preload("res://scripts/board.gd")
const Battle = preload("res://scripts/battle.gd")
const Profile = preload("res://scripts/profile.gd")
var profile=Profile.new()
var catalog_cards: Array=[]
var save_enabled=true
var save_failed=false
var rewarded_run=false
var inventory_open=false
var inventory_slot=0
var inventory_card=""
var growth_open=false
var growth_confirm=false
var growth_notice=""
const INVENTORY_GROWTH=Rect2(360,848,140,27)
const GROWTH_TRAIN=Rect2(64,538,412,57)
const GROWTH_EVOLVE=Rect2(64,612,412,57)
const GROWTH_CLOSE=Rect2(168,702,204,45)
const INVENTORY_RECT=Rect2(276,915,240,34)
const INVENTORY_CLOSE=Rect2(24,898,240,48)
const INVENTORY_EQUIP=Rect2(276,898,240,48)
const CustomAssets = preload("res://scripts/custom_assets.gd")
const AssetPanel = preload("res://scripts/asset_panel.gd")
var custom_assets=CustomAssets.new()
var asset_panel=AssetPanel.new()
const SFX = preload("res://scripts/sfx.gd")
const SOUND_RECT=Rect2(330,12,64,37)
const LEADER_RECT=Rect2(28,128,142,54)
const LEADER_CLOSE=Rect2(168,715,204,52)
var leader_open=false
var floor_banner=""
const SKILL_CAST=Rect2(283,622,192,54)
const SKILL_CLOSE=Rect2(65,622,192,54)
var skill_index=-1
var skill_flash: Array=[]
var skill_flash_until=0.0
var default_sounds: Dictionary = {}
var music_player: AudioStreamPlayer
var render_elapsed=0.0
var sound_enabled=true
var shown_enemy_hp=0
var shown_team_hp=0
var shown_damage=0
var active_attacker=-1
var fx_mode=""
var fx_start=0.0
var fx_value=0
var sound_players: Dictionary = {}
var last_swap_sound: float = -1.0
var battle = Battle.new()
var battle_age = 10.0
const ORIGIN = Vector2(24,470)
const RESET_RECT=Rect2(24,915,240,34)
const CELL = 82.0
const LIMIT = 5.0
const COLORS = [Color("#48a5da"),Color("#ed7956"),Color("#67b89a"),Color("#e3c46b"),Color("#987ad2"),Color("#e58db7")]
const GEM_ART = [
	preload("res://assets/visual/water.webp"),
	preload("res://assets/visual/fire.webp"),
	preload("res://assets/visual/wood.webp"),
	preload("res://assets/visual/light.webp"),
	preload("res://assets/visual/dark.webp"),
	preload("res://assets/visual/heal.webp")
]
const HERO_ART = {
	"W001":preload("res://assets/visual/W001.jpg"),
	"F001":preload("res://assets/visual/F001.jpg"),
	"G001":preload("res://assets/visual/G001.jpg"),
	"L001":preload("res://assets/visual/L001.jpg"),
	"D001":preload("res://assets/visual/D001.jpg"),
	"W002":preload("res://assets/visual/W002.jpg"),
	"F002":preload("res://assets/visual/F002.jpg"),
	"G002":preload("res://assets/visual/G002.jpg"),
	"L002":preload("res://assets/visual/L002.jpg"),
	"D002":preload("res://assets/visual/D002.jpg"),
	"W003":preload("res://assets/visual/W003.jpg"),
	"F003":preload("res://assets/visual/F003.jpg"),
	"G003":preload("res://assets/visual/G003.jpg"),
	"L003":preload("res://assets/visual/L003.jpg"),
	"D003":preload("res://assets/visual/D003.jpg")
}
const ARENA_ART=preload("res://assets/visual/arena.jpg")
const ENEMY_ARTS=[preload("res://assets/visual/enemy.webp"),preload("res://assets/visual/enemy_wood.webp"),preload("res://assets/visual/enemy_boss.webp")]
const UI_FONT=preload("res://assets/visual/astral_ui.otf")
const GOLD=Color("#d9b97c")
const ELEMENT_NAMES=["水","火","木","光","暗","心"]
const BG = Color("#0c1729")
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
var status = "按住符石，自由拖曳"
var db_count = 0
const SWAP_SECONDS = 0.085
const MATCH_SECONDS = 0.19
var motions = {}
var drops = {}
var match_age = 0.0
var combo_age = 10.0
var touch_trail: Array[Vector2] = []
var time_clock = 0.0
var panel_cache: Dictionary = {}

func _ready() -> void:
	asset_panel.assets=custom_assets
	add_child(asset_panel)
	model.reset()
	if FileAccess.file_exists("res://data/cards.json"):
		var raw = JSON.parse_string(FileAccess.get_file_as_string("res://data/cards.json"))
		if raw is Dictionary and raw.has("cards") and raw.cards is Array:
			db_count = raw.cards.size()
			catalog_cards=raw.cards
			profile.setup(catalog_cards)
			if save_enabled:
				profile.load_progress()
			_load_team()
	default_sounds=SFX.build()
	music_player=AudioStreamPlayer.new()
	var music: AudioStreamOggVorbis=SFX.BATTLE_MUSIC.duplicate()
	music.loop=true
	music_player.stream=music
	music_player.volume_db=-19.0
	add_child(music_player)
	_sync_display()
	queue_redraw()

func _process(delta: float) -> void:
	time_clock += delta
	battle_age += delta
	match_age += delta
	combo_age += delta
	if not resolving and fx_mode=="heal" and time_clock-fx_start>0.32:
		fx_mode=""
	for i in motions.keys():
		if time_clock >= motions[i].start + motions[i].duration:
			motions.erase(i)
	for i in drops.keys():
		if time_clock >= drops[i].start + drops[i].duration:
			drops.erase(i)
	if selected>=0 and moved:
		elapsed += delta
		if elapsed>=battle.move_limit():
			_finish_drag()
	render_elapsed+=delta
	if selected>=0 or resolving or not motions.is_empty() or not drops.is_empty() or render_elapsed>=1.0/30.0:
		render_elapsed=0.0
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
	if sound_enabled and not SOUND_RECT.has_point(pos) and music_player!=null and not music_player.playing:
		music_player.play()
	if resolving or selected>=0 or asset_panel.opened:
		return
	if inventory_open:
		_inventory_press(pos)
		return
	if leader_open:
		if LEADER_CLOSE.has_point(pos):
			leader_open=false
			return
		for i in range(battle.team.size()):
			if _leader_option_rect(i).has_point(pos):
				if battle.set_leader(i):
					profile.leader_id=str(battle.team[i].id)
					_save_profile()
					_sync_display()
				return
		return
	if skill_index>=0:
		if SKILL_CLOSE.has_point(pos):
			skill_index=-1
		elif SKILL_CAST.has_point(pos):
			_activate_skill()
		return
	if SOUND_RECT.has_point(pos):
		sound_enabled=not sound_enabled
		if sound_enabled:
			if music_player!=null and not music_player.playing:
				music_player.play()
			play_asset_sound("pick")
		else:
			stop_asset_sounds()
		return
	if Rect2(398,12,118,37).has_point(pos):
		asset_panel.show_panel()
		return
	if INVENTORY_RECT.has_point(pos):
		inventory_open=true
		inventory_slot=0
		inventory_card=profile.team_ids[0]
		return
	if RESET_RECT.has_point(pos):
		model.reset()
		_load_team()
		rewarded_run=false
		floor_banner=""
		skill_index=-1
		skill_flash.clear()
		_sync_display()
		shown_damage=0
		fx_mode=""
		active_attacker=-1
		battle_age=10.0
		motions.clear()
		drops.clear()
		touch_trail.clear()
		combo=0
		counts=[0,0,0,0,0,0]
		total_score=0
		turns=0
		status="開始新挑戰"
		return
	if LEADER_RECT.has_point(pos):
		leader_open=true
		return
	if battle.outcome!="active":
		return
	for i in range(battle.team.size()):
		if Rect2(24+i*82,367,76,72).has_point(pos):
			skill_index=i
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

func _load_team() -> void:
	battle.setup(catalog_cards,profile.team_ids,Battle.ENCOUNTERS,profile.growth)
	battle.set_leader(profile.team_ids.find(profile.leader_id))

func _save_profile() -> void:
	if save_enabled:
		save_failed=not profile.save_progress()

func _inventory_team_rect(index: int) -> Rect2:
	return Rect2(24+index*82,102,76,77)

func _inventory_card_rect(index: int) -> Rect2:
	return Rect2(24+(index%3)*166,216+(index/3)*76,158,69)

func _can_equip() -> bool:
	return (not battle.encounter_started or battle.outcome!="active") and inventory_card in profile.owned and inventory_card!=profile.team_ids[inventory_slot]

func _inventory_press(pos: Vector2) -> void:
	if growth_open:
		_growth_press(pos)
		return
	if INVENTORY_GROWTH.has_point(pos):
		growth_open=true
		growth_confirm=false
		growth_notice=""
		return
	if INVENTORY_CLOSE.has_point(pos):
		inventory_open=false
		return
	if INVENTORY_EQUIP.has_point(pos):
		if _can_equip() and profile.equip(inventory_slot,inventory_card):
			if not battle.encounter_started and battle.outcome=="active":
				_load_team()
				_sync_display()
			_save_profile()
		return
	for i in range(profile.team_ids.size()):
		if _inventory_team_rect(i).has_point(pos):
			inventory_slot=i
			inventory_card=profile.team_ids[i]
			return
	for i in range(catalog_cards.size()):
		if _inventory_card_rect(i).has_point(pos):
			inventory_card=str(catalog_cards[i].id)
			return

func _growth_locked() -> bool:
	return battle.encounter_started and battle.outcome=="active"

func _growth_reason(evolution: bool) -> String:
	if _growth_locked():
		return "戰鬥中不可強化"
	return profile.evolution_reason(inventory_card) if evolution else profile.training_reason(inventory_card)

func _after_growth() -> void:
	if not battle.encounter_started and battle.outcome=="active":
		_load_team()
		_sync_display()
	_save_profile()

func _growth_press(pos: Vector2) -> void:
	if GROWTH_CLOSE.has_point(pos):
		growth_open=false
		growth_confirm=false
		return
	if GROWTH_TRAIN.has_point(pos):
		growth_confirm=false
		var reason=_growth_reason(false)
		if not reason.is_empty():
			growth_notice=reason
		elif profile.train(inventory_card):
			growth_notice="強化成功！經驗 +%d" % Profile.TRAIN_XP
			_after_growth()
		return
	if GROWTH_EVOLVE.has_point(pos):
		var reason=_growth_reason(true)
		if not reason.is_empty():
			growth_confirm=false
			growth_notice=reason
		elif not growth_confirm:
			growth_confirm=true
			growth_notice="再次點擊確認進化"
		elif profile.evolve(inventory_card):
			growth_confirm=false
			growth_notice="進化成功！星級提升"
			_after_growth()

func _draw_growth() -> void:
	if not growth_open:
		return
	var card: Dictionary=profile.catalog[inventory_card]
	var state: Dictionary=profile.state_for(inventory_card)
	var stats: Dictionary=profile.stats_for(inventory_card)
	var cap=profile.level_cap(inventory_card)
	var element=Battle.ELEMENTS.find(card.element)
	draw_rect(Rect2(0,0,540,960),Color(0.02,0.03,0.08,0.84))
	_panel(Rect2(42,211,456,552),Color("#172a42"),GOLD,12)
	_center_text("卡片成長",Vector2(270,251),25,GOLD)
	_crop_texture(_card_texture(inventory_card,element),Rect2(66,273,103,117))
	_text(str(card.name),188,302,23,GOLD)
	_text("Lv.%d / %d    %d★" % [state.level,cap,profile.rarity_for(inventory_card)],188,335,18)
	_text("已進化" if state.evolved else "未進化",188,365,15,Color("#90dfb6"))
	_center_text("生命 %d  攻擊 %d  回復 %d" % [stats.hp,stats.attack,stats.recovery],Vector2(270,420),18)
	var xp_max=Profile.xp_needed(state.level)
	_health_bar(Rect2(66,443,408,16),xp_max if state.level>=cap else int(state.xp),xp_max,Color("#a0bdf9"))
	_center_text("最高等級" if state.level>=cap else "經驗 %d / %d" % [state.xp,xp_max],Vector2(270,484),16)
	_center_text("金幣 %d" % profile.gold,Vector2(270,515),18,GOLD)
	var train_available=_growth_reason(false).is_empty()
	var evolve_available=_growth_reason(true).is_empty()
	_panel(GROWTH_TRAIN,Color("#285a65") if train_available else Color("#293143"),GOLD,7)
	_center_text("強化  +%d EXP / %d 金幣" % [Profile.TRAIN_XP,Profile.TRAIN_COST],GROWTH_TRAIN.get_center()+Vector2(0,6),18)
	_panel(GROWTH_EVOLVE,Color("#654d32") if evolve_available else Color("#293143"),GOLD,7)
	_center_text("確認進化（%d 金幣）" % Profile.EVOLVE_COST if growth_confirm else "進化  +1★ / %d 金幣" % Profile.EVOLVE_COST,GROWTH_EVOLVE.get_center()+Vector2(0,6),18)
	var note=growth_notice
	if note.is_empty():
		note="滿級進化：三圍提升 20%" if not state.evolved else "已完成進化"
	if _growth_locked():
		note="戰鬥中不可強化"
	if save_failed:
		note="存檔失敗：瀏覽器儲存受限"
	_center_text(note,Vector2(270,690),15,Color("#b8dceb"))
	_panel(GROWTH_CLOSE,Color("#294361"),GOLD,7)
	_center_text("返回背包",GROWTH_CLOSE.get_center()+Vector2(0,6),18)

func _card_texture(id: String, element: int) -> Texture2D:
	var tex=custom_assets.texture_for(id)
	if tex==null:
		tex=HERO_ART.get(id)
	if tex==null:
		tex=GEM_ART[element]
	return tex

func _draw_inventory() -> void:
	if not inventory_open:
		return
	draw_rect(Rect2(0,0,540,960),Color("#101d31"))
	_center_text("卡片背包與隊伍",Vector2(270,38),25,GOLD)
	_center_text("收藏 %d/%d    金幣 %d    通關 %d" % [profile.owned.size(),catalog_cards.size(),profile.gold,profile.clears],Vector2(270,72),17)
	_center_text("選擇隊伍位置，再選卡片" if not battle.encounter_started or battle.outcome!="active" else "戰鬥中不可更換隊伍",Vector2(270,95),13,Color("#b7cee7"))
	for i in range(profile.team_ids.size()):
		var rect=_inventory_team_rect(i)
		var card: Dictionary=profile.catalog[profile.team_ids[i]]
		var element=Battle.ELEMENTS.find(card.element)
		_panel(rect,Color("#23374e"),GOLD if i==inventory_slot else COLORS[element],5)
		_crop_texture(_card_texture(str(card.id),element),Rect2(rect.position+Vector2(3,3),Vector2(70,51)))
		draw_rect(Rect2(rect.position+Vector2(0,54),Vector2(76,23)),Color("#18273c"))
		_center_text("隊長" if card.id==profile.leader_id else str(i+1),rect.position+Vector2(38,71),14,GOLD)
	_center_text("卡片圖鑑",Vector2(270,207),18,GOLD)
	for i in range(catalog_cards.size()):
		var card: Dictionary=catalog_cards[i]
		var rect=_inventory_card_rect(i)
		var element=Battle.ELEMENTS.find(card.element)
		var owned_card=card.id in profile.owned
		_panel(rect,Color("#283c56") if owned_card else Color("#18243a"),GOLD if card.id==inventory_card else COLORS[element],6)
		_crop_texture(_card_texture(str(card.id),element),Rect2(rect.position+Vector2(4,4),Vector2(47,61)),Color.WHITE if owned_card else Color(0.4,0.4,0.4))
		_text(str(card.name),rect.position.x+55,rect.position.y+23,13)
		_text(ELEMENT_NAMES[element]+"屬  "+str(profile.rarity_for(str(card.id)))+"★",rect.position.x+55,rect.position.y+43,12,GOLD)
		_text(("Lv.%d" % profile.state_for(str(card.id)).level)+(" 隊伍" if card.id in profile.team_ids else "") if owned_card else "未取得",rect.position.x+55,rect.position.y+59,12,Color("#93dfbd") if owned_card else Color("#9bacc1"))
	var card: Dictionary=profile.catalog.get(inventory_card,{})
	_panel(Rect2(24,603,492,279),Color("#203149"),GOLD,8)
	if not card.is_empty():
		var stats: Dictionary=profile.stats_for(inventory_card)
		_text(str(card.name)+"  Lv."+str(profile.state_for(inventory_card).level),40,633,20,GOLD)
		_text("生命 %d   攻擊 %d   回復 %d" % [stats.hp,stats.attack,stats.recovery],40,661,17)
		_text("主動："+str(card.active_skill.name)+"  CD "+str(int(card.active_skill.cooldown_turns)),40,695,16,GOLD)
		var y=721
		for effect in card.active_skill.effects:
			_text(_skill_description(effect),40,y,15)
			y+=23
		_text("隊長："+str(card.leader_skill.name),40,789,16,GOLD)
		y=814
		for effect in card.leader_skill.effects:
			_text(_leader_description(effect),40,y,14)
			y+=21
		var note="存檔失敗：瀏覽器儲存受限" if save_failed else ("未取得：完成關卡可解鎖新卡" if not card.id in profile.owned else "已取得")
		_text(note,40,865,13,Color("#ffbb98") if save_failed else Color("#adddcc"))
		_panel(INVENTORY_GROWTH,Color("#285a65"),GOLD,5)
		_center_text("成長／強化",INVENTORY_GROWTH.get_center()+Vector2(0,5),15,GOLD)
	_panel(INVENTORY_CLOSE,Color("#294361"),GOLD,7)
	_center_text("返回戰鬥",INVENTORY_CLOSE.get_center()+Vector2(0,6),18)
	_panel(INVENTORY_EQUIP,Color("#285a65") if _can_equip() else Color("#293143"),GOLD if _can_equip() else Color("#66728a"),7)
	_center_text("編入隊伍" if battle.outcome=="active" else "下次挑戰生效",INVENTORY_EQUIP.get_center()+Vector2(0,6),18)
	_draw_growth()

func _leader_option_rect(i: int) -> Rect2:
	return Rect2(55+(i%2)*220,404+(i/2)*96,210,87)

func _leader_description(effect: Dictionary) -> String:
	var target=effect.get("target","team")
	var subject="全隊" if target is String and target=="team" else ELEMENT_NAMES[Battle.ELEMENTS.find(target.element)]+"屬"
	var stat="攻擊"
	match effect.type:
		"hp_multiplier": stat="生命"
		"recovery_multiplier": stat="回復"
	var desc="%s%s ×%s" % [subject,stat,str(effect.multiplier)]
	var condition: Dictionary=effect.get("condition",{})
	if condition.has("min_combo"):
		desc+=" · %d Combo" % int(condition.min_combo)
	elif condition.has("min_matched_orbs"):
		for element in condition.min_matched_orbs:
			desc+=" · %s%d顆" % [ELEMENT_NAMES[Battle.ORBS.find(element)],int(condition.min_matched_orbs[element])]
	elif condition.has("min_distinct_attack_elements"):
		desc+=" · %d屬攻擊" % int(condition.min_distinct_attack_elements)
	elif condition.has("max_hp_fraction"):
		desc+=" · 半血以下"
	return desc

func _draw_leader() -> void:
	if not leader_open or battle.team.is_empty():
		return
	draw_rect(Rect2(0,0,540,960),Color(0.02,0.03,0.08,0.82))
	_panel(Rect2(42,240,456,545),Color("#15243d"),GOLD,12)
	_center_text("隊長技能",Vector2(270,275),23,GOLD)
	_center_text("戰鬥開始後不可更換" if battle.encounter_started else "選擇隊長，獲得常駐加成",Vector2(270,304),16,Color("#bdd6f2"))
	var leader: Dictionary=battle.team[battle.leader_index]
	_center_text(str(leader.leader.get("name","—")),Vector2(270,339),25,GOLD)
	_center_text("生命 %d  /  回復 %d" % [battle.max_hp,battle.recovery],Vector2(270,378),18,Color("#9fefbd"))
	for i in range(battle.team.size()):
		var rect=_leader_option_rect(i)
		var card: Dictionary=battle.team[i]
		var chosen=i==battle.leader_index
		_panel(rect,Color("#294b50") if chosen else Color("#24344d"),GOLD if chosen else COLORS[card.element],7)
		_center_text(str(card.name),rect.position+Vector2(105,26),17,GOLD if chosen else Color.WHITE)
		var effects: Array=card.leader.get("effects",[])
		if not effects.is_empty():
			_center_text(_leader_description(effects[0]),rect.position+Vector2(105,52),15,Color("#bad5ed"))
		_center_text("現任隊長" if chosen else ("已鎖定" if battle.encounter_started else "設為隊長"),rect.position+Vector2(105,73),12,Color("#c9d6df"))
	_panel(LEADER_CLOSE,Color("#294361"),GOLD,7)
	_center_text("返回戰鬥",LEADER_CLOSE.get_center()+Vector2(0,7),20)

func _activate_skill() -> void:
	var i=skill_index
	var previous_enemy=battle.enemy_hp
	var result=battle.cast_skill(i,model)
	if result.is_empty():
		return
	skill_index=-1
	skill_flash=result.changed
	skill_flash_until=time_clock+0.6
	_sync_display()
	status=str(battle.team[i].skill.name)+"！"
	if result.heal>0:
		_start_fx("heal",result.heal)
		play_asset_sound("heal")
	if result.damage>0:
		resolving=true
		shown_enemy_hp=previous_enemy
		shown_damage=0
		active_attacker=i
		_start_fx("travel",int(result.damage))
		await get_tree().create_timer(0.14).timeout
		shown_enemy_hp=battle.enemy_hp
		shown_damage=int(result.damage)
		_start_fx("impact",int(result.damage))
		play_asset_sound("attack",1.0,battle.team[i].element)
		await get_tree().create_timer(0.24).timeout
		active_attacker=-1
		fx_mode=""
		await _finish_encounter()
		resolving=false
	queue_redraw()

func _skill_description(effect: Dictionary) -> String:
	match effect.type:
		"convert_orbs":
			return "%s符石 → %s符石（最多 %d 顆）" % [ELEMENT_NAMES[Battle.ORBS.find(effect.from)],ELEMENT_NAMES[Battle.ORBS.find(effect.to)],int(effect.count)]
		"heal":
			return "恢復隊伍最大生命的 %d%%" % roundi(float(effect.fraction)*100)
		"damage_reduction":
			return "%d 回合內受到傷害降低 %d%%" % [int(effect.turns),roundi(float(effect.fraction)*100)]
		"enemy_delay": return "敵方攻擊延遲 %d 回合" % int(effect.turns)
		"direct_damage": return "立即造成攻擊力 ×%s 傷害" % str(effect.multiplier)
		"attack_buff": return "%d 回合%s屬攻擊 ×%s" % [int(effect.turns),ELEMENT_NAMES[Battle.ELEMENTS.find(effect.target.element)],str(effect.multiplier)]
		"extend_move_time": return "%d 回合轉珠時間 +%s 秒" % [int(effect.turns),str(effect.seconds)]
		"extra_combo": return "%d 回合額外 %d Combo" % [int(effect.turns),int(effect.amount)]
		"extra_attack": return "%d 回合自身追擊 %d 次 ×%s" % [int(effect.turns),int(effect.hits),str(effect.multiplier)]
		"enemy_defense_reduction": return "%d 回合敵方受到傷害 +%d%%" % [int(effect.turns),roundi(float(effect.fraction)*100)]
	return "尚未開放"

func _draw_skill() -> void:
	if skill_index<0:
		return
	var card: Dictionary=battle.team[skill_index]
	var skill: Dictionary=card.skill
	draw_rect(Rect2(0,0,540,960),Color(0.02,0.03,0.08,0.73))
	_panel(Rect2(46,277,448,420),Color("#15243d"),GOLD,12)
	_center_text("主動技能",Vector2(270,310),16,GOLD)
	_center_text(str(card.name),Vector2(270,343),20)
	_center_text(str(skill.get("name","—")),Vector2(270,390),28,GOLD)
	var y=439
	for effect in skill.get("effects",[]):
		_center_text(_skill_description(effect),Vector2(270,y),18)
		y+=33
	_center_text("冷卻：%d 回合" % int(skill.get("cooldown_turns",0)),Vector2(270,500),17,Color("#a0b9d8"))
	var reason=battle.skill_reason(skill_index,model)
	var cd=battle.skill_cd[skill_index]
	var label="可以施放" if reason.is_empty() else reason
	if cd>0:
		label+="（%d）" % cd
	_center_text(label,Vector2(270,565),20,Color("#85e6b4") if reason.is_empty() else Color("#db9b87"))
	_panel(SKILL_CLOSE,Color("#24374f"),GOLD,7)
	_center_text("取消",SKILL_CLOSE.get_center()+Vector2(0,7),20)
	_panel(SKILL_CAST,Color("#285a65") if reason.is_empty() else Color("#293143"),GOLD if reason.is_empty() else Color("#66728a"),7)
	_center_text("施放",SKILL_CAST.get_center()+Vector2(0,7),20)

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
				status="移動符石，連成三顆"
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
		status="按住符石，自由拖曳"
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
	fx_mode=""
	skill_flash.clear()
	_sync_display()
	shown_damage=0
	combo=0
	counts=[0,0,0,0,0,0]
	turns+=1
	status="結算連擊中"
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
	combo=int(battle.last.get("effective_combo",combo))
	await _animate_combat()
	await _finish_encounter()
	resolving=false
	elapsed=0.0

func _finish_encounter() -> void:
	if battle.outcome=="floor_clear":
		floor_banner="第 %d 層通過" % (battle.floor_index+1)
		status=floor_banner
		await get_tree().create_timer(0.70).timeout
		battle.advance_floor()
		_sync_display()
		floor_banner="首領出現！" if battle.enemy.boss else "第 %d 層" % (battle.floor_index+1)
		await get_tree().create_timer(0.65).timeout
		floor_banner=""
	if battle.outcome=="won":
		play_asset_sound("victory")
	elif battle.outcome=="lost":
		play_asset_sound("defeat")
	battle_age=0.0
	if battle.outcome=="won":
		if not rewarded_run:
			rewarded_run=true
			var reward=profile.award_clear()
			_save_profile()
			status="通關！金幣 +100  EXP +120"
			if not reward.is_empty():
				status+="  新卡："+str(profile.catalog[reward].name)
		else:
			status="勝利！關卡全部通過"
	elif battle.outcome=="lost":
		status="戰敗！再次挑戰"
	else:
		status="準備下一回合" if combo>0 else "未消除符石，敵方回合推進"

func _sync_display() -> void:
	shown_enemy_hp=battle.enemy_hp
	shown_team_hp=battle.hp

func _start_fx(mode: String, value: int=0) -> void:
	fx_mode=mode
	fx_value=value
	fx_start=time_clock

func _animate_combat() -> void:
	var hits: Array=battle.last.get("member_hits",[])
	for i in range(hits.size()):
		var hit: int=hits[i]
		if hit<=0:
			continue
		active_attacker=i
		_start_fx("travel",hit)
		await get_tree().create_timer(0.14).timeout
		shown_damage+=hit
		shown_enemy_hp=maxi(0,shown_enemy_hp-hit)
		_start_fx("impact",hit)
		play_asset_sound("attack",1.0,battle.team[i].element)
		await get_tree().create_timer(0.24).timeout
	active_attacker=-1
	var healed: int=battle.last.get("heal",0)
	if healed>0:
		shown_team_hp=mini(battle.max_hp,shown_team_hp+healed)
		_start_fx("heal",healed)
		play_asset_sound("heal")
		await get_tree().create_timer(0.32).timeout
	var hurt: int=battle.last.get("received",0)
	if hurt>0:
		_start_fx("counter",hurt)
		await get_tree().create_timer(0.15).timeout
		shown_team_hp=maxi(0,shown_team_hp-hurt)
		_start_fx("hurt",hurt)
		play_asset_sound("hurt")
		await get_tree().create_timer(0.32).timeout
	if battle.last.get("enemy_skill",false):
		var corrupted: Array[int]=battle.apply_enemy_skill(model)
		if not corrupted.is_empty():
			skill_flash=corrupted
			skill_flash_until=time_clock+0.60
			floor_banner="侵蝕：心符石轉木"
			await get_tree().create_timer(0.60).timeout
			floor_banner=""
	if battle.last.get("newly_enraged",false):
		floor_banner="首領狂暴！"
		await get_tree().create_timer(0.55).timeout
		floor_banner=""
	fx_mode=""
	_sync_display()

func _draw_combat_fx() -> void:
	var age=maxf(0,time_clock-fx_start)
	var target=Vector2(270,223)
	if active_attacker>=0 and active_attacker<battle.team.size():
		var color: Color=COLORS[battle.team[active_attacker].element]
		var source=Vector2(62+active_attacker*82,398)
		if fx_mode=="travel":
			var t=clampf(age/0.14,0,1)
			var p=source.lerp(target,t)
			var tail=source.lerp(target,maxf(0,t-0.32))
			draw_line(tail,p,Color(color,0.48),12,true)
			draw_line(tail,p,color.lightened(0.45),4,true)
			draw_circle(p,11,color)
			draw_circle(p,5,Color.WHITE)
		elif fx_mode=="impact":
			var t=clampf(age/0.24,0,1)
			draw_circle(target,18+30*t,Color(color,0.16*(1-t)))
			draw_arc(target,12+65*t,0,TAU,48,Color(color,1-t),4,true)
			draw_arc(target,8+46*t,0,TAU,48,Color(Color.WHITE,0.75*(1-t)),2,true)
			draw_circle(target,12+12*t,Color(color.lightened(0.7),0.55*(1-t)))
			for j in range(12):
				var direction=Vector2.from_angle(TAU*j/12.0+active_attacker*0.4)
				draw_circle(target+direction*(14+70*t),4*(1-t)+1,Color(color.lightened(0.6),1-t))
				draw_line(target+direction*(12+42*t),target+direction*(25+65*t),Color(color.lightened(0.4),1-t),3,true)
			_center_text(str(fx_value),target+Vector2(2,-26-38*t),29,Color("#101729"))
			_center_text(str(fx_value),target+Vector2(0,-28-38*t),29,Color("#fff3bd"))
	elif fx_mode=="counter":
		var p=target.lerp(Vector2(270,442),clampf(age/0.15,0,1))
		draw_circle(p,17,Color("#ed7956"))
		draw_circle(p,8,Color("#fff3bd"))
	elif fx_mode=="heal" or fx_mode=="hurt":
		var color=Color("#83f6c6") if fx_mode=="heal" else Color("#ff807e")
		var t=clampf(age/0.32,0,1)
		draw_rect(Rect2(24,367,492,72),Color(color,0.12*(1-t)))
		_center_text(("+" if fx_mode=="heal" else "-")+str(fx_value),Vector2(270,365-20*t),25,color)
	if resolving and combo>1 and combo_age<0.35 and fx_mode=="":
		var color=Color("#ffe8a6")
		var pos=Vector2(270,164-20*combo_age)
		_center_text("%d COMBO" % combo,pos+Vector2(2,2),30,Color("#101729"))
		_center_text("%d COMBO" % combo,pos,30,color)

func _text(s: String, x: float, y: float, sz: int, col: Color=Color.WHITE) -> void:
	draw_string(UI_FONT,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)

func _center_text(s: String, center: Vector2, sz: int, col: Color=Color.WHITE) -> void:
	var width=UI_FONT.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	_text(s,center.x-width/2,center.y,sz,col)

func _panel(rect: Rect2, fill: Color, edge: Color=Color("#796348"), radius: int=9) -> void:
	var key=[fill,edge,radius]
	if not panel_cache.has(key):
		var style=StyleBoxFlat.new()
		style.bg_color=fill
		style.border_color=edge
		style.set_border_width_all(1)
		style.set_corner_radius_all(radius)
		panel_cache[key]=style
	draw_style_box(panel_cache[key],rect)

func _crop_texture(tex: Texture2D, rect: Rect2, tint: Color=Color.WHITE) -> void:
	var dim=tex.get_size()
	var aspect=rect.size.x/rect.size.y
	var source=dim
	if dim.x/dim.y>aspect:
		source.x=dim.y*aspect
	else:
		source.y=dim.x/aspect
	draw_texture_rect_region(tex,rect,Rect2((dim-source)/2,source),tint)

func _orb(center: Vector2, typ: int, r: float, bright: bool=false, squash: Vector2=Vector2.ONE) -> void:
	var tex: Texture2D=GEM_ART[typ]
	var size=tex.get_size()
	size*=r*2.0/maxf(size.x,size.y)
	size*=squash
	draw_circle(center+Vector2(0,4),r*0.76,Color(0.03,0.05,0.06,0.58))
	if bright:
		draw_circle(center,r*1.08,Color(COLORS[typ],0.24))
		draw_arc(center,r*1.08,0,TAU,48,GOLD,2.0,true)
	draw_texture_rect(tex,Rect2(center-size/2,size),false)
	if bright:
		draw_arc(center,r*0.98,0,TAU,48,Color(1,1,1,0.65),1.5,true)

func _draw() -> void:
	draw_rect(Rect2(0,0,540,960),BG)
	_draw_battle()
	_draw_combat_fx()
	if not floor_banner.is_empty():
		_panel(Rect2(116,179,308,66),Color("#17253e"),GOLD,7)
		_center_text(floor_banner,Vector2(270,222),23,GOLD)
	# The original board geometry and state machine are unchanged.
	_panel(Rect2(16,462,508,426),Color("#09141e"),Color("#bc9b64"),10)
	for i in range(model.cells.size()):
		var rect=Rect2(ORIGIN+Vector2(i%Board.W,(i/Board.W))*CELL+Vector2(2,2),Vector2(CELL-4,CELL-4))
		_panel(rect,Color("#22344a") if (i%Board.W+i/Board.W)%2==0 else Color("#19293b"),Color("#3b5365"),8)
	for i in range(model.cells.size()):
		if model.cells[i]<0 or i==selected:
			continue
		var pos = _orb_position(i)
		var radius = 36.0
		var squash=Vector2.ONE
		if drops.has(i):
			var motion: Dictionary=drops[i]
			var land=clampf((time_clock-motion.start)/motion.duration,0,1)
			if land>0.80:
				var bump=sin((land-0.8)*PI/0.2)
				squash=Vector2(1.0+0.12*bump,1.0-0.18*bump)
			else:
				squash=Vector2(0.96,1.06)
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
					draw_line(pos+v*(24.0+p*16.0),pos+v*(31.0+p*21.0),Color(COLORS[model.cells[i]].lightened(0.6),1.0-p),3.0,true)
					draw_circle(pos+v*(18+26*p),3.6*(1-p),Color(1,0.95,0.78,1-p))
		if radius>4.0:
			_orb(pos,model.cells[i],radius,flash.has(i),squash)
			if i in skill_flash and time_clock<skill_flash_until:
				draw_arc(pos,39,0,TAU,40,Color(GOLD,clampf((skill_flash_until-time_clock)/0.6,0,1)),3,true)
	if selected>=0:
		var marker = _center(selected)
		draw_arc(marker,37,0,TAU,40,Color(1,0.87,0.55,0.66),3,true)
		for j in range(1,touch_trail.size()):
			draw_line(touch_trail[j-1],touch_trail[j],Color(1,0.88,0.6,float(j)/touch_trail.size()*0.24),4,true)
		_orb(visual_pos,model.cells[selected],39,true)
	_center_text(status,Vector2(270,906),15,Color("#dce7fa"))
	_panel(RESET_RECT,Color("#203c49"),GOLD,7)
	_center_text("重新挑戰" if battle.outcome=="active" else "再次出發",RESET_RECT.get_center()+Vector2(0,6),16,GOLD)
	_panel(INVENTORY_RECT,Color("#203c49"),GOLD,7)
	_center_text("背包 %d/15" % profile.owned.size(),INVENTORY_RECT.get_center()+Vector2(0,6),16,GOLD)
	_draw_skill()
	_draw_leader()
	_draw_inventory()

func _health_bar(rect: Rect2, value: int, maximum: int, color: Color) -> void:
	_panel(rect,Color("#101613"),Color("#5d6a58"),3)
	var inner=rect.grow(-2)
	inner.size.x*=clampf(float(value)/maxi(1,maximum),0,1)
	if inner.size.x>0:
		draw_rect(inner,color)
		draw_rect(Rect2(inner.position,Vector2(inner.size.x,2)),color.lightened(0.32))

func _draw_battle() -> void:
	# Distinct project-specific fantasy presentation over the original battle model.
	draw_rect(Rect2(0,0,540,62),Color("#111e33"))
	_text("星痕祕境",24,34,27,GOLD)
	_text("ASTRAL RELICS",150,33,11,Color("#b7cee7"))
	_text("V"+str(ProjectSettings.get_setting("application/config/version","1.0.0")),271,33,11,Color("#e6cc92"))
	_panel(SOUND_RECT,Color("#223652"),GOLD,7)
	_center_text("音效開" if sound_enabled else "音效關",SOUND_RECT.get_center()+Vector2(0,5),11,GOLD)
	_panel(Rect2(398,12,118,37),Color("#223652"),GOLD,7)
	_center_text("素材："+("開" if custom_assets.enabled else "關"),Vector2(457,36),14)
	draw_line(Vector2(18,56),Vector2(522,56),Color("#736a5a"),2,true)
	_crop_texture(ARENA_ART,Rect2(16,62,508,276))
	draw_rect(Rect2(16,62,508,276),Color(0.025,0.055,0.12,0.12))
	draw_rect(Rect2(16,62,508,276),Color("#67788a"),false,2)
	# Stage labels float over the painted scene; the full-body enemy has room to breathe.
	_panel(Rect2(28,73,142,48),Color(0.045,0.09,0.17,0.85),Color("#8690a8"),5)
	_text("灰岩之境 %d/%d" % [battle.floor_index+1,battle.encounters.size()],39,92,14,GOLD)
	_text("第 %d 回合" % (turns+1),39,112,13,Color("#c0d7ef"))
	_panel(Rect2(370,73,134,51),Color(0.045,0.09,0.17,0.89),Color("#a78e71"),6)
	_text("敵方攻擊倒數",382,93,12,Color("#e4c593"))
	_center_text(str(battle.cooldown) if battle.outcome=="active" else "—",Vector2(436,116),24,Color("#ffcf9c"))
	var sprite: Texture2D=ENEMY_ARTS[clampi(battle.floor_index,0,ENEMY_ARTS.size()-1)]
	var enemy_dim=sprite.get_size()
	var available=Vector2(304,232) if not battle.enemy.boss else Vector2(330,243)
	var enemy_scale=minf(available.x/enemy_dim.x,available.y/enemy_dim.y)
	var enemy_size=enemy_dim*enemy_scale
	var bounce=sin(time_clock*2.2)*1.5
	var enemy_pos=Vector2(270-enemy_size.x/2,322-enemy_size.y+bounce)
	var tint=Color("#ffc3ca") if battle.enraged else Color.WHITE
	if fx_mode=="impact" and time_clock-fx_start<0.15:
		var impact=1.0-clampf((time_clock-fx_start)/0.15,0,1)
		enemy_pos.x+=sin(impact*36.0)*7.0*impact
		tint=Color(1.18+0.20*impact,1.13+0.15*impact,1.10)
	if shown_enemy_hp==0:
		tint.a=0.30
	draw_set_transform(Vector2(270,320),0,Vector2(1,0.23))
	draw_circle(Vector2.ZERO,76,Color(0.02,0.025,0.06,0.48))
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	draw_texture_rect(sprite,Rect2(enemy_pos,enemy_size),false,tint)
	# Combo label uses its own left-hand panel, independent of the gem board.
	_panel(Rect2(28,226,90,80),Color(0.045,0.09,0.17,0.84),Color("#8493a8"),8)
	_text("連擊",41,247,14,GOLD)
	var pulse_size=38+roundi(9.0*maxf(0.0,1.0-combo_age*5.0))
	_center_text(str(combo),Vector2(73,289),pulse_size,Color("#ffe7ae"))
	_panel(Rect2(422,226,90,80),Color(0.045,0.09,0.17,0.84),Color("#8493a8"),8)
	_center_text("傷害",Vector2(467,247),14,Color("#bcd7f5"))
	_center_text(str(shown_damage),Vector2(467,284),23,Color("#ffe4a7"))
	# Enemy bar + name, over a separate information strip.
	_panel(Rect2(16,335,508,26),Color("#101e32"),Color("#7b8797"),4)
	_text(str(battle.enemy.name),25,353,13,GOLD)
	_health_bar(Rect2(128,341,236,13),shown_enemy_hp,int(battle.enemy.hp),COLORS[int(battle.enemy.element)])
	_text("%d / %d" % [shown_enemy_hp,int(battle.enemy.hp)],376,353,13,Color("#e0e7fa"))
	_panel(Rect2(370,129,134,60),Color("#253148"),COLORS[int(battle.enemy.element)],6)
	_center_text(ELEMENT_NAMES[int(battle.enemy.element)]+"屬"+(" BOSS" if battle.enemy.boss else ""),Vector2(437,149),13,GOLD)
	var special="普通攻擊"
	match battle.enemy.skill:
		"corrupt": special="反擊侵蝕心符石"
		"enrage": special="狂暴：攻擊 ×1.5" if battle.enraged else "半血後狂暴"
	_center_text(special,Vector2(437,175),13,Color("#f7c1b5") if battle.enraged else Color("#b9d7e8"))
	# Six original, face-focused portraits with element markers and independent damage values.
	for i in range(battle.team.size()):
		var card: Dictionary=battle.team[i]
		var typ: int=card.element
		var x=24+i*82
		var rect=Rect2(x,367,76,72)
		var tex=_card_texture(str(card.id),typ)
		_panel(rect,Color("#152540"),COLORS[typ],5)
		if tex!=null:
			_crop_texture(tex,rect.grow(-3))
		draw_rect(rect,Color(COLORS[typ],0.85),false,2)
		var hits: Array=battle.last.get("member_hits",[])
		var hit: int=hits[i] if i<hits.size() else 0
		if active_attacker==i:
			draw_rect(rect.grow(-1),GOLD,false,3)
			var bonuses: Array=battle.last.get("leader_multipliers",[])
			if i<bonuses.size() and bonuses[i]>1.0:
				_center_text("×"+str(bonuses[i]),Vector2(x+48,416),13,GOLD)
		_panel(Rect2(x+2,369,19,20),Color("#0d1829"),COLORS[typ],4)
		_center_text(ELEMENT_NAMES[typ],Vector2(x+12,384),13)
		if i==battle.leader_index:
			_panel(Rect2(x+2,391,19,20),Color("#775d31"),GOLD,4)
			_center_text("L",Vector2(x+12,406),12,GOLD)
		var cd: int=battle.skill_cd[i]
		_panel(Rect2(x+38,369,36,20),Color("#28624f") if cd==0 else Color("#263148"),GOLD if cd==0 else Color("#67768a"),4)
		_center_text("OK" if cd==0 else str(cd),Vector2(x+56,384),12)
		draw_rect(Rect2(x+3,421,70,15),Color(0.02,0.05,0.12,0.84))
		_center_text(str(hit) if hit>0 and (not resolving or active_attacker==i) else str(card.name),Vector2(x+38,433),10,Color("#f6eacf"))
	if not battle.team.is_empty():
		_panel(LEADER_RECT,Color("#203a4b"),GOLD,7)
		_center_text("隊長技能",Vector2(99,148),13,GOLD)
		_center_text(str(battle.team[battle.leader_index].leader.get("name","—")),Vector2(99,169),14)
	if battle.shield_turns>0:
		_panel(Rect2(28,187,142,28),Color("#244e65"),Color("#82d0ee"),5)
		_center_text("屏障 %d" % battle.shield_turns,Vector2(99,207),14)
	_text("隊伍生命",24,457,12,Color("#d4e9fc"))
	_health_bar(Rect2(101,445,267,13),shown_team_hp,battle.max_hp,Color("#6ac9a9"))
	_text("%d/%d" % [shown_team_hp,battle.max_hp],379,457,13)
	draw_rect(Rect2(24,461,492,4),Color("#354256"))
	var remaining=clampf(1.0-elapsed/battle.move_limit(),0,1)
	draw_rect(Rect2(24,461,492*remaining,4),GOLD.lerp(Color("#ea645f"),1.0-remaining))

func play_asset_sound(event: String, pitch: float=1.0, element: int=-1) -> void:
	if not sound_enabled:
		return
	var stream=custom_assets.sound_for(event)
	if stream==null:
		var key=event if element<0 else "%s_%d" % [event,element]
		stream=default_sounds.get(key,default_sounds.get(event))
	if stream==null:
		return
	if not sound_players.has(event):
		var player=AudioStreamPlayer.new()
		player.volume_db=-16.0 if event in ["pick","swap","drop"] else -9.0
		add_child(player)
		sound_players[event]=player
	var player: AudioStreamPlayer=sound_players[event]
	player.stream=stream
	player.pitch_scale=pitch
	player.play()

func stop_asset_sounds() -> void:
	if music_player!=null:
		music_player.stop()
	for player in sound_players.values():
		player.stop()
		player.stream=null
