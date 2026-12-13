extends "res://tests/adventure_test.gd"
func _run():
	cards=JSON.parse_string(FileAccess.get_file_as_string("res://data/cards.json")).cards
	var teams=[
		[P.STARTERS,1,"rainbow","starter","M01"],
		[["W001","W002","W003","CE01","ME01","MY02"],35,"element","water","M08"],
		[["IN01","IN02","IN03","IN04","IN05","GH01"],60,"divine","god","M16"],
		[["CE01","CE02","CE03","CE04","CE05","ME01"],50,"rainbow","rainbow","M13"],
		[["BG01","BG02","BG03","BG04","BG05","CE01"],85,"rainbow","burst","X05"]]
	for t in teams:
		var b=fight(t[0],[dummy()],t[1],t[2])
		var board=Board.new()
		var results=[]
		for i in range(10):
			var groups=tactical_groups(board,b.enemy,int(b.team[0].element),1000+i)
			var r=b.resolve(groups)
			results.append(r.damage)
		print("PROBE ",t[3]," lvl ",t[1]," maxhp ",b.max_hp," hits ",results," mean ",int(results.reduce(func(a,v):return a+v,0)/10))
		simulate(A.get_stage(t[4]),t[0],t[1],t[2],t[3])
	quit()
