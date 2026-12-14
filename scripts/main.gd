extends Node2D

const Artifact=preload("res://scripts/artifact.gd")
const ARTIFACT_ICONS=preload("res://assets/visual/artifact_icons.png")
const TEAM_ARTIFACT=Rect2(24,365,492,42)
const ARTIFACT_BACK=Rect2(24,898,240,48)
const ARTIFACT_NONE=Rect2(276,898,240,48)
const ARTIFACT_EQUIP=Rect2(48,838,444,49)
const ARTIFACT_BUTTON=Rect2(354,324,162,40)
const ARTIFACT_CANCEL=Rect2(58,619,202,54)
const ARTIFACT_CAST=Rect2(280,619,202,54)
var artifact_open=false
var artifact_selection="AR01"
var artifact_confirm=false
const Board = preload("res://scripts/board.gd")
const Battle = preload("res://scripts/battle.gd")
const LongChallenge=preload("res://scripts/challenge.gd")
var long_mode=""
var long_summary: Dictionary={}
var long_confirm=""
const LONG_ABANDON=Rect2(64,760,412,50)
const LONG_REST=[Rect2(52,405,436,64),Rect2(52,484,436,64),Rect2(52,563,436,64)]
const Adventure=preload("res://scripts/adventure.gd")
const Stages=preload("res://scripts/stages.gd")
const Resonance=preload("res://scripts/resonance.gd")
const Profile = preload("res://scripts/profile.gd")
var profile=Profile.new()
var catalog_cards: Array=[]
var save_enabled=true
var save_failed=false
var rewarded_run=false
var inventory_open=false
var team_open=false
var resonance_detail=""
var name_editor: LineEdit
var team_summary: Battle
var resonance_feedback=""
var resonance_feedback_until=0.0
const TEAM_BUTTON=Rect2(24,81,492,30)
const TEAM_RENAME=Rect2(398,141,118,40)
const TEAM_BACK=Rect2(24,898,240,48)
const TEAM_NONE=Rect2(276,898,240,48)
const TEAM_DETAIL_APPLY=Rect2(276,696,204,54)
const TEAM_DETAIL_CLOSE=Rect2(60,696,204,54)
const TEAM_NAME_SAVE=Rect2(276,540,204,54)
const TEAM_NAME_CANCEL=Rect2(60,540,204,54)
var inventory_slot=0
var inventory_card=""
var inventory_page=0
var filter_open=false
var filters=[0,0,0,0,0]
const FILTER_BUTTON=Rect2(294,24,108,54)
const FILTER_RESET=Rect2(24,850,240,64)
const FILTER_DONE=Rect2(276,850,240,64)
const FILTER_LABELS=["收藏","屬性","種族","系列","星級"]
const FILTER_OPTIONS=[
	["全部","已取得","未取得"],
	["全部","水","火","木","光","暗"],
	["全部","人類","獸族","精靈","機械","神族","魔族","龍族"],
	["全部","旅者","希臘","埃及","北歐","中國","日本","魔族","龍族","黑金","星界","凱爾特","美索不達米亞","星界機械","荒野獸靈","遠古精靈","太古霸主","印度","希臘第二篇","人族遠征軍","原初龍裔","深淵契約","幻境妖靈"],
	["全部","3★","4★","5★","6★","7★","8★"]
]
const FILTER_RACES=["human","beast","spirit","construct","god","demon","dragon"]
var detail_card=""
const DETAIL_CLOSE=Rect2(410,24,104,46)
const DETAIL_GROWTH=Rect2(384,435,130,31)
const DETAIL_BACK=Rect2(18,896,244,54)
const DETAIL_LEADER=Rect2(278,896,244,54)
const DETAIL_PREVIEW=Rect2(30,604,96,96)
const DETAIL_SUMMON=Rect2(154,310,232,269)
const DETAIL_SKILL=Rect2(218,262,104,80)
const DETAIL_RACES={"human":"人類","beast":"獸族","spirit":"精靈","construct":"機械","god":"神族","demon":"魔族","dragon":"龍族"}
const PAGE_SIZE=15
const INVENTORY_PREV=Rect2(18,212,72,27)
const INVENTORY_NEXT=Rect2(450,212,72,27)
var growth_open=false
var growth_confirm=false
var growth_notice=""
const INVENTORY_GROWTH=Rect2(360,848,140,27)
const Growth=preload("res://scripts/growth.gd")
const GROWTH_TRAIN=Rect2(48,420,140,48)
const GROWTH_TEN=Rect2(200,420,140,48)
const GROWTH_MAX=Rect2(352,420,140,48)
const GROWTH_ASCEND=Rect2(48,650,444,46)
const GROWTH_UNLOCK=Rect2(48,739,444,46)
const GROWTH_EVOLVE=Rect2(48,532,444,47)
const GROWTH_SKILL=Rect2(48,480,444,44)
const GROWTH_CLOSE=Rect2(168,891,204,47)
const INVENTORY_RECT=Rect2(358,915,158,34)
const INVENTORY_CLOSE=Rect2(24,898,240,48)
const INVENTORY_EQUIP=Rect2(276,898,240,48)
const CustomAssets = preload("res://scripts/custom_assets.gd")
const AssetPanel = preload("res://scripts/asset_panel.gd")
var custom_assets=CustomAssets.new()
var asset_panel=AssetPanel.new()
const SFX = preload("res://scripts/sfx.gd")
const SOUND_RECT=Rect2(68,401,404,62)
const ASSETS_RECT=Rect2(68,479,404,62)
const HOME_SETTINGS=Rect2(396,839,120,90)
const HOME_SUMMON=Rect2(272,839,120,90)
const SUMMON_DRAW=Rect2(24,745,298,68)
const SUMMON_TEN=Rect2(332,745,184,68)
const SUMMON_SKIP=Rect2(178,675,184,37)
var summon_batch: Array[String]=[]
const HOME_LEGACY=Rect2(24,574,240,76)
const HOME_LAW=Rect2(276,574,240,76)
var detail_scroll=0.0
var detail_scroll_id=-99
var detail_scroll_max=0.0
var detail_gallery=false
var home_press_until=0.0
var home_press_pos=Vector2.ZERO
const SUMMON_CLOSE=Rect2(65,835,195,65)
const SUMMON_BAG=Rect2(280,835,195,65)
var summon_open=false
var summon_pool=0
var summon_pool_page=0
const SUMMON_PAGE=Rect2(24,105,240,36)
var summon_card=""
var summon_reveal_until=0.0
var summon_notice=""
const CREDITS_RECT=Rect2(68,550,404,50)
const SETTINGS_CLOSE=Rect2(140,610,260,49)
const HOME_NAV_TOWER=Rect2(24,839,120,90)
var settings_open=false
const HOME_CHALLENGE=Rect2(64,666,412,89)
const HOME_TRIALS=Rect2(24,154,170,48)
const HOME_ADVENTURE=Rect2(208,154,308,48)
const ADV_BACK=Rect2(24,898,236,48)
const ADV_START=Rect2(276,898,240,48)
const ADV_FLOOR_PREV=Rect2(28,596,80,40)
const ADV_FLOOR_NEXT=Rect2(432,596,80,40)
const LawRules=preload("res://scripts/law.gd")
const ADV_CATS=["主線冒險","元素試煉","資源副本","極限挑戰","傳承秘境","星辰試煉塔","無限迴廊","覺醒聖域","法則試煉"]
const MAIN_CHAPTERS=["星痕邊境","破碎王國","神代遺跡","星海深處"]
const ADV_KEYS=["main","","resource","extreme","legacy","tower","infinite","awakening","law"]
var adventure_open=false
var adventure_category=0
var legacy_page=0
var adventure_run_id=0
const LEGACY_CARD_RECT=Rect2(24,86,492,147)
const DROP_DETAIL_RECT=Rect2(112,546,316,56)
var adventure_chapter=0
var adventure_detail=""
var adventure_floor=0
var adventure_confirm=false
var adventure_id=""
var enemy_help=-1
var adventure_reward={}
const TRIAL_START=Rect2(44,740,452,65)
const TRIAL_TUTORIAL=Rect2(28,836,230,55)
const TRIAL_CLOSE=Rect2(282,836,230,55)
var trial_open=false
var trial_region=0
var trial_difficulty=0
var trial_confirm=false
var trial_confirm_target=Vector2i(-2,-1)
var stage_region=-1
var stage_difficulty=0
const HOME_TOWER=Rect2(100,190,340,461)
const HOME_BAG=Rect2(148,839,120,90)
const HOME_RECT=Rect2(191,915,158,34)
var home_open=true
var challenge_started=false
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
var shown_enemies: Array=[]
var fx_target_index=0
var black_fx_until=0.0
var black_fx_color=Color.WHITE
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
const RESET_RECT=Rect2(24,915,158,36)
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
	"SP01":preload("res://assets/visual/SP01.jpg"),
	"SP02":preload("res://assets/visual/SP02.jpg"),
	"SP03":preload("res://assets/visual/SP03.jpg"),
	"SP04":preload("res://assets/visual/SP04.jpg"),
	"SP05":preload("res://assets/visual/SP05.jpg"),
	"OL01":preload("res://assets/visual/OL01.jpg"),
	"OL02":preload("res://assets/visual/OL02.jpg"),
	"OL03":preload("res://assets/visual/OL03.jpg"),
	"OL04":preload("res://assets/visual/OL04.jpg"),
	"OL05":preload("res://assets/visual/OL05.jpg"),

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
	"D003":preload("res://assets/visual/D003.jpg"),
	"MY01":preload("res://assets/visual/MY01.jpg"),
	"MY02":preload("res://assets/visual/MY02.jpg"),
	"MY03":preload("res://assets/visual/MY03.jpg"),
	"MY04":preload("res://assets/visual/MY04.jpg"),
	"MY05":preload("res://assets/visual/MY05.jpg"),
	"MY06":preload("res://assets/visual/MY06.jpg"),
	"MY07":preload("res://assets/visual/MY07.jpg"),
	"MY08":preload("res://assets/visual/MY08.jpg"),
	"MY09":preload("res://assets/visual/MY09.jpg"),
	"MY10":preload("res://assets/visual/MY10.jpg"),
	"MY11":preload("res://assets/visual/MY11.jpg"),
	"MY12":preload("res://assets/visual/MY12.jpg"),
	"MY13":preload("res://assets/visual/MY13.jpg"),
	"MY14":preload("res://assets/visual/MY14.jpg"),
	"MY15":preload("res://assets/visual/MY15.jpg"),
	"CN01":preload("res://assets/visual/CN01.jpg"),
	"CN02":preload("res://assets/visual/CN02.jpg"),
	"CN03":preload("res://assets/visual/CN03.jpg"),
	"CN04":preload("res://assets/visual/CN04.jpg"),
	"CN05":preload("res://assets/visual/CN05.jpg"),
	"JP01":preload("res://assets/visual/JP01.jpg"),
	"JP02":preload("res://assets/visual/JP02.jpg"),
	"JP03":preload("res://assets/visual/JP03.jpg"),
	"JP04":preload("res://assets/visual/JP04.jpg"),
	"JP05":preload("res://assets/visual/JP05.jpg"),
	"DM01":preload("res://assets/visual/DM01.jpg"),
	"DM02":preload("res://assets/visual/DM02.jpg"),
	"DM03":preload("res://assets/visual/DM03.jpg"),
	"DM04":preload("res://assets/visual/DM04.jpg"),
	"DM05":preload("res://assets/visual/DM05.jpg"),
	"DR01":preload("res://assets/visual/DR01.jpg"),
	"DR02":preload("res://assets/visual/DR02.jpg"),
	"DR03":preload("res://assets/visual/DR03.jpg"),
	"DR04":preload("res://assets/visual/DR04.jpg"),
	"DR05":preload("res://assets/visual/DR05.jpg"),
	"BG01":preload("res://assets/visual/BG01.jpg"),
	"BG02":preload("res://assets/visual/BG02.jpg"),
	"BG03":preload("res://assets/visual/BG03.jpg"),
	"BG04":preload("res://assets/visual/BG04.jpg"),
	"BG05":preload("res://assets/visual/BG05.jpg"),
	"AS01":preload("res://assets/visual/AS01.jpg"),
	"AS02":preload("res://assets/visual/AS02.jpg"),
	"AS03":preload("res://assets/visual/AS03.jpg"),
	"AS04":preload("res://assets/visual/AS04.jpg"),
	"AS05":preload("res://assets/visual/AS05.jpg"),
	"CE01":preload("res://assets/visual/CE01.jpg"),
	"CE02":preload("res://assets/visual/CE02.jpg"),
	"CE03":preload("res://assets/visual/CE03.jpg"),
	"CE04":preload("res://assets/visual/CE04.jpg"),
	"CE05":preload("res://assets/visual/CE05.jpg"),
	"ME01":preload("res://assets/visual/ME01.jpg"),
	"ME02":preload("res://assets/visual/ME02.jpg"),
	"ME03":preload("res://assets/visual/ME03.jpg"),
	"ME04":preload("res://assets/visual/ME04.jpg"),
	"ME05":preload("res://assets/visual/ME05.jpg"),
	"MC01":preload("res://assets/visual/MC01.jpg"),
	"MC02":preload("res://assets/visual/MC02.jpg"),
	"MC03":preload("res://assets/visual/MC03.jpg"),
	"MC04":preload("res://assets/visual/MC04.jpg"),
	"MC05":preload("res://assets/visual/MC05.jpg"),
	"WB01":preload("res://assets/visual/WB01.jpg"),
	"WB02":preload("res://assets/visual/WB02.jpg"),
	"WB03":preload("res://assets/visual/WB03.jpg"),
	"WB04":preload("res://assets/visual/WB04.jpg"),
	"WB05":preload("res://assets/visual/WB05.jpg"),
	"IN01":preload("res://assets/visual/IN01.jpg"),
	"IN02":preload("res://assets/visual/IN02.jpg"),
	"IN03":preload("res://assets/visual/IN03.jpg"),
	"IN04":preload("res://assets/visual/IN04.jpg"),
	"IN05":preload("res://assets/visual/IN05.jpg"),
	"GH01":preload("res://assets/visual/GH01.jpg"),
	"GH02":preload("res://assets/visual/GH02.jpg"),
	"GH03":preload("res://assets/visual/GH03.jpg"),
	"GH04":preload("res://assets/visual/GH04.jpg"),
	"GH05":preload("res://assets/visual/GH05.jpg"),
	"HM01":preload("res://assets/visual/HM01.jpg"),
	"HM02":preload("res://assets/visual/HM02.jpg"),
	"HM03":preload("res://assets/visual/HM03.jpg"),
	"HM04":preload("res://assets/visual/HM04.jpg"),
	"HM05":preload("res://assets/visual/HM05.jpg"),
	"PD01":preload("res://assets/visual/PD01.jpg"),
	"PD02":preload("res://assets/visual/PD02.jpg"),
	"PD03":preload("res://assets/visual/PD03.jpg"),
	"PD04":preload("res://assets/visual/PD04.jpg"),
	"PD05":preload("res://assets/visual/PD05.jpg"),
	"DC01":preload("res://assets/visual/DC01.jpg"),
	"DC02":preload("res://assets/visual/DC02.jpg"),
	"DC03":preload("res://assets/visual/DC03.jpg"),
	"DC04":preload("res://assets/visual/DC04.jpg"),
	"DC05":preload("res://assets/visual/DC05.jpg"),
	"FS01":preload("res://assets/visual/FS01.jpg"),
	"FS02":preload("res://assets/visual/FS02.jpg"),
	"FS03":preload("res://assets/visual/FS03.jpg"),
	"FS04":preload("res://assets/visual/FS04.jpg"),
	"FS05":preload("res://assets/visual/FS05.jpg"),
}
const FULL_HERO_ART = {
	"SP01":"res://assets/visual/portraits/SP01.webp",
	"SP02":"res://assets/visual/portraits/SP02.webp",
	"SP03":"res://assets/visual/portraits/SP03.webp",
	"SP04":"res://assets/visual/portraits/SP04.webp",
	"SP05":"res://assets/visual/portraits/SP05.webp",
	"OL01":"res://assets/visual/portraits/OL01.webp",
	"OL02":"res://assets/visual/portraits/OL02.webp",
	"OL03":"res://assets/visual/portraits/OL03.webp",
	"OL04":"res://assets/visual/portraits/OL04.webp",
	"OL05":"res://assets/visual/portraits/OL05.webp",

	"D001":"res://assets/visual/portraits/D001.webp",
	"D002":"res://assets/visual/portraits/D002.webp",
	"D003":"res://assets/visual/portraits/D003.webp",
	"F001":"res://assets/visual/portraits/F001.webp",
	"F002":"res://assets/visual/portraits/F002.webp",
	"F003":"res://assets/visual/portraits/F003.webp",
	"G001":"res://assets/visual/portraits/G001.webp",
	"G002":"res://assets/visual/portraits/G002.webp",
	"G003":"res://assets/visual/portraits/G003.webp",
	"L001":"res://assets/visual/portraits/L001.webp",
	"L002":"res://assets/visual/portraits/L002.webp",
	"L003":"res://assets/visual/portraits/L003.webp",
	"W001":"res://assets/visual/portraits/W001.webp",
	"W002":"res://assets/visual/portraits/W002.webp",
	"W003":"res://assets/visual/portraits/W003.webp",
	"MY01":"res://assets/visual/portraits/MY01.webp",
	"MY02":"res://assets/visual/portraits/MY02.webp",
	"MY03":"res://assets/visual/portraits/MY03.webp",
	"MY04":"res://assets/visual/portraits/MY04.webp",
	"MY05":"res://assets/visual/portraits/MY05.webp",
	"MY06":"res://assets/visual/portraits/MY06.webp",
	"MY07":"res://assets/visual/portraits/MY07.webp",
	"MY08":"res://assets/visual/portraits/MY08.webp",
	"MY09":"res://assets/visual/portraits/MY09.webp",
	"MY10":"res://assets/visual/portraits/MY10.webp",
	"MY11":"res://assets/visual/portraits/MY11.webp",
	"MY12":"res://assets/visual/portraits/MY12.webp",
	"MY13":"res://assets/visual/portraits/MY13.webp",
	"MY14":"res://assets/visual/portraits/MY14.webp",
	"MY15":"res://assets/visual/portraits/MY15.webp",
	"CN01":"res://assets/visual/portraits/CN01.webp",
	"CN02":"res://assets/visual/portraits/CN02.webp",
	"CN03":"res://assets/visual/portraits/CN03.webp",
	"CN04":"res://assets/visual/portraits/CN04.webp",
	"CN05":"res://assets/visual/portraits/CN05.webp",
	"JP01":"res://assets/visual/portraits/JP01.webp",
	"JP02":"res://assets/visual/portraits/JP02.webp",
	"JP03":"res://assets/visual/portraits/JP03.webp",
	"JP04":"res://assets/visual/portraits/JP04.webp",
	"JP05":"res://assets/visual/portraits/JP05.webp",
	"DM01":"res://assets/visual/portraits/DM01.webp",
	"DM02":"res://assets/visual/portraits/DM02.webp",
	"DM03":"res://assets/visual/portraits/DM03.webp",
	"DM04":"res://assets/visual/portraits/DM04.webp",
	"DM05":"res://assets/visual/portraits/DM05.webp",
	"DR01":"res://assets/visual/portraits/DR01.webp",
	"DR02":"res://assets/visual/portraits/DR02.webp",
	"DR03":"res://assets/visual/portraits/DR03.webp",
	"DR04":"res://assets/visual/portraits/DR04.webp",
	"DR05":"res://assets/visual/portraits/DR05.webp",
	"BG01":"res://assets/visual/portraits/BG01.webp",
	"BG02":"res://assets/visual/portraits/BG02.webp",
	"BG03":"res://assets/visual/portraits/BG03.webp",
	"BG04":"res://assets/visual/portraits/BG04.webp",
	"BG05":"res://assets/visual/portraits/BG05.webp",
	"AS01":"res://assets/visual/portraits/AS01.webp",
	"AS02":"res://assets/visual/portraits/AS02.webp",
	"AS03":"res://assets/visual/portraits/AS03.webp",
	"AS04":"res://assets/visual/portraits/AS04.webp",
	"AS05":"res://assets/visual/portraits/AS05.webp",
	"CE01":"res://assets/visual/portraits/CE01.webp",
	"CE02":"res://assets/visual/portraits/CE02.webp",
	"CE03":"res://assets/visual/portraits/CE03.webp",
	"CE04":"res://assets/visual/portraits/CE04.webp",
	"CE05":"res://assets/visual/portraits/CE05.webp",
	"ME01":"res://assets/visual/portraits/ME01.webp",
	"ME02":"res://assets/visual/portraits/ME02.webp",
	"ME03":"res://assets/visual/portraits/ME03.webp",
	"ME04":"res://assets/visual/portraits/ME04.webp",
	"ME05":"res://assets/visual/portraits/ME05.webp",
	"MC01":"res://assets/visual/portraits/MC01.webp",
	"MC02":"res://assets/visual/portraits/MC02.webp",
	"MC03":"res://assets/visual/portraits/MC03.webp",
	"MC04":"res://assets/visual/portraits/MC04.webp",
	"MC05":"res://assets/visual/portraits/MC05.webp",
	"WB01":"res://assets/visual/portraits/WB01.webp",
	"WB02":"res://assets/visual/portraits/WB02.webp",
	"WB03":"res://assets/visual/portraits/WB03.webp",
	"WB04":"res://assets/visual/portraits/WB04.webp",
	"WB05":"res://assets/visual/portraits/WB05.webp",	"IN01":"res://assets/visual/portraits/IN01.webp",
	"IN02":"res://assets/visual/portraits/IN02.webp",
	"IN03":"res://assets/visual/portraits/IN03.webp",
	"IN04":"res://assets/visual/portraits/IN04.webp",
	"IN05":"res://assets/visual/portraits/IN05.webp",
	"GH01":"res://assets/visual/portraits/GH01.webp",
	"GH02":"res://assets/visual/portraits/GH02.webp",
	"GH03":"res://assets/visual/portraits/GH03.webp",
	"GH04":"res://assets/visual/portraits/GH04.webp",
	"GH05":"res://assets/visual/portraits/GH05.webp",
	"HM01":"res://assets/visual/portraits/HM01.webp",
	"HM02":"res://assets/visual/portraits/HM02.webp",
	"HM03":"res://assets/visual/portraits/HM03.webp",
	"HM04":"res://assets/visual/portraits/HM04.webp",
	"HM05":"res://assets/visual/portraits/HM05.webp",
	"PD01":"res://assets/visual/portraits/PD01.webp",
	"PD02":"res://assets/visual/portraits/PD02.webp",
	"PD03":"res://assets/visual/portraits/PD03.webp",
	"PD04":"res://assets/visual/portraits/PD04.webp",
	"PD05":"res://assets/visual/portraits/PD05.webp",
	"DC01":"res://assets/visual/portraits/DC01.webp",
	"DC02":"res://assets/visual/portraits/DC02.webp",
	"DC03":"res://assets/visual/portraits/DC03.webp",
	"DC04":"res://assets/visual/portraits/DC04.webp",
	"DC05":"res://assets/visual/portraits/DC05.webp",
	"FS01":"res://assets/visual/portraits/FS01.webp",
	"FS02":"res://assets/visual/portraits/FS02.webp",
	"FS03":"res://assets/visual/portraits/FS03.webp",
	"FS04":"res://assets/visual/portraits/FS04.webp",
	"FS05":"res://assets/visual/portraits/FS05.webp",
}
var full_art_cache: Dictionary={}
func _full_hero_texture(id: String,fallback: Texture2D=null) -> Texture2D:
	if not FULL_HERO_ART.has(id): return fallback
	if full_art_cache.has(id): return full_art_cache[id]
	var texture: Texture2D=load(FULL_HERO_ART[id])
	if full_art_cache.size()>=4: full_art_cache.erase(full_art_cache.keys()[0])
	full_art_cache[id]=texture
	return texture
const STAGE_ART=[preload("res://assets/visual/stages/water.jpg"),preload("res://assets/visual/stages/fire.jpg"),preload("res://assets/visual/stages/wood.jpg"),preload("res://assets/visual/stages/light.jpg"),preload("res://assets/visual/stages/dark.jpg")]
const ARENA_ART=preload("res://assets/visual/arena.jpg")
const TOWER_ART=preload("res://assets/visual/tower_home.jpg")
const ENEMY_ARTS=[preload("res://assets/visual/enemy.webp"),preload("res://assets/visual/enemy_wood.webp"),preload("res://assets/visual/enemy_boss.webp")]
var UI_FONT=preload("res://assets/visual/astral_ui.otf")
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
const MATCH_SECONDS = 0.085
const ATTACK_TRAVEL = 0.085
const ATTACK_IMPACT = 0.12
const FLOOR_OUT = 0.20
const FLOOR_IN = 0.25
const RESULT_CONFIRM = Rect2(46,867,448,65)
var result_data: Dictionary = {}
var combat_epoch = 0
var home_input_unlock = 0.0
var settlement_pending=false
var motions = {}
var drops = {}
var match_age = 0.0
const FantasyTheme=preload("res://scripts/fantasy_theme.gd")
const Visual21=preload("res://scripts/visual21.gd")
var combo_feedback: Dictionary={}
var battle_play_seconds=0.0
var combo_age = 10.0
var touch_trail: Array[Vector2] = []
var time_clock = 0.0
var panel_cache: Dictionary = {}

func _ready() -> void:
	UI_FONT.fallbacks=[preload("res://assets/visual/astral_supplement.otf"),preload("res://assets/visual/astral_star.otf"),preload("res://assets/visual/astral_archive.otf"),preload("res://assets/visual/astral_mythic.otf"),preload("res://assets/visual/astral_resonance.otf"),preload("res://assets/visual/astral_adventure.otf"),preload("res://assets/visual/astral_legacy.otf"),preload("res://assets/visual/astral_challenge.otf"),preload("res://assets/visual/astral_growth.otf"),preload("res://assets/visual/astral_artifact.otf"),preload("res://assets/visual/astral_gods.otf"),preload("res://assets/visual/astral_law.otf"),preload("res://assets/visual/astral_fantasy.otf")]
	name_editor=LineEdit.new()
	name_editor.position=Vector2(60,470)
	name_editor.size=Vector2(420,54)
	name_editor.max_length=16
	name_editor.add_theme_font_override("font",UI_FONT)
	name_editor.add_theme_font_size_override("font_size",22)
	name_editor.z_index=20
	name_editor.text_submitted.connect(func(_value): _finish_rename())
	add_child(name_editor)
	name_editor.hide()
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
	if not home_open and result_data.is_empty() and battle.outcome=="active": battle_play_seconds+=delta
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
	if not detail_card.is_empty() and not detail_gallery:
		if event is InputEventScreenTouch:
			if event.pressed and Rect2(18,540,504,345).has_point(event.position):
				detail_scroll_id=event.index
				return
			elif not event.pressed and detail_scroll_id==event.index:
				detail_scroll_id=-99
				return
		elif event is InputEventScreenDrag and event.index==detail_scroll_id:
			detail_scroll=clampf(detail_scroll-event.relative.y,0.0,detail_scroll_max)
			queue_redraw()
			return
		elif event is InputEventMouseButton and event.pressed and Rect2(18,540,504,345).has_point(event.position):
			if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
				detail_scroll=clampf(detail_scroll+(-60.0 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 60.0),0.0,detail_scroll_max)
				queue_redraw()
				return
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
	if resolving or selected>=0 or asset_panel.opened or time_clock<home_input_unlock:
		return
	if not detail_card.is_empty():
		if detail_gallery:
			detail_gallery=false
			return
		if Rect2(18,92,259,337).has_point(pos):
			detail_gallery=true
			return
		if DETAIL_CLOSE.has_point(pos) or DETAIL_BACK.has_point(pos):
			detail_card=""
		elif DETAIL_GROWTH.has_point(pos) and inventory_open:
			inventory_card=detail_card
			detail_card=""
			growth_open=true
			growth_confirm=false
			growth_notice=""
		elif DETAIL_LEADER.has_point(pos):
			if _can_choose_leader(detail_card) and profile.choose_leader(detail_card):
				if battle.outcome=="active" and not battle.encounter_started:
					battle.set_leader(profile.team_ids.find(detail_card))
					_sync_display()
				_save_profile()
		return
	if not result_data.is_empty():
		if RESULT_CONFIRM.has_point(pos): _confirm_settlement()
		elif not result_data.get("card","").is_empty() and DROP_DETAIL_RECT.has_point(pos): _open_card_detail(result_data.card)
		return
	if inventory_open:
		_inventory_press(pos)
		return
	if home_open:
		if trial_open:
			_trial_press(pos)
			return
		if adventure_open:
			_adventure_press(pos)
			return
		if summon_open:
			_summon_press(pos)
			return
		if settings_open:
			if SETTINGS_CLOSE.has_point(pos):
				settings_open=false
			elif SOUND_RECT.has_point(pos):
				sound_enabled=not sound_enabled
				if sound_enabled:
					play_asset_sound("pick")
				else:
					stop_asset_sounds()
			elif CREDITS_RECT.has_point(pos):
				OS.shell_open("https://github.com/Lucypigr/Game-bridge2-tower/blob/main/ASSET_CREDITS.md")
			elif ASSETS_RECT.has_point(pos):
				asset_panel.show_panel()
			return
		home_press_until=time_clock+0.18
		home_press_pos=pos
		if HOME_LEGACY.has_point(pos) or HOME_LAW.has_point(pos):
			adventure_open=true
			adventure_detail=""
			adventure_category=4 if HOME_LEGACY.has_point(pos) else 8
			adventure_confirm=false
			return
		if not profile.challenge_run.is_empty():
			if LONG_ABANDON.has_point(pos):
				_confirm_long_abandon()
				return
			if HOME_CHALLENGE.has_point(pos) or HOME_TOWER.has_point(pos):
				_resume_long()
				return
			if HOME_TRIALS.has_point(pos):
				adventure_open=true
				adventure_detail=""
				adventure_category=5
				return
		if HOME_ADVENTURE.has_point(pos):
			adventure_open=true
			adventure_detail=""
			adventure_confirm=false
			return
		if HOME_TRIALS.has_point(pos):
			trial_open=true
			trial_confirm=false
			return
		if HOME_SETTINGS.has_point(pos):
			settings_open=true
			play_asset_sound("pick")
			return
		if HOME_SUMMON.has_point(pos):
			summon_open=true
			summon_card=""
			summon_batch.clear()
			summon_notice=""
			summon_reveal_until=0.0
			play_asset_sound("pick")
			return
		if HOME_NAV_TOWER.has_point(pos):
			return
		if HOME_BAG.has_point(pos):
			_open_inventory()
			return
		if HOME_CHALLENGE.has_point(pos) or HOME_TOWER.has_point(pos):
			if not challenge_started or battle.outcome!="active":
				_reset_run()
			home_open=false
			challenge_started=true
			if sound_enabled and music_player!=null and not music_player.playing:
				music_player.play()
			play_asset_sound("pick")
		return
	if not long_mode.is_empty():
		if HOME_RECT.has_point(pos):
			_suspend_long()
			return
		if not long_summary.is_empty():
			return
		if profile.challenge_run.get("phase","")=="rest":
			for i in range(3):
				if LONG_REST[i].has_point(pos): _choose_long_rest(i)
			return
		if RESET_RECT.has_point(pos) or INVENTORY_RECT.has_point(pos):
			return
	if artifact_confirm:
		if ARTIFACT_CANCEL.has_point(pos): artifact_confirm=false
		elif ARTIFACT_CAST.has_point(pos): _activate_artifact()
		return
	if enemy_help>=0:
		enemy_help=-1
		return
	if skill_index>=0:
		if DETAIL_SKILL.has_point(pos):
			_open_card_detail(str(battle.team[skill_index].id))
		elif SKILL_CLOSE.has_point(pos):
			skill_index=-1
		elif SKILL_CAST.has_point(pos):
			_activate_skill()
		return
	if HOME_RECT.has_point(pos):
		home_open=true
		if not adventure_id.is_empty():
			adventure_open=true
			adventure_detail=adventure_id
			adventure_floor=battle.floor_index
			adventure_confirm=false
		stop_asset_sounds()
		return
	if INVENTORY_RECT.has_point(pos):
		_open_inventory()
		return
	if RESET_RECT.has_point(pos):
		_reset_run()
		return
	if battle.outcome!="active":
		return
	if not battle.artifact.is_empty() and ARTIFACT_BUTTON.has_point(pos):
		artifact_confirm=true
		return
	for i in range(battle.team.size()):
		if Rect2(24+i*82,367,76,72).has_point(pos):
			skill_index=i
			return
	if pos.y<365:
		for i in range(battle.enemies.size()):
			if _enemy_help_rect(i).has_point(pos) and battle.enemy_states()[i].hp>0 :
				enemy_help=i
				return
	if pos.y<365 and battle.enemies.size()>1:
		for i in range(battle.enemies.size()):
			if _enemy_area(i).has_point(pos) and battle.select_target(i):
				_sync_display()
				status="指定目標： "+str(battle.enemy.name)
				return
	var index = _cell_at(pos)
	if index>=0 and model.mark_at(index)==Board.Mark.FROZEN:
		status="冰珠本回合不可移動"
		return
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

func _summon_pool_rect(index: int) -> Rect2:
	index%=14
	return Rect2(20+(index%5)*100,150+(index/5)*40,94,36)

func _summon_press(pos: Vector2) -> void:
	if time_clock<summon_reveal_until:
		if SUMMON_SKIP.has_point(pos): summon_reveal_until=0.0
		return
	if summon_batch.size()>1:
		for i in range(summon_batch.size()):
			if _batch_rect(i).has_point(pos):
				_open_card_detail(summon_batch[i])
				return
	if summon_batch.size()<=1 and not summon_card.is_empty() and DETAIL_SUMMON.has_point(pos):
		_open_card_detail(summon_card)
		return
	if SUMMON_CLOSE.has_point(pos):
		summon_open=false
		return
	if SUMMON_BAG.has_point(pos):
		summon_open=false
		_open_inventory()
		if not summon_card.is_empty():
			inventory_card=summon_card
			for i in range(catalog_cards.size()):
				if catalog_cards[i].id==inventory_card:
					inventory_page=i/PAGE_SIZE
					break
		return
	if SUMMON_PAGE.has_point(pos):
		summon_pool_page=1-summon_pool_page
		summon_pool=summon_pool_page*14
		summon_batch.clear()
		summon_card=""
		summon_notice=""
		return
	for i in range(summon_pool_page*14,mini((summon_pool_page+1)*14,Profile.SUMMON_POOLS.size())):
		if _summon_pool_rect(i).has_point(pos):
			summon_pool=i
			summon_batch.clear()
			summon_card=""
			summon_notice=""
			return
	if SUMMON_TEN.has_point(pos):
		var pool: String=Profile.SUMMON_POOLS[summon_pool]
		if profile.summon_candidates(pool).size()<10 or profile.gold<_ten_cost(pool): return
		summon_batch.clear()
		# Exactly ten existing uniform, nonduplicating summon operations; same costs.
		for i in range(10):
			var drawn=profile.summon(pool)
			if not drawn.is_empty(): summon_batch.append(drawn)
		summon_card=summon_batch[0]
		summon_notice="召喚成功"
		summon_reveal_until=time_clock+0.65
		_save_profile()
		play_asset_sound("victory")
		return
	if SUMMON_DRAW.has_point(pos):
		var pool: String=Profile.SUMMON_POOLS[summon_pool]
		var reason=profile.summon_reason(pool)
		if not reason.is_empty():
			summon_notice=reason
			return
		var result=profile.summon(pool)
		if result.is_empty():
			return
		summon_card=result
		summon_batch.assign([result])
		summon_notice="召喚成功"
		summon_reveal_until=time_clock+0.65
		_save_profile()
		play_asset_sound("victory")

func _open_inventory() -> void:
	artifact_open=false
	inventory_open=true
	team_open=false
	resonance_detail=""
	name_editor.hide()
	filters=[0,0,0,0,0]
	filter_open=false
	inventory_slot=0
	inventory_card=profile.team_ids[0]
	inventory_page=0
	for i in range(catalog_cards.size()):
		if catalog_cards[i].id==inventory_card:
			inventory_page=i/PAGE_SIZE
			break

func _reset_run() -> void:
	battle_play_seconds=0.0
	_invalidate_combat()
	result_data={}
	artifact_confirm=false
	model.reset()
	enemy_help=-1
	adventure_reward={}
	adventure_run_id=profile.begin_adventure(adventure_id) if not adventure_id.is_empty() else 0
	if adventure_run_id>0: _save_profile()
	_load_team()
	battle.entry_marks(model)
	resonance_feedback=""
	_show_resonance_feedback(battle.resonance_event)
	black_fx_until=0.0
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
	flash.clear()
	touch_trail.clear()
	combo=0
	combo_feedback={}
	counts=[0,0,0,0,0,0]
	total_score=0
	turns=0
	elapsed=0.0
	status=["冰珠一回合不可移動","燃珠經過會扣血","鎖珠不可轉換","強化珠提高攻擊與回復","鎖珠不可轉換"][stage_region] if stage_region>=0 else "開始新挑戰"
	if not adventure_id.is_empty(): status="第1/%d層 · %s" % [battle.encounters.size(),Adventure.get_stage(adventure_id).name]

func _load_team() -> void:
	battle.leader_enabled=true
	var stages=Adventure.get_stage(adventure_id).floors if not adventure_id.is_empty() else (Stages.encounters(stage_region,stage_difficulty) if stage_region>=0 else Battle.ENCOUNTERS)
	battle.setup(catalog_cards,profile.team_ids,stages,profile.growth,profile.skill_levels,profile.resonance_id,Artifact.get_rule(profile.equipped_artifact()))
	battle.set_leader(profile.team_ids.find(profile.leader_id))

func _save_profile() -> void:
	if save_enabled:
		save_failed=not profile.save_progress()

func _inventory_team_rect(index: int) -> Rect2:
	return Rect2(24+index*82,112,76,80)

func _inventory_card_rect(index: int) -> Rect2:
	return Rect2(18+(index%5)*102,241+(index/5)*115,96,108)

func _filtered_cards() -> Array:
	var result=[]
	for card in catalog_cards:
		var id: String=card.id
		if filters[0]==1 and not id in profile.owned or filters[0]==2 and id in profile.owned:
			continue
		if filters[1]>0 and card.element!=Battle.ELEMENTS[filters[1]-1]:
			continue
		if filters[2]>0 and card.race!=FILTER_RACES[filters[2]-1]:
			continue
		if filters[3]>0 and profile.series_for(id)!=FILTER_OPTIONS[3][filters[3]]:
			continue
		if filters[4]>0 and profile.rarity_for(id)!=filters[4]+2:
			continue
		result.append(card)
	return result

func _filter_option_rect(group: int,index: int) -> Rect2:
	var y: int=[110,230,350,476,727][group]
	var columns=4 if group==2 else 5
	var width=492.0/columns
	return Rect2(24+(index%columns)*width,y+(index/columns)*(43 if group==3 else 42),width-5,38)

func _filter_press(pos: Vector2) -> void:
	if FILTER_RESET.has_point(pos):
		filters=[0,0,0,0,0]
	elif FILTER_DONE.has_point(pos):
		filter_open=false
		_select_inventory_page(0)
	else:
		for group in range(FILTER_OPTIONS.size()):
			for index in range(FILTER_OPTIONS[group].size()):
				if _filter_option_rect(group,index).has_point(pos):
					filters[group]=index
					return

func _draw_filters() -> void:
	draw_rect(Rect2(0,0,540,960),Color("#101d30"))
	_center_text("圖鑑篩選",Vector2(270,55),30,GOLD)
	for group in range(FILTER_OPTIONS.size()):
		_text(FILTER_LABELS[group],24,_filter_option_rect(group,0).position.y-11,20,GOLD)
		for index in range(FILTER_OPTIONS[group].size()):
			var rect=_filter_option_rect(group,index)
			var chosen=filters[group]==index
			_plate(rect,Color("#345c66") if chosen else Color("#192938"),GOLD,chosen)
			_center_text(FILTER_OPTIONS[group][index],rect.get_center()+Vector2(0,6),13 if FILTER_OPTIONS[group][index].length()>4 else 17,GOLD if chosen else Color.WHITE)
	_center_text("符合 %d / %d 張" % [_filtered_cards().size(),catalog_cards.size()],Vector2(270,831),20,GOLD)
	_plate(FILTER_RESET,Color("#253c50"),GOLD)
	_center_text("清除篩選",FILTER_RESET.get_center()+Vector2(0,7),22)
	_plate(FILTER_DONE,Color("#285a56"),GOLD,true)
	_center_text("顯示結果",FILTER_DONE.get_center()+Vector2(0,7),22,GOLD)

func _page_count() -> int:
	return maxi(1,ceili(float(_filtered_cards().size())/PAGE_SIZE))

func _inventory_page_tab_rect(index: int) -> Rect2:
	var width=88.0
	return Rect2(94+(index%4)*width,212,width-2,27)

func _visible_page_tabs() -> Array:
	var start=(inventory_page/4)*4
	return range(start,mini(start+4,_page_count()))

func _inventory_page_series(page: int) -> Array[String]:
	var series: Array[String]=[]
	var cards=_filtered_cards()
	for i in range(page*PAGE_SIZE,mini((page+1)*PAGE_SIZE,cards.size())):
		var label=str(cards[i].get("series","初始卡"))
		if not label in series:
			series.append(label)
	return series

func _select_inventory_page(page: int) -> void:
	inventory_page=clampi(page,0,_page_count()-1)
	var cards=_filtered_cards()
	inventory_card=str(cards[inventory_page*PAGE_SIZE].id) if not cards.is_empty() else ""

func _can_equip() -> bool:
	return profile.challenge_run.is_empty() and (not battle.encounter_started or battle.outcome!="active") and inventory_card in profile.owned and inventory_card!=profile.team_ids[inventory_slot]

func _inventory_press(pos: Vector2) -> void:
	if team_open:
		_team_press(pos)
		return
	if not filter_open and not growth_open and TEAM_BUTTON.has_point(pos):
		team_open=true
		_refresh_team_summary()
		return
	if filter_open:
		_filter_press(pos)
		return
	if not growth_open and FILTER_BUTTON.has_point(pos):
		filter_open=true
		return
	if growth_open:
		_growth_press(pos)
		return
	if DETAIL_PREVIEW.has_point(pos):
		_open_card_detail(inventory_card)
		return
	if INVENTORY_GROWTH.has_point(pos) and not inventory_card.is_empty():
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
			filters=[0,0,0,0,0]
			inventory_card=profile.team_ids[i]
			for j in range(catalog_cards.size()):
				if catalog_cards[j].id==inventory_card:
					inventory_page=j/PAGE_SIZE
					break
			return
	if INVENTORY_PREV.has_point(pos):
		_select_inventory_page(inventory_page-1)
		return
	if INVENTORY_NEXT.has_point(pos):
		_select_inventory_page(inventory_page+1)
		return
	for page in _visible_page_tabs():
		if _inventory_page_tab_rect(page).has_point(pos):
			_select_inventory_page(page)
			return
	var visible_cards=_filtered_cards()
	for i in range(mini(PAGE_SIZE,visible_cards.size()-inventory_page*PAGE_SIZE)):
		if _inventory_card_rect(i).has_point(pos):
			inventory_card=str(visible_cards[inventory_page*PAGE_SIZE+i].id)
			# The name strip selects the card without opening the portrait.
			if pos.y<_inventory_card_rect(i).position.y+86:
				_open_card_detail(inventory_card)
			return

func _growth_locked() -> bool:
	return not long_mode.is_empty() or (battle.encounter_started and battle.outcome=="active")

func _training_locked() -> bool:
	return not long_mode.is_empty() or (battle.encounter_started and battle.outcome=="active")

func _growth_reason(evolution: bool) -> String:
	if _training_locked():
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
	if GROWTH_TRAIN.has_point(pos) or GROWTH_TEN.has_point(pos) or GROWTH_MAX.has_point(pos):
		growth_confirm=false
		var reason=_growth_reason(false)
		if not reason.is_empty():
			growth_notice=reason
		else:
			var count=profile.train_batch(inventory_card,1 if GROWTH_TRAIN.has_point(pos) else (10 if GROWTH_TEN.has_point(pos) else 100000))
			growth_notice="強化成功！經驗 +%d" % (Profile.TRAIN_XP*count)
			_after_growth()
		return
	if GROWTH_SKILL.has_point(pos):
		growth_confirm=false
		var reason="戰鬥中不可強化" if _training_locked() else profile.skill_upgrade_reason(inventory_card)
		if not reason.is_empty():
			growth_notice=reason
		elif profile.upgrade_skill(inventory_card):
			growth_notice="技能升級！冷卻減少 1 回合"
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

	if GROWTH_ASCEND.has_point(pos):
		var reason="戰鬥中不可強化" if _training_locked() else profile.ascension_reason(inventory_card)
		if reason.is_empty() and profile.ascend(inventory_card):
			growth_notice="昇華成功"
			_after_growth()
		else: growth_notice=reason
		return
	for i in range(4):
		if _asc_node(i).has_point(pos):
			growth_notice="昇華 %s：等級 %d / 通關 %d 次 / %d 金幣" % [["I","II","III","IV"][i],Growth.level_required(profile.level_cap(inventory_card),i+1),Growth.CLEARS[i],Growth.COSTS[i]]
			return
	if GROWTH_UNLOCK.has_point(pos):
		var reason="戰鬥中不可強化" if _training_locked() else profile.potential_reason(inventory_card)
		if reason.is_empty() and profile.unlock_potential(inventory_card):
			growth_notice="潛能解放成功"
			_after_growth()
		else: growth_notice=reason
		return
	for i in range(2):
		if _branch_rect(i).has_point(pos):
			if not _training_locked() and profile.choose_branch(inventory_card,i):
				growth_notice="分支已切換"
				_after_growth()
			return

func _asc_node(i: int) -> Rect2:
	return Rect2(48+i*113,599,105,42)

func _branch_rect(i: int) -> Rect2:
	return Rect2(48+i*225,795,219,48)

func _draw_growth() -> void:
	if not growth_open: return
	var card: Dictionary=profile.catalog[inventory_card]
	var state: Dictionary=profile.state_for(inventory_card)
	var stats: Dictionary=profile.stats_for(inventory_card)
	var cap=profile.level_cap(inventory_card)
	var element=Battle.ELEMENTS.find(card.element)
	var asc=int(state.get("ascension",0))
	draw_rect(Rect2(0,0,540,960),Color(0.02,0.03,0.08,0.94))
	_plate(Rect2(24,18,492,930),Color("#182c42"),GOLD,true)
	_center_text("角色養成",Vector2(270,55),28,GOLD)
	var art: Texture2D=custom_assets.texture_for(inventory_card)
	if art==null: art=_full_hero_texture(inventory_card)
	if art==null: art=_card_texture(inventory_card,element)
	var area=Rect2(48,74,180,210)
	_panel(area,Color("#142238"),COLORS[element],5)
	var factor=minf(area.size.x/art.get_width(),area.size.y/art.get_height())
	var size=art.get_size()*factor
	draw_texture_rect(art,Rect2(area.get_center()-size/2,size),false)
	_detail_fit_text(str(card.name),242,105,250,24,GOLD)
	_text("Lv.%d / %d   %d★" % [state.level,cap,profile.rarity_for(inventory_card)],242,140,18)
	_text("已進化" if state.evolved else "未進化",242,172,17,Color("#90dfb6"))
	_text("有效通關 %d 次" % int(state.get("valid_clears",0)),242,203,17)
	_text("金幣 %d" % profile.gold,242,235,18,GOLD)
	_text("潛能已解放" if state.get("potential",false) else "昇華 %d / 4" % asc,242,265,17,GOLD)
	_center_text("生命 %d   攻擊 %d   回復 %d" % [stats.hp,stats.attack,stats.recovery],Vector2(270,308),19)
	var xp_max=Profile.xp_needed(state.level)
	_health_bar(Rect2(48,321,444,13),xp_max if state.level>=cap else int(state.xp),xp_max,Color("#a0bdf9"))
	_center_text("最高等級" if state.level>=cap else "經驗 %d / %d" % [state.xp,xp_max],Vector2(270,356),15)
	var preview=profile.training_preview(inventory_card,10)
	_center_text("強化10次預覽：生命 %+d  攻擊 %+d  回復 %+d" % [preview.stats.hp-stats.hp,preview.stats.attack-stats.attack,preview.stats.recovery-stats.recovery],Vector2(270,384),15,Color("#90dfb6"))
	for i in range(3):
		var r=[GROWTH_TRAIN,GROWTH_TEN,GROWTH_MAX][i]
		var plan=profile.training_preview(inventory_card,[1,10,100000][i])
		_plate(r,Color("#285a56") if plan.count>0 and not _training_locked() else Color("#293143"),GOLD)
		_center_text(["強化1次","強化10次","強化至滿級"][i],r.get_center()+Vector2(0,-4),15)
		_center_text("%d 金幣 / %d次" % [plan.cost,plan.count],r.get_center()+Vector2(0,14),13)
	var skill_lv=profile.skill_level(inventory_card)
	var cd=Profile.skill_cooldown(int(card.active_skill.cooldown_turns),skill_lv)
	var skill_ok=not _training_locked() and profile.skill_upgrade_reason(inventory_card).is_empty()
	_plate(GROWTH_SKILL,Color("#285a56") if skill_ok else Color("#293143"),GOLD)
	_center_text("技能 Lv.%d CD %d → %d / 80金幣" % [skill_lv,cd,Profile.skill_cooldown(int(card.active_skill.cooldown_turns),skill_lv+1) if skill_ok else cd],GROWTH_SKILL.get_center()+Vector2(0,6),17)
	_plate(GROWTH_EVOLVE,Color("#654d32") if _growth_reason(true).is_empty() else Color("#293143"),GOLD)
	_center_text("已進化" if state.evolved else ("確認進化 / 500金幣" if growth_confirm else "滿級進化 +1★ / 三圍+20% / 500金幣"),GROWTH_EVOLVE.get_center()+Vector2(0,6),17)
	for i in range(4):
		var r=_asc_node(i)
		_plate(r,Color("#285a56") if asc>i else Color("#293143"),GOLD)
		_center_text(["I 生命","II 攻擊","III 回復","IV 能力"][i],r.get_center()+Vector2(0,6),16)
	_plate(GROWTH_ASCEND,Color("#285a56") if profile.ascension_reason(inventory_card).is_empty() and not _training_locked() else Color("#293143"),GOLD)
	var asc_label="昇華已完成" if asc==4 else "昇華 %s · Lv.%d · 通關 %d次 · %d金幣" % [["I","II","III","IV"][asc],Growth.level_required(cap,asc+1),Growth.CLEARS[asc],Growth.COSTS[asc]]
	_center_text(asc_label,GROWTH_ASCEND.get_center()+Vector2(0,6),16)
	var ability=Growth.rules().abilities.get(inventory_card,{}).get("type","")
	_detail_fit_text("IV："+str(Growth.LABELS.get(ability,"")),48,721,444,15,GOLD)
	var eligible=Growth.rules().branches.has(inventory_card)
	_plate(GROWTH_UNLOCK,Color("#285a56") if profile.potential_reason(inventory_card).is_empty() and not _training_locked() else Color("#293143"),GOLD)
	var potential_label="潛能已解放 · 免費切換" if state.get("potential",false) else ("解放 %d金幣 · 試煉%s" % [profile.potential_cost(inventory_card),"完成" if state.get("awakened_trial",false) else "未完成"] if eligible else "潛能解放尚未開放")
	_center_text(potential_label,GROWTH_UNLOCK.get_center()+Vector2(0,6),17)
	if eligible:
		for i in range(2):
			var r=_branch_rect(i)
			var selected=state.get("potential",false) and int(state.get("branch",-1))==i
			_plate(r,Color("#285a56") if selected else Color("#293143"),GOLD,selected)
			_center_text(["A","B"][i]+(" 已啟用" if selected else ""),r.get_center()+Vector2(0,-4),15,GOLD)
			_detail_fit_text(str(Growth.rules().branches[inventory_card][i].label),r.position.x+7,r.position.y+38,r.size.x-14,15)
	var note=growth_notice
	if _training_locked(): note="戰鬥中不可強化"
	if save_failed: note="存檔失敗：瀏覽器儲存受限"
	_detail_fit_text(note,48,873,444,15,Color("#b8dceb"))
	_plate(GROWTH_CLOSE,Color("#294361"),GOLD)
	_center_text("返回背包",GROWTH_CLOSE.get_center()+Vector2(0,6),18)

func _card_texture(id: String, element: int) -> Texture2D:
	var tex=custom_assets.texture_for(id)
	if tex==null:
		tex=HERO_ART.get(id)
	if tex==null:
		tex=GEM_ART[element]
	return tex

func _can_choose_leader(id: String) -> bool:
	return inventory_open and not _growth_locked() and id in profile.team_ids and id!=profile.leader_id

func _open_card_detail(id: String) -> void:
	if profile.catalog.has(id):
		detail_card=id
		detail_scroll=0.0
		detail_scroll_id=-99
		detail_gallery=false
		play_asset_sound("pick")
		queue_redraw()

func _detail_fit_text(value: String, x: float, y: float, width: float, size: int, color: Color=Color.WHITE) -> void:
	var font_size=size
	while font_size>11 and UI_FONT.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>width:
		font_size-=1
	_text(value,x,y,font_size,color)

func _detail_effect_lines(effects: Array, fallback: String) -> Array[String]:
	var lines: Array[String]=[]
	for effect in effects:
		var description=_skill_description(effect)
		if description=="尚未開放":
			description="效果資訊尚未提供"
		var line=""
		for i in range(description.length()):
			var ch=description.substr(i,1)
			if UI_FONT.get_string_size(line+ch,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x>474 and not line.is_empty():
				lines.append(line)
				line=""
			line+=ch
		if not line.is_empty():
			lines.append(line)
	if lines.is_empty():
		lines.append(fallback)
	return lines

func _draw_card_detail() -> void:
	if detail_card.is_empty(): return
	var card: Dictionary=profile.catalog.get(detail_card,{})
	if card.is_empty(): return
	var element=Battle.ELEMENTS.find(card.element)
	var accent: Color=COLORS[element]
	var owned: bool=detail_card in profile.owned
	var state: Dictionary=profile.state_for(detail_card)
	var stats: Dictionary=profile.stats_for(detail_card)
	var race: String=str(DETAIL_RACES.get(str(card.get("race","")),"未知"))
	var black: bool=card.get("black_gold",false)
	var rarity=profile.rarity_for(detail_card)
	var art: Texture2D=custom_assets.texture_for(detail_card)
	if art==null: art=_full_hero_texture(detail_card,_card_texture(detail_card,element))
	_crop_texture(TOWER_ART,Rect2(0,0,540,960),Color(0.24,0.29,0.43))
	draw_rect(Rect2(0,0,540,960),Color(0.015,0.025,0.055,0.78))
	_draw_halo(Vector2(150,261),144,accent,0.40)
	_text("角色圖鑑  ·  "+detail_card,28,31,14,GOLD)
	_detail_fit_text(str(card.name),28,69,362,32,Color("#fff2d6"))
	_panel(DETAIL_CLOSE,Color("#21354d"),GOLD,8)
	_center_text("返回",DETAIL_CLOSE.get_center()+Vector2(0,6),19)
	var ar=Rect2(18,92,259,337)
	_panel(ar,Color("#101d30"),accent,8)
	_fit_art(art,ar.grow(-5))
	_card_border(ar,rarity,black,accent)
	_draw_stars(Vector2(29,ar.end.y-15),rarity,black,12)
	_text("+",ar.end.x-26,ar.position.y+25,21,GOLD)
	_orb(Vector2(309,118),element,22)
	_text(ELEMENT_NAMES[element]+"屬 · "+race,339,123,16,accent.lightened(0.5))
	_detail_fit_text(profile.series_for(detail_card),294,159,220,23,GOLD)
	_detail_fit_text(("黑金 · " if black else "")+str(rarity)+" ★",294,187,220,19,GOLD)
	_text("Lv.%d / %d" % [state.level,profile.level_cap(detail_card)],294,226,22)
	_health_bar(Rect2(295,239,211,9),int(state.xp),Profile.xp_needed(state.level),accent)
	_text("生命",295,279,15,Color("#a7bbcf"))
	_text(str(stats.hp),295,310,29)
	_text("攻擊",295,340,15,Color("#a7bbcf"))
	_text(str(stats.attack),295,365,24,GOLD)
	_text("回復",411,340,15,Color("#a7bbcf"))
	_text(str(stats.recovery),411,365,24)
	_detail_fit_text(("已取得" if owned else "未取得")+"  ·  昇華 %d" % int(state.get("ascension",0)),294,397,224,16,GOLD)
	_detail_fit_text("潛能已解放" if state.get("potential",false) else "潛能未解放",294,422,224,14)
	if inventory_open:
		_plate(DETAIL_GROWTH,Color("#285a56"),GOLD,true)
		_center_text("養成 / 昇華",DETAIL_GROWTH.get_center()+Vector2(0,5),14,GOLD)
	_text("取得方式",28,456,15,accent.lightened(0.4))
	_detail_fit_text(profile.acquisition_for(detail_card),28,480,484,17,GOLD)
	_detail_fit_text(str(card.get("description","")),28,514,484,14)
	draw_texture_rect(FantasyTheme.tex("divider_ornate_gold"),Rect2(42,526,456,9),false)
	var active: Dictionary=card.get("active_skill",{})
	var leader: Dictionary=card.get("leader_skill",{})
	var passive: Dictionary=card.get("passive_skill",{})
	var skill_lv=profile.skill_level(detail_card)
	var sections=[
		["主動技能",str(active.get("name","—")),_detail_effect_lines(Growth.effects(detail_card,state,active.get("effects",[])),"無主動技能"),"Lv.%d · CD %d" % [skill_lv,Profile.skill_cooldown(int(active.get("cooldown_turns",1)),skill_lv)],accent],
		["隊長技能",str(leader.get("name","—")),_detail_effect_lines(leader.get("effects",[]),"無隊長技能"),"擔任隊長時生效",GOLD],
		["被動技能",str(passive.get("name","—")),_detail_effect_lines(passive.get("effects",[]),"無被動技能"),"編入隊伍時生效",Color("#8eaac7")]
	]
	var total=0.0
	for section in sections: total+=56+section[2].size()*22
	detail_scroll_max=maxf(0.0,total-350.0)
	detail_scroll=clampf(detail_scroll,0.0,detail_scroll_max)
	var y=540.0-detail_scroll
	for section in sections:
		var h=56+section[2].size()*22
		if y+18>=549 and y+18<=874:
			_text(section[0],28,y+18,14,section[4].lightened(0.3))
			_detail_fit_text(section[3],370,y+18,140,12,Color("#c4d5e5"))
		if y+41>=555 and y+41<=874: _detail_fit_text(section[1],28,y+41,484,21,GOLD)
		for i in range(section[2].size()):
			var line_y=y+62+i*22
			if line_y>=555 and line_y<=878: _text(section[2][i],28,line_y,17)
		if y+h-4>=548 and y+h-4<=883:
			draw_line(Vector2(28,y+h-4),Vector2(505,y+h-4),Color(section[4],0.40),1,true)
		y+=h
	if detail_scroll_max>0:
		var track=Rect2(524,548,3,330)
		draw_rect(track,Color("#47576b"))
		var f=330.0*350.0/total
		draw_rect(Rect2(524,548+(330-f)*detail_scroll/detail_scroll_max,3,f),GOLD)
	_panel(DETAIL_BACK,Color("#20374e"),Color("#6583a4"),8)
	_center_text("返回上一頁",DETAIL_BACK.get_center()+Vector2(0,6),20)
	var enabled=_can_choose_leader(detail_card)
	_plate(DETAIL_LEADER,Color("#285a56") if enabled else Color("#20374e"),GOLD,enabled)
	var leader_label="目前隊長" if detail_card==profile.leader_id else ("設為隊長" if enabled else ("戰鬥中不可更換" if _growth_locked() else "先編入隊伍"))
	_center_text(leader_label,DETAIL_LEADER.get_center()+Vector2(0,6),18,GOLD if enabled or detail_card==profile.leader_id else Color("#abb8c8"))
	if detail_gallery:
		draw_rect(Rect2(0,0,540,960),Color("#0a101d"))
		_fit_art(art,Rect2(15,55,510,830))
		_card_border(Rect2(15,55,510,830),rarity,black,accent)
		_center_text(str(card.name),Vector2(270,33),24,GOLD)
		_center_text("點擊返回",Vector2(270,929),20,GOLD)

func _show_resonance_feedback(message: String) -> void:
	if not message.is_empty():
		resonance_feedback=message
		resonance_feedback_until=time_clock+6.0

func _refresh_team_summary() -> void:
	team_summary=Battle.new()
	team_summary.setup(catalog_cards,profile.team_ids,Battle.ENCOUNTERS,profile.growth,profile.skill_levels,profile.resonance_id)
	team_summary.set_leader(profile.team_ids.find(profile.leader_id))

func _apply_team_change() -> void:
	if not _growth_locked() and battle.outcome=="active":
		_load_team()
		_sync_display()
	_refresh_team_summary()
	_save_profile()

func _team_tab(i: int) -> Rect2:
	return Rect2(24+i*99,84,96,48)

func _team_card(i: int) -> Rect2:
	return Rect2(24+i*82,190,76,82)

func _team_rule(i: int) -> Rect2:
	return Rect2(24,414+i*41,492,38)

func _finish_rename() -> void:
	if not _growth_locked() and profile.rename_preset(name_editor.text):
		_save_profile()
	name_editor.hide()
	name_editor.release_focus()

func _team_press(pos: Vector2) -> void:
	if artifact_open:
		_artifact_catalog_press(pos)
		return
	if name_editor.visible:
		if TEAM_NAME_SAVE.has_point(pos):
			_finish_rename()
		elif TEAM_NAME_CANCEL.has_point(pos):
			name_editor.hide()
			name_editor.release_focus()
		return
	if not resonance_detail.is_empty():
		if TEAM_DETAIL_CLOSE.has_point(pos):
			resonance_detail=""
		elif TEAM_DETAIL_APPLY.has_point(pos) and not _growth_locked() and profile.choose_resonance(resonance_detail):
			resonance_detail=""
			_apply_team_change()
		return
	if TEAM_ARTIFACT.has_point(pos):
		artifact_open=true
		artifact_selection=profile.equipped_artifact() if not profile.equipped_artifact().is_empty() else "AR01"
		return
	if TEAM_BACK.has_point(pos):
		team_open=false
		return
	if TEAM_NONE.has_point(pos) and not _growth_locked():
		profile.choose_resonance("")
		_apply_team_change()
		return
	if TEAM_RENAME.has_point(pos) and not _growth_locked():
		name_editor.text=str(profile.presets[profile.preset_index].name)
		name_editor.show()
		name_editor.grab_focus()
		name_editor.select_all()
		return
	for i in range(5):
		if _team_tab(i).has_point(pos):
			if not _growth_locked() and profile.switch_preset(i):
				inventory_slot=0
				inventory_card=profile.team_ids[0]
				_apply_team_change()
			return
	for i in range(6):
		if _team_card(i).has_point(pos):
			if pos.y>=248:
				if not _growth_locked() and profile.choose_leader(profile.team_ids[i]):
					_apply_team_change()
			else:
				team_open=false
				inventory_slot=i
				inventory_card=profile.team_ids[i]
				filters=[0,0,0,0,0]
				for j in range(catalog_cards.size()):
					if catalog_cards[j].id==inventory_card:
						inventory_page=j/PAGE_SIZE
						break
			return
	for i in range(Resonance.RULES.size()):
		if _team_rule(i).has_point(pos):
			resonance_detail=Resonance.RULES[i].id
			return

func _draw_team_editor() -> void:
	if artifact_open:
		_draw_artifact_catalog()
		return
	_crop_texture(TOWER_ART,Rect2(0,0,540,960),Color(0.25,0.30,0.42))
	draw_rect(Rect2(0,0,540,960),Color(0.035,0.065,0.11,0.88))
	_plate(Rect2(14,12,512,62),Color("#192e42"),GOLD,true)
	_center_text("隊伍編成 · 共鳴",Vector2(270,52),27,GOLD)
	for i in range(5):
		var tab=_team_tab(i)
		_plate(tab,Color("#285a56") if i==profile.preset_index else Color("#192938"),GOLD,i==profile.preset_index)
		_center_text("隊伍 %d" % (i+1),tab.get_center()+Vector2(0,5),17)
	_detail_fit_text(str(profile.presets[profile.preset_index].name),28,167,350,24,GOLD)
	_plate(TEAM_RENAME,Color("#294361"),GOLD)
	_center_text("改名",TEAM_RENAME.get_center()+Vector2(0,5),17)
	for i in range(6):
		var rect=_team_card(i)
		var card: Dictionary=profile.catalog[profile.team_ids[i]]
		var element=Battle.ELEMENTS.find(card.element)
		_plate(rect,Color("#182c40"),GOLD if card.id==profile.leader_id else COLORS[element],card.id==profile.leader_id)
		_crop_texture(_card_texture(str(card.id),element),Rect2(rect.position+Vector2(4,4),Vector2(68,55)))
		draw_texture_rect(FantasyTheme.tex(FantasyTheme.rarity(profile.rarity_for(str(card.id)),card.get("black_gold",false))),Rect2(rect.position+Vector2(2,2),Vector2(72,59)),false)
		_center_text("隊長" if card.id==profile.leader_id else "設隊長",rect.position+Vector2(38,75),13,GOLD)
	_center_text("點立繪更換隊員 · 點下方設隊長",Vector2(270,288),14)
	var attack=0
	for card in team_summary.team:
		attack+=card.attack
	_center_text("生命 %d  基礎攻擊 %d  回復 %d" % [team_summary.max_hp,attack,team_summary.recovery],Vector2(270,312),17,GOLD)
	var comp=Resonance.composition(profile.team_members())
	var elements=[]
	var races=[]
	for e in Resonance.ELEMENTS:
		elements.append(Resonance.ELEMENT_NAMES[Resonance.ELEMENTS.find(e)]+str(comp.elements.get(e,0)))
	for race in comp.races:
		races.append(Resonance.RACES.get(race,race)+str(comp.races[race]))
	_center_text("屬性："+ " · ".join(elements),Vector2(270,334),15)
	_detail_fit_text("種族："+" · ".join(races),28,355,484,15)
	var equipped=Artifact.get_rule(profile.equipped_artifact())
	_plate(TEAM_ARTIFACT,Color("#285a56"),GOLD,true)
	if not equipped.is_empty(): _draw_artifact_icon(equipped,Rect2(30,368,36,36))
	_detail_fit_text("星痕神器 · "+str(equipped.get("name","未裝備")),74,391,308,17,GOLD)
	_text("圖鑑 %d/15" % profile.artifact_owned.size(),411,391,14)
	for i in range(Resonance.RULES.size()):
		var rule: Dictionary=Resonance.RULES[i]
		var rect=_team_rule(i)
		var missing=Resonance.missing(rule,profile.team_members())
		var active=profile.resonance_id==rule.id
		_plate(rect,Color("#285a56") if active else Color("#1d3043"),GOLD if missing.is_empty() else Color("#667187"),active)
		_text(rule.name,36,rect.position.y+27,19,GOLD if missing.is_empty() else Color("#c6cdd6"))
		_detail_fit_text("已啟用" if active else ("可選擇" if missing.is_empty() else missing),230,rect.position.y+27,276,16,Color("#b8dceb") if missing.is_empty() else Color("#abb8c8"))
	_detail_fit_text("戰鬥中不可更換隊伍或共鳴" if _growth_locked() else (profile.resonance_notice if not profile.resonance_notice.is_empty() else "每組隊伍限選一種共鳴 · 設定自動保存"),28,884,484,15)
	_plate(TEAM_BACK,Color("#294361"),GOLD)
	_center_text("返回背包",TEAM_BACK.get_center()+Vector2(0,6),19)
	_plate(TEAM_NONE,Color("#293143") if _growth_locked() else Color("#285a56"),GOLD)
	_center_text("停用共鳴",TEAM_NONE.get_center()+Vector2(0,6),19)
	if not resonance_detail.is_empty():
		var rule=Resonance.get_rule(resonance_detail)
		var missing=Resonance.missing(rule,profile.team_members())
		draw_rect(Rect2(0,0,540,960),Color(0,0,0,0.73))
		_plate(Rect2(40,280,460,490),Color("#1d3043"),GOLD,true)
		_center_text(rule.name,Vector2(270,332),30,GOLD)
		var desc=str(rule.description)
		for i in range(0,desc.length(),18):
			_text(desc.substr(i,18),66,396+30*floori(i/18.0),20)
		_detail_fit_text("條件："+Resonance.requirement(rule),66,536,410,17)
		_detail_fit_text("符合資格" if missing.is_empty() else missing,66,570,410,19,GOLD)
		_center_text("獨立於隊長技 · 不與其他共鳴疊加",Vector2(270,635),17)
		_plate(TEAM_DETAIL_CLOSE,Color("#294361"),GOLD)
		_center_text("返回",TEAM_DETAIL_CLOSE.get_center()+Vector2(0,6),20)
		_plate(TEAM_DETAIL_APPLY,Color("#285a56") if missing.is_empty() and not _growth_locked() else Color("#293143"),GOLD)
		_center_text("啟用" if not _growth_locked() else "戰鬥中鎖定",TEAM_DETAIL_APPLY.get_center()+Vector2(0,6),20)
	if name_editor.visible:
		draw_rect(Rect2(0,0,540,960),Color(0,0,0,0.73))
		_plate(Rect2(40,380,460,240),Color("#1d3043"),GOLD,true)
		_center_text("修改隊伍名稱",Vector2(270,430),25,GOLD)
		_plate(TEAM_NAME_CANCEL,Color("#294361"),GOLD)
		_center_text("取消",TEAM_NAME_CANCEL.get_center()+Vector2(0,6),20)
		_plate(TEAM_NAME_SAVE,Color("#285a56"),GOLD)
		_center_text("保存",TEAM_NAME_SAVE.get_center()+Vector2(0,6),20)

func _draw_inventory() -> void:
	if not inventory_open:
		return
	if team_open:
		_draw_team_editor()
		return
	if filter_open:
		_draw_filters()
		return
	_crop_texture(TOWER_ART,Rect2(0,0,540,960),Color(0.25,0.30,0.42))
	draw_rect(Rect2(0,0,540,960),Color(0.035,0.065,0.11,0.82))
	_plate(Rect2(14,12,512,83),Color("#192e42"),GOLD,true)
	_glyph("cards",Vector2(46,52),GOLD)
	_text("卡片背包",81,48,27,GOLD)
	_text("收藏 %d/%d  ·  通關 %d" % [profile.owned.size(),catalog_cards.size(),profile.clears],81,76,16,Color("#d9e2eb"))
	_plate(FILTER_BUTTON,Color("#285a56") if filters!=[0,0,0,0,0] else Color("#253c50"),GOLD,true)
	_center_text("篩選 %d" % _filtered_cards().size(),FILTER_BUTTON.get_center()+Vector2(0,5),16,GOLD)
	_glyph("coin",Vector2(422,42),GOLD)
	_text(str(profile.gold),445,48,18,GOLD)
	_plate(TEAM_BUTTON,Color("#285a56"),GOLD,true)
	_center_text("隊伍編成 · "+str(profile.presets[profile.preset_index].name)+" · 共鳴",TEAM_BUTTON.get_center()+Vector2(0,5),15,GOLD)
	for i in range(profile.team_ids.size()):
		var rect=_inventory_team_rect(i)
		var card: Dictionary=profile.catalog[profile.team_ids[i]]
		var element=Battle.ELEMENTS.find(card.element)
		_plate(rect,Color("#182c40"),GOLD if i==inventory_slot else COLORS[element],i==inventory_slot)
		_crop_texture(_card_texture(str(card.id),element),Rect2(rect.position+Vector2(4,4),Vector2(68,60)))
		draw_rect(Rect2(rect.position+Vector2(4,61),Vector2(68,15)),Color("#122031"))
		_center_text("隊長" if card.id==profile.leader_id else "隊伍 %d" % (i+1),rect.position+Vector2(38,75),11,GOLD if card.id==profile.leader_id or i==inventory_slot else Color("#c2cddd"))
	_center_text(profile.resonance_notice if not profile.resonance_notice.is_empty() else ("點卡面看詳情 · 點卡名選擇編隊" if not battle.encounter_started or battle.outcome!="active" else "戰鬥中不可更換隊伍"),Vector2(270,209),13,Color("#a7bbcf"))
	draw_line(Vector2(24,225),Vector2(516,225),Color(GOLD,0.55),1,true)
	for page in _visible_page_tabs():
		var tab=_inventory_page_tab_rect(page)
		var series=_inventory_page_series(page)
		_plate(tab,Color("#345c66") if page==inventory_page else Color("#192938"),GOLD,page==inventory_page)
		var first="·".join(series.slice(0,2)) if _page_count()<=4 else "第%d頁" % (page+1)
		var second="·".join(series.slice(2,4)) if series.size()>2 and _page_count()<=4 else "%d/%d" % [page+1,_page_count()]
		_center_text(first,tab.get_center()+Vector2(0,-2),11,GOLD if page==inventory_page else Color("#d6e3ee"))
		_center_text(second,tab.get_center()+Vector2(0,10),11,GOLD if page==inventory_page else Color("#d6e3ee"))
	_plate(INVENTORY_PREV,Color("#294361") if inventory_page>0 else Color("#192938"),GOLD)
	_plate(INVENTORY_NEXT,Color("#294361") if inventory_page<_page_count()-1 else Color("#192938"),GOLD)
	_center_text("上一頁",INVENTORY_PREV.get_center()+Vector2(0,5),13)
	_center_text("下一頁",INVENTORY_NEXT.get_center()+Vector2(0,5),13)
	var visible_cards=_filtered_cards()
	for i in range(mini(PAGE_SIZE,visible_cards.size()-inventory_page*PAGE_SIZE)):
		var card: Dictionary=visible_cards[inventory_page*PAGE_SIZE+i]
		var rect=_inventory_card_rect(i)
		var element=Battle.ELEMENTS.find(card.element)
		var owned_card=card.id in profile.owned
		var picked=card.id==inventory_card
		_plate(rect,Color("#1d1520") if card.get("black_gold",false) else (Color("#24364a") if owned_card else Color("#111d2a")),GOLD if picked or card.get("black_gold",false) else COLORS[element].darkened(0.2),picked)
		_crop_texture(_card_texture(str(card.id),element),Rect2(rect.position+Vector2(4,4),Vector2(88,82)),Color.WHITE if owned_card else Color(0.42,0.42,0.45))
		_card_border(Rect2(rect.position+Vector2(2,2),Vector2(92,86)),profile.rarity_for(str(card.id)),card.get("black_gold",false),COLORS[element])
		_draw_stars(rect.position+Vector2(5,66),profile.rarity_for(str(card.id)),card.get("black_gold",false),10)
		if card.id in profile.team_ids:
			draw_texture_rect(FantasyTheme.tex("iconCheck_bronze"),Rect2(rect.position+Vector2(71,47),Vector2(18,18)),false)
		_panel(Rect2(rect.position+Vector2(5,5),Vector2(20,20)),Color("#0c1828"),COLORS[element],4)
		_center_text(ELEMENT_NAMES[element],rect.position+Vector2(15,19),12)
		if card.get("black_gold",false):
			_panel(Rect2(rect.position+Vector2(60,5),Vector2(30,19)),Color("#17121a"),GOLD,3)
			_center_text("黑金",rect.position+Vector2(75,19),11,GOLD)
		draw_rect(Rect2(rect.position+Vector2(4,69),Vector2(88,17)),Color(0.03,0.06,0.11,0.90))
		_center_text("Lv.%d" % profile.state_for(str(card.id)).level if owned_card else "未取得",rect.position+Vector2(48,82),11,GOLD if owned_card else Color("#b3bdc7"))
		_center_text(str(card.name),rect.position+Vector2(48,101),12,Color("#e8e4d6") if owned_card else Color("#909eae"))
	if visible_cards.is_empty():
		_center_text("沒有符合條件的卡片",Vector2(270,400),22,GOLD)
	var card: Dictionary=profile.catalog.get(inventory_card,{})
	_plate(Rect2(18,590,504,291),Color("#1c3044"),GOLD,true)
	if not card.is_empty():
		var element=Battle.ELEMENTS.find(card.element)
		var stats: Dictionary=profile.stats_for(inventory_card)
		_crop_texture(_card_texture(inventory_card,element),Rect2(30,604,96,96))
		draw_rect(Rect2(30,604,96,96),COLORS[element],false,2)
		_text(str(card.name),140,627,23,GOLD)
		_text("Lv.%d   %d★  ·  %s屬%s" % [profile.state_for(inventory_card).level,profile.rarity_for(inventory_card),ELEMENT_NAMES[element],(" · "+str(card.series)) if card.has("series") else ""],140,654,17,Color("#c9d9e5"))
		_text("生命 %d  攻擊 %d  回復 %d" % [stats.hp,stats.attack,stats.recovery],140,681,15)
		draw_line(Vector2(30,711),Vector2(510,711),Color(GOLD,0.40),1,true)
		_text("主動技能",32,737,15,Color("#afc4d0"))
		_text(str(card.active_skill.name)+"  CD "+str(Profile.skill_cooldown(int(card.active_skill.cooldown_turns),profile.skill_level(inventory_card))),132,737,18,GOLD)
		var y=758 if card.active_skill.effects.size()>2 else 765
		for effect in card.active_skill.effects:
			_detail_fit_text(_skill_description(effect),32,y,474,15)
			y+=18 if card.active_skill.effects.size()>2 else 23
		if card.has("leader_skill"):
			_text("隊長技能："+str(card.leader_skill.name),32,816,15,GOLD)
			_detail_fit_text(_skill_description(card.leader_skill.effects[0]),32,838,474,14)
		var note="存檔失敗：瀏覽器儲存受限" if save_failed else ("已取得" if card.id in profile.owned else profile.acquisition_for(inventory_card))
		_detail_fit_text(note,32,864,315,13,Color("#ffbb98") if save_failed else Color("#adddcc"))
		_plate(INVENTORY_GROWTH,Color("#285a56"),GOLD,true)
		_center_text("成長／強化",INVENTORY_GROWTH.get_center()+Vector2(0,5),15,GOLD)
	_plate(INVENTORY_CLOSE,Color("#243b50"),GOLD)
	_center_text("返回主塔" if home_open else "返回戰鬥",INVENTORY_CLOSE.get_center()+Vector2(0,6),18)
	_plate(INVENTORY_EQUIP,Color("#285a56") if _can_equip() else Color("#293143"),GOLD if _can_equip() else Color("#66728a"),_can_equip())
	_center_text("編入隊伍" if battle.outcome=="active" else "下次挑戰生效",INVENTORY_EQUIP.get_center()+Vector2(0,6),18)
	_draw_growth()

func _activate_skill() -> void:
	var epoch=combat_epoch
	var i=skill_index
	var previous_enemy=battle.enemy_hp
	var previous_states=battle.enemy_states()
	var result=battle.cast_skill(i,model)
	if result.is_empty():
		return
	skill_index=-1
	skill_flash=result.changed
	skill_flash_until=time_clock+0.6
	_sync_display()
	status=str(battle.team[i].skill.name)+"！"
	_show_resonance_feedback(battle.resonance_event)
	if profile.catalog[battle.team[i].id].get("black_gold",false):
		black_fx_until=time_clock+1.2
		black_fx_color=COLORS[battle.team[i].element]
		play_asset_sound("victory",0.85)
	if result.heal>0:
		_start_fx("heal",result.heal)
		play_asset_sound("heal")
	if result.damage>0:
		resolving=true
		shown_enemy_hp=previous_enemy
		shown_enemies=previous_states
		fx_target_index=int(result.target)
		shown_damage=0
		active_attacker=i
		_start_fx("travel",int(result.damage))
		await get_tree().create_timer(ATTACK_TRAVEL).timeout
		if epoch!=combat_epoch: return
		shown_enemy_hp=battle.enemy_hp
		shown_enemies=battle.enemy_states()
		shown_damage=int(result.damage)
		_start_fx("impact",int(result.damage))
		play_asset_sound("attack",1.0,battle.team[i].element)
		await get_tree().create_timer(ATTACK_IMPACT).timeout
		if epoch!=combat_epoch: return
		active_attacker=-1
		fx_mode=""
		await _finish_encounter()
		if epoch!=combat_epoch: return
		resolving=false
	queue_redraw()

func _target_label(target) -> String:
	if target is Dictionary:
		if target.has("element"):
			return ELEMENT_NAMES[Battle.ELEMENTS.find(target.element)]+"屬"
		if target.has("race"):
			return str(DETAIL_RACES.get(target.race,"種族"))
	return "全隊"

func _condition_label(condition: Dictionary) -> String:
	var parts: Array[String]=[]
	if condition.has("all_team_race"):
		parts.append("全隊6名"+str(DETAIL_RACES.get(condition.all_team_race,"")))
	if condition.has("enemy_elements"):
		var enemy_names: Array[String]=[]
		for enemy_element in condition.enemy_elements:
			enemy_names.append(ELEMENT_NAMES[Battle.ELEMENTS.find(enemy_element)])
		parts.append("敵人為"+"／".join(enemy_names)+"屬")
	if condition.has("min_team_elements"):
		for element in condition.min_team_elements:
			parts.append("隊伍至少 %d 名%s屬角色" % [int(condition.min_team_elements[element]),ELEMENT_NAMES[Battle.ELEMENTS.find(element)]])
	if condition.has("min_match_streak"):
		for element in condition.min_match_streak:
			parts.append("連續 %d 回合消除%s符石" % [int(condition.min_match_streak[element]),ELEMENT_NAMES[Battle.ORBS.find(element)]])
	if condition.has("min_distinct_matched_elements"):
		parts.append("消除至少 %d 種攻擊符石" % int(condition.min_distinct_matched_elements))
	if condition.has("min_natural_combo"):
		parts.append("實際消除 %d Combo 以上" % int(condition.min_natural_combo))
	if condition.has("min_groups"):
		for element in condition.min_groups:
			parts.append("消除至少 %d 組%s符石" % [int(condition.min_groups[element]),ELEMENT_NAMES[Battle.ORBS.find(element)]])
	if condition.has("min_enhanced"):
		for element in condition.min_enhanced:
			parts.append("消除至少 %d 顆%s強化符石" % [int(condition.min_enhanced[element]),ELEMENT_NAMES[Battle.ORBS.find(element)]])
	if condition.has("min_combo"):
		parts.append("%d Combo 以上" % int(condition.min_combo))
	if condition.has("min_distinct_attack_elements"):
		parts.append("消除隊伍中 %d 種攻擊屬性" % int(condition.min_distinct_attack_elements))
	if condition.has("max_hp_fraction"):
		parts.append("生命不超過 %d%%" % roundi(float(condition.max_hp_fraction)*100))
	if condition.has("min_matched_orbs"):
		for element in condition.min_matched_orbs:
			parts.append("消除至少 %d 顆%s符石" % [int(condition.min_matched_orbs[element]),ELEMENT_NAMES[Battle.ORBS.find(element)]])
	return "、".join(parts)

func _skill_description(effect: Dictionary) -> String:
	match effect.type:
		"attack_multiplier","hp_multiplier","recovery_multiplier","conditional_attack_multiplier":
			var stat: String={"attack_multiplier":"攻擊","hp_multiplier":"生命","recovery_multiplier":"回復","conditional_attack_multiplier":"攻擊"}[effect.type]
			var condition=_condition_label(effect.get("condition",{}))
			return (condition+"，" if not condition.is_empty() else "")+_target_label(effect.get("target","team"))+stat+" ×"+str(effect.multiplier)
		"leader_skyfall": return "消除%s珠後，前%d次落珠：%s珠權重 ×%s" % [ELEMENT_NAMES[Battle.ORBS.find(effect.element)],int(effect.waves),ELEMENT_NAMES[Battle.ORBS.find(effect.element)],str(effect.weight)]
		"skyfall_buff": return "%d回合前%d次落珠：%s珠權重 ×%s" % [int(effect.turns),int(effect.waves),ELEMENT_NAMES[Battle.ORBS.find(effect.element)],str(effect.weight)]
		"leader_rune_power": return "每顆強化%s珠額外增加 %d%% 基礎攻擊力" % [ELEMENT_NAMES[Battle.ELEMENTS.find(effect.element)],roundi(float(effect.bonus)*100)]
		"leader_orb_echo":
			var labels=["水","火","木","光","暗","心"]
			var target=Battle.ORBS.find(effect.get("target_orb",effect.get("element","")))
			var source=Battle.ORBS.find(effect.source_orb)
			return "%s符石兼具%s %d%% %s效果" % [labels[source],labels[target],roundi(float(effect.fraction)*100),"回復" if target==5 else "攻擊"]
		"leader_charge": return ("連續" if effect.get("consecutive",false) else "")+"消除火符石累積 1 能量；%d 次後火屬攻擊 ×%s" % [int(effect.needed),str(effect.multiplier)]
		"leader_overheal_guard": return "溢出的回復抵擋本回合敵方攻擊，上限生命 %d%%" % roundi(float(effect.fraction)*100)
		"leader_combo_bonus": return "消除至少 4 種攻擊符石，額外 %d Combo" % int(effect.amount)
		"pattern_board": return "排成六色三連符石陣（保留異常限制）"
		"sacrifice_hp": return "消耗當前生命 %d%%（至少保留1點）" % roundi(float(effect.fraction)*100)
		"blood_pact": return "將生命降至不超過 %d%%，不會死亡" % roundi(float(effect.fraction)*100)
		"leader_time": return "轉珠時間 +%s 秒" % str(effect.seconds)
		"leader_guard":
			var condition=_condition_label(effect.get("condition",{}))
			return (condition+"，" if not condition.is_empty() else "")+"全隊減傷 %d%%" % roundi(float(effect.fraction)*100)
		"cleanse_marks":
			var label="鎖定、冰凍或燃燒"
			if effect.has("marks"): label="冰凍" if int(effect.marks[0])==3 else "燃燒" if int(effect.marks[0])==4 else "鎖定" if effect.marks.size()==1 else label
			return "解除最多 %d 顆符石的%s" % [int(effect.count),label]
		"regen": return "%d回合每回合回復最大生命 %d%%" % [int(effect.turns),roundi(float(effect.fraction)*100)]
		"armor_break": return "%d回合敵方防禦降低 %d%%" % [int(effect.turns),roundi(float(effect.fraction)*100)]
		"enhance_orbs": return "強化最多 %d 顆%s符石" % [int(effect.count),ELEMENT_NAMES[Battle.ORBS.find(effect.element)]]
		"convert_orbs":
			return "%s符石 → %s符石（最多 %d 顆）" % [ELEMENT_NAMES[Battle.ORBS.find(effect.from)],ELEMENT_NAMES[Battle.ORBS.find(effect.to)],int(effect.count)]
		"recharge_allies": return "其他隊員技能冷卻減少 %d 回合" % int(effect.amount)
		"recovery_buff": return "%d 回合隊伍回復 ×%s" % [int(effect.turns),str(effect.multiplier)]
		"create_orbs": return "隨機將最多 %d 顆轉為%s符石" % [int(effect.count),ELEMENT_NAMES[Battle.ORBS.find(effect.element)]]
		"passive_attack": return _condition_label(effect.get("condition",{}))+"，自身攻擊 ×"+str(effect.multiplier)
		"passive_recovery": return "自身回復力 ×%s" % str(effect.multiplier)
		"passive_guard": return _condition_label(effect.get("condition",{}))+"，隊伍減傷 %d%%" % roundi(float(effect.fraction)*100)
		"passive_followup": return _condition_label(effect.condition)+"，自身追擊 %d 次 ×%s" % [int(effect.hits),str(effect.multiplier)]
		"passive_energy": return "施技或消除自身屬性各蓄1能量（上限%d），滿能普攻追擊 ×%s 並清空；每次新戰鬥歸零" % [int(effect.cap),str(effect.multiplier)]
		"passive_time": return "轉珠時間 +%s 秒" % str(effect.seconds)
		"heal":
			return "恢復隊伍最大生命的 %d%%" % roundi(float(effect.fraction)*100)
		"damage_reduction":
			return "%d 回合內受到傷害降低 %d%%" % [int(effect.turns),roundi(float(effect.fraction)*100)]
		"enemy_delay": return ("敵方攻擊延遲 %d 回合" % int(effect.turns))+("（全隊共用3回合限制）" if effect.get("limited",false) else "")
		"direct_damage":
			var desc="立即造成攻擊力 ×%s 傷害" % str(effect.multiplier)
			if effect.has("pierce_fraction"):
				desc+="，穿透屬性盾 %d%%" % roundi(float(effect.pierce_fraction)*100)
			return desc
		"guard_pierce": return "%d回合%s普攻穿透敵盾 %d%%" % [int(effect.turns),_target_label(effect.target),roundi(float(effect.fraction)*100)]
		"attack_buff":
			var condition=_condition_label(effect.get("condition",{}))
			return "%d 回合" % int(effect.turns)+(condition+"，" if not condition.is_empty() else "")+_target_label(effect.target)+"攻擊 ×"+str(effect.multiplier)
		"extend_move_time": return "%d 回合轉珠時間 +%s 秒" % [int(effect.turns),str(effect.seconds)]
		"extra_combo": return "%d 回合額外 %d Combo" % [int(effect.turns),int(effect.amount)]
		"extra_attack": return "%d 回合" % int(effect.turns)+_condition_label(effect.get("condition",{}))+" 自身追擊 %d 次 ×%s" % [int(effect.hits),str(effect.multiplier)]
		"enemy_defense_reduction": return "%d 回合敵方受到傷害 +%d%%" % [int(effect.turns),roundi(float(effect.fraction)*100)]
	return "尚未開放"

func _draw_skill() -> void:
	if skill_index<0:
		return
	var card: Dictionary=battle.team[skill_index]
	var skill: Dictionary=card.skill
	draw_rect(Rect2(0,0,540,960),Color(0.02,0.03,0.08,0.73))
	_plate(Rect2(38,250,464,460),Color("#152b41"),GOLD,true)
	_crop_texture(_card_texture(str(card.id),int(card.element)),Rect2(218,262,104,80))
	draw_rect(Rect2(218,262,104,80),COLORS[int(card.element)],false,2)
	_center_text("主動技能",Vector2(270,364),15,GOLD)
	_center_text(str(card.name),Vector2(270,389),18)
	_center_text(str(skill.get("name","—")),Vector2(270,424),26,GOLD)
	var y=455 if skill.get("effects",[]).size()>2 else 461
	for effect in skill.get("effects",[]):
		var desc=_skill_description(effect)
		var size=18
		while size>11 and UI_FONT.get_string_size(desc,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>420:
			size-=1
		_center_text(desc,Vector2(270,y),size)
		y+=22 if skill.get("effects",[]).size()>2 else 33
	_center_text("技能 Lv.%d · 冷卻 %d 回合" % [card.skill_level,int(skill.get("cooldown_turns",0))],Vector2(270,528),17,Color("#a0b9d8"))
	var reason=battle.skill_reason(skill_index,model)
	var cd=battle.skill_cd[skill_index]
	var label="可以施放" if reason.is_empty() else reason
	if cd>0:
		label+="（%d）" % cd
	_center_text(label,Vector2(270,557),19,Color("#85e6b4") if reason.is_empty() else Color("#db9b87"))
	if skill_index==battle.leader_index:
		_center_text("隊長："+str(card.leader.name),Vector2(270,581),14,GOLD)
		_center_text("點立繪查看隊長與被動技能",Vector2(270,603),13)
	elif not card.passive.is_empty():
		_center_text("被動："+str(card.passive.name),Vector2(270,581),14,GOLD)
		var passive_effect: Dictionary=card.passive.effects[0]
		if passive_effect.type=="passive_energy":
			_center_text("能量 %d/%d · 點立繪查看被動" % [battle.energy[skill_index],int(passive_effect.cap)],Vector2(270,603),13)
		else:
			_detail_fit_text(_skill_description(passive_effect),60,603,420,13,Color.WHITE)
	_plate(SKILL_CLOSE,Color("#24374f"),GOLD)
	_center_text("取消",SKILL_CLOSE.get_center()+Vector2(0,7),20)
	_plate(SKILL_CAST,Color("#285a56") if reason.is_empty() else Color("#293143"),GOLD if reason.is_empty() else Color("#66728a"),reason.is_empty())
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
		var delay = float(i%Board.W)*0.006
		var duration = clampf(0.10+sqrt(float(distance))*0.067,0.15,0.28)
		var source = ORIGIN+Vector2(i%Board.W,from_row)*CELL+Vector2(CELL/2.0,CELL/2.0)
		drops[i]={"from":source,"start":time_clock+delay,"duration":duration}
		latest=maxf(latest,delay+duration)
	return latest

func _resolve() -> void:
	var epoch=combat_epoch
	resolving=true
	fx_mode=""
	skill_flash.clear()
	_sync_display()
	shown_damage=0
	combo=0
	combo_feedback={}
	counts=[0,0,0,0,0,0]
	turns+=1
	status="結算連擊中"
	var turn_groups: Array = []
	# Finish the last swap before displaying any match result.
	await get_tree().create_timer(SWAP_SECONDS).timeout
	if epoch!=combat_epoch: return
	motions.clear()
	var cascades=0
	while cascades<64:
		var groups = model.matches()
		if groups.is_empty():
			if not model.is_full():
				var repair_origins = model.repair_empty()
				var repair_duration = _start_falls(repair_origins)
				queue_redraw()
				await get_tree().create_timer(repair_duration+0.015).timeout
				if epoch!=combat_epoch: return
				drops.clear()
				cascades+=1
				continue
			break
		cascades+=1
		for group in groups:
			var enhanced=0
			for i in group:
				if model.mark_at(i)==Board.Mark.ENHANCED:
					enhanced+=1
			turn_groups.append(model.group_record(group,cascades-1))
			combo+=1
			combo_feedback=battle.combo_breakdown(turn_groups)
			play_asset_sound("match",minf(1.5,1.0+0.06*(combo-1)))
			combo_age=0.0
			match_age=0.0
			flash.clear()
			for i in group:
				counts[model.cells[i]]+=1
				flash[i]=true
				total_score+=10
			await get_tree().create_timer(MATCH_SECONDS).timeout
			if epoch!=combat_epoch: return
			model.clear_groups([group])
			flash.clear()
		# All groups belong to the same wave. Apply one gravity pass.
		var origins = model.refill(battle.skyfall_weights(cascades,turn_groups))
		var duration = _start_falls(origins)
		play_asset_sound("drop")
		await get_tree().create_timer(duration+0.015).timeout
		if epoch!=combat_epoch: return
		drops.clear()
	if not model.is_full() or not model.matches().is_empty():
		var saved_burn_touches = model.burn_touches
		var saved_terrain=model.terrain.duplicate()
		var saved_races=model.races.duplicate()
		var special=bool(battle.enemy.get("law",false))
		model.reset(model.rng.randi() if not long_mode.is_empty() or special else -1)
		if special:
			model.terrain.assign(saved_terrain)
			model.races.assign(saved_races)
		model.burn_touches=saved_burn_touches
	drops.clear()
	flash.clear()
	queue_redraw()
	var burn_damage=roundi(battle.max_hp*0.025*mini(model.burn_touches,8))
	model.burn_touches=0
	model.thaw()
	battle.resolve(turn_groups,burn_damage)
	_show_resonance_feedback(battle.resonance_event)
	var law_text=[]
	var race_code=int(battle.last.get("race_effect",{}).get("code",0))
	if race_code>0: law_text.append(Board.RACE_NAMES[race_code]+"族印記 · "+["","冷卻-1","攻擊+15%","攻擊+20%","護盾8%","追擊20%","回血5%","蓄能+1"][race_code])
	if battle.last.terrain_heal>0: law_text.append("星光 +%d" % battle.last.terrain_heal)
	if battle.last.terrain_damage>0: law_text.append("裂痕 -%d" % battle.last.terrain_damage)
	if not law_text.is_empty(): _show_resonance_feedback(" · ".join(law_text))
	combo=int(battle.last.get("effective_combo",combo))
	combo_feedback={"natural":battle.last.natural_combo,"first":battle.last.turn_data.first_combo,"extra":battle.last.turn_data.extra_combo,"effective":combo,"bonus_percent":roundi((battle.combo_multiplier(combo)-1.0)*100)}
	await _animate_combat()
	if epoch!=combat_epoch: return
	if battle.outcome=="active" and battle.phase_event.is_empty():
		battle.prepare_law_turn(model,not turn_groups.is_empty())
	await _finish_encounter()
	if epoch!=combat_epoch: return
	if not model.law_notice.is_empty(): status=model.law_notice

	if not model.is_full():
		model.repair_empty()
		if not model.matches().is_empty():
			model.reset(model.rng.randi() if not long_mode.is_empty() else -1)
	drops.clear()
	flash.clear()
	resolving=false
	elapsed=0.0
	queue_redraw()

func _finish_encounter() -> void:
	var epoch=combat_epoch
	if not battle.phase_event.is_empty() and battle.outcome=="active":
		battle.phase_entry_marks(model)
		floor_banner=battle.phase_event
		_sync_display()
		await get_tree().create_timer(0.40).timeout
		if epoch!=combat_epoch: return
		floor_banner=""
		battle.phase_event=""
	if not long_mode.is_empty():
		_finish_long_floor()
		return
	if battle.outcome=="floor_clear":
		floor_banner="第 %d 層通過" % (battle.floor_index+1)
		status=floor_banner
		await get_tree().create_timer(FLOOR_OUT).timeout
		if epoch!=combat_epoch: return
		battle.advance_floor()
		_show_resonance_feedback(battle.resonance_event)
		battle.entry_marks(model)
		_sync_display()
		floor_banner="首領出現！" if battle.enemy.boss else "第 %d 層" % (battle.floor_index+1)
		await get_tree().create_timer(0.45 if battle.enemy.boss else FLOOR_IN).timeout
		if epoch!=combat_epoch: return
		floor_banner=""
	battle_age=0.0
	if battle.outcome in ["won","lost"]:
		if settlement_pending or not result_data.is_empty(): return
		settlement_pending=true
		var won=battle.outcome=="won"
		var earned: Dictionary={}
		var before=profile.artifact_owned.duplicate()
		var growth_before=profile.growth.duplicate(true)
		var money_before=profile.gold
		if won and not rewarded_run:
			rewarded_run=true
			if not adventure_id.is_empty():
				earned=profile.award_adventure(adventure_id,battle.run_result(),adventure_run_id,battle.team)
				adventure_reward=earned
			elif stage_region>=0:
				earned=profile.award_stage(stage_region,stage_difficulty)
				if not earned.is_empty(): profile.record_growth_clear(battle.team)
			else:
				var reward=profile.award_clear()
				profile.record_growth_clear(battle.team)
				earned={"card":reward,"gold":profile.gold-money_before,"xp":Profile.CLEAR_XP}
			_save_profile()
		var stage=Adventure.get_stage(adventure_id) if not adventure_id.is_empty() else {}
		var name_text=str(stage.get("name","")) if not stage.is_empty() else (Stages.NAMES[stage_region] if stage_region>=0 else "灰岩之境")
		var difficulty=("%d★" % int(stage.get("stars",1))) if not stage.is_empty() else (Stages.DIFFICULTIES[stage_difficulty] if stage_region>=0 else "普通")
		var goals=[]
		for i in earned.get("goals",[]): goals.append(Adventure.objective_label(stage.objectives[i]))
		var artifacts=profile.artifact_owned.filter(func(id): return not id in before)
		play_asset_sound("victory" if won else "defeat")
		floor_banner="挑戰成功" if won else "挑戰失敗"
		await get_tree().create_timer(0.30).timeout
		if epoch!=combat_epoch: return
		_show_settlement(won,name_text,difficulty,battle.encounters.size() if won else battle.floor_index,battle.encounters.size(),earned,goals,artifacts,growth_before)
	else:
		status="燃珠扣血 %d" % int(battle.last.get("burn_damage",0)) if battle.last.get("burn_damage",0)>0 else ("準備下一回合" if combo>0 else "未消除符石，敵方回合推進")
		if not adventure_id.is_empty(): status="第%d/%d層 · %s" % [battle.floor_index+1,battle.encounters.size(),status]

func _sync_display() -> void:
	shown_enemy_hp=battle.enemy_hp
	shown_enemies=battle.enemy_states()
	fx_target_index=battle.target_index
	shown_team_hp=battle.hp

func _start_fx(mode: String, value: int=0) -> void:
	fx_mode=mode
	fx_value=value
	fx_start=time_clock

func _animate_combat() -> void:
	var epoch=combat_epoch
	var hits: Array=battle.last.get("member_hits",[])
	for i in range(hits.size()):
		var hit: int=hits[i]
		if hit<=0:
			continue
		active_attacker=i
		fx_target_index=int(battle.last.get("hit_targets",[])[i]) if i<battle.last.get("hit_targets",[]).size() else battle.target_index
		_start_fx("travel",hit)
		await get_tree().create_timer(ATTACK_TRAVEL).timeout
		if epoch!=combat_epoch: return
		shown_damage+=hit
		shown_enemy_hp=maxi(0,shown_enemy_hp-hit)
		if fx_target_index<shown_enemies.size():
			shown_enemies[fx_target_index].hp=maxi(0,int(shown_enemies[fx_target_index].hp)-hit)
		_start_fx("impact",hit)
		play_asset_sound("attack",1.0,battle.team[i].element)
		await get_tree().create_timer(ATTACK_IMPACT).timeout
		if epoch!=combat_epoch: return
	active_attacker=-1
	var healed: int=battle.last.get("heal",0)
	if healed>0:
		shown_team_hp=mini(battle.max_hp,shown_team_hp+healed)
		_start_fx("heal",healed)
		play_asset_sound("heal")
		await get_tree().create_timer(0.08).timeout
		if epoch!=combat_epoch: return
	var burned=int(battle.last.get("burn_damage",0))+int(battle.last.get("terrain_damage",0))
	if burned>0:
		shown_team_hp=maxi(0,shown_team_hp-burned)
		_start_fx("hurt",burned)
		play_asset_sound("hurt")
		await get_tree().create_timer(0.13).timeout
		if epoch!=combat_epoch: return
	for counter in battle.last.get("counter_hits",[]):
		var hurt=int(counter.damage)
		if hurt<=0:
			continue
		fx_target_index=int(counter.target)
		_start_fx("counter",hurt)
		await get_tree().create_timer(0.08).timeout
		if epoch!=combat_epoch: return
		shown_team_hp=maxi(0,shown_team_hp-hurt)
		_start_fx("hurt",hurt)
		play_asset_sound("hurt")
		await get_tree().create_timer(0.13).timeout
		if epoch!=combat_epoch: return
	if battle.last.get("enemy_skill",false):
		var corrupted: Array[int]=battle.apply_enemy_skill(model)
		if not corrupted.is_empty():
			skill_flash=corrupted
			skill_flash_until=time_clock+0.60
			floor_banner="敵人施放符石異常"
			await get_tree().create_timer(0.22).timeout
			if epoch!=combat_epoch: return
			floor_banner=""
	if battle.last.get("enemy_heal",0)>0:
		shown_enemy_hp=battle.enemy_hp
		floor_banner="敵人吸取生命"
		await get_tree().create_timer(0.18).timeout
		if epoch!=combat_epoch: return
		floor_banner=""
	if battle.last.get("newly_enraged",false):
		floor_banner="首領變身！" if battle.enemy.get("phase_two",false) else "首領狂暴！"
		await get_tree().create_timer(0.30).timeout
		if epoch!=combat_epoch: return
		floor_banner=""
	fx_mode=""
	_sync_display()

func _draw_combat_fx() -> void:
	var age=maxf(0,time_clock-fx_start)
	var target=Vector2(_enemy_area(fx_target_index).get_center().x,210)
	if active_attacker>=0 and active_attacker<battle.team.size():
		var color: Color=COLORS[battle.team[active_attacker].element]
		var source=Vector2(62+active_attacker*82,398)
		if fx_mode=="travel":
			var t=clampf(age/ATTACK_TRAVEL,0,1)
			var p=source.lerp(target,t)
			var tail=source.lerp(target,maxf(0,t-0.32))
			draw_line(tail,p,Color(color,0.48),12,true)
			draw_line(tail,p,color.lightened(0.45),4,true)
			draw_circle(p,11,color)
			draw_circle(p,5,Color.WHITE)
		elif fx_mode=="impact":
			var t=clampf(age/ATTACK_IMPACT,0,1)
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
		var p=target.lerp(Vector2(270,442),clampf(age/0.08,0,1))
		draw_circle(p,17,Color("#ed7956"))
		draw_circle(p,8,Color("#fff3bd"))
	elif fx_mode=="heal" or fx_mode=="hurt":
		var color=Color("#83f6c6") if fx_mode=="heal" else Color("#ff807e")
		var t=clampf(age/0.15,0,1)
		draw_rect(Rect2(24,367,492,72),Color(color,0.12*(1-t)))
		_center_text(("+" if fx_mode=="heal" else "-")+str(fx_value),Vector2(270,365-20*t),25,color)
	if time_clock<black_fx_until:
		var t=clampf(1.0-(black_fx_until-time_clock)/1.2,0,1)
		var center=Vector2(270,190)
		for ring in range(3):
			draw_arc(center,45+155*t+ring*12,t*TAU+ring, t*TAU+ring+PI*1.7,64,Color(GOLD,(1-t)*0.85),3,true)
		for j in range(12):
			var a=j*TAU/12+time_clock*1.3
			var point=center+Vector2.from_angle(a)*(80+100*t)
			draw_circle(point,4.0*(1-t)+1,Color(black_fx_color.lightened(0.5),1-t))
		draw_rect(Rect2(0,0,540,365),Color(black_fx_color,0.10*(1-t)))

func _draw_combo_feedback() -> void:
	# Dedicated compact strip below the arena; never covers enemy face or board.
	if resolving and not combo_feedback.is_empty() and int(combo_feedback.natural)>0:
		var f=combo_feedback
		var pulse=1.0+0.10*maxf(0.0,1.0-combo_age/0.20)
		var strip=Rect2(24,888,492,26)
		_plate(strip,Color("#201b2b"),GOLD,int(f.effective)>=5)
		var sz=roundi(17*pulse)
		_detail_fit_text("%d COMBO  攻擊+%d%%" % [int(f.effective),int(f.bonus_percent)],35,907,241,sz,GOLD)
		_detail_fit_text("首消 %d · 自然 %d · 附加 +%d" % [int(f.first),int(f.natural),int(f.extra)],285,906,219,13,Color("#f5e9cf"))
		if int(f.effective)>=7:
			draw_line(Vector2(30,913),Vector2(510,913),Color(GOLD,0.7),2,true)

func _text(s: String, x: float, y: float, sz: int, col: Color=Color.WHITE) -> void:
	draw_string(UI_FONT,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)

func _center_text(s: String, center: Vector2, sz: int, col: Color=Color.WHITE) -> void:
	var width=UI_FONT.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	_text(s,center.x-width/2,center.y,sz,col)

func _panel(rect: Rect2, fill: Color, edge: Color=Color("#796348"), radius: int=9) -> void:
	if rect.size.x>=70 and rect.size.y>=34:
		var kind="panel_recessed_well" if rect.size.y<90 and absf(rect.size.x-rect.size.y)<15 else "panel_iron_dark"
		# Preserve element and selection accents with existing edge.
		var tint=Color(0.77,0.85,1.0,fill.a)
		draw_style_box(FantasyTheme.style(kind,tint),rect)
		draw_rect(rect.grow(-1),Color(edge,0.48),false,1)
		return
	var key=[fill,edge,radius]
	if not panel_cache.has(key):
		var style=StyleBoxFlat.new()
		style.bg_color=fill
		style.border_color=edge
		style.set_border_width_all(1)
		style.set_corner_radius_all(radius)
		panel_cache[key]=style
	draw_style_box(panel_cache[key],rect)

func _plate(rect: Rect2, tint: Color, accent: Color=GOLD, active: bool=false) -> void:
	var kind="panel_stone_ornate" if rect.size.y>=100 else ("btn_primary_hover" if active else "btn_primary_normal")
	if rect.size.y<24:
		_panel(rect,tint,accent,4)
		return
	var shade=Color(0.88,0.91,1.0) if active else Color(0.74,0.79,0.89)
	if tint.r>tint.g*1.3 and rect.size.y<100: kind="btn_crimson_normal"
	draw_style_box(FantasyTheme.style(kind,shade),rect)
	if active: draw_rect(rect.grow(-2),Color(accent,0.58),false,1)

func _glyph(kind: String, center: Vector2, color: Color) -> void:
	var p=center
	var icons={"tower":"castle","cards":"open-book","settings":"gears","sword":"crossed-swords","coin":"gems","summon":"sun"}
	if icons.has(kind):
		draw_texture_rect(FantasyTheme.tex(icons[kind]),Rect2(center-Vector2(20,20),Vector2(40,40)),false,color)
		return
	match kind:
		"tower":
			draw_colored_polygon(PackedVector2Array([p+Vector2(-16,16),p+Vector2(-11,-10),p+Vector2(-5,-10),p+Vector2(0,-24),p+Vector2(5,-10),p+Vector2(11,-10),p+Vector2(16,16)]),color)
			draw_rect(Rect2(p+Vector2(-4,-2),Vector2(8,18)),Color("#142333"))
			draw_line(p+Vector2(-20,18),p+Vector2(20,18),color,2,true)
		"cards":
			for offset in [Vector2(-11,-5),Vector2(0,-2),Vector2(10,3)]:
				var r=Rect2(p+offset-Vector2(13,19),Vector2(26,37))
				draw_rect(r,Color("#132536"))
				draw_rect(r,color,false,2)
			draw_colored_polygon(PackedVector2Array([p+Vector2(10,-9),p+Vector2(17,3),p+Vector2(10,14),p+Vector2(3,3)]),color)
		"settings":
			draw_arc(p,15,0,TAU,36,color,4,true)
			draw_arc(p,6,0,TAU,24,color,2,true)
			for j in range(8):
				var d=Vector2.from_angle(j*TAU/8)
				draw_line(p+d*15,p+d*21,color,5,true)
		"sword":
			draw_line(p+Vector2(-14,16),p+Vector2(15,-18),color,5,true)
			draw_line(p+Vector2(-17,2),p+Vector2(0,16),color,3,true)
			draw_circle(p+Vector2(-16,18),3,color)
		"summon":
			draw_arc(p,21,0,TAU,40,color,2,true)
			draw_colored_polygon(PackedVector2Array([p+Vector2(0,-17),p+Vector2(10,0),p+Vector2(0,17),p+Vector2(-10,0)]),color)
			draw_circle(p,4,Color("#142333"))
		"coin":
			draw_circle(p,12,color)
			draw_arc(p,8,0,TAU,24,Color("#785629"),1.8,true)
			draw_colored_polygon(PackedVector2Array([p+Vector2(0,-5),p+Vector2(5,0),p+Vector2(0,5),p+Vector2(-5,0)]),Color("#785629"))

func _nav_tile(r: Rect2, kind: String, title: String, active: bool=false) -> void:
	_plate(r,Color("#24464d") if active else Color("#172b40"),GOLD,active)
	_glyph(kind,r.get_center()+Vector2(0,-12),Color("#f3db9a") if active else Color("#b6bdcc"))
	_center_text(title,r.get_center()+Vector2(0,34),20,Color("#f7e6bf") if active else Color("#e8e9df"))

func _fit_art(tex: Texture2D,rect: Rect2,tint: Color=Color.WHITE) -> void:
	if tex==null: return
	var size=tex.get_size()
	size*=minf(rect.size.x/size.x,rect.size.y/size.y)
	draw_texture_rect(tex,Rect2(rect.get_center()-size/2,size),false,tint)

func _draw_halo(center: Vector2,radius: float,tint: Color,alpha: float=0.6) -> void:
	for i in range(3):
		draw_arc(center,radius-i*11,0,TAU,72,Color(tint,alpha*(0.8-i*0.23)),1.5,true)
	for i in range(12):
		var q=center+Vector2.from_angle(i*TAU/12+time_clock*0.045)*radius
		draw_circle(q,2.5,Color(tint,alpha))

func _draw_stars(pos: Vector2,stars: int,black: bool=false,sz: int=12) -> void:
	_text("★".repeat(stars),pos.x,pos.y,sz,Color("#ffdc84") if black or stars>=5 else Color("#e0e5ec"))

func _card_border(rect: Rect2,stars: int,black: bool,accent: Color) -> void:
	var color=Color("#a2abb1") if stars<=3 else (Color("#dce1ea") if stars==4 else (Color("#b68a53") if stars==5 else GOLD))
	draw_rect(rect,Color("#0a0c15"),false,3 if black else 2)
	draw_rect(rect.grow(-2),color,false,1.5)
	draw_rect(rect.grow(-4),Color(accent,0.65),false,1)
	if stars>=6:
		var length=minf(16,rect.size.x*0.13)
		for q in [Vector2(1,1),Vector2(-1,1),Vector2(1,-1),Vector2(-1,-1)]:
			var p=rect.get_center()+q*(rect.size/2-Vector2(3,3))
			draw_line(p,p-Vector2(q.x*length,0),color,2,true)
			draw_line(p,p-Vector2(0,q.y*length),color,2,true)
	if black or stars>=7:
		var glow=0.5+0.35*sin(time_clock*2.5)
		draw_rect(rect.grow(-1),Color(Color("#ffdb82"),glow),false,2)

func _ten_cost(pool: String) -> int:
	return Profile.BLACK_SUMMON_COST*10 if pool=="黑金" else Profile.SUMMON_COST*10-(0 if profile.free_summon_used else Profile.SUMMON_COST)

func _batch_rect(i: int) -> Rect2:
	return Rect2(24+i%5*99,350+(i/5)*145,92,134)

func _draw_summon() -> void:
	if not summon_open:
		return
	_crop_texture(TOWER_ART,Rect2(0,0,540,960),Color(0.27,0.33,0.48))
	draw_rect(Rect2(0,0,540,960),Color(0.035,0.055,0.1,0.68))
	_plate(Rect2(18,14,504,130),Color("#152c42"),GOLD,true)
	_glyph("summon",Vector2(55,59),GOLD)
	_text("星界召喚",96,50,31,GOLD)
	_text("選擇卡池，隨機取得新角色",96,87,17,Color("#d6e3ee"))
	_glyph("coin",Vector2(392,115),GOLD)
	_text(str(profile.gold),416,123,21,Color("#ffdda0"))
	_plate(SUMMON_PAGE,Color("#294361"),GOLD,true)
	_center_text("卡池 %d/2  ·  切換" % (summon_pool_page+1),SUMMON_PAGE.get_center()+Vector2(0,6),17,GOLD)
	for i in range(summon_pool_page*14,mini((summon_pool_page+1)*14,Profile.SUMMON_POOLS.size())):
		var r=_summon_pool_rect(i)
		_plate(r,Color("#4e3820") if i==summon_pool and Profile.SUMMON_POOLS[i]=="黑金" else (Color("#345c66") if i==summon_pool else Color("#182c42")),GOLD,i==summon_pool)
		_center_text(Profile.SUMMON_POOLS[i],r.get_center()+Vector2(0,6),13 if Profile.SUMMON_POOLS[i].length()>4 else 17,GOLD if i==summon_pool else Color("#c5d3e4"))
	var pool: String=Profile.SUMMON_POOLS[summon_pool]
	var count=profile.summon_candidates(pool).size()
	_center_text("尚有 %d 張未取得 · 不會重複" % count,Vector2(270,284),17,Color("#d5ddeb"))
	_center_text("星界守衛：星界級首通限定" if pool!="黑金" else "黑金也可由地獄級首通取得",Vector2(270,302),14,GOLD)
	var pulse=0.6+0.22*sin(time_clock*2.5)
	var center=Vector2(270,475)
	draw_circle(center,153,Color(0.12,0.32,0.42,0.30))
	for r in [108.0,138.0,158.0]:
		draw_arc(center,r,0,TAU,72,Color(GOLD,pulse*0.65),2,true)
	for i in range(12):
		var a=i*TAU/12+time_clock*0.09
		var p=center+Vector2.from_angle(a)*153
		draw_circle(p,3.5,Color(GOLD,pulse))
	var revealing=time_clock<summon_reveal_until
	if summon_batch.size()>1 and not revealing:
		for i in range(summon_batch.size()):
			var d: Dictionary=profile.catalog[summon_batch[i]]
			var el=Battle.ELEMENTS.find(d.element)
			var rr=_batch_rect(i)
			_crop_texture(_card_texture(d.id,el),Rect2(rr.position,Vector2(rr.size.x,100)))
			_card_border(Rect2(rr.position,Vector2(rr.size.x,100)),int(d.rarity),d.get("black_gold",false),COLORS[el])
			_detail_fit_text(d.name,rr.position.x+3,rr.position.y+118,rr.size.x-6,12,GOLD)
			_draw_stars(rr.position+Vector2(4,131),int(d.rarity),d.get("black_gold",false),10)
		_center_text("取得 %d 張新角色 · 點卡面查看" % summon_batch.size(),Vector2(270,681),17,GOLD)
	elif summon_card.is_empty() or revealing:
		if not revealing and count>0:
			var featured=profile.summon_candidates(pool)[0]
			var featured_card: Dictionary=profile.catalog[featured]
			var featured_art=_full_hero_texture(featured,_card_texture(featured,Battle.ELEMENTS.find(featured_card.element)))
			_fit_art(featured_art,Rect2(136,312,268,305))
			_card_border(Rect2(136,312,268,305),int(featured_card.rarity),featured_card.get("black_gold",false),GOLD)
			_center_text(featured_card.name,Vector2(270,640),24,GOLD)
		else:
			_glyph("summon",center,Color("#ffedaa"))
			_center_text("召喚中..." if revealing else "星界之門",Vector2(270,640),26,GOLD)
		if revealing:
			_plate(SUMMON_SKIP,Color("#29374b"),GOLD)
			_center_text("查看結果",SUMMON_SKIP.get_center()+Vector2(0,6),16)
	else:
		var card: Dictionary=profile.catalog[summon_card]
		var element=Battle.ELEMENTS.find(card.element)
		var card_rect=Rect2(154,310,232,269)
		_plate(card_rect,Color("#17121a") if card.get("black_gold",false) else Color("#1d3148"),GOLD if card.get("black_gold",false) else COLORS[element],true)
		_fit_art(_full_hero_texture(summon_card,_card_texture(summon_card,element)),Rect2(164,317,212,240))
		_card_border(card_rect,int(card.rarity),card.get("black_gold",false),COLORS[element])
		if int(card.rarity)>=6: _draw_halo(center,168,GOLD,0.7)
		_center_text(("黑金 · " if card.get("black_gold",false) else "")+str(int(card.rarity))+" ★",Vector2(270,555),20,GOLD)
		_center_text(str(card.name),Vector2(270,630),31,GOLD)
		_center_text(ELEMENT_NAMES[element]+"屬 · "+str(card.get("series","旅者")),Vector2(270,660),17,Color("#d4ddea"))
	var reason=profile.summon_reason(pool)
	var price=profile.summon_price(pool)
	var text="首次免費" if price==0 else "%d 金幣 / 次" % price
	if not reason.is_empty():
		text=reason
	_center_text("成功取得角色" if not summon_card.is_empty() and not revealing else "每張未取得卡片的機率相同",Vector2(270,712),16,Color("#c8d8e6"))
	_plate(SUMMON_DRAW,Color("#27605c") if reason.is_empty() and not revealing else Color("#293343"),GOLD,reason.is_empty() and not revealing)
	_center_text("召喚  ·  "+text,SUMMON_DRAW.get_center()+Vector2(0,8),21,GOLD)
	var ten_ok=count>=10 and profile.gold>=_ten_cost(pool) and not revealing
	_plate(SUMMON_TEN,Color("#285a56") if ten_ok else Color("#182636"),GOLD,ten_ok)
	_center_text("十連召喚",SUMMON_TEN.get_center()+Vector2(0,-4),19,GOLD)
	_center_text("%d 金幣" % _ten_cost(pool) if count>=10 else "未滿十張",SUMMON_TEN.get_center()+Vector2(0,20),13)
	_plate(SUMMON_CLOSE,Color("#253c50"),GOLD)
	_center_text("返回主塔",SUMMON_CLOSE.get_center()+Vector2(0,7),19)
	_plate(SUMMON_BAG,Color("#254b50"),GOLD,true)
	_center_text("前往背包",SUMMON_BAG.get_center()+Vector2(0,7),19,GOLD)
	if save_failed:
		_center_text("存檔失敗：瀏覽器儲存受限",Vector2(270,931),14,Color("#ffb3a0"))

func _draw_settings() -> void:
	if not settings_open:
		return
	draw_rect(Rect2(0,0,540,960),Color(0.02,0.04,0.09,0.84))
	_plate(Rect2(38,290,464,385),Color("#1a2e43"),GOLD,true)
	_glyph("settings",Vector2(270,327),GOLD)
	_center_text("設定",Vector2(270,376),26,GOLD)
	_plate(SOUND_RECT,Color("#22434b"),GOLD)
	_center_text("音效：開" if sound_enabled else "音效：關",SOUND_RECT.get_center()+Vector2(0,7),22)
	_plate(ASSETS_RECT,Color("#26384f"),GOLD)
	_center_text("自訂素材："+("開" if custom_assets.enabled else "關"),ASSETS_RECT.get_center()+Vector2(0,7),22)
	_plate(CREDITS_RECT,Color("#26384f"),GOLD)
	_center_text("美術來源與授權",CREDITS_RECT.get_center()+Vector2(0,6),20,GOLD)
	_center_text("Icons made by Lorc · CC BY 3.0 · game-icons.net",Vector2(270,612),12,Color("#e8d6ab"))
	_plate(SETTINGS_CLOSE,Color("#254b50"),GOLD,true)
	_center_text("返回主塔",SETTINGS_CLOSE.get_center()+Vector2(0,7),20,GOLD)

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
	draw_circle(center+Vector2(0,4),r*0.82,Color(0.01,0.025,0.05,0.72))
	draw_circle(center,r*0.83,Color(COLORS[typ],0.11))
	draw_arc(center,r*0.82,PI*1.10,PI*1.70,20,Color(COLORS[typ].lightened(0.65),0.38),1.2,true)
	if bright:
		draw_circle(center,r*1.08,Color(COLORS[typ],0.24))
		draw_arc(center,r*1.08,0,TAU,48,GOLD,2.0,true)
	draw_texture_rect(tex,Rect2(center-size/2,size),false)
	if bright:
		draw_arc(center,r*0.98,0,TAU,48,Color(1,1,1,0.65),1.5,true)

func _draw() -> void:
	if not result_data.is_empty():
		_draw_settlement()
		_draw_card_detail()
		return
	if home_open:
		_draw_home()
		_draw_adventure()
		_draw_trials()
		_draw_summon()
		_draw_inventory()
		_draw_card_detail()
		return
	draw_rect(Rect2(0,0,540,960),BG)
	_draw_battle()
	_draw_combat_fx()
	if not floor_banner.is_empty():
		_center_text(floor_banner,Vector2(272,166),30,Color("#0b1520"))
		_center_text(floor_banner,Vector2(270,164),30,GOLD)
	if not LawRules.guards(battle.enemy).is_empty() and not resolving:
		_panel(Rect2(84,45,372,21),Color(0.06,0.10,0.16,0.9),Color("#806e4e"),4)
		_detail_fit_text(("法則 · " if battle.enemy.get("law",false) else "護盾 · ")+Adventure.guard_label(LawRules.guards(battle.enemy)[0]),92,60,354,13,GOLD)
	# The original board geometry and state machine are unchanged.
	draw_style_box(FantasyTheme.style("panel_stone_ornate",Color(0.80,0.86,0.98)),Rect2(16,462,508,426))
	draw_rect(Rect2(20,466,500,418),Color("#0d1525"))
	for i in range(model.cells.size()):
		var rect=Rect2(ORIGIN+Vector2(i%Board.W,(i/Board.W))*CELL+Vector2(2,2),Vector2(CELL-4,CELL-4))
		_panel(rect,Color("#253045") if (i%Board.W+i/Board.W)%2==0 else Color("#172338"),Color("#4b5c75"),5)
		if model.terrain_at(i)>0:
			var tint=Color("#f18b75") if model.terrain_at(i)==Board.Terrain.RIFT else Color("#f7dc83")
			draw_rect(rect.grow(-1),tint, false,4 if flash.has(i) else 2)
			var p=rect.position+Vector2(4,4)
			if model.terrain_at(i)==Board.Terrain.RIFT:
				draw_polyline(PackedVector2Array([p+Vector2(0,15),p+Vector2(9,4),p+Vector2(15,13),p+Vector2(24,0)]),tint,3,true)
			else:
				draw_polyline(PackedVector2Array([p+Vector2(9,0),p+Vector2(12,7),p+Vector2(19,9),p+Vector2(12,12),p+Vector2(9,19),p+Vector2(6,12),p+Vector2(0,9),p+Vector2(6,7),p+Vector2(9,0)]),tint,2,true)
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
			_draw_mark(pos,model.mark_at(i),radius)
			_draw_race(pos,model.race_at(i),radius)
			if i in skill_flash and time_clock<skill_flash_until:
				draw_arc(pos,39,0,TAU,40,Color(GOLD,clampf((skill_flash_until-time_clock)/0.6,0,1)),3,true)
	if selected>=0:
		var marker = _center(selected)
		draw_arc(marker,37,0,TAU,40,Color(1,0.87,0.55,0.66),3,true)
		for j in range(1,touch_trail.size()):
			draw_line(touch_trail[j-1],touch_trail[j],Color(1,0.88,0.6,float(j)/touch_trail.size()*0.24),4,true)
		_orb(visual_pos,model.cells[selected],39,true)
		_draw_mark(visual_pos,model.mark_at(selected),39)
		_draw_race(visual_pos,model.race_at(selected),39)
	if resolving and not combo_feedback.is_empty() and int(combo_feedback.natural)>0:
		_draw_combo_feedback()
	else:
		_center_text(resonance_feedback if time_clock<resonance_feedback_until and battle.outcome=="active" else status,Vector2(270,906),15,Color("#dce7fa"))
	_plate(RESET_RECT,Color("#203c49"),GOLD)
	_center_text("挑戰鎖定" if not long_mode.is_empty() else ("重新挑戰" if battle.outcome=="active" else "再次出發"),RESET_RECT.get_center()+Vector2(0,6),16,GOLD)
	_plate(HOME_RECT,Color("#203c49"),GOLD)
	_center_text("暫停／返回" if not long_mode.is_empty() else ("返回冒險" if not adventure_id.is_empty() else "返回主塔"),HOME_RECT.get_center()+Vector2(0,6),16,GOLD)
	_plate(INVENTORY_RECT,Color("#203c49"),GOLD)
	_center_text("隊伍鎖定" if not long_mode.is_empty() else "背包 %d/%d" % [profile.owned.size(),catalog_cards.size()],INVENTORY_RECT.get_center()+Vector2(0,6),16,GOLD)
	_draw_long_overlay()
	_draw_skill()
	_draw_enemy_help()
	_draw_artifact_modal()
	_draw_inventory()
	_draw_card_detail()

func _health_bar(rect: Rect2, value: int, maximum: int, color: Color) -> void:
	_panel(rect,Color("#101613"),Color("#5d6a58"),3)
	var inner=rect.grow(-2)
	inner.size.x*=clampf(float(value)/maxi(1,maximum),0,1)
	if inner.size.x>0:
		draw_rect(inner,color)
		draw_rect(Rect2(inner.position,Vector2(inner.size.x,2)),color.lightened(0.32))
	draw_texture_rect(FantasyTheme.tex("bar_frame"),rect.grow(1),false)

func _home_promo(r: Rect2,title: String,subtitle: String,art: Texture2D,icon: String) -> void:
	_crop_texture(art,r)
	draw_rect(r,Color(0.025,0.035,0.075,0.48))
	draw_rect(r,Color(GOLD,0.75),false,2)
	draw_texture_rect(FantasyTheme.tex(icon),Rect2(r.position+Vector2(9,16),Vector2(44,44)),false,GOLD)
	_text(title,r.position.x+61,r.position.y+31,21,GOLD)
	_text(subtitle,r.position.x+61,r.position.y+56,15)

func _draw_home() -> void:
	_crop_texture(TOWER_ART,Rect2(0,0,540,960))
	# Cinematic hub: genuine leader art, temple, compact resource header and actual shortcuts.
	for i in range(18):
		draw_rect(Rect2(0,i*10,540,10),Color(0.02,0.035,0.08,0.95*(1.0-float(i)/18)))
	for i in range(30):
		draw_rect(Rect2(0,960-(i+1)*14,540,14),Color(0.02,0.035,0.08,0.95*(1.0-float(i)/30)))
	var first: Dictionary=profile.catalog[profile.leader_id]
	var typ=Battle.ELEMENTS.find(first.element)
	var state=profile.state_for(profile.leader_id)
	var portrait=Rect2(22,24,76,76)
	_crop_texture(_card_texture(first.id,typ),portrait)
	_card_border(portrait,profile.rarity_for(first.id),first.get("black_gold",false),COLORS[typ])
	_text("星痕祕境",111,47,31,GOLD)
	_text("ASTRAL RELICS",113,69,12,Color("#dbdee5"))
	_text("隊長 Lv.%d" % int(state.level),113,96,16)
	_health_bar(Rect2(113,105,177,8),int(state.xp),Profile.xp_needed(state.level),COLORS[typ])
	_glyph("coin",Vector2(346,48),GOLD)
	_text(str(profile.gold),370,54,23,Color("#ffe5a4"))
	_text("收藏 %d/%d" % [profile.owned.size(),catalog_cards.size()],335,84,16)
	_text("通關 %d" % profile.clears,335,109,14,GOLD)
	draw_texture_rect(FantasyTheme.tex("divider_ornate_gold"),Rect2(30,130,480,10),false)
	_plate(HOME_TRIALS,Color("#223c48"),GOLD,true)
	_center_text("五屬試煉",HOME_TRIALS.get_center()+Vector2(0,7),19,GOLD)
	_plate(HOME_ADVENTURE,Color("#285a56"),GOLD,true)
	_center_text("星痕冒險",HOME_ADVENTURE.get_center()+Vector2(0,7),23,GOLD)
	var hero=_full_hero_texture(first.id,_card_texture(first.id,typ))
	_draw_halo(Vector2(288,387),163,GOLD,0.5)
	_fit_art(hero,Rect2(50,210,420,350))
	_draw_halo(Vector2(270,536),40,GOLD,0.65)
	_detail_fit_text(first.name,26,550,300,24,GOLD)
	_text("隊長立繪",28,523,15,Color("#e7dfcf"))
	# Existing permanent content, not fictional time-limited events.
	_home_promo(HOME_LEGACY,"傳承秘境","限定角色",Visual21.background("legacy"),"moon")
	_home_promo(HOME_LAW,"法則試煉","進階挑戰",Visual21.background("astral"),"magic-shield")
	_plate(HOME_CHALLENGE,Color("#163b40"),Color("#e7c179"),true)
	_glyph("sword",Vector2(108,713),GOLD)
	_text("繼續挑戰" if challenge_started and battle.outcome=="active" else "進入主塔",150,700,27,Color("#f9ebc7"))
	_detail_fit_text(("%s · 第 %d / %d 層" % [Adventure.get_stage(adventure_id).name if not adventure_id.is_empty() else (Stages.NAMES[stage_region] if stage_region>=0 else "灰岩之境"),battle.floor_index+1 if challenge_started and battle.outcome=="active" else 1,battle.encounters.size()]),150,729,350,17,Color("#b9d9d5"))
	# Progress only reflects real state.
	for j in range(mini(5,battle.encounters.size())):
		var q=Vector2(392+j*19,712)
		var c=GOLD if challenge_started and j<=battle.floor_index else Color("#58767c")
		draw_colored_polygon(PackedVector2Array([q+Vector2(0,-7),q+Vector2(6,0),q+Vector2(0,7),q+Vector2(-6,0)]),c)
	if profile.challenge_run.is_empty():
		_plate(Rect2(24,772,492,45),Color(0.10,0.18,0.25,0.94),Color("#9b8563"))
		for j in range(profile.team_ids.size()):
			var id=profile.team_ids[j]
			var c: Dictionary=profile.catalog[id]
			var e=Battle.ELEMENTS.find(c.element)
			_crop_texture(_card_texture(id,e),Rect2(35+j*40,779,32,32))
			draw_rect(Rect2(35+j*40,779,32,32),COLORS[e],false,1.5)
		_text("目前隊伍",295,798,16,Color("#dbe3de"))
		_text("%d / 6" % profile.team_ids.size(),443,799,16,GOLD)
	_nav_tile(HOME_NAV_TOWER,"tower","主塔",true)
	_nav_tile(HOME_BAG,"cards","背包")
	_nav_tile(HOME_SUMMON,"summon","召喚")
	_nav_tile(HOME_SETTINGS,"settings","設定")
	_center_text("JewelSaviorFREE | http://www.jewel-s.jp/   ·   V"+str(ProjectSettings.get_setting("application/config/version","1.4.0")),Vector2(270,941),10,Color("#b5c1cf"))
	_center_text("UI: Amompharetus / Kenney · Icons: Lorc (Game-icons.net)",Vector2(270,954),10,Color("#b5c1cf"))
	if not profile.challenge_run.is_empty():
		var r=profile.challenge_run
		_plate(HOME_CHALLENGE,Color("#163b40"),GOLD,true)
		_center_text("繼續挑戰 · "+LongChallenge.title(r.mode),Vector2(270,700),23,GOLD)
		_center_text("第%d層 · 已通過 %d" % [int(r.floor),int(r.cleared)],Vector2(270,732),18)
		_plate(LONG_ABANDON,Color("#55363b"),GOLD)
		_center_text("再次點擊確認放棄" if long_confirm=="abandon" else "放棄挑戰",LONG_ABANDON.get_center()+Vector2(0,6),19,GOLD)
	if time_clock<home_press_until:
		draw_circle(home_press_pos,14+8*(home_press_until-time_clock)/0.18,Color(GOLD,0.22))
	_draw_settings()

func _draw_battle() -> void:
	# Full-bleed arena, no top header or side panels.
	var scenery: Texture2D=Visual21.stage(Adventure.get_stage(adventure_id)) if not adventure_id.is_empty() else (STAGE_ART[stage_region] if stage_region>=0 else ARENA_ART)
	_crop_texture(scenery,Rect2(0,0,540,365))
	for j in range(9):
		draw_rect(Rect2(0,j*9,540,9),Color(0.02,0.035,0.08,0.48*(1.0-j/9.0)))
	draw_rect(Rect2(0,0,540,365),Color(0.025,0.055,0.12,0.05))
	var states=shown_enemies if resolving else battle.enemy_states()
	if states.is_empty():
		states=battle.enemy_states()
	for i in range(states.size()):
		_draw_enemy(i,states[i])
	if not battle.artifact.is_empty():
		_draw_artifact_button()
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
		_card_border(rect,profile.rarity_for(str(card.id)),profile.catalog.get(card.id,{}).get("black_gold",false),COLORS[typ])
		if battle.skill_cd[i]==0:
			draw_rect(rect.grow(-2),Color(GOLD,0.35+0.25*sin(time_clock*3.0+i)),false,2)
		draw_rect(rect,GOLD if i==battle.leader_index or profile.catalog.get(card.id,{}).get("black_gold",false) else Color(COLORS[typ],0.85),false,2)
		var hits: Array=battle.last.get("member_hits",[])
		var hit: int=hits[i] if i<hits.size() else 0
		if active_attacker==i:
			draw_rect(rect.grow(-1),GOLD,false,3)
		_panel(Rect2(x+2,369,19,20),Color("#0d1829"),COLORS[typ],4)
		_center_text(ELEMENT_NAMES[typ],Vector2(x+12,384),13)
		if i==battle.leader_index:
			_panel(Rect2(x+2,391,30,17),Color("#2b3021"),GOLD,3)
			_center_text("隊長",Vector2(x+17,404),10,GOLD)
			var progress: Dictionary=battle.leader_streak_progress()
			if not progress.is_empty():
				var charged: bool=int(progress.current)>=int(progress.needed)
				_panel(Rect2(x+35,391,39,17),Color("#293d36") if charged else Color("#182637"),GOLD if charged else COLORS[int(progress.type)],3)
				_center_text("%s%d/%d" % [ELEMENT_NAMES[int(progress.type)],int(progress.current),int(progress.needed)],Vector2(x+54,404),10,GOLD if charged else Color.WHITE)
		var energy_info=battle.energy_effect(i)
		if not energy_info.is_empty():
			_panel(Rect2(x+34,391,40,17),Color("#142f48"),GOLD,4)
			_center_text("能 %d/%d" % [battle.energy[i],int(energy_info.cap)],Vector2(x+54,404),10,GOLD)
		var cd: int=battle.skill_cd[i]
		_panel(Rect2(x+38,369,36,20),Color("#28624f") if cd==0 else Color("#263148"),GOLD if cd==0 else Color("#67768a"),4)
		if cd>0:
			draw_texture_rect(FantasyTheme.tex("cooldown_overlay_radial"),Rect2(x+40,371,16,16),false,Color(1,1,1,0.35))
		_center_text("OK" if cd==0 else str(cd),Vector2(x+56,384),12)
		draw_rect(Rect2(x+3,421,70,15),Color(0.02,0.05,0.12,0.84))
		_center_text(str(hit) if hit>0 and (not resolving or active_attacker==i) else str(card.name),Vector2(x+38,433),10,Color("#f6eacf"))
	_text("屏障 %d" % battle.shield_turns if battle.shield_turns>0 else "隊伍生命",24,457,12,Color("#d4e9fc"))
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

func _adv_cat_rect(i: int) -> Rect2:
	if i==8: return Rect2(402,17,112,52)
	return Rect2(14+i*64,82,63,48)

func _adv_chapter_rect(i: int) -> Rect2:
	if adventure_category==0:
		return Rect2(24+i*123,145,119,42)
	return Rect2(24+i*165,145,160,42)

func _adv_row(i: int) -> Rect2:
	return Rect2(24,205+i*130,492,120)

func _adv_preset(i: int) -> Rect2:
	return Rect2(25+i*99,815,94,40)

func _adv_list() -> Array:
	if adventure_category in [5,6]: return []
	var list=Adventure.by_category(ADV_KEYS[adventure_category])
	if adventure_category==0: return list.slice(adventure_chapter*4,adventure_chapter*4+4)
	if adventure_category==4: return list.slice(legacy_page*5,legacy_page*5+5)
	return list

func _adventure_press(pos: Vector2) -> void:
	if ADV_BACK.has_point(pos):
		long_confirm=""
		if not adventure_detail.is_empty():
			adventure_detail=""
			adventure_confirm=false
		else:
			adventure_open=false
		return
	if adventure_detail.is_empty():
		for i in range(ADV_CATS.size()):
			if _adv_cat_rect(i).has_point(pos):
				adventure_category=i
				long_confirm=""
				if i==1 and not profile.challenge_run.is_empty():
					adventure_category=5
					return
				if i==1:
					trial_open=true
					adventure_category=0
				return
		if adventure_category in [5,6]:
			_long_menu_press(pos)
			return
		if adventure_category==4:
			for i in range(2):
				if _adv_chapter_rect(i).has_point(pos):
					legacy_page=i
					return
		if adventure_category==0:
			for i in range(MAIN_CHAPTERS.size()):
				if _adv_chapter_rect(i).has_point(pos):
					adventure_chapter=i
					return
		var list=_adv_list()
		for i in range(list.size()):
			if _adv_row(i).has_point(pos):
				adventure_detail=list[i].id
				adventure_floor=0
				adventure_confirm=false
				return
	else:
		var stage=Adventure.get_stage(adventure_detail)
		if stage.has("card_reward") and LEGACY_CARD_RECT.has_point(pos):
			_open_card_detail(stage.card_reward.id)
			return
		if ADV_FLOOR_PREV.has_point(pos):
			adventure_floor=maxi(0,adventure_floor-1)
			return
		if ADV_FLOOR_NEXT.has_point(pos):
			adventure_floor=mini(stage.floors.size()-1,adventure_floor+1)
			return
		for i in range(5):
			if _adv_preset(i).has_point(pos):
				if not _growth_locked():
					profile.switch_preset(i)
					_apply_team_change()
				return
		if ADV_START.has_point(pos) and profile.adventure_unlocked(stage.id) and profile.challenge_run.is_empty():
			var same=adventure_id==stage.id and challenge_started and battle.outcome=="active"
			if not same and challenge_started and _growth_locked() and not adventure_confirm:
				adventure_confirm=true
				return
			if not same:
				adventure_id=stage.id
				stage_region=-1
				_reset_run()
			adventure_open=false
			adventure_confirm=false
			home_open=false
			challenge_started=true
			if sound_enabled and music_player!=null and not music_player.playing: music_player.play()

func _draw_adventure() -> void:
	if not adventure_open: return
	_crop_texture(TOWER_ART,Rect2(0,0,540,960),Color(0.25,0.30,0.42))
	draw_rect(Rect2(0,0,540,960),Color(0.02,0.05,0.09,0.9))
	_plate(Rect2(14,12,512,62),Color("#192e42"),GOLD,true)
	if adventure_detail.is_empty():
		_center_text("星痕冒險",Vector2(270,52),28,GOLD)
		for i in range(ADV_CATS.size()):
			var r=_adv_cat_rect(i)
			_plate(r,Color("#285a56") if i==adventure_category else Color("#192938"),GOLD,i==adventure_category)
			_center_text(ADV_CATS[i],r.get_center()+Vector2(0,5),17 if i==8 else (10 if i==5 else 13))
		if adventure_category in [5,6]:
			_draw_long_menu()
			return
		if adventure_category==0:
			for i in range(MAIN_CHAPTERS.size()):
				var r=_adv_chapter_rect(i)
				_plate(r,Color("#285a56") if adventure_chapter==i else Color("#192938"),GOLD,adventure_chapter==i)
				_center_text(MAIN_CHAPTERS[i],r.get_center()+Vector2(0,5),17)
		elif adventure_category==4:
			for i in range(2):
				var r=_adv_chapter_rect(i)
				_plate(r,Color("#285a56") if legacy_page==i else Color("#192938"),GOLD)
				_center_text(["遠古精靈","太古霸主"][i],r.get_center()+Vector2(0,5),18)
		else:
			_center_text("永久開放 · 可重複挑戰",Vector2(270,174),19,GOLD)
		var list=_adv_list()
		for i in range(list.size()):
			var stage: Dictionary=list[i]
			var r=_adv_row(i)
			var unlocked=profile.adventure_unlocked(stage.id)
			_crop_texture(Visual21.stage(stage),r,Color(0.6,0.65,0.78))
			draw_rect(r,Color(0.03,0.05,0.085,0.65))
			draw_rect(r,Color(GOLD if unlocked else Color("#68748a"),0.75),false,1.5)
			_crop_texture(HERO_ART[stage.card_reward.id] if stage.has("card_reward") else Visual21.stage(stage),Rect2(r.position+Vector2(5,5),Vector2(126,110)))
			_text(("%d-%d " % [adventure_chapter+1,i+1] if adventure_category==0 else "")+stage.name,166,r.position.y+30,21,GOLD if unlocked else Color("#9ca9b7"))
			_text("%d★ · %d層 · 推薦 Lv.%d" % [int(stage.stars),stage.floors.size(),int(stage.recommended)],166,r.position.y+56,16)
			var labels=Adventure.stage_labels(stage)
			if adventure_category==8: labels=labels.map(func(value): return "交替法印" if str(value).begins_with("交替法印") else value)
			_detail_fit_text(" · ".join(labels.slice(0,2 if adventure_category==8 else 3)) if not labels.is_empty() else "基礎戰鬥",166,r.position.y+81,334,14)
			_text("已通關" if profile.adventure_clears.has(stage.id) else ("可挑戰" if unlocked else "尚未解鎖"),166,r.position.y+104,15,Color("#adddcc") if unlocked else Color("#a5aabb"))
			_detail_fit_text(_legacy_drop_label(stage) if stage.has("card_reward") else "首通 +%d金幣" % int(stage.reward.first_gold),300,r.position.y+104,205,14,GOLD)
	else:
		var stage=Adventure.get_stage(adventure_detail)
		_center_text(stage.name,Vector2(270,52),27,GOLD)
		_crop_texture(Visual21.stage(stage),Rect2(24,85,492,155))
		var boss=stage.floors[-1]
		var boss_art=_full_hero_texture(str(boss.get("art","")),ENEMY_ARTS[2])
		_fit_art(boss_art,Rect2(348,88,154,109))
		if stage.has("card_reward"):
			var art=_full_hero_texture(stage.card_reward.id)
			var sz=art.get_size()*minf(195.0/art.get_width(),110.0/art.get_height())
			draw_texture_rect(art,Rect2(Vector2(155,141)-sz/2,sz),false)
			_crop_texture(HERO_ART[stage.card_reward.id],Rect2(286,92,98,98))
			_text("查看角色",391,154,17,GOLD)
		_plate(Rect2(30,201,480,38),Color("#192e42"),GOLD)
		_center_text("%s · %d★ · %d層 · 推薦 Lv.%d" % [stage.chapter,int(stage.stars),stage.floors.size(),int(stage.recommended)],Vector2(270,226),17,GOLD)
		_detail_fit_text(_legacy_drop_label(stage) if stage.has("card_reward") else stage.story,28,263,484,17,GOLD)
		_text("重複：金幣 %d · EXP %d／隊員" % [int(stage.reward.gold),int(stage.reward.xp)],28,291,18)
		_text("首通額外 +%d金幣 · %s" % [int(stage.reward.first_gold),"已領取" if profile.adventure_clears.has(stage.id) else "未領取"],28,318,17,GOLD)
		_text("額外挑戰（每項一次 +%d金幣）" % int(stage.reward.objective_gold),28,350,17,GOLD)
		for i in range(3):
			var done=i in profile.adventure_goals.get(stage.id,[])
			_text(("已達成 · " if done else "未達成 · ")+Adventure.objective_label(stage.objectives[i]),36,378+i*25,16,Color("#adddcc") if done else Color.WHITE)
		var floor: Dictionary=stage.floors[adventure_floor]
		_plate(Rect2(24,461,492,175),Color("#1d3043"),GOLD)
		_text("第%d層 · %s" % [adventure_floor+1,floor.name],36,487,19,GOLD)
		_text("生命 %d · 攻 %d · CD %d" % [int(floor.hp),int(floor.attack),int(floor.period)],36,510,15)
		var labels=Adventure.enemy_labels(floor)
		if floor.get("allies",[]).size()>0: labels.append("另有%d名護衛" % floor.allies.size())
		_detail_fit_text(" · ".join(labels) if not labels.is_empty() else "基礎攻擊",36,534,468,16)
		for i in range(floor.get("phases",[]).size()):
			var phase=floor.phases[i]
			_detail_fit_text("第%d階段：%s · 攻%d CD%d" % [i+2," · ".join(Adventure.enemy_labels(phase)),int(phase.attack),int(phase.period)],36,557+i*20,468,14)
		_plate(ADV_FLOOR_PREV,Color("#294361"),GOLD)
		_center_text("上一層",ADV_FLOOR_PREV.get_center()+Vector2(0,5),14)
		_plate(ADV_FLOOR_NEXT,Color("#294361"),GOLD)
		_center_text("下一層",ADV_FLOOR_NEXT.get_center()+Vector2(0,5),14)
		_center_text("樓層 %d/%d" % [adventure_floor+1,stage.floors.size()],Vector2(270,621),17)
		_text("目前隊伍："+str(profile.presets[profile.preset_index].name),28,670,19,GOLD)
		for i in range(6):
			var id=profile.team_ids[i]
			var card=profile.catalog[id]
			var typ=Battle.ELEMENTS.find(card.element)
			var r=Rect2(24+i*82,686,76,82)
			_plate(r,Color("#1d3043"),GOLD if id==profile.leader_id else COLORS[typ])
			_crop_texture(_card_texture(id,typ),Rect2(r.position+Vector2(4,4),Vector2(68,57)))
			_center_text("Lv.%d" % int(profile.state_for(id).level),r.position+Vector2(38,75),13)
		_center_text("切換隊伍預設" if not _growth_locked() else "戰鬥中隊伍鎖定",Vector2(270,796),15)
		for i in range(5):
			var r=_adv_preset(i)
			_plate(r,Color("#285a56") if i==profile.preset_index else Color("#192938"),GOLD,i==profile.preset_index)
			_center_text("隊伍%d" % (i+1),r.get_center()+Vector2(0,5),16)
		_plate(ADV_START,Color("#285a56") if profile.adventure_unlocked(stage.id) else Color("#344052"),GOLD)
		_center_text("再次確認切換" if adventure_confirm else ("進入關卡" if profile.adventure_unlocked(stage.id) else "尚未解鎖"),ADV_START.get_center()+Vector2(0,6),20,GOLD)
		if not profile.adventure_unlocked(stage.id):
			_center_text("先通關 "+Adventure.missing_requirements(stage,profile.adventure_clears),Vector2(270,877),15)
		elif adventure_confirm: _center_text("切換會放棄目前戰鬥",Vector2(270,877),15)
	_plate(ADV_BACK,Color("#294361"),GOLD)
	_center_text("返回主塔" if adventure_detail.is_empty() else "返回關卡",ADV_BACK.get_center()+Vector2(0,6),20)

func _enemy_help_rect(i: int) -> Rect2:
	var area=_enemy_area(i)
	var w=minf(area.size.x-20,232.0)
	return Rect2(area.get_center().x-w/2,7,w,52)

func _enemy_art_rect(i: int,data: Dictionary) -> Rect2:
	var area=_enemy_area(i)
	var sprite: Texture2D=_full_hero_texture(str(data.get("art","")),ENEMY_ARTS[clampi(battle.floor_index,0,ENEMY_ARTS.size()-1)])
	var dim=sprite.get_size()
	var bottom=316.0 if not battle.artifact.is_empty() or not long_mode.is_empty() else 350.0
	var size=dim*minf(minf(area.size.x-16,410.0)/dim.x,(bottom-66.0)/dim.y)
	return Rect2(Vector2(area.get_center().x-size.x/2,bottom-size.y+sin(time_clock*2.2+i)*1.5),size)

func _draw_race(pos: Vector2,code: int,radius: float) -> void:
	if code<=0 or radius<15: return
	var p=pos+Vector2(-radius*0.68,radius*0.65)
	draw_circle(p,12,Color("#162338"))
	draw_arc(p,12,0,TAU,24,Color("#ebd6a1"),2,true)
	_center_text(Board.RACE_NAMES[code],p+Vector2(0,4),13,GOLD)

func _draw_enemy_help() -> void:
	if enemy_help<0 or enemy_help>=battle.enemies.size(): return
	var state: Dictionary=battle.enemy_states()[enemy_help]
	var data: Dictionary=state.data
	draw_rect(Rect2(0,0,540,960),Color(0,0,0,0.82))
	_plate(Rect2(26,182,488,596),Color("#1d3043"),GOLD,true)
	_detail_fit_text(str(data.name),52,231,436,27,GOLD)
	_text("生命 %d / %d" % [state.hp,data.hp],52,269,20)
	_text("攻擊 %d · CD %d" % [roundi(float(data.attack)*(1.5 if state.enraged else 1.0)),state.cd],52,301,18)
	var labels=Adventure.enemy_labels(data)
	if labels.is_empty(): labels=["普通攻擊"]
	for i in range(mini(6,labels.size())):
		draw_texture_rect(FantasyTheme.tex("magic-shield"),Rect2(50,325+i*26,20,20),false,GOLD)
		_detail_fit_text(labels[i],77,342+i*26,409,17)
	if data.get("law",false):
		_detail_fit_text("種族印記：三粒同族實消；地格紅裂、金星",52,510,436,16,GOLD)
		_detail_fit_text("裂痕每格5%（上限10%）；星光3%（上限9%）",52,536,436,15)
	if data.get("law",false) or (int(data.get("valid_turns",0))==0 and LawRules.guards(data).any(func(g):return g.type=="first_turn")):
		if model.law_route.size()>1 and not LawRules.candidate(model,LawRules.guards(data),model.law_route).is_empty():
			# Miniature 6×5 boards: left-to-right then second row, highlighted drag cell.
			_detail_fit_text("參考拖曳路線 · 依序連接亮格",52,520 if not data.get("law",false) else 556,436,16,GOLD)
			for step in range(model.law_route.size()):
				var origin=Vector2(53+(step%10)*43,(535 if not data.get("law",false) else 566)+int(step/10)*37)
				for cell in range(30):
					var rect=Rect2(origin+Vector2((cell%6)*5,int(cell/6)*5),Vector2(4,4))
					draw_rect(rect,Color("#7fffd5") if cell==model.law_route[step] else Color("#41566b"))
				_center_text(str(step+1),origin+Vector2(15,34),10)
	if not data.get("guards",[]).is_empty() or data.has("natural_guard") or data.has("element_guard") or data.get("skill","")=="combo_guard":
		var active_guards=LawRules.guards(data)
		var rates=active_guards.map(func(g):return roundi(float(g.get("reduction",0.2))*100))
		var rule_text="未達條件：傷害 %d%%" % (int(rates.min()) if not rates.is_empty() else 25)
		if rates.size()>1: rule_text+="（各盾獨立判定）"
		_detail_fit_text(rule_text,52,654,436,16,GOLD)
		_detail_fit_text("主動直傷不得代替實際消除；護甲另計" if not data.get("guards",[]).is_empty() else "依既有屬性／連擊盾規則結算",52,682,436,16)
	_plate(Rect2(110,711,320,48),Color("#294361"),GOLD)
	_center_text("點擊關閉",Vector2(270,741),20,GOLD)

func _legacy_drop_label(stage: Dictionary) -> String:
	var rule: Dictionary=stage.card_reward
	if rule.id in profile.owned: return "限定角色已取得"
	if int(rule.pity)==1: return "首次通關保證掉落"
	return "掉落35% · 保底 %d/3" % int(profile.legacy_pity.get(stage.id,0))

func _trial_region_rect(i: int) -> Rect2:
	return Rect2(28,115+i*90,484,80)

func _trial_difficulty_rect(i: int) -> Rect2:
	return Rect2(29+i*122,585,116,55)

func _start_trial(region: int,difficulty: int) -> void:
	if not profile.challenge_run.is_empty(): return
	var same=adventure_id.is_empty() and stage_region==region and stage_difficulty==difficulty
	if not same and challenge_started and battle.encounter_started and battle.outcome=="active" and (not trial_confirm or trial_confirm_target!=Vector2i(region,difficulty)):
		trial_confirm=true
		trial_confirm_target=Vector2i(region,difficulty)
		return
	if not same or not challenge_started or battle.outcome!="active":
		adventure_id=""
		stage_region=region
		stage_difficulty=difficulty
		_reset_run()
	trial_confirm=false
	trial_open=false
	adventure_open=false
	home_open=false
	challenge_started=true
	if sound_enabled and music_player!=null and not music_player.playing:
		music_player.play()
	play_asset_sound("pick")

func _trial_press(pos: Vector2) -> void:
	if TRIAL_CLOSE.has_point(pos):
		trial_open=false
		trial_confirm=false
		return
	if TRIAL_TUTORIAL.has_point(pos):
		_start_trial(-1,0)
		return
	for i in range(5):
		if _trial_region_rect(i).has_point(pos):
			trial_region=i
			trial_difficulty=0
			trial_confirm=false
			return
	for i in range(Stages.DIFFICULTIES.size()):
		if _trial_difficulty_rect(i).has_point(pos):
			trial_difficulty=i
			trial_confirm=false
			return
	if TRIAL_START.has_point(pos) and profile.stage_unlocked(trial_region,trial_difficulty):
		_start_trial(trial_region,trial_difficulty)

func _draw_trials() -> void:
	if not trial_open:
		return
	_crop_texture(TOWER_ART,Rect2(0,0,540,960),Color(0.25,0.30,0.42))
	draw_rect(Rect2(0,0,540,960),Color(0.035,0.055,0.1,0.85))
	_plate(Rect2(18,14,504,88),Color("#152c42"),GOLD,true)
	_glyph("tower",Vector2(54,54),GOLD)
	_text("五屬試煉",95,50,29,GOLD)
	_text("探索五座神域 · 首次通關限定獎勵",95,77,16)
	for i in range(5):
		var r=_trial_region_rect(i)
		_plate(r,Color("#233b44") if trial_region==i else Color("#182433"),GOLD if trial_region==i else COLORS[i],trial_region==i)
		_crop_texture(STAGE_ART[i],Rect2(r.position+Vector2(5,5),Vector2(142,70)))
		_text(Stages.NAMES[i],r.position.x+165,r.position.y+33,23,COLORS[i].lightened(0.3))
		var progress=0
		for d in range(Stages.DIFFICULTIES.size()):
			if profile.stage_completed(i,d):
				progress+=1
		_text("已通關 %d / %d 難度" % [progress,Stages.DIFFICULTIES.size()],r.position.x+165,r.position.y+59,15)
		_center_text(ELEMENT_NAMES[i],r.position+Vector2(455,46),21,COLORS[i])
	for d in range(Stages.DIFFICULTIES.size()):
		var r=_trial_difficulty_rect(d)
		var unlocked=profile.stage_unlocked(trial_region,d)
		_plate(r,Color("#544025") if d==trial_difficulty else Color("#182a3a"),GOLD if unlocked else Color("#596273"),d==trial_difficulty)
		_center_text(Stages.DIFFICULTIES[d]+(" · 鎖定" if not unlocked else (" · 已通關" if profile.stage_completed(trial_region,d) else "")),r.get_center()+Vector2(0,5),15,GOLD if unlocked else Color("#a3a9b8"))
	var id=Stages.reward_id(trial_region,trial_difficulty)
	var reward: Dictionary=profile.catalog[id]
	var bonus:int=0 if profile.stage_completed(trial_region,trial_difficulty) else Stages.FIRST_BONUS[trial_difficulty]
	_text("%d 層 · "%Stages.floor_count(trial_difficulty)+(Stages.ASCENSION_HINTS[trial_region] if trial_difficulty==3 else Stages.SKILL_NAMES[trial_region]),34,669,16,GOLD)
	_detail_fit_text("通關金幣 %d · 首通：%s" % [Stages.BASE_GOLD[trial_difficulty]+bonus,reward.name],34,696,388,17)
	_crop_texture(_card_texture(id,Battle.ELEMENTS.find(reward.element)),Rect2(438,650,64,64))
	draw_rect(Rect2(438,650,64,64),GOLD,false,2)
	_text("先通過上一個難度" if not profile.stage_unlocked(trial_region,trial_difficulty) else ("再次確認將重置未完成戰鬥" if trial_confirm else ("五層連戰 · 首通限定卡" if trial_difficulty==3 else "前兩層雙敵 · 地獄級首領會變身")),34,722,14,Color("#c2d5df"))
	var unlocked=profile.stage_unlocked(trial_region,trial_difficulty)
	_plate(TRIAL_START,Color("#285a56") if unlocked else Color("#293143"),GOLD,unlocked)
	_center_text("再次確認切換" if trial_confirm else ("進入試煉" if unlocked else "尚未解鎖"),TRIAL_START.get_center()+Vector2(0,7),22,GOLD)
	_plate(TRIAL_TUTORIAL,Color("#263647"),GOLD)
	_center_text("灰岩之境",TRIAL_TUTORIAL.get_center()+Vector2(0,6),19)
	_plate(TRIAL_CLOSE,Color("#263647"),GOLD)
	_center_text("返回主塔",TRIAL_CLOSE.get_center()+Vector2(0,6),19)

func _enemy_area(index: int) -> Rect2:
	var n=maxi(1,battle.enemies.size())
	var width=540.0/n
	return Rect2(index*width,0,width,365)

func _draw_enemy(index: int,state: Dictionary) -> void:
	var data: Dictionary=state.data
	var area=_enemy_area(index)
	var x=area.get_center().x
	var multi=battle.enemies.size()>1
	var sprite: Texture2D=_full_hero_texture(str(data.get("art","")),ENEMY_ARTS[clampi(battle.floor_index,0,ENEMY_ARTS.size()-1)])
	var art=_enemy_art_rect(index,data)
	var tint=Color("#ffc3ca") if state.enraged else Color.WHITE
	if fx_mode=="impact" and fx_target_index==index and time_clock-fx_start<ATTACK_IMPACT:
		tint=Color(1.3,1.18,1.12)
	if state.hp<=0: tint.a=0.16
	draw_set_transform(Vector2(x,art.end.y-6),0,Vector2(1,0.23))
	draw_circle(Vector2.ZERO,62 if multi else 76,Color(0.02,0.025,0.06,0.48))
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	var render_sprite=Visual21.battle_art(str(data.get("art","")),sprite)
	draw_texture_rect(render_sprite,art,false,tint)
	if state.hp<=0: return
	var info=_enemy_help_rect(index)
	var accent=GOLD if battle.target_index==index and multi else COLORS[int(data.element)]
	_health_bar(Rect2(info.position+Vector2(3,0),Vector2(info.size.x-6,9)),int(state.hp),int(data.hp),accent)
	if data.get("boss",false):
		draw_texture_rect(FantasyTheme.tex("boss_bar_frame"),Rect2(info.position+Vector2(0,-3),Vector2(info.size.x,15)),false)
	var row=Rect2(info.position+Vector2(0,13),Vector2(info.size.x,24))
	_panel(row,Color(0.025,0.04,0.075,0.87),accent,4)
	_detail_fit_text("攻 %d   CD %d" % [roundi(float(data.attack)*(1.5 if state.enraged else 1.0)),int(state.cd)],row.position.x+5,row.position.y+17,row.size.x-31,14)
	_orb(Vector2(row.position.x-9,row.get_center().y),int(data.element),9)
	var icon=Vector2(row.end.x-13,row.get_center().y)
	draw_texture_rect(FantasyTheme.tex("magic-shield" if not Adventure.enemy_labels(data).is_empty() else "glyph_info"),Rect2(icon-Vector2(10,10),Vector2(20,20)),false,GOLD)
	if data.has("phase_index"):
		_center_text("第%d/%d階段" % [int(data.phase_index),int(data.phase_total)],Vector2(x,info.end.y-2),12,GOLD)
	if multi and battle.target_index==index:
		draw_arc(Vector2(x,art.end.y-6),34,0,TAU,36,Color(GOLD,0.9),2,true)

func _draw_mark(pos: Vector2,kind: int,r: float) -> void:
	if kind==Board.Mark.NORMAL:
		return
	var color=Color("#ffdf77")
	var label="+"
	match kind:
		Board.Mark.LOCKED:
			color=Color("#c4d2de")
			label="鎖"
		Board.Mark.FROZEN:
			color=Color("#a4eaff")
			label="冰"
			draw_circle(pos,r*0.88,Color(0.55,0.85,1,0.22))
		Board.Mark.BURNING:
			color=Color("#ff8052")
			label="燃"
			draw_circle(pos,r*0.90,Color(1,0.3,0.05,0.15))
	draw_arc(pos,r*0.91,0,TAU,32,color,2.5,true)
	var badge=pos+Vector2(r*0.55,-r*0.55)
	draw_circle(badge,11,Color("#101725"))
	draw_arc(badge,11,0,TAU,24,color,1.5,true)
	_center_text(label,badge+Vector2(0,5),14,color)

func _long_checkpoint() -> void:
	profile.challenge_run.state=LongChallenge.capture(battle,model)
	_save_profile()
	if save_failed: status="存檔失敗：請勿關閉網頁"

func _load_long_battle(r: Dictionary) -> void:
	adventure_id=""
	stage_region=-1
	battle.leader_enabled=true
	battle.setup(catalog_cards,r.team,[r.config],r.growth,r.skills,r.resonance,r.get("artifact",{}))
	battle.set_leader(r.team.find(r.leader))
	battle.encounter_started=true

func _enter_long_display() -> void:
	_invalidate_combat()
	result_data={}
	artifact_confirm=false
	home_open=false
	adventure_open=false
	trial_open=false
	challenge_started=true
	long_confirm=""
	long_summary={}
	enemy_help=-1
	skill_index=-1
	combo=0
	combo_feedback={}
	turns=battle.run_turns
	black_fx_until=0.0
	floor_banner=""
	_sync_display()
	status="首領出現！" if battle.enemy.boss else "開始挑戰"
	if sound_enabled and music_player!=null and not music_player.playing: music_player.play()

func _start_long(mode: String) -> void:
	if not profile.begin_long_challenge(mode,randi()): return
	long_mode=mode
	var r=profile.challenge_run
	_load_long_battle(r)
	model.reset(int(r.seed))
	battle.entry_marks(model)
	_enter_long_display()
	_long_checkpoint()

func _resume_long() -> void:
	var r=profile.challenge_run
	if r.is_empty(): return
	long_mode=r.mode
	_load_long_battle(r)
	LongChallenge.restore_state(battle,model,r.state)
	_enter_long_display()
	if r.phase!="battle":
		battle.outcome="won"
		if r.phase=="next": _next_long_floor()
		else: status="休整：三選一"
	_sync_display()

func _suspend_long() -> void:
	_invalidate_combat()
	artifact_confirm=false
	# Persisted snapshot is the floor-start checkpoint, not a partial turn.
	home_open=true
	adventure_open=false
	adventure_detail=""
	adventure_category=5 if long_mode=="tower" else 6
	long_mode=""
	long_summary={}
	challenge_started=false
	rewarded_run=false
	long_confirm=""
	stop_asset_sounds()
	_load_team()
	_sync_display()

func _end_long(success: bool) -> void:
	long_summary=profile.challenge_run.duplicate(true)
	long_summary.success=success
	var r=long_summary
	profile.challenge_run={}
	_save_profile()
	status="挑戰完成！" if success else "挑戰結束"
	play_asset_sound("victory" if success else "defeat")
	var goals=[]
	for floor in r.get("new_milestones",[]): goals.append("首次通過第%d層"%int(floor))
	goals.append_array(r.get("new_titles",[]))
	_show_settlement(success,"星辰試煉塔" if r.mode=="tower" else "無限迴廊","連續挑戰",int(r.cleared),50 if r.mode=="tower" else 0,{"gold":r.gold,"xp":r.xp,"xp_actual":r.get("xp_actual",0),"legacy_xp":r.get("legacy_xp",int(r.xp) if not r.has("xp_actual") else 0),"level_changes":r.get("level_changes",[])},goals,[],r.growth)

func _finish_long_floor() -> void:
	if battle.outcome=="lost":
		_end_long(false)
	elif battle.outcome=="won":
		if not profile.settle_long_floor(battle,model): return
		var r=profile.challenge_run
		_save_profile()
		if r.mode=="tower" and int(r.floor)==50:
			_end_long(true)
		elif int(r.floor)>=LongChallenge.MAX_FLOOR:
			_end_long(true)
		elif r.phase=="rest":
			status="休整：三選一"
		else:
			_next_long_floor()
	else:
		status="準備下一回合"

func _next_long_floor() -> void:
	var r=profile.challenge_run
	if r.is_empty() or r.phase!="next": return
	if r.mode=="tower" and int(r.floor)>=50:
		_end_long(true)
		return
	r.floor=int(r.floor)+1
	r.config=LongChallenge.floor_config(r.mode,int(r.floor),int(r.seed))
	if not battle.advance_challenge_floor(r.config): return
	battle.entry_marks(model)
	r.phase="battle"
	_show_resonance_feedback(battle.resonance_event)
	_sync_display()
	status="首領出現！ · 第%d層" % int(r.floor) if battle.enemy.boss else "進入第%d層" % int(r.floor)
	_long_checkpoint()

func _choose_long_rest(choice: int) -> void:
	var r=profile.challenge_run
	if r.is_empty() or r.phase!="rest" or int(r.floor) in r.rests: return
	if not LongChallenge.rest(battle,model,choice): return
	r.rests.append(int(r.floor))
	r.phase="next"
	_long_checkpoint()
	_next_long_floor()

func _confirm_long_abandon() -> void:
	if long_confirm!="abandon":
		long_confirm="abandon"
		return
	profile.challenge_run={}
	long_mode=""
	long_confirm=""
	_save_profile()
	_load_team()
	_sync_display()

func _long_menu_press(pos: Vector2) -> void:
	var mode=LongChallenge.MODES[adventure_category-5]
	var r=profile.challenge_run
	if LONG_ABANDON.has_point(pos) and not r.is_empty():
		_confirm_long_abandon()
		return
	if ADV_START.has_point(pos) and profile.challenge_unlocked(mode):
		if not r.is_empty():
			if r.mode==mode:
				_resume_long()
				return
			if long_confirm!=mode:
				long_confirm=mode
				return
			profile.challenge_run={}
		elif _growth_locked() and long_confirm!=mode:
			long_confirm=mode
			return
		_start_long(mode)
		return
	if r.is_empty():
		for i in range(5):
			if _adv_preset(i).has_point(pos) and not _growth_locked():
				profile.switch_preset(i)
				_apply_team_change()

func _draw_long_menu() -> void:
	var mode=LongChallenge.MODES[adventure_category-5]
	var r=profile.challenge_run
	var rec: Dictionary=profile.challenge_records.get(mode,{})
	_crop_texture(TOWER_ART,Rect2(24,143,492,170),Color(0.75,0.83,0.94))
	_plate(Rect2(28,249,484,60),Color("#192e42"),GOLD)
	_center_text(LongChallenge.title(mode),Vector2(270,286),28,GOLD)
	_text("最高通過 %d 層 · 最佳 %d 回合" % [int(rec.get("highest",0)),int(rec.get("turns",0))],30,343,20)
	_text("最高自然 Combo %d" % int(rec.get("combo",0)),30,373,18,GOLD)
	_text("里程碑 %d/10" % rec.get("milestones",[]).size(),374,373,16,GOLD)
	_detail_fit_text("稱號："+(" · ".join(rec.get("titles",[])) if not rec.get("titles",[]).is_empty() else "尚未取得"),30,403,480,18)
	if mode=="tower":
		for i in range(10):
			var rect=Rect2(28+(i%2)*246,420+(i/2)*38,238,34)
			_plate(rect,Color("#285a56") if int(rec.get("highest",0))>=(i+1)*5 else Color("#192938"),GOLD)
			_center_text("%02d–%02d %s" % [i*5+1,(i+1)*5,LongChallenge.config().regions[i]],rect.get_center()+Vector2(0,5),15)
	else:
		_text("隨機樓層 · 每五層首領",32,460,20)
		_text("每十層休整 · 首通獎勵至100層",32,498,19)
		_text("以本機保存最佳挑戰紀錄",32,536,18)
	if rec.has("team") and rec.team is Array and rec.team.size()==6:
		for i in range(6):
			var best_id=str(rec.team[i])
			if profile.catalog.has(best_id):
				_crop_texture(_card_texture(best_id,Battle.ELEMENTS.find(profile.catalog[best_id].element)),Rect2(28+i*35,610,30,25))
	if mode=="tower" and int(rec.get("highest",0))==50:
		_detail_fit_text("完整通關",255,627,253,18,GOLD)
	elif rec.has("team"):
		_detail_fit_text("最佳隊長："+str(profile.catalog.get(rec.get("leader",""),{}).get("name",""))+" · "+str(Resonance.get_rule(str(rec.get("resonance",""))).get("name","無")),255,627,253,15,GOLD)
	var ids=profile.team_ids if r.is_empty() else r.team
	_text("目前隊伍" if r.is_empty() else "挑戰隊伍已鎖定",30,653,19,GOLD)
	for i in range(6):
		var id=ids[i]
		var card=profile.catalog[id]
		var typ=Battle.ELEMENTS.find(card.element)
		_crop_texture(_card_texture(id,typ),Rect2(24+i*82,662,76,76))
		draw_rect(Rect2(24+i*82,662,76,76),GOLD if id==(profile.leader_id if r.is_empty() else r.leader) else COLORS[typ],false,2)
	if not r.is_empty():
		_center_text("%s · 第%d層" % [LongChallenge.title(r.mode),int(r.floor)],Vector2(270,750),17,GOLD)
		_plate(LONG_ABANDON,Color("#55363b"),GOLD)
		_center_text("再次確認放棄" if long_confirm=="abandon" else "放棄挑戰",LONG_ABANDON.get_center()+Vector2(0,6),18)
	else:
		for i in range(5):
			var rect=_adv_preset(i)
			_plate(rect,Color("#285a56") if profile.preset_index==i else Color("#192938"),GOLD)
			_center_text("隊伍%d" % (i+1),rect.get_center()+Vector2(0,5),16)
	var unlocked=profile.challenge_unlocked(mode)
	if save_failed: _center_text("存檔失敗：瀏覽器儲存受限",Vector2(270,850),15,Color("#ffbb98"))
	if not unlocked: _center_text("完成主線第二章後解鎖" if mode=="tower" else "試煉塔第30層通過後解鎖",Vector2(270,877),16)
	_plate(ADV_BACK,Color("#294361"),GOLD)
	_center_text("返回主塔",ADV_BACK.get_center()+Vector2(0,6),20)
	_plate(ADV_START,Color("#285a56") if unlocked else Color("#344052"),GOLD)
	var label="尚未解鎖" if not unlocked else ("繼續挑戰" if not r.is_empty() and r.mode==mode else ("確認放棄並切換" if long_confirm==mode else "開始挑戰"))
	_center_text(label,ADV_START.get_center()+Vector2(0,6),18,GOLD)

func _draw_long_overlay() -> void:
	if long_mode.is_empty(): return
	var r=profile.challenge_run if long_summary.is_empty() else long_summary
	_plate(Rect2(16,328,124,32),Color("#192e42"),GOLD)
	_center_text("R%d%s" % [int(r.floor),"/50" if long_mode=="tower" else ""],Vector2(78,350),17,GOLD)
	if not long_summary.is_empty():
		_panel(Rect2(36,225,468,450),Color("#192e42"),GOLD)
		_center_text("挑戰完成" if r.success else "挑戰結束",Vector2(270,272),30,GOLD)
		_center_text("最終通過 %d 層" % int(r.cleared),Vector2(270,320),25)
		_center_text("累計回合 %d · 自然 Combo %d" % [battle.run_turns,battle.run_max_combo],Vector2(270,356),18)
		_center_text("金幣 +%d · EXP +%d" % [int(r.gold),int(r.xp)],Vector2(270,396),20,GOLD)
		_center_text("刷新最高紀錄！" if r.record else "歷史紀錄已保存",Vector2(270,433),19)
		for i in range(6):
			var id=r.team[i]
			var typ=Battle.ELEMENTS.find(profile.catalog[id].element)
			_crop_texture(_card_texture(id,typ),Rect2(58+i*71,466,65,65))
		_center_text("返回主塔可再次挑戰",Vector2(270,612),19)
	elif r.phase=="rest":
		draw_rect(Rect2(0,0,540,900),Color(0.02,0.04,0.08,0.84))
		_plate(Rect2(28,295,484,390),Color("#192e42"),GOLD,true)
		_center_text("第%d層通過 · 休整" % int(r.floor),Vector2(270,345),25,GOLD)
		_center_text("存檔失敗：請勿關閉網頁" if save_failed else "每個休整點只能選擇一次",Vector2(270,378),17)
		for i in range(3):
			_plate(LONG_REST[i],Color("#285a56"),GOLD,true)
			_center_text(["回復最大生命 60%","全隊技能冷卻 -3","清除不利符石標記"][i],LONG_REST[i].get_center()+Vector2(0,6),21)

func _draw_artifact_icon(rule: Dictionary, rect: Rect2) -> void:
	var i=int(rule.icon)
	draw_texture_rect_region(ARTIFACT_ICONS,rect,Rect2((i%5)*96,floori(i/5.0)*96,96,96))

func _artifact_cell(i: int) -> Rect2:
	return Rect2(24+(i%3)*166,128+floori(i/3.0)*112,160,106)

func _artifact_catalog_press(pos: Vector2) -> void:
	if ARTIFACT_BACK.has_point(pos):
		artifact_open=false
		return
	if ARTIFACT_NONE.has_point(pos):
		if not _growth_locked() and profile.equip_artifact(""): _apply_team_change()
		return
	if ARTIFACT_EQUIP.has_point(pos):
		if not _growth_locked() and profile.equip_artifact(artifact_selection): _apply_team_change()
		return
	for i in range(Artifact.all().size()):
		if _artifact_cell(i).has_point(pos):
			artifact_selection=Artifact.all()[i].id
			return

func _draw_artifact_catalog() -> void:
	_crop_texture(TOWER_ART,Rect2(0,0,540,960),Color(0.25,0.30,0.42))
	draw_rect(Rect2(0,0,540,960),Color(0.035,0.065,0.11,0.92))
	_plate(Rect2(14,12,512,62),Color("#192e42"),GOLD,true)
	_center_text("星痕神器 · 圖鑑",Vector2(270,52),28,GOLD)
	_center_text("隊伍 %d · 收藏 %d/15 · 每隊限一件" % [profile.preset_index+1,profile.artifact_owned.size()],Vector2(270,101),17)
	for i in range(Artifact.all().size()):
		var rule=Artifact.all()[i]
		var r=_artifact_cell(i)
		var owned=rule.id in profile.artifact_owned
		var equipped=rule.id==profile.equipped_artifact()
		_plate(r,Color("#285a56") if equipped else Color("#1b3043"),GOLD if artifact_selection==rule.id else Color("#67788b"),artifact_selection==rule.id)
		_draw_artifact_icon(rule,Rect2(r.get_center().x-26,r.position.y+3,52,52))
		_center_text(str(rule.name),r.get_center()+Vector2(0,20),16,GOLD if owned else Color("#b8c4d0"))
		_center_text(("已裝備" if equipped else ("已取得" if owned else "未取得"))+" · "+str(int(rule.cost))+"能",r.get_center()+Vector2(0,42),13)
	var selected_rule=Artifact.get_rule(artifact_selection)
	var selected_owned=artifact_selection in profile.artifact_owned
	_plate(Rect2(24,700,492,130),Color("#162c40"),GOLD,true)
	_text(str(selected_rule.name)+"  ·  "+["初階","高階","傳說"][int(selected_rule.tier)],42,730,21,GOLD)
	_detail_fit_text(str(selected_rule.description),42,757,456,17)
	_detail_fit_text("取得："+Artifact.unlock_label(selected_rule),42,785,456,17)
	_detail_fit_text("消耗 %d / 10 能量 · 每回合一次" % int(selected_rule.cost),42,812,456,16)
	var active=selected_owned and not _growth_locked()
	_plate(ARTIFACT_EQUIP,Color("#285a56") if active else Color("#293143"),GOLD,active)
	_center_text("戰鬥中鎖定" if _growth_locked() else ("已裝備" if profile.equipped_artifact()==artifact_selection else ("裝備所選神器" if selected_owned else "尚未取得")),ARTIFACT_EQUIP.get_center()+Vector2(0,6),20)
	_plate(ARTIFACT_BACK,Color("#294361"),GOLD)
	_center_text("返回隊伍",ARTIFACT_BACK.get_center()+Vector2(0,6),19)
	_plate(ARTIFACT_NONE,Color("#293143") if _growth_locked() else Color("#285a56"),GOLD)
	_center_text("卸下神器",ARTIFACT_NONE.get_center()+Vector2(0,6),19)
	_center_text("Icons made by Lorc · CC BY 3.0",Vector2(270,957),10,Color("#b8c4d0"))

func _draw_artifact_button() -> void:
	var ready=battle.artifact_reason(model).is_empty() and selected<0 and not resolving
	_plate(ARTIFACT_BUTTON,Color("#285a56") if ready else Color("#192e42"),GOLD if ready else Color("#66788b"),ready)
	_draw_artifact_icon(battle.artifact,Rect2(358,327,32,32))
	_detail_fit_text(str(battle.artifact.name),392,339,118,13,GOLD if ready else Color.WHITE)
	_health_bar(Rect2(393,344,55,9),battle.artifact_energy,10,Color("#e1ba63"))
	_text("%d/%d" % [battle.artifact_energy,int(battle.artifact.cost)],452,355,13,GOLD)

func _draw_artifact_modal() -> void:
	if not artifact_confirm or battle.artifact.is_empty(): return
	draw_rect(Rect2(0,0,540,960),Color(0.02,0.03,0.08,0.78))
	_plate(Rect2(36,268,468,430),Color("#192e42"),GOLD,true)
	_draw_artifact_icon(battle.artifact,Rect2(218,288,104,104))
	_center_text(str(battle.artifact.name),Vector2(270,424),29,GOLD)
	_detail_fit_text(str(battle.artifact.description),57,461,426,20)
	_center_text("能量 %d / 10 · 消耗 %d" % [battle.artifact_energy,int(battle.artifact.cost)],Vector2(270,497),20)
	_center_text("每回合一次 · 計入技能次數限制",Vector2(270,530),17)
	var reason=battle.artifact_reason(model)
	_detail_fit_text("可以施放" if reason.is_empty() else reason,62,574,416,20,Color("#85e6b4") if reason.is_empty() else Color("#db9b87"))
	_plate(ARTIFACT_CANCEL,Color("#294361"),GOLD)
	_center_text("取消",ARTIFACT_CANCEL.get_center()+Vector2(0,6),20)
	_plate(ARTIFACT_CAST,Color("#285a56") if reason.is_empty() else Color("#293143"),GOLD,reason.is_empty())
	_center_text("施放神器",ARTIFACT_CAST.get_center()+Vector2(0,6),20)

func _activate_artifact() -> void:
	if resolving or selected>=0 or not artifact_confirm: return
	var result=battle.cast_artifact(model)
	if result.is_empty(): return
	artifact_confirm=false
	skill_flash=result.changed
	skill_flash_until=time_clock+0.65
	_sync_display()
	status=str(battle.artifact.name)+"！"
	if int(result.heal)>0:
		_start_fx("heal",int(result.heal))
		play_asset_sound("heal")
	else: play_asset_sound("pick",0.85)
	queue_redraw()


func _invalidate_combat() -> void:
	settlement_pending=false
	combat_epoch+=1
	resolving=false
	selected=-1
	pointer=-2
	motions.clear()
	drops.clear()
	flash.clear()
	touch_trail.clear()
	skill_flash.clear()
	fx_mode=""
	active_attacker=-1
	floor_banner=""

func _show_settlement(won: bool,name_text: String,difficulty: String,cleared: int,total: int,earned: Dictionary,goals: Array,artifacts: Array,before: Dictionary) -> void:
	var levels=[]
	var xp_total=0
	for member in battle.team:
		var id=str(member.id)
		var old: Dictionary=before.get(id,profile.state_for(id))
		var now=profile.state_for(id)
		if int(now.level)>int(old.level): levels.append("%s Lv%d → %d" % [member.name,old.level,now.level])
		if int(earned.get("xp",0))<=0: continue
		var gained=int(now.xp)-int(old.get("xp",0))
		for lv in range(int(old.level),int(now.level)): gained+=profile.xp_needed(lv)
		xp_total+=maxi(0,gained)
	if earned.has("xp_actual"):
		xp_total=int(earned.xp_actual)
		levels=earned.get("level_changes",[])
	result_data={"won":won,"name":name_text,"difficulty":difficulty,"cleared":cleared,"total":total,"turns":battle.run_turns,"combo":battle.run_max_combo,"seconds":int(battle_play_seconds),"gold":earned.get("gold",0),"xp":xp_total,"legacy_xp":earned.get("legacy_xp",0),"first":earned.get("first",false),"first_gold":earned.get("first_gold",0),"goals":goals,"card":earned.get("card",""),"artifacts":artifacts,"levels":levels}
	floor_banner=""
	skill_index=-1
	enemy_help=-1
	artifact_confirm=false
	queue_redraw()

func _confirm_settlement() -> void:
	if result_data.is_empty(): return
	_invalidate_combat()
	result_data={}
	adventure_reward={}
	long_summary={}
	long_mode=""
	long_confirm=""
	adventure_id=""
	adventure_detail=""
	adventure_open=false
	trial_open=false
	summon_open=false
	settings_open=false
	inventory_open=false
	team_open=false
	growth_open=false
	artifact_open=false
	artifact_confirm=false
	detail_card=""
	skill_index=-1
	enemy_help=-1
	stage_region=-1
	challenge_started=false
	home_open=true
	home_input_unlock=time_clock+0.35
	_load_team()
	_sync_display()
	shown_damage=0
	turns=0
	combo=0
	combo_feedback={}
	elapsed=0.0
	stop_asset_sounds()
	queue_redraw()

func _draw_settlement() -> void:
	var r=result_data
	_crop_texture(TOWER_ART,Rect2(0,0,540,960),Color(0.38,0.45,0.58))
	draw_rect(Rect2(0,0,540,960),Color(0.025,0.045,0.085,0.88))
	_draw_halo(Vector2(270,93),110,GOLD if r.won else Color("#ba6579"),0.7)
	draw_texture_rect(FantasyTheme.tex("divider_ornate_gold"),Rect2(40,36,460,12),false)
	draw_texture_rect(FantasyTheme.tex("sun" if r.won else "moon"),Rect2(235,43,70,70),false,Color(GOLD if r.won else Color("#bd7881"),0.31))
	if r.won: draw_texture_rect(FantasyTheme.tex("iconCheck_bronze"),Rect2(45,49,38,38),false)
	_center_text("挑戰成功" if r.won else "挑戰失敗",Vector2(270,85),39,GOLD if r.won else Color("#ed9a92"))
	_center_text(r.name,Vector2(270,123),25)
	draw_texture_rect(FantasyTheme.tex("divider_ornate_gold"),Rect2(120,156,300,10),false)
	_center_text("%s · %02d:%02d" % [str(r.difficulty),int(r.get("seconds",0))/60,int(r.get("seconds",0))%60],Vector2(270,150),17,GOLD)
	_plate(Rect2(24,185,492,109),Color("#182a3d"),GOLD)
	_center_text("完成樓層",Vector2(104,214),16)
	_center_text("戰鬥回合",Vector2(270,214),16)
	_center_text("自然 Combo",Vector2(436,214),16)
	_center_text("%d/%d" % [r.cleared,r.total] if r.total>0 else str(r.cleared),Vector2(104,265),30,GOLD)
	_center_text(str(r.turns),Vector2(270,265),30,GOLD)
	_center_text(str(r.combo),Vector2(436,265),30,GOLD)
	var y=324
	if r.gold>0 or r.xp>0 or r.first or r.legacy_xp>0:
		_plate(Rect2(24,y-15,492,89),Color("#213544"),GOLD)
		_text("金幣 +%d" % int(r.gold),48,y+15,23,GOLD)
		_text("角色 EXP +%d" % int(r.xp),264,y+15,21)
		if r.first: _text("首次通關獎勵 +%d 金幣" % int(r.first_gold),48,y+47,17,GOLD)
		if r.legacy_xp>0: _text("原紀錄 EXP +%d / 人（發放量）" % int(r.legacy_xp),48,y+47,16,GOLD)
		y+=93
	if not r.card.is_empty():
		var card: Dictionary=profile.catalog[r.card]
		_plate(Rect2(24,421,492,187),Color("#243847"),GOLD,true)
		_crop_texture(_card_texture(r.card,Battle.ELEMENTS.find(card.element)),Rect2(42,438,101,101))
		_text("新角色",165,458,19,GOLD)
		_detail_fit_text("%s · %s · %d★" % [card.name,ELEMENT_NAMES[Battle.ELEMENTS.find(card.element)],int(card.rarity)],165,495,320,22)
		_plate(DROP_DETAIL_RECT,Color("#285a56"),GOLD)
		_center_text("查看完整技能與立繪",DROP_DETAIL_RECT.get_center()+Vector2(0,6),19)
		y=630
	var details=[]
	if not long_summary.is_empty():
		details.append("刷新最高紀錄！" if long_summary.record else "歷史紀錄已保存")
		for i in range(battle.team.size()):
			var member=battle.team[i]
			_crop_texture(_card_texture(member.id,member.element),Rect2(37+i*78, y,72,72))
		y+=94
	for id in r.artifacts: details.append("新神器："+str(Artifact.get_rule(id).name))
	for goal in r.goals: details.append("達成："+str(goal))
	for level in r.levels: details.append(str(level))
	# All ordinary rewards fit; longer runs summarize milestones in two columns.
	for i in range(details.size()):
		var cols=2 if details.size()>6 else 1
		var row=i/cols
		var x=38+(i%cols)*242
		_detail_fit_text(str(details[i]),x,y+row*24,230 if cols==2 else 464,17,GOLD if i<r.artifacts.size() else Color.WHITE)
	_plate(RESULT_CONFIRM,Color("#285a56"),GOLD,true)
	_center_text("確認・返回主塔",RESULT_CONFIRM.get_center()+Vector2(0,8),25,GOLD)
	if save_failed: _center_text("存檔失敗：請勿關閉網頁",Vector2(270,850),17,Color("#ff807e"))
