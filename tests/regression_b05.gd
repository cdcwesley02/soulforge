extends SceneTree
## B5: o texto da prévia do confronto precisa ter pelo menos 14 px reais na janela padrão de 405 × 720.
## Histórico: a prévia acompanhava a escala do tabuleiro e ficava com cerca de 8 px.
## O tamanho real é o tamanho da fonte (em unidades de 720 × 1280) vezes a escala da janela.

const DUEL_PATH := "res://scenes/game.tscn"
const MIN_PX := 14.0
const WINDOW := Vector2i(405, 720)

var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(5)
	root.size = WINDOW
	var game = (load(DUEL_PATH) as PackedScene).instantiate()
	game.ai_controls.assign([false, false])
	root.add_child(game)
	await process_frame
	var screen_scale: float = float(WINDOW.y) / root.get_visible_rect().size.y

	game.field.unit_pressed.emit(game.units_of(0, Unit.Kind.WARRIOR)[0])
	game.field.unit_pressed.emit(game.units_of(1, Unit.Kind.PAWN)[0])
	await process_frame
	var labels := {"prévia": game.info_label, "aviso rápido": game.hint_label}
	for name: String in labels:
		var label: Label = labels[name]
		var px := label.get_theme_font_size("font_size") * screen_scale
		_expect(px >= MIN_PX, "%s com %.1f px reais (fonte %d)" % [name, px, label.get_theme_font_size("font_size")])
	_expect(game.info_box.visible and game.info_label.text.contains("golpeia"), "a prévia não apareceu: \"%s\"" % game.info_label.text)

	game.free()
	if failures.is_empty():
		print("B5 passou.")
		quit(0)
	else:
		for f in failures:
			push_error("B5 falhou: " + f)
		quit(1)


func _expect(cond: bool, message: String) -> void:
	if not cond:
		failures.append(message)
