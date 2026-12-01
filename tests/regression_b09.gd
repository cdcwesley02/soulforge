extends SceneTree
## B9: rótulos de guerreiros vizinhos não podem se encostar, em nenhum nível.
## Histórico: com o nível no rótulo ("BER3 · 3"), dois vizinhos viravam "BER3 · 3BER4 · 3".

const DUEL_PATH := "res://scenes/game.tscn"
const SIZES := [Vector2i(720, 1280), Vector2i(405, 720)]

var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var game = (load(DUEL_PATH) as PackedScene).instantiate()
	root.add_child(game)
	game.ai_controls.assign([false, false])
	await process_frame
	var field: Battlefield = game.field
	var font := ThemeDB.fallback_font
	# A classe com a sigla mais larga em todas as posições, no nível máximo.
	var widest := ""
	var widest_w := 0.0
	for id: String in GameData.CLASSES:
		var w := font.get_string_size(GameData.CLASSES[id]["short"] + "6", HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x
		if w > widest_w:
			widest_w = w
			widest = id
	for size: Vector2i in SIZES:
		root.size = size
		await process_frame
		await process_frame
		var s := field._scale()
		var fs := field._unit_font(28, s)
		for team in 2:
			for slot in 5:
				var a := Unit.make_warrior(team, slot, widest)
				var b := Unit.make_warrior(team, slot + 1, widest)
				for u: Unit in [a, b]:
					u.level = 4
				var wa := font.get_string_size(field.unit_title(a), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
				var wb := font.get_string_size(field.unit_title(b), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
				var ca := field.art_to_screen(Battlefield.WARRIORS[team][slot])
				var cb := field.art_to_screen(Battlefield.WARRIORS[team][slot + 1])
				if absf(cb.y - ca.y) < fs:
					_expect((wa + wb) / 2.0 <= absf(cb.x - ca.x) - 2.0,
							"%s: \"%s\" e \"%s\" se encostam (%.0f + %.0f px, distância %.0f px, fonte %d)" % [
								size, field.unit_title(a), field.unit_title(b), wa, wb, absf(cb.x - ca.x), fs])
	game.free()
	if failures.is_empty():
		print("B9 passou.")
		quit(0)
	else:
		for f in failures:
			push_error("B9 falhou: " + f)
		quit(1)


func _expect(cond: bool, message: String) -> void:
	if not cond:
		failures.append(message)
