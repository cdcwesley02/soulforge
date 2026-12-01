extends "res://tests/duel_regression.gd"


func check() -> void:
	var pair := fighters()
	var att := pair[0]
	var fenix := Unit.make_champion(0, "fenix")
	game.units.append(fenix)
	for source in ["fenix", "regeneracao", "vampirismo"]:
		for missing in [0, 2]:
			game.field.popups.clear()
			att.hp = att.max_hp - missing
			att.runes.clear()
			match source:
				"fenix":
					game.use_champion_ability(fenix)
				"regeneracao":
					att.equip_rune(source)
					game._turn_start_effects(0)
				"vampirismo":
					att.equip_rune(source)
					game._resolve_strike(att, pair[1], false, false)
			var heals: Array = game.field.popups.filter(func(p): return p.unit == att and p.text.begins_with("+"))
			expect(att.hp == att.max_hp, "Cura incompleta")
			if missing == 0:
				expect(heals.is_empty(), source + ": cura inexistente foi anunciada")
			else:
				expect(heals.size() == 1 and heals[0].text == "+2", source + ": aviso deve mostrar +2")
