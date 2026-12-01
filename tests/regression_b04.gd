extends SceneTree
## B4: campeões não atacam nem revidam, então ATK e SPD não podem aparecer como se valessem
## nem ser gastos neles. Histórico: a escolha de campeão mostrava ATK/SPD e um power-up de
## ATK ou SPD aplicado no campeão era desperdiçado sem efeito.

const DUEL_PATH := "res://scenes/game.tscn"
const MENU_PATH := "res://scenes/menu.tscn"

var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(4)
	var game = (load(DUEL_PATH) as PackedScene).instantiate()
	game.ai_controls.assign([false, false])
	root.add_child(game)
	await process_frame

	var champ: Unit = game.champion_of(0)
	var warrior: Unit = game.units_of(0, Unit.Kind.WARRIOR)[0]
	var s := GameData.STAT_SCALE
	var options: Array = [
		{"rarity": "comum", "stat": "atk", "value": s},
		{"rarity": "comum", "stat": "spd", "value": s},
		{"rarity": "comum", "stat": "def", "value": s},
	]

	# Regra: ATK e SPD não servem no campeão; DEF e Vida servem.
	for p: Dictionary in options:
		var expected: bool = p["stat"] in ["def", "hp"]
		_expect(game.powerup_useful(p, champ) == expected, "powerup_useful(%s, campeão) errado" % p["stat"])
		_expect(game.powerup_useful(p, warrior), "powerup_useful(%s, guerreiro) deveria aceitar" % p["stat"])

	# Arrastar: soltar ATK/SPD no campeão é recusado e não gasta o power-up.
	(game.choices[0] as Array).assign(options.duplicate(true))
	var atk_before := champ.atk
	_expect(not game.can_drop_on({"kind": "powerup", "index": 0}, champ), "arrastar ATK até o campeão foi aceito")
	_expect(not game.can_drop_on({"kind": "powerup", "index": 1}, champ), "arrastar SPD até o campeão foi aceito")
	game.drop_on({"kind": "powerup", "index": 0}, champ)
	_expect(champ.atk == atk_before and (game.choices[0] as Array).size() == 3, "ATK foi gasto no campeão")
	_expect(game.can_drop_on({"kind": "powerup", "index": 2}, champ), "arrastar DEF até o campeão foi recusado")

	# Caminho direto (IA): choose_powerup também recusa.
	_expect(game.choose_powerup(0, 1, champ) == "", "choose_powerup aplicou SPD no campeão")
	game.free()

	# Tela de escolha de campeão: a linha de atributos mostra só PV e DEF.
	var menu = (load(MENU_PATH) as PackedScene).instantiate()
	root.add_child(menu)
	await process_frame
	var checked := 0
	for b in _buttons(menu.pick_box):
		var lines: PackedStringArray = b.text.split("\n")
		if lines.size() >= 2 and lines[1].begins_with("PV"):
			checked += 1
			_expect(not lines[1].contains("ATK") and not lines[1].contains("SPD"), "escolha de campeão mostra \"%s\"" % lines[1])
	_expect(checked == GameData.CHAMPIONS.size(), "esperava %d botões de campeão, achei %d" % [GameData.CHAMPIONS.size(), checked])
	menu.free()

	if failures.is_empty():
		print("B4 passou.")
		quit(0)
	else:
		for f in failures:
			push_error("B4 falhou: " + f)
		quit(1)


func _buttons(node: Node) -> Array[Button]:
	var result: Array[Button] = []
	for child in node.get_children():
		if child is Button:
			result.append(child)
		result.append_array(_buttons(child))
	return result


func _expect(cond: bool, message: String) -> void:
	if not cond:
		failures.append(message)
