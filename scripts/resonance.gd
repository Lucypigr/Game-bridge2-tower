extends RefCounted
# Rules are independent of card definitions; only one selected ID is active.
const ELEMENTS=["water","fire","wood","light","dark"]
const ELEMENT_NAMES=["水","火","木","光","暗"]
const RACES={"god":"神族","demon":"魔族","dragon":"龍族","construct":"機械族","beast":"獸族","human":"人類","spirit":"精靈"}
const RULES=[
	{"id":"element","name":"元素同調","require":{"same_element":6},"description":"心符石兼具同隊屬性 50% 攻擊，不計實際消除。","effects":[{"type":"leader_orb_echo","source_orb":"heal","element":"team_element","fraction":0.5}]},
	{"id":"rainbow","name":"五曜共鳴","require":{"distinct_elements":5},"description":"同回合實際消除至少四種攻擊符石，全隊攻擊 +25%。","effects":[{"type":"attack","condition":{"min_distinct_matched_elements":4},"multiplier":1.25}]},
	{"id":"divine","name":"神聖契約","require":{"race":"god","count":6},"description":"進入關卡及每個新樓層，全隊技能冷卻 -1（最低 0）。","effects":[{"type":"entry_recharge","amount":1}]},
	{"id":"demon","name":"魔血狂潮","require":{"race":"demon","count":6},"description":"傷害結算時生命低於 50%，全隊攻擊 +40%。","effects":[{"type":"attack","condition":{"below_hp_fraction":0.5},"multiplier":1.4}]},
	{"id":"dragon","name":"龍魂守護","require":{"race":"dragon","count":6},"description":"全隊最大生命 +20%。","effects":[{"type":"hp","multiplier":1.2}]},
	{"id":"machine","name":"機械同步","require":{"race":"construct","count":6},"description":"每場挑戰首次成功施放主動技能，具有蓄能能力的機械各蓄 1，遵守原上限。","effects":[{"type":"first_cast_energy","race":"construct","amount":1}]},
	{"id":"beast","name":"群獸狩獵","require":{"race":"beast","count":6},"description":"自然消除兩組自身屬性符石，該角色追加一次 35% 普攻傷害。","effects":[{"type":"followup","own_groups":2,"fraction":0.35}]},
	{"id":"tide","name":"雙海潮汐","require":{"ids":["CE01","ME01"],"names":["瑪納南","恩基"]},"description":"實際消除至少兩組水符石，水屬角色攻擊 +30%。","effects":[{"type":"attack","target":{"element":"water"},"condition":{"min_groups":{"water":2}},"multiplier":1.3}]},
	{"id":"forest","name":"森之契約","require":{"ids":["CE03","ME03"],"names":["瑟努諾斯","寧胡爾薩格"]},"description":"同回合實際消除木及心符石，本回合護盾吸收最多最大生命 10% 的敵方攻擊。","effects":[{"type":"turn_guard","condition":{"min_groups":{"wood":1,"heal":1}},"fraction":0.1}]},
	{"id":"circuit","name":"雙機連線","require":{"ids":["MC01","MC04"],"names":["深藍機兵","天穹機神"]},"description":"每場挑戰首次成功施放其中一人技能，另一人冷卻 -2（最低 0）。","effects":[{"type":"first_pair_recharge","ids":["MC01","MC04"],"amount":2}]},
	{"id":"hunt","name":"雙獸獵影","require":{"ids":["WB01","WB04"],"names":["霜海白狼","聖翼獅鷲"]},"description":"五個自然 Combo 時，兩名有有效普攻的指定角色各追加一次 40% 普攻傷害。","effects":[{"type":"followup","target":{"ids":["WB01","WB04"]},"condition":{"min_natural_combo":5},"fraction":0.4}]}
]

static func get_rule(id: String) -> Dictionary:
	for rule in RULES:
		if rule.id==id:
			return rule
	return {}

static func element_of(card: Dictionary) -> String:
	var e=card.get("element","")
	return ELEMENTS[int(e)] if e is int and e>=0 and e<5 else str(e)

static func composition(members: Array) -> Dictionary:
	var elements={}
	var races={}
	var ids=[]
	for card in members:
		var e=element_of(card)
		var race=str(card.get("race",""))
		elements[e]=int(elements.get(e,0))+1
		races[race]=int(races.get(race,0))+1
		ids.append(str(card.get("id","")))
	return {"elements":elements,"races":races,"ids":ids}

static func requirement(rule: Dictionary) -> String:
	var req: Dictionary=rule.require
	if req.has("same_element"):
		return "六名同屬性隊員"
	if req.has("distinct_elements"):
		return "隊伍包含五種屬性"
	if req.has("race"):
		return "六名"+str(RACES.get(req.race,req.race))
	return "、".join(req.get("names",[]))+" 共同上陣"

static func missing(rule: Dictionary, members: Array) -> String:
	if members.size()!=6:
		return "需要六名角色"
	var c=composition(members)
	if c.ids.size()!=6 or c.ids.any(func(id): return c.ids.count(id)>1):
		return "隊員不可重複"
	var req: Dictionary=rule.require
	if req.has("same_element"):
		var greatest=0
		for count in c.elements.values():
			greatest=maxi(greatest,int(count))
		if greatest<int(req.same_element):
			return "同屬性 %d/%d 人" % [greatest,int(req.same_element)]
	elif req.has("distinct_elements"):
		if c.elements.size()<int(req.distinct_elements):
			return "不同屬性 %d/%d 種" % [c.elements.size(),int(req.distinct_elements)]
	elif req.has("race"):
		var n=int(c.races.get(req.race,0))
		if n<int(req.count):
			return "%s %d/%d 人" % [RACES.get(req.race,req.race),n,int(req.count)]
	elif req.has("ids"):
		var absent=[]
		for i in range(req.ids.size()):
			if not req.ids[i] in c.ids:
				absent.append(req.names[i])
		if not absent.is_empty():
			return "欠缺 "+"、".join(absent)
	return ""

static func eligible(id: String, members: Array) -> bool:
	var rule=get_rule(id)
	return not rule.is_empty() and missing(rule,members).is_empty()

static func effects(id: String,members: Array) -> Array:
	if not eligible(id,members):
		return []
	var result=get_rule(id).effects.duplicate(true)
	for effect in result:
		if effect.get("element","")=="team_element":
			effect.element=element_of(members[0])
	return result
