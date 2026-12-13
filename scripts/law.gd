extends RefCounted
const Board=preload("res://scripts/board.gd")
static var puzzles: Dictionary={}
static func record(data: Dictionary, groups: Array) -> void:
	data.merge({"races":[0,0,0,0,0,0,0,0],"first_races":[0,0,0,0,0,0,0,0],"first_cells":[],"cascade_cells":[],"rifts":[],"stars":[],"first_stars":[],"lines":[]})
	for g in groups:
		if int(g.size)<3 or int(g.type)<0 or int(g.type)>5: continue
		var first=int(g.get("wave",0))==0
		var cells: Array=g.get("cells",[])
		(data.first_cells if first else data.cascade_cells).append_array(cells)
		for race in g.get("races",[]):
			if int(race)>0 and int(race)<8:
				data.races[int(race)]+=1
				if first: data.first_races[int(race)]+=1
		for key in ["rifts","stars"]:
			for cell in g.get(key,[]):
				if not cell in data[key]: data[key].append(cell)
				if first and key=="stars" and not cell in data.first_stars: data.first_stars.append(cell)
		if first:
			for i in cells:
				for step in [1,6]:
					var length=1
					while i+step*length in cells and (step==6 or int((i+step*length)/6)==int(i/6)):
						length+=1
					if length>=3: data.lines.append({"element":int(g.type),"length":length,"axis":"horizontal" if step==1 else "vertical"})
static func guards(enemy: Dictionary) -> Array:
	var result=[]
	for g in enemy.get("guards",[]):
		if g.type=="alternate":
			var options: Array=g.options
			if not options.is_empty():
				var selected: Dictionary=options[int(enemy.get("law_turn",0))%options.size()].duplicate(true)
				if g.has("reduction") and not selected.has("reduction"): selected.reduction=g.reduction
				result.append(selected)
		elif g.type!="first_turn" or int(enemy.get("valid_turns",0))==0: result.append(g)
	return result
static func met(g: Dictionary,d: Dictionary) -> bool:
	var v=int(g.get("value",0))
	match str(g.type):
		"natural": return d.natural_combo>=v
		"total_combo": return int(d.get("effective_combo",int(d.natural_combo)+int(d.get("extra_combo",0))))>=v
		"elements": return g.elements.all(func(e): return d.matched[int(e)]>0)
		"enhanced_element": return d.enhanced[int(g.element)]>=v
		"first_turn": return met(g.condition,d)
		"first": return d.first_combo>=v
		"element": return d.matched[v]>0
		"first_element": return d.first_matched[v]>0
		"colors": return d.matched.slice(0,5).filter(func(n): return n>0).size()>=v
		"enhanced": return d.enhanced.reduce(func(a,b): return a+b,0)>=v
		"forbid": return d.first_matched[v]==0
		"first_exact": return d.first_combo==v
		"first_count": return d.first_matched[int(g.element)]==v
		"line": return d.lines.any(func(l): return l.element==int(g.element) and l.length>=v and l.axis==g.axis)
		"race":
			var counts: Array=d.first_races if g.get("first",false) else d.races
			var r=Board.RACES.find(g.get("race",""))
			return counts[r]>=v if r>0 else counts.slice(1).any(func(n): return n>=v)
		"star": return not d.first_stars.is_empty()
	return false
static func template_key(gs: Array) -> String:
	for g in gs:
		match g.type:
			"first_exact": return "combo"+str(int(g.value))
			"first_count": return "count"
			"line": return g.axis
			"star": return "star"
			"natural":
				if g.value>=5: return "combo5"
	return "combo3"
static func simulate(board, route: Array) -> Dictionary:
	var copy=Board.new()
	copy.cells.assign(board.cells)
	copy.marks.assign(board.marks)
	copy.races.assign(board.races)
	copy.terrain.assign(board.terrain)
	var origins=range(30)
	for i in range(1,route.size()):
		var a=int(route[i-1])
		var b=int(route[i])
		if not copy.swap(a,b): return {}
		var tmp=origins[a]
		origins[a]=origins[b]
		origins[b]=tmp
	var records=[]
	var positions=[]
	for group in copy.matches():
		records.append(copy.group_record(group,0))
		for cell in group: positions.append(origins[cell])
	var d={"first_combo":records.size(),"natural_combo":records.size(),"matched":[0,0,0,0,0,0],"first_matched":[0,0,0,0,0,0],"enhanced":[0,0,0,0,0,0]}
	for g in records:
		d.matched[g.type]+=g.size
		d.first_matched[g.type]+=g.size
		d.enhanced[g.type]+=g.enhanced
	record(d,records)
	return {"data":d,"positions":positions}
static func candidate(board, gs: Array, route: Array) -> Dictionary:
	var result=simulate(board,route)
	if result.is_empty() or result.positions.size()<3: return {}
	# A suggested route must deal damage, not merely clear a heart-only board.
	if result.data.matched.slice(0,5).filter(func(n): return n>0).size()<2: return {}
	if gs.any(func(g): return g.type=="race") and result.positions.size()<6: return {}
	for g in gs:
		if g.type!="race" and not met(g,result.data): return {}
	return result
static func preferred(board,gs: Array) -> Array:
	if not board.law_route.is_empty() and not candidate(board,gs,board.law_route).is_empty(): return board.law_route.duplicate()
	for a in range(30):
		for b in range(a+1,30):
			if absi(a%6-b%6)>1 or absi(int(a/6)-int(b/6))>1: continue
			if not candidate(board,gs,[a,b]).is_empty(): return [a,b]
	return []
static func stamp(board,positions: Array,code: int,amount: int) -> void:
	for i in positions:
		if amount<=0: break
		if board.races[i]==0:
			board.races[i]=code
			amount-=1
static func prepare(b,board,entering: bool,matched: bool,phase: bool=false) -> void:
	board.ensure_layers()
	board.law_notice=""
	if not b.enemy.get("law",false):
		board.races.fill(0)
		board.terrain.fill(0)
		board.law_route.clear()
		return
	var gs=guards(b.enemy)
	if entering:
		if not phase: board.races.fill(0)
		board.terrain.fill(0)
		for i in b.enemy.get("terrain",{}).get("rift",[]): board.terrain[int(i)]=Board.Terrain.RIFT
		for i in b.enemy.get("terrain",{}).get("star",[]): board.terrain[int(i)]=Board.Terrain.STAR
		board.law_route.clear()
	var route=preferred(board,gs) if not entering else []
	if route.is_empty():
		if puzzles.is_empty(): puzzles=JSON.parse_string(FileAccess.get_file_as_string("res://data/law_puzzles.json"))
		var variants: Array=puzzles[template_key(gs)]
		var t: Dictionary=variants[board.rng.randi_range(0,variants.size()-1)]
		board.cells.assign(t.cells)
		# Explicit law refresh preserves anomaly and race layers; thaw to make the route legal.
		board.thaw()
		route=t.route
		board.law_notice="法則整盤 · 已提供可解路線"
	board.law_route.assign(route)
	var result=candidate(board,gs,route)
	if result.is_empty(): return
	var positions: Array=result.positions
	var own=Board.RACES.find(b.team[b.leader_index].race) if not b.team.is_empty() else 0
	if own>0:
		var budget=3 if entering and not phase else (mini(2,6-board.races.count(own)) if matched else 0)
		stamp(board,positions,own,budget)
	for g in gs:
		if g.type!="race": continue
		var code=Board.RACES.find(g.get("race",""))
		if code<=0:
			code=own if own>0 and board.races.count(own)>=int(g.value) else (2 if own!=2 else 1)
		var needed=int(g.value)
		var found=positions.filter(func(i): return board.races[i]==code).size()
		# Enemy-provided seals: relocate existing seals first, only create on entry or real clear.
		for i in range(30):
			if found>=needed: break
			if board.races[i]!=code or i in positions: continue
			for dest in positions:
				if board.races[dest]!=code:
					var old=board.races[dest]
					board.races[dest]=code
					board.races[i]=old
					found+=1
					break
		if found<needed and (entering or matched):
			for dest in positions:
				if found>=needed: break
				if board.races[dest]==code: continue
				if board.races[dest]!=0:
					var spare=-1
					for i in range(30):
						if not i in positions and board.races[i]==0:
							spare=i
							break
					if spare<0: continue
					board.races[spare]=board.races[dest]
				if code==own and board.races.count(own)>=6: break
				board.races[dest]=code
				found+=1
		board.law_notice="敵方供應法印 · 可查看解盾路線"
static func choose(b, data: Dictionary) -> Dictionary:
	var eligible=[]
	var leader=Board.RACES.find(b.team[b.leader_index].race) if not b.team.is_empty() else 0
	for code in range(1,8):
		if data.races[code]<3: continue
		var members=[]
		for i in range(b.team.size()):
			if b.team[i].race!=Board.RACES[code]: continue
			if code==1 and b.skill_cd[i]<=0: continue
			if code==3 and b.hp*2>=b.max_hp: continue
			if code==5 and (b.team[i].element<0 or data.matched[b.team[i].element]<=0): continue
			if code==7:
				var e: Dictionary=b.energy_effect(i)
				if e.is_empty() or b.energy[i]>=int(e.cap): continue
			members.append(i)
		if not members.is_empty(): eligible.append({"code":code,"index":members[0]})
	eligible.sort_custom(func(a,c): return (a.code==leader) if (a.code==leader)!=(c.code==leader) else (data.races[a.code]>data.races[c.code] if data.races[a.code]!=data.races[c.code] else a.code<c.code))
	return eligible[0] if not eligible.is_empty() else {"code":0,"index":-1}
