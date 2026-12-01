extends SceneTree
## B3: o registro e a prévia do confronto dizem de qual time é cada unidade.
## Histórico: "G4 enfrenta G4 — G4 é mais rápido" não dizia quem era o Azul e quem era o Vermelho.

const DUEL_PATH := "res://scenes/game.tscn"

var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(3)
	var game = (load(DUEL_PATH) as PackedScene).instantiate()
	game.ai_controls.assign([false, false])
	root.add_child(game)
	await process_frame

	var blue: Unit = game.units_of(0, Unit.Kind.WARRIOR)[3]
	var red: Unit = game.units_of(1, Unit.Kind.WARRIOR)[3]
	# As duas unidades têm o mesmo rótulo; só o time as distingue.
	var label := blue.short_label()
	_expect(red.short_label() == label, "rótulos diferentes: %s / %s" % [label, red.short_label()])
	_expect(game.who(blue) == label + " Azul" and game.who(red) == label + " Vermelho", "who() = %s / %s" % [game.who(blue), game.who(red)])

	# Prévia entre unidades de mesmo rótulo precisa distinguir os times.
	game.field.unit_pressed.emit(blue)
	game.field.unit_pressed.emit(red)
	var preview: String = game.band_lines()[1]
	_expect(preview.contains("Azul") and preview.contains("Vermelho"), "prévia sem os times: \"%s\"" % preview)

	# Registro do confronto.
	game.log_lines.clear()
	game.engage(blue, red)
	var engage_line := ""
	for line: String in game.log_lines:
		if line.contains("enfrenta"):
			engage_line = line
	_expect(engage_line.contains(label + " Azul") and engage_line.contains(label + " Vermelho"), "registro sem os times: \"%s\"" % engage_line)

	game.free()
	if failures.is_empty():
		print("B3 passou.")
		quit(0)
	else:
		for f in failures:
			push_error("B3 falhou: " + f)
		quit(1)


func _expect(cond: bool, message: String) -> void:
	if not cond:
		failures.append(message)
