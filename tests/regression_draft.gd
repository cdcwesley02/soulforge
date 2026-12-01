extends SceneTree
## Draft: ordem em serpente, limite de classes por lado, campeões por último, quem joga
## primeiro no duelo e a IA do draft.

var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_test_order()
	_test_limits_and_phases()
	_test_ai()
	_test_apply()
	if failures.is_empty():
		print("Draft passou.")
		quit(0)
	else:
		for f in failures:
			push_error("Draft falhou: " + f)
		quit(1)


func _test_order() -> void:
	var d := DraftState.new(1)
	var seen: Array[int] = []
	var left: Array[int] = []
	var ids := ["guardiao", "assassino", "berserker", "mago", "curandeiro", "guardiao"]
	var counts := [0, 0]
	while d.phase() == "warriors":
		var team := d.current_team()
		seen.append(team)
		left.append(d.picks_left_in_turn())
		_expect(d.pick_class(ids[counts[team]]), "escolha %d recusada" % seen.size())
		counts[team] += 1
	_expect(seen == [1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1], "ordem dos guerreiros %s" % [seen])
	_expect(left.slice(0, 3) == [1, 2, 1], "escolhas restantes %s" % [left.slice(0, 3)])
	_expect(d.phase() == "champions", "fase depois dos guerreiros: %s" % d.phase())
	var champ_order: Array[int] = []
	while d.phase() == "champions":
		champ_order.append(d.current_team())
		_expect(d.pick_champion("ares"), "campeão recusado")
	_expect(champ_order == [0, 1], "ordem dos campeões %s" % [champ_order])
	_expect(d.phase() == "done" and d.current_team() == -1, "fim do draft: %s / %d" % [d.phase(), d.current_team()])
	_expect(d.classes[0].size() == 6 and d.classes[1].size() == 6, "times com %d e %d guerreiros" % [d.classes[0].size(), d.classes[1].size()])
	_expect(d.battle_first_team() == 0, "quem joga primeiro: %d, esperava 0" % d.battle_first_team())
	_expect(not d.pick_class("mago") and not d.pick_champion("fenix"), "aceitou escolha depois do fim")


func _test_limits_and_phases() -> void:
	var d := DraftState.new(0)
	_expect(not d.pick_champion("ares"), "aceitou campeão na fase dos guerreiros")
	_expect(d.pick_class("assassino"), "1º assassino do Azul recusado")        # A
	_expect(d.pick_class("assassino"), "1º assassino do Vermelho recusado")    # B
	_expect(d.pick_class("assassino"), "2º assassino do Vermelho recusado")    # B
	_expect(d.current_team() == 0, "vez do Azul esperada")
	_expect(d.can_pick_class("assassino"), "Azul deveria poder pegar o 2º assassino")
	_expect(d.pick_class("assassino"), "2º assassino do Azul recusado")       # A
	_expect(not d.can_pick_class("assassino"), "Azul pode pegar o 3º assassino")
	var step := d.step
	_expect(not d.pick_class("assassino"), "3º assassino aceito")
	_expect(d.step == step and d.classes[0].size() == 2, "escolha recusada mudou o estado")
	_expect(not d.pick_class("dragao"), "classe inexistente aceita")


func _test_ai() -> void:
	var hits := 0
	for i in 20:
		seed(100 + i)
		var enemy := DraftState.new(0)
		enemy.classes = [[], ["assassino", "assassino"]]
		if enemy.ai_class(0) == "berserker":
			hits += 1
	_expect(hits >= 18, "IA respondeu 2 assassinos com berserker só %d de 20 vezes" % hits)

	seed(42)
	for n in 200:
		var d := DraftState.new(randi() % 2)
		var guard := 0
		while d.phase() != "done" and guard < 40:
			guard += 1
			if d.phase() == "warriors":
				var id := d.ai_class(d.current_team())
				_expect(d.pick_class(id), "IA escolheu %s, recusado" % id)
			else:
				_expect(d.pick_champion(d.ai_champion()), "IA escolheu campeão recusado")
		_expect(d.phase() == "done", "draft da IA não terminou")
		for team in 2:
			_expect(d.classes[team].size() == 6 and d.champions[team] != "", "time %d incompleto" % team)
			for id: String in GameData.CLASSES:
				_expect(d.classes[team].count(id) <= GameData.MAX_SAME_CLASS, "IA passou do limite com %s" % id)
		if not failures.is_empty():
			return


func _test_apply() -> void:
	var config := root.get_node("/root/GameConfig")
	var old_classes: Array = config.warrior_classes.duplicate(true)
	var old_champs: Array[String] = config.champions.duplicate()
	var old_first: int = config.first_team
	var d := DraftState.new(0)
	while d.phase() == "warriors":
		d.pick_class(d.ai_class(d.current_team()))
	d.pick_champion("fenix")
	d.pick_champion("merlin")
	d.apply_to(config)
	_expect(config.warrior_classes == d.classes, "classes não gravadas")
	_expect(config.champions == ["merlin", "fenix"], "campeões gravados %s" % [config.champions])
	_expect(config.first_team == 1, "first_team gravado %d" % config.first_team)
	config.warrior_classes = old_classes
	config.champions = old_champs
	config.first_team = old_first


func _expect(cond: bool, message: String) -> void:
	if not cond and message != "":
		failures.append(message)
