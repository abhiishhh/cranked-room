extends RefCounted

const LIST := [
	{"id": "boots", "name": "SPEED BOOTS", "text": ["MOVE 15% FASTER"], "max": 3},
	{"id": "quick", "name": "QUICK DASH", "text": ["DASH RECHARGES", "25% SOONER"], "max": 3},
	{"id": "long", "name": "LONG DASH", "text": ["DASH GOES", "30% FURTHER"], "max": 2},
	{"id": "shield", "name": "SHIELD", "text": ["BLOCKS ONE HIT"], "max": 3},
	{"id": "blade", "name": "ORBIT BLADE", "text": ["A SWORD SPINS", "AROUND YOU"], "max": 3},
	{"id": "shock", "name": "SHOCKWAVE", "text": ["DASHING BLASTS", "NEARBY ENEMIES"], "max": 3},
	{"id": "slow", "name": "TIME WARP", "text": ["ENEMIES AND SHOTS", "12% SLOWER"], "max": 3},
	{"id": "gun", "name": "AUTO BLASTER", "text": ["SHOOTS THE", "CLOSEST ENEMY"], "max": 3},
]

var owned := {}


func reset() -> void:
	owned.clear()


func level_of(id: String) -> int:
	return owned.get(id, 0)


func add(id: String) -> void:
	owned[id] = level_of(id) + 1


func slow_factor() -> float:
	return pow(0.88, level_of("slow"))


func roll_choices() -> Array:
	var open: Array = []
	for i in LIST.size():
		if level_of(LIST[i]["id"]) < LIST[i]["max"]:
			open.append(i)
	open.shuffle()
	return open.slice(0, 3)
