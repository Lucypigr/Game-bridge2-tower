extends RefCounted

const STARTERS=["W001","F001","G001","L001","D001","W002"]
const SAVE_PATH="user://astral_relics_profile.json"
# The repository Pages releases share an origin even when their paths change.
const WEB_KEY="astral-relics-game-bridge2-profile-v1"
var catalog: Dictionary={}
var owned: Array[String]=[]
var team_ids: Array[String]=[]
var leader_id="W001"
var gold=0
var clears=0

func setup(cards: Array) -> void:
	catalog.clear()
	for card in cards:
		catalog[str(card.id)]=card
	owned.assign(STARTERS)
	team_ids.assign(STARTERS)
	leader_id=team_ids[0]
	gold=0
	clears=0

func snapshot() -> Dictionary:
	return {"version":1,"owned":owned.duplicate(),"team":team_ids.duplicate(),"leader":leader_id,"gold":gold,"clears":clears}

func restore(raw) -> bool:
	if not raw is Dictionary or raw.get("version",0)!=1:
		return false
	if not raw.get("owned") is Array or not raw.get("team") is Array:
		return false
	var new_owned: Array[String]=[]
	for id in raw.owned:
		if not id is String or not catalog.has(id) or id in new_owned:
			return false
		new_owned.append(id)
	for id in STARTERS:
		if not id in new_owned:
			return false
	var new_team: Array[String]=[]
	for id in raw.team:
		if not id is String or not id in new_owned or id in new_team:
			return false
		new_team.append(id)
	var new_leader=raw.get("leader","")
	if new_team.size()!=6 or not new_leader is String or not new_leader in new_team:
		return false
	var money=raw.get("gold",0)
	var wins=raw.get("clears",0)
	if not (money is int or money is float) or not (wins is int or wins is float):
		return false
	if money<0 or wins<0 or money>1000000000 or wins>10000000:
		return false
	owned.assign(new_owned)
	team_ids.assign(new_team)
	leader_id=new_leader
	gold=int(money)
	clears=int(wins)
	return true

func equip(slot: int, id: String) -> bool:
	if slot<0 or slot>=team_ids.size() or not id in owned:
		return false
	var previous=team_ids[slot]
	if previous==id:
		return false
	var existing=team_ids.find(id)
	if existing>=0:
		team_ids[existing]=previous
	else:
		if leader_id==previous:
			leader_id=id
	team_ids[slot]=id
	return true

func award_clear() -> String:
	clears+=1
	gold+=100
	for id in catalog:
		if not id in owned:
			owned.append(id)
			return id
	return ""

func load_progress(path: String=SAVE_PATH) -> bool:
	var contents=""
	if OS.has_feature("web") and path==SAVE_PATH:
		var result=JavaScriptBridge.eval("try { localStorage.getItem("+JSON.stringify(WEB_KEY)+") || '' } catch(e) { '' }",true)
		if result is String:
			contents=result
	elif FileAccess.file_exists(path):
		contents=FileAccess.get_file_as_string(path)
	if contents.is_empty():
		return false
	return restore(JSON.parse_string(contents))

func save_progress(path: String=SAVE_PATH) -> bool:
	var contents=JSON.stringify(snapshot())
	if OS.has_feature("web") and path==SAVE_PATH:
		return JavaScriptBridge.eval("try { localStorage.setItem("+JSON.stringify(WEB_KEY)+","+JSON.stringify(contents)+"); true } catch(e) { false }",true)==true
	var file=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if file==null:
		return false
	file.store_string(contents)
	file.close()
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path))==OK
