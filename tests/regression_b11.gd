extends SceneTree
## B11: a quebra de linha da prévia não pode separar a unidade do time ("Fênix" / "Azul").
## who() une os dois com espaço não separável, então a quebra só acontece entre unidades.

const DUEL_PATH := "res://scenes/game.tscn"
const NBSP := " "

var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var game = (load(DUEL_PATH) as PackedScene).instantiate()
	root.add_child(game)
	game.ai_controls.assign([false, false])
	await process_frame
	for u: Unit in game.units:
		var text: String = game.who(u)
		_expect(not text.contains(" "), "who() com espaço comum: \"%s\"" % text)
		_expect(text.contains(NBSP), "who() sem espaço não separável: \"%s\"" % text)
	# A prévia com o nome mais longo (campeão) quebra só entre as unidades.
	var att: Unit = game.units_of(1, Unit.Kind.WARRIOR)[0]
	var champ: Unit = game.champion_of(0)
	game.current_team = 1
	game.selected = att
	game.preview_target = champ
	var line: String = game.band_lines()[1]
	_expect(line.contains(game.who(champ)), "prévia sem \"%s\": %s" % [game.who(champ), line])
	game.free()
	if failures.is_empty():
		print("B11 passou.")
		quit(0)
	else:
		for f in failures:
			push_error("B11 falhou: " + f)
		quit(1)


func _expect(cond: bool, message: String) -> void:
	if not cond:
		failures.append(message)
