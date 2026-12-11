extends RefCounted

const IDS = ["W001","F001","G001","L001","D001","W002"]
const EVENTS = ["pick","swap","match","drop","attack","heal","hurt","victory","defeat"]
const MAX_BYTES = 2 * 1024 * 1024
const MAX_JSON = 12 * 1024 * 1024
var enabled = false
var portraits: Dictionary = {}
var icons: Dictionary = {}
var skill_icons: Dictionary = {}
var names: Dictionary = {}
var sounds: Dictionary = {}

func clear() -> void:
	enabled=false
	portraits.clear()
	icons.clear()
	skill_icons.clear()
	names.clear()
	sounds.clear()

func _texture(format: String, bytes: PackedByteArray) -> ImageTexture:
	if bytes.is_empty() or bytes.size()>MAX_BYTES:
		return null
	var image=Image.new()
	var err=ERR_INVALID_DATA
	match format.to_lower():
		"png": err=image.load_png_from_buffer(bytes)
		"jpg","jpeg": err=image.load_jpg_from_buffer(bytes)
		"webp": err=image.load_webp_from_buffer(bytes)
	if err!=OK or image.is_empty() or image.get_width()>4096 or image.get_height()>4096:
		return null
	var longest=maxi(image.get_width(),image.get_height())
	if longest>512:
		image.resize(maxi(1,roundi(image.get_width()*512.0/longest)),maxi(1,roundi(image.get_height()*512.0/longest)),Image.INTERPOLATE_LANCZOS)
	return ImageTexture.create_from_image(image)

func _sound(format: String, bytes: PackedByteArray) -> AudioStream:
	if bytes.is_empty() or bytes.size()>MAX_BYTES:
		return null
	var stream: AudioStream
	match format.to_lower():
		"wav": stream=AudioStreamWAV.load_from_buffer(bytes)
		"mp3": stream=AudioStreamMP3.load_from_buffer(bytes)
		"ogg": stream=AudioStreamOggVorbis.load_from_buffer(bytes)
	if stream==null or stream.get_length()>12.0:
		return null
	return stream

func import_one(target: String, id: String, format: String, bytes: PackedByteArray) -> bool:
	if target=="sound" and id in EVENTS:
		var audio=_sound(format,bytes)
		if audio==null:
			return false
		sounds[id]=audio
		return true
	if not id in IDS or not target in ["portrait","icon","skill_icon"]:
		return false
	var texture=_texture(format,bytes)
	if texture==null:
		return false
	match target:
		"portrait": portraits[id]=texture
		"icon": icons[id]=texture
		"skill_icon": skill_icons[id]=texture
	return true

func import_pack(bytes: PackedByteArray) -> bool:
	if bytes.is_empty() or bytes.size()>MAX_JSON:
		return false
	var raw=JSON.parse_string(bytes.get_string_from_utf8())
	if not raw is Dictionary or raw.get("version")!=1 or not raw.get("cards",[]) is Array or not raw.get("sounds",{}) is Dictionary:
		return false
	if raw.get("cards",[]).size()>IDS.size() or raw.get("sounds",{}).size()>EVENTS.size():
		return false
	# Apply atomically; invalid packs do not partially overwrite previous assets.
	var pending=load("res://scripts/custom_assets.gd").new()
	for c in raw.get("cards",[]):
		if not c is Dictionary or not c.get("id","") in IDS:
			return false
		var id: String=c.id
		if c.has("name"):
			if not c.name is String or c.name.length()>40:
				return false
			pending.names[id]=c.name
		for target in ["portrait","icon","skill_icon"]:
			if c.has(target) and not pending._import_record(target,id,c[target]):
				return false
	for event in raw.get("sounds",{}):
		if not pending._import_record("sound",str(event),raw.sounds[event]):
			return false
	portraits.merge(pending.portraits,true)
	icons.merge(pending.icons,true)
	skill_icons.merge(pending.skill_icons,true)
	names.merge(pending.names,true)
	sounds.merge(pending.sounds,true)
	return true

func _import_record(target: String, id: String, record: Variant) -> bool:
	if not record is Dictionary or not record.get("format") is String or not record.get("data") is String:
		return false
	if record.data.length()>MAX_BYTES*4/3+4:
		return false
	return import_one(target,id,record.format,Marshalls.base64_to_raw(record.data))

func texture_for(id: String) -> Texture2D:
	if not enabled:
		return null
	return icons.get(id,portraits.get(id))

func sound_for(event: String) -> AudioStream:
	return sounds.get(event) if enabled else null
