extends SceneTree
## B13: o aviso da Prece mostra quanto curou de verdade.
## Histórico: aparecia sempre "+30", mesmo quando faltavam só 10 PV.

const DUEL_PATH := "res://scenes/game.tscn"

var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var game = (load(DUEL_PATH) as PackedScene).instantiate()
	root.add_child(game)
	game.ai_controls.assign([false, false])
	await process_frame
	var champs: Array[Unit] = [game.champion_of(0), game.champion_of(1)]
	game.units.clear()
	game.units.append_array(champs)
	var cur := Unit.make_warrior(0, 0, "curandeiro")
	var ber := Unit.make_warrior(0, 1, "berserker")
	game.units.append_array([cur, ber])
	ber.hp = ber.max_hp - 10
	game.field.popups.clear()
	game._prayer(0)
	_expect(ber.hp == ber.max_hp, "Prece não completou a vida")
	var texts: Array = game.field.popups.map(func(p: Dictionary) -> String: return p["text"])
	_expect(texts == ["+10"], "avisos da Prece: %s, esperava [\"+10\"]" % [texts])
	game.free()
	if failures.is_empty():
		print("B13 passou.")
		quit(0)
	else:
		for f in failures:
			push_error("B13 falhou: " + f)
		quit(1)


func _expect(cond: bool, message: String) -> void:
	if not cond:
		failures.append(message)
