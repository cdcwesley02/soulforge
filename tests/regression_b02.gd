extends SceneTree
## B2: os textos dentro das unidades nunca ficam menores que MIN_UNIT_FONT (14 px), em qualquer tela.
## Histórico: rótulos e vida acompanhavam a escala do tabuleiro e ficavam ilegíveis em 405 × 720.

const DUEL_PATH := "res://scenes/game.tscn"
const MIN_READABLE := 14
## Escalas do tabuleiro: de uma janela minúscula até um tablet.
const SCALES: Array[float] = [0.2, 0.37, 0.5, 0.884, 1.2]

var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(2)
	var game = (load(DUEL_PATH) as PackedScene).instantiate()
	root.add_child(game)
	await process_frame
	var field: Battlefield = game.field
	var font := ThemeDB.fallback_font

	_expect(Battlefield.MIN_UNIT_FONT >= MIN_READABLE, "MIN_UNIT_FONT caiu para %d" % Battlefield.MIN_UNIT_FONT)
	for s in SCALES:
		for art_size in [24, 28, 34]:
			var px: int = field._unit_font(art_size, s)
			_expect(px >= MIN_READABLE, "fonte %d da arte na escala %.2f virou %d px" % [art_size, s, px])
		for u: Unit in game.units:
			var r := Rect2(Vector2.ZERO, field.unit_rect(u).size * s)
			var fitted: Array = field._fit_health(font, u, " •", r.size.x * 0.92, field._unit_font(24, s))
			_expect(int(fitted[1]) >= MIN_READABLE, "vida de %s na escala %.2f com %d px" % [u.short_label(), s, fitted[1]])

	game.free()
	if failures.is_empty():
		print("B2 passou.")
		quit(0)
	else:
		for f in failures:
			push_error("B2 falhou: " + f)
		quit(1)


func _expect(cond: bool, message: String) -> void:
	if not cond:
		failures.append(message)
