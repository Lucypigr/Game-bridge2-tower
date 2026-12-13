extends RefCounted
const ROOT="res://assets/visual/fantasy120/"
const PATCHES={"panel_stone_ornate":[24,24,24,24],"panel_iron_dark":[20,20,20,20],"panel_recessed_well":[14,14,14,14],"btn_primary_normal":[12,9,12,9],"btn_primary_hover":[12,9,12,9],"btn_crimson_normal":[12,9,12,9],"tab_active":[9,8,9,4],"slot_normal":[9,9,9,9]}
static var textures: Dictionary={}
static var styles: Dictionary={}
static func tex(name: String) -> Texture2D:
	if not textures.has(name):
		var file=ROOT+name+(".svg" if name in ["castle","crossed-swords","gears","gems","leaf-swirl","magic-shield","moon","open-book","sun","fire-shield"] else ".png")
		textures[name]=load(file)
	return textures[name]
static func style(name: String, tint: Color=Color.WHITE) -> StyleBoxTexture:
	var key=[name,tint]
	if not styles.has(key):
		var box=StyleBoxTexture.new()
		box.texture=tex(name)
		var m=PATCHES[name]
		box.texture_margin_left=m[0]
		box.texture_margin_top=m[1]
		box.texture_margin_right=m[2]
		box.texture_margin_bottom=m[3]
		box.modulate_color=tint
		styles[key]=box
	return styles[key]
static func rarity(stars: int, black: bool=false) -> String:
	return "rarity_legendary" if black or stars>=7 else ("rarity_epic" if stars>=6 else ("rarity_rare" if stars>=5 else "rarity_common"))
