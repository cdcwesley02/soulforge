extends "res://tests/duel_regression.gd"


func check() -> void:
	var pair := fighters()
	var author := pair[0]
	var target := pair[1]
	var ally := Unit.make_warrior(0, 3, "mago")
	game.units.append(ally)
	target.hp = 50
	game._element_effect(author, target, "veneno", 1.5)
	game._element_effect(ally, target, "veneno", 0.5)
	var before: int = game.diamonds[0]
	game._turn_start_effects(1)
	game._turn_start_effects(1)
	expect(target not in game.units and game.diamonds[0] == before + 1, "Morte por veneno deve premiar o time uma vez")
	expect(author.xp == GameData.XP_FOR_WARRIOR and ally.xp == 0, "Atribuir XP ao dono do veneno ativo")
	target.revive()
	game.units.append(target)
	target.hp = 10
	game._element_effect(ally, target, "veneno", 0.5)
	ally.take_damage(ally.hp)
	game._on_death(ally, target, target.team)
	game._turn_start_effects(1)
	expect(ally.xp == GameData.XP_FOR_WARRIOR, "Renascer deve limpar o dono anterior do veneno")
