extends RefCounted
const Law=preload("res://scripts/law.gd")
const Board=preload("res://scripts/board.gd")
static var cache: Array=[]
static func all() -> Array:
	if cache.is_empty():
		cache=JSON.parse_string(FileAccess.get_file_as_string("res://data/adventure.json")).stages
		cache.append_array(JSON.parse_string(FileAccess.get_file_as_string("res://data/awakening.json")).stages)
	return cache

static func get_stage(id: String) -> Dictionary:
	for stage in all():
		if stage.id==id:
			return stage
	return {}

static func by_category(category: String) -> Array:
	return all().filter(func(stage): return stage.category==category)

static func guard_label(guard: Dictionary) -> String:
	var v=int(guard.get("value",0))
	var colors=["水","火","木","光","暗","心"]
	match str(guard.type):
		"natural": return "自然連擊 ≥%d" % v
		"total_combo": return "有效 Combo ≥%d" % v
		"elements": return "實消"+"／".join(g_colors(guard.elements))+"符石"
		"enhanced_element": return "實消%d粒%s強化珠" % [v,colors[int(guard.element)]]
		"damage_element": return "指定%s屬傷害" % colors[v]
		"direct_resist": return "主動直傷抗性 %d%%" % roundi((1-float(guard.get("reduction",0.2)))*100)
		"first_turn": return "首次有效消珠 · "+guard_label(guard.condition)
		"first": return "首批連擊 ≥%d" % v
		"element": return "實消%s符石" % colors[v]
		"first_element": return "首批消%s符石" % colors[v]
		"colors": return "實消%d種攻擊屬性" % v
		"enhanced": return "實消%d顆強化珠" % v
		"forbid": return "首批禁消%s符石" % colors[v]
		"first_exact": return "首批恰好 %d Combo" % v
		"first_count": return "首批恰好%d粒%s符石" % [v,colors[int(guard.element)]]
		"line": return "首批%s符石%s連續%d粒" % [colors[int(guard.element)],"橫列" if guard.axis=="horizontal" else "直列",v]
		"race":
			var r=Board.RACES.find(guard.get("race",""))
			return "%s實消%d粒%s族印記" % ["首批" if guard.get("first",false) else "全回合",v,Board.RACE_NAMES[r] if r>0 else "任一"]
		"star": return "首批消除星光地格"
		"alternate": return "交替法印："+ "／".join(guard.options.map(func(g): return guard_label(g)))
	return ""

static func g_colors(elements: Array) -> Array:
	return elements.map(func(e):return ["水","火","木","光","暗","心"][int(e)])

static func enemy_labels(enemy: Dictionary) -> Array:
	var labels=[]
	if enemy.has("natural_guard"): labels.append("自然連擊 ≥%d" % int(enemy.natural_guard))
	if enemy.has("element_guard"): labels.append(["水","火","木","光","暗"][int(enemy.element_guard)]+"屬實消攻擊")
	if enemy.get("skill","")=="combo_guard": labels.append("4 Combo 盾")
	if enemy.get("skill","") in ["corrupt","shift"]: labels.append("心符石轉化")
	for guard in enemy.get("guards",[]):
		if guard.type=="first_turn" and int(enemy.get("valid_turns",0))>0: continue
		if guard.type=="alternate" and enemy.has("law_turn"):
			labels.append("交替法印 · "+guard_label(guard.options[int(enemy.law_turn)%guard.options.size()]))
		else:
			var label=guard_label(guard)
			if guard.has("reduction") and guard.type!="direct_resist": label+=" · 未解%d%%" % roundi(float(guard.reduction)*100)
			labels.append(label)
	if int(enemy.get("defense",0))>0: labels.append("防禦 %d" % int(enemy.defense))
	if int(enemy.get("entry_cd",0))>0: labels.append("進場 CD +%d" % int(enemy.entry_cd))
	if int(enemy.get("skill_limit",0))>0: labels.append("每回合技能限%d次" % int(enemy.skill_limit))
	var mark=int(enemy.get("hazard",0))
	if mark>0: labels.append(["","強化珠","鎖定珠","冰凍珠","燃燒珠"][mark])
	if enemy.get("skill","")=="enrage": labels.append("半血狂暴")
	if enemy.get("skill","")=="drain": labels.append("反擊回復")
	if enemy.get("phases",[]).size()>0: labels.append("%d階段首領" % (enemy.phases.size()+1))
	return labels

static func stage_labels(stage: Dictionary) -> Array:
	var labels=[]
	for floor in stage.floors:
		for unit in [floor]+floor.get("allies",[])+floor.get("phases",[]):
			for label in enemy_labels(unit):
				if not label in labels: labels.append(label)
		if floor.get("allies",[]).size()>0 and not "雙敵人" in labels: labels.append("雙敵人")
	return labels

static func drops(stage: Dictionary) -> Dictionary:
	var total={"gold":0,"xp":0}
	for floor in stage.floors:
		for unit in [floor]+floor.get("allies",[]):
			total.gold+=int(unit.get("drop",{}).get("gold",0))
			total.xp+=int(unit.get("drop",{}).get("xp",0))
	return total

static func objective_label(obj: Dictionary) -> String:
	match str(obj.type):
		"turns": return "%d回合內通關" % int(obj.value)
		"hp": return "通關生命 ≥%d%%" % roundi(float(obj.value)*100)
		"combo": return "達成%d自然Combo" % int(obj.value)
	return ""

static func achieved(obj: Dictionary, result: Dictionary) -> bool:
	match str(obj.type):
		"turns": return int(result.get("turns",999999))<=int(obj.value)
		"hp": return float(result.get("hp_fraction",0))>=float(obj.value)
		"combo": return int(result.get("max_combo",0))>=int(obj.value)
	return false

static func requirements_met(stage: Dictionary, clears: Dictionary) -> bool:
	if stage.requires!="" and not clears.has(stage.requires): return false
	for id in stage.get("requires_extra",[]):
		if not clears.has(id): return false
	return true

static func missing_requirements(stage: Dictionary, clears: Dictionary) -> String:
	var ids=[]
	if stage.requires!="" and not clears.has(stage.requires): ids.append(stage.requires)
	for id in stage.get("requires_extra",[]):
		if not clears.has(id): ids.append(id)
	var names=[]
	for id in ids: names.append(get_stage(id).name)
	return "、".join(names)
