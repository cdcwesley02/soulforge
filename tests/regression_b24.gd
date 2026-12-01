extends "res://tests/duel_regression.gd"


func check() -> void:
	for armor in [0, 20, 40, 80]:
		var pair := fighters()
		var att := pair[0]
		var def := pair[1]
		att.defense = armor
		var base: int = game.calc_damage(def, att, true)
		def.equip_rune("contra")
		var expected := int(base * 1.5)
		expect(game.calc_damage(def, att, true) == expected, "Multiplicador do revide deve ser aplicado após DEF e piso")
		game._resolve_strike(def, att, true, false)
		expect(att.max_hp - att.hp == expected, "Dano real do revide difere da regra")
