extends SceneTree
## B7: o texto de vida dentro das unidades nunca aparece cortado ("80/" ou "160/16").
## Histórico: com a escala ×10, "160/160" não cabia no círculo e o desenho cortava o final.
## O texto escolhido tem que ser inteiro ("160/220" ou "160") e caber na unidade nas telas comuns.

const DUEL_PATH := "res://scenes/game.tscn"
## Escala do tabuleiro em unidades da viewport. Em tela cheia ela vai de ~0,7 (tablet 3:4)
## a ~1,1 (celular 20:9); 0,884 é o celular 9:16. As menores servem só para conferir
## que o texto nunca sai partido, mesmo quando não cabe.
const SCALES: Array[float] = [0.3, 0.5, 0.7, 0.884, 1.105]
const MIN_REAL_SCALE := 0.7

var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(7)
	# Os casos abaixo variam a escala da arte em um viewport de referência de 720 × 1280.
	root.size = Vector2i(720, 1280)
	var game = (load(DUEL_PATH) as PackedScene).instantiate()
	root.add_child(game)
	await process_frame
	var field: Battlefield = game.field
	var font := ThemeDB.fallback_font

	# Vidas grandes: o pior caso é um guerreiro ferido com muita vida máxima (power-ups de Vida).
	var heavy := Unit.make_warrior(0, 0, "guardiao")
	heavy.max_hp = 999 * GameData.STAT_SCALE
	heavy.hp = 987 * GameData.STAT_SCALE
	var units: Array[Unit] = game.units.duplicate()
	units.append(heavy)

	for s in SCALES:
		for u in units:
			for mark in ["", " ✦", " •"]:
				var width: float = field.unit_rect(u).size.x * s
				var fitted: Array = field._fit_health(font, u, mark, width * 0.92, field._unit_font(24, s))
				var label: String = fitted[0]
				var full := "%d/%d%s" % [u.hp, u.max_hp, mark]
				var short := "%d%s" % [u.hp, mark]
				_expect(label == full or label == short or label == str(u.hp), "texto partido \"%s\" para %s" % [label, u.short_label()])
				var text_width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, int(fitted[1])).x
				# Nas escalas reais de tela cheia, o texto escolhido tem que caber na unidade.
				if s >= MIN_REAL_SCALE:
					_expect(text_width <= width, "\"%s\" (%d px) não cabe em %s com %.0f px na escala %.2f" % [label, fitted[1], u.short_label(), width, s])

	game.free()
	if failures.is_empty():
		print("B7 passou.")
		quit(0)
	else:
		for f in failures:
			push_error("B7 falhou: " + f)
		quit(1)


func _expect(cond: bool, message: String) -> void:
	if not cond:
		failures.append(message)
