extends "res://tests/duel_regression.gd"


func check() -> void:
	for rune in ["fogo", "vampirismo", "protecao", "gelo"]:
		var pair := fighters("guardiao", "mago" if rune == "fogo" else "guardiao")
		var att := pair[0]
		var def := pair[1]
		def.counter_chance = 100
		if rune == "fogo":
			def.equip_rune(rune)
		else:
			att.equip_rune(rune)
		if rune == "gelo":
			def.stacks["gelo"] = 2
		var p: Dictionary = game.preview(att, def)
		var extras: Array = p.critical_outcomes.filter(func(o): return o.get("extra_counter", false))
		var line: String = game.band_lines()[1]
		game.engage(att, def)
		if rune == "gelo":
			expect(extras.is_empty() and not line.contains("Contra-ataque extra"), "Gelo permitiu prever um extra impossível")
			continue
		expect(extras.size() == 1, rune + ": quantidade de extras incorreta")
		if extras.is_empty():
			continue
		var outcome: Dictionary = extras[0]
		var loss: int = outcome.first_dmg if p.first == def else outcome.second_dmg
		expect(loss == att.max_hp - att.hp, "%s: previsto %d, real %d" % [rune, loss, att.max_hp - att.hp])
		if rune == "fogo":
			expect(outcome.reactions.has("Inferno") and line.contains("Inferno"), "Inferno do golpe extra ausente na prévia")

	# Os stacks anteriores também podem curar ou ferir terceiros durante a simulação.
	for stored in ["raio", "luz"]:
		var trio := fighters()
		var ally := Unit.make_warrior(0, 1, "guardiao")
		ally.hp -= 50
		var enemy := Unit.make_warrior(1, 1, "guardiao")
		game.units.append_array([ally, enemy])
		trio[0].equip_rune("terra")
		trio[1].stacks[stored] = 2
		var ally_hp := ally.hp
		var enemy_hp := enemy.hp
		game.preview(trio[0], trio[1])
		expect(ally.hp == ally_hp and enemy.hp == enemy_hp, "A prévia alterou um vizinho por " + stored)

	var pair := fighters()
	pair[0].equip_rune("protecao")
	pair[1].critical_chance = 20
	pair[1].counter_chance = 25
	var p: Dictionary = game.preview(pair[0], pair[1])
	var chance := 0.0
	for o: Dictionary in p.critical_outcomes:
		if o.get("extra_critical", false):
			chance += float(o.probability)
	expect(is_equal_approx(chance, 0.05), "O escudo consumido deve permitir crítico no extra")
