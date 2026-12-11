extends RefCounted

const ELEMENTS = ["water","fire","wood","light","dark"]
const STARTERS = ["W001","F001","G001","L001","D001","W002"]
const ENEMY_MAX = 1500
const ENEMY_ATK = 260
const ENEMY_PERIOD = 2
const ENEMY_ELEMENT = 1
var team: Array[Dictionary] = []
var max_hp: int = 0
var recovery: int = 0
var hp: int = 0
var enemy_hp: int = ENEMY_MAX
var cooldown: int = ENEMY_PERIOD
var outcome: String = "active"
var last: Dictionary = {}

func setup(cards: Array) -> void:
	team.clear()
	max_hp=0
	recovery=0
	for id in STARTERS:
		for card in cards:
			if card.id==id:
				var stats: Dictionary=card.stats.level_1
				team.append({"id":id,"element":ELEMENTS.find(card.element),"attack":int(stats.attack),"name":str(card.name)})
				max_hp+=int(stats.hp)
				recovery+=int(stats.recovery)
				break
	reset()

func reset() -> void:
	hp=max_hp
	enemy_hp=ENEMY_MAX
	cooldown=ENEMY_PERIOD
	outcome="active"
	last={}

static func affinity(attacker: int, defender: int) -> float:
	if (attacker==0 and defender==1) or (attacker==1 and defender==2) or (attacker==2 and defender==0) or (attacker==3 and defender==4) or (attacker==4 and defender==3):
		return 1.5
	if (attacker==1 and defender==0) or (attacker==2 and defender==1) or (attacker==0 and defender==2):
		return 0.75
	return 1.0

func resolve(groups: Array) -> Dictionary:
	if outcome!="active":
		return {}
	var powers: Array[float]=[0.0,0.0,0.0,0.0,0.0,0.0]
	var multiplier=1.0+0.2*maxi(0,groups.size()-1)
	for g in groups:
		var typ: int=g.type
		var size: int=g.size
		if typ>=0 and typ<6 and size>=3:
			powers[typ]+=1.0+0.25*(size-3)
	var damage=0
	var attacks: Array[int]=[0,0,0,0,0]
	var member_hits: Array[int]=[]
	for card in team:
		var typ: int=card.element
		if typ>=0 and typ<5:
			var hit=roundi(card.attack*powers[typ]*multiplier*affinity(typ,ENEMY_ELEMENT))
			attacks[typ]+=hit
			damage+=hit
			member_hits.append(hit)
		else:
			member_hits.append(0)
	var heal=mini(max_hp-hp,roundi(recovery*powers[5]*multiplier))
	hp+=heal
	enemy_hp=maxi(0,enemy_hp-damage)
	var received=0
	if enemy_hp==0:
		outcome="won"
	else:
		cooldown-=1
		if cooldown==0:
			received=mini(hp,ENEMY_ATK)
			hp-=received
			cooldown=ENEMY_PERIOD
			if hp==0:
				outcome="lost"
	last={"damage":damage,"heal":heal,"received":received,"attacks":attacks,"member_hits":member_hits}
	return last
