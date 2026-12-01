extends SceneTree
## B10: quando o duelo acaba durante o turno da IA, o topo não pode continuar dizendo "IA jogando...".
## Histórico: _ai_turn() saía sem desligar busy, e a tela de fim mostrava "Rodada 6 · IA jogando...".

const DUEL_PATH := "res://scenes/game.tscn"

var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var game = (load(DUEL_PATH) as PackedScene).instantiate()
	game.delay_scale = 0.0
	root.add_child(game)
	game.ai_controls.assign([false, true])
	await process_frame
	# A IA está no meio do turno dela e o campeão Azul cai.
	game.current_team = 1
	game.busy = true
	var champ: Unit = game.champion_of(0)
	game._on_death(champ, game.units_of(1, Unit.Kind.WARRIOR)[0], 1)
	game._update_ui()
	_expect(game.winner == 1, "o duelo não terminou")
	_expect(not game.busy, "busy continuou ligado depois do fim")
	_expect(not game.hud_turn.text.contains("jogando"), "topo na tela de fim: \"%s\"" % game.hud_turn.text)
	_expect(game.hud_turn.text.contains("fim"), "topo não diz que o duelo acabou: \"%s\"" % game.hud_turn.text)
	game.free()
	if failures.is_empty():
		print("B10 passou.")
		quit(0)
	else:
		for f in failures:
			push_error("B10 falhou: " + f)
		quit(1)


func _expect(cond: bool, message: String) -> void:
	if not cond:
		failures.append(message)
