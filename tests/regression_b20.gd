extends "res://tests/duel_regression.gd"


func check() -> void:
	var simulation = load("res://tests/crit_duel.gd").new()
	for hp in [50, 102]:
		var pair := fighters()
		pair[0].equip_rune("fogo")
		pair[1].stacks["fogo"] = 2
		pair[1].hp = hp
		simulation.units.assign(pair)
		simulation._resolve_strike(pair[0], pair[1], false, true)
		expect(not pair[1].is_alive(), "O crítico com Inferno devia derrotar o alvo")
		expect(simulation.crit.crit_kills.warrior == int(hp == 102), "Crédito crítico incorreto com %d PV" % hp)
	simulation.free()
