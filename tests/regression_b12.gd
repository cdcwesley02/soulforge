extends SceneTree
## B12: avisos flutuantes na mesma unidade não podem nascer um em cima do outro.
## Histórico: "+40 Vida", "Bloqueou" e "-340" saíam no mesmo ponto e ficavam ilegíveis.

const DUEL_PATH := "res://scenes/game.tscn"
const POPUP_HEIGHT := 26.0   # altura do texto do aviso, em pixels da arte

var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var game = (load(DUEL_PATH) as PackedScene).instantiate()
	root.add_child(game)
	game.ai_controls.assign([false, false])
	await process_frame
	var field: Battlefield = game.field
	var u: Unit = game.units_of(0, Unit.Kind.WARRIOR)[2]
	var other: Unit = game.units_of(0, Unit.Kind.WARRIOR)[4]
	field.popups.clear()
	for text in ["-340", "Bloqueou", "+40 Vida", "Nível 2!"]:
		field.add_popup(u, text, Color.WHITE)
	field.add_popup(other, "-30", Color.WHITE)
	var mine: Array = field.popups.filter(func(p: Dictionary) -> bool: return p["unit"] == u)
	_expect(mine.size() == 4, "esperava 4 avisos na unidade, achei %d" % mine.size())
	for i in mine.size():
		for j in range(i + 1, mine.size()):
			var dy := absf((mine[i]["pos"] as Vector2).y - (mine[j]["pos"] as Vector2).y)
			_expect(dy >= POPUP_HEIGHT, "\"%s\" e \"%s\" a %.0f px na vertical" % [mine[i]["text"], mine[j]["text"], dy])
	# O aviso de outra unidade não é empurrado pelos dessa.
	var theirs: Dictionary = field.popups.filter(func(p: Dictionary) -> bool: return p["unit"] == other)[0]
	var base_y := field.unit_rect(other).get_center().y - 10.0
	_expect(absf((theirs["pos"] as Vector2).y - base_y) < 1.0, "aviso de outra unidade deslocado")
	game.free()
	if failures.is_empty():
		print("B12 passou.")
		quit(0)
	else:
		for f in failures:
			push_error("B12 falhou: " + f)
		quit(1)


func _expect(cond: bool, message: String) -> void:
	if not cond:
		failures.append(message)
