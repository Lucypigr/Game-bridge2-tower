extends RefCounted
# Visual routing only; no gameplay/configuration data is rewritten.
const SCENES={
	"forest":"res://assets/visual/v121/scenery/forest.jpg",
	"ruins":"res://assets/visual/v121/scenery/ruins.jpg",
	"wood":"res://assets/visual/stages/wood.jpg",
	"fire":"res://assets/visual/stages/fire.jpg",
	"water":"res://assets/visual/stages/water.jpg",
	"light":"res://assets/visual/stages/light.jpg",
	"dark":"res://assets/visual/stages/dark.jpg",
	"astral":"res://assets/visual/arena.jpg",
	"legacy":"res://assets/visual/stages/wood.jpg"
}
static var scenery_cache: Dictionary={}
static var battle_cache: Dictionary={}
static func background(key: String) -> Texture2D:
	if not SCENES.has(key): key="astral"
	if not scenery_cache.has(key):
		if scenery_cache.size()>=4: scenery_cache.erase(scenery_cache.keys()[0])
		scenery_cache[key]=load(SCENES[key])
	return scenery_cache[key]
static func stage(data: Dictionary) -> Texture2D:
	var id=str(data.get("id",""))
	var default_keys=["water","fire","wood","light","dark"]
	var key: String=default_keys[clampi(int(data.get("background",0)),0,4)]
	if id in ["M01","M02"]: key="forest" if id=="M01" else "wood"
	elif id in ["M03","M05","M07","M08"]: key="ruins"
	elif id in ["M13","M15"]: key="astral"
	return background(key)
static func battle_art(id: String, fallback: Texture2D) -> Texture2D:
	var path="res://assets/visual/v121/battle/"+id+".webp"
	if not ResourceLoader.exists(path): return fallback
	if not battle_cache.has(id):
		if battle_cache.size()>=4: battle_cache.erase(battle_cache.keys()[0])
		battle_cache[id]=load(path)
	return battle_cache[id]
