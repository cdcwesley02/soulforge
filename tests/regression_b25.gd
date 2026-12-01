extends "res://tests/duel_regression.gd"


func check() -> void:
	var pair := fighters("berserker", "guardiao")
	pair[0].hp = 50
	pair[0].equip_rune("vampirismo")
	pair[1].hp = 2
	game._resolve_strike(pair[0], pair[1], false, true)
	expect(pair[0].hp == 51, "Vampirismo deve curar metade dos PV efetivamente removidos")
