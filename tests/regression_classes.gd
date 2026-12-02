extends SceneTree
## Classes: cada guerreiro nasce com a classe escolhida no draft (GameConfig.warrior_classes),
## com os atributos fixos da classe, e o rótulo mostra a sigla e a posição ("MAG4").

const DUEL_PATH := "res://scenes/game.tscn"

var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(5)
	var config := root.get_node("/root/GameConfig")
	var game = (load(DUEL_PATH) as PackedScene).instantiate()
	game.ai_controls.assign([false, false])
	root.add_child(game)
	await process_frame

	for team in 2:
		var warriors: Array = game.units_of(team, Unit.Kind.WARRIOR)
		_expect(warriors.size() == 6, "time %d com %d guerreiros" % [team, warriors.size()])
		for i in warriors.size():
			var u: Unit = warriors[i]
			var id: String = config.warrior_classes[team][i]
			_expect(u.class_id == id, "time %d posição %d: classe %s, esperava %s" % [team, i, u.class_id, id])
			var d: Dictionary = GameData.CLASSES[id]
			_expect(u.max_hp == d["hp"] and u.hp == d["hp"] and u.atk == d["atk"] and u.defense == d["def"] and u.spd == d["spd"],
					"atributos de %s fora da tabela" % id)
			_expect(u.effective_critical_chance() == d["critical_chance"]
				and u.effective_critical_bonus() == d["critical_bonus"], "crítico de %s fora da tabela" % id)
			_expect(u.unit_name == d["name"], "nome de %s = %s" % [id, u.unit_name])
			if id == "mago":
				_expect(u.runes.size() == 1 and GameData.RUNES[u.runes[0]]["category"] == "elemental",
						"mago sem runa elemental inicial: %s" % [u.runes])
			else:
				_expect(u.runes.is_empty(), "%s começou com runas %s" % [id, u.runes])

	# Valores da tabela do spec (× STAT_SCALE).
	var s := GameData.STAT_SCALE
	var expected := {
		"guardiao": [24, 4, 4, 3], "assassino": [14, 8, 1, 9], "berserker": [20, 8.5, 1, 5],
		"mago": [14, 5, 1, 5], "curandeiro": [18, 4, 2, 4],
	}
	for id: String in expected:
		var d: Dictionary = GameData.CLASSES[id]
		var v: Array = expected[id]
		_expect([d["hp"], d["atk"], d["def"], d["spd"]] == [v[0] * s, roundi(v[1] * s), v[2] * s, v[3] * s], "tabela de %s errada" % id)

	var mage: Unit = game.units_of(0, Unit.Kind.WARRIOR)[3]
	_expect(mage.short_label() == "MAG4", "short_label = %s" % mage.short_label())
	_expect(game.who(mage) == "MAG4 Azul", "who = %s" % game.who(mage))

	game.free()
	if failures.is_empty():
		print("Classes passou.")
		quit(0)
	else:
		for f in failures:
			push_error("Classes falhou: " + f)
		quit(1)


func _expect(cond: bool, message: String) -> void:
	if not cond:
		failures.append(message)
