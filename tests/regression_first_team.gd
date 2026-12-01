extends SceneTree
## Primeiro turno: quem joga primeiro vem do GameConfig.first_team (definido no draft),
## e o bônus de quem joga em segundo vai para o outro time, seja Azul ou Vermelho.

const DUEL_PATH := "res://scenes/game.tscn"

var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(7)
	var config := root.get_node("/root/GameConfig")
	config.first_team = 1
	var game = (load(DUEL_PATH) as PackedScene).instantiate()
	game.delay_scale = 0.0
	root.add_child(game)
	# _ready() redefine ai_controls a partir do GameConfig; o primeiro turno é adiado, então
	# definir aqui, depois de entrar na árvore, ainda vale para ele.
	game.ai_controls.assign([false, false])
	await process_frame
	await process_frame

	_expect(game.current_team == 1, "começou o time %d, esperava o Vermelho" % game.current_team)
	_expect(game.round_num == 1, "rodada %d no primeiro turno" % game.round_num)
	_expect(game.gold == [5, 2], "ouro %s, esperava [5, 2]" % [game.gold])
	_expect(game.diamonds == [2, 0], "diamantes %s, esperava [2, 0]" % [game.diamonds])
	_expect(game.draws == [1, 2], "puxadas %s, esperava [1, 2]" % [game.draws])

	# Fere um guerreiro Azul: ele recupera até 40 PV no primeiro turno do Azul.
	# Sem peões vermelhos e sem a Prece do Curandeiro, só a cura inicial mexe nessa vida.
	var hurt: Unit = game.units_of(0, Unit.Kind.WARRIOR)[0]
	hurt.hp = hurt.max_hp - 100
	for p: Unit in game.units_of(1, Unit.Kind.PAWN):
		game.units.erase(p)
	for w: Unit in game.units_of(0, Unit.Kind.WARRIOR):
		if w.class_id == "curandeiro":
			game.units.erase(w)
	game.end_turn()
	for i in 30:
		if game.current_team == 0:
			break
		await process_frame
	_expect(game.current_team == 0, "o turno não passou para o Azul")
	_expect(game.round_num == 1, "rodada %d no turno do Azul, esperava 1" % game.round_num)
	_expect(hurt.hp == hurt.max_hp - 100 + GameData.SECOND_TEAM_OPENING_HEAL, "cura inicial do Azul: vida %d de %d" % [hurt.hp, hurt.max_hp])

	game.end_turn()
	for i in 30:
		if game.current_team == 1:
			break
		await process_frame
	_expect(game.round_num == 2, "rodada %d no segundo turno do Vermelho, esperava 2" % game.round_num)

	game.free()
	config.first_team = 0
	if failures.is_empty():
		print("Primeiro turno passou.")
		quit(0)
	else:
		for f in failures:
			push_error("Primeiro turno falhou: " + f)
		quit(1)


func _expect(cond: bool, message: String) -> void:
	if not cond:
		failures.append(message)
