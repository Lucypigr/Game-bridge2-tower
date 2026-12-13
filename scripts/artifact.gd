extends RefCounted
const CAP=10
static var data: Array=[]
static func all() -> Array:
	if data.is_empty(): data=JSON.parse_string(FileAccess.get_file_as_string("res://data/artifacts.json")).artifacts
	return data
static func get_rule(id: String) -> Dictionary:
	for rule in all():
		if rule.id==id: return rule.duplicate(true)
	return {}
static func earned(stage_clears: Dictionary,adventure_clears: Dictionary) -> Array[String]:
	var ids: Array[String]=[]
	for rule in all():
		if (stage_clears if ":" in rule.unlock else adventure_clears).get(rule.unlock,false): ids.append(rule.id)
	return ids
static func unlock_label(rule: Dictionary) -> String:
	if rule.unlock=="M04": return "完成主線第一章"
	if ":" in rule.unlock:
		return ["水","火","木","光","暗"][["water","fire","wood","light","dark"].find(rule.unlock.split(":")[0])]+"屬試煉地獄級首通"
	return {"X01":"深淵之王","X02":"元素審判","X03":"時序崩壞","X04":"星界禁域","X05":"虛空神座"}.get(rule.unlock,"")+"首通"
