extends "res://tests/duel_regression.gd"


func check() -> void:
	var pair := fighters("mago", "curandeiro")
	var att := pair[0]
	att.equip_rune("fogo")
	pair[1].hp = 30
	var champ := Unit.make_champion(1, "ares")
	champ.hp = 80
	champ.stacks["fogo"] = 1
	game.units.append(champ)
	var action: Dictionary = game._ai_best_action(0)
	expect(action.target == champ, "IA trocou uma vitória certa com Inferno por um abate de guerreiro")
	game.engage(att, action.target)
	expect(game.winner == 0, "O ataque escolhido deveria vencer o duelo")
