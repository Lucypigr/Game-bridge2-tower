extends RefCounted
# Recorded CC0 sounds; exact source and processing in ASSET_CREDITS.md.
const BATTLE_MUSIC=preload("res://assets/audio/battle.ogg")

static func build() -> Dictionary:
	return {
		"pick":preload("res://assets/audio/pick.wav"),
		"swap":preload("res://assets/audio/swap.wav"),
		"match":preload("res://assets/audio/match.wav"),
		"drop":preload("res://assets/audio/drop.wav"),
		"attack":preload("res://assets/audio/attack.wav"),
		"attack_0":preload("res://assets/audio/attack_0.wav"),
		"attack_1":preload("res://assets/audio/attack_1.wav"),
		"attack_2":preload("res://assets/audio/attack_2.wav"),
		"attack_3":preload("res://assets/audio/attack_3.wav"),
		"attack_4":preload("res://assets/audio/attack_4.wav"),
		"heal":preload("res://assets/audio/heal.wav"),
		"hurt":preload("res://assets/audio/hurt.wav"),
		"victory":preload("res://assets/audio/victory.wav"),
		"defeat":preload("res://assets/audio/defeat.wav")
	}
