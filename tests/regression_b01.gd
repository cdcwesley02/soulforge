extends SceneTree
## B1: controles da tela não podem cobrir a prévia do confronto, o painel de escolhas nem as unidades.
## Histórico: o botão da habilidade ficava por cima do tabuleiro e cortava o texto da prévia.
## Hoje os controles são círculos sobre o tabuleiro em tela cheia; o teste confere, em vários
## formatos de tela, que nenhum círculo encosta na prévia, no painel ou numa posição de unidade.

const DUEL_PATH := "res://scenes/game.tscn"
## Tamanhos de janela que equivalem a celulares 9:16, 19.5:9 e 20:9, e a um formato mais largo.
const WINDOW_SIZES: Array[Vector2i] = [Vector2i(405, 720), Vector2i(370, 800), Vector2i(360, 800), Vector2i(480, 720)]

var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(1)
	for window_size in WINDOW_SIZES:
		root.size = window_size
		await _check_layout(window_size)
	if failures.is_empty():
		print("B1 passou.")
		quit(0)
	else:
		for f in failures:
			push_error("B1 falhou: " + f)
		quit(1)


func _check_layout(window_size: Vector2i) -> void:
	var game = (load(DUEL_PATH) as PackedScene).instantiate()
	game.ai_controls.assign([false, false])
	root.add_child(game)
	await process_frame
	await process_frame
	var viewport_rect: Rect2 = root.get_visible_rect()
	var where := "%dx%d (viewport %s)" % [window_size.x, window_size.y, viewport_rect.size]
	var circles := {"habilidade": game.ability_btn, "saquinho": game.rune_btn, "baús": game.chest_btn, "encerrar": game.end_btn}

	# Prévia do confronto aberta
	game.field.unit_pressed.emit(game.units_of(0, Unit.Kind.WARRIOR)[0])
	game.field.unit_pressed.emit(game.units_of(1, Unit.Kind.PAWN)[0])
	await process_frame
	_expect(game.info_box.visible, "%s: a prévia não apareceu" % where)
	_check_free(game.info_box.get_global_rect(), "prévia", circles, viewport_rect, where)

	# Painel do saquinho aberto
	game._on_unit_pressed(game.units_of(0, Unit.Kind.WARRIOR)[0])
	game.draws[0] = 1
	game._on_rune_bag_pressed()
	await process_frame
	_expect(game.choice_panel.visible, "%s: o painel de runas não abriu" % where)
	_check_free(game.choice_panel.get_global_rect(), "painel de escolhas", circles, viewport_rect, where)

	# Nenhum círculo cobre uma posição de unidade (inclusive peões ainda não invocados)
	for name: String in circles:
		var c: Rect2 = (circles[name] as Control).get_global_rect()
		for slot_rect in _all_slot_rects(game):
			if c.intersects(slot_rect):
				failures.append("%s: o círculo %s cobre uma posição de unidade em %s" % [where, name, slot_rect])
				break
		_expect(viewport_rect.encloses(c), "%s: o círculo %s sai da tela" % [where, name])
	game.free()


func _check_free(rect: Rect2, label: String, circles: Dictionary, viewport_rect: Rect2, where: String) -> void:
	_expect(viewport_rect.encloses(rect), "%s: %s sai da tela (%s)" % [where, label, rect])
	for name: String in circles:
		var c: Rect2 = (circles[name] as Control).get_global_rect()
		_expect(not rect.intersects(c), "%s: o círculo %s cobre %s" % [where, name, label])


func _all_slot_rects(game) -> Array[Rect2]:
	var field: Battlefield = game.field
	var rects: Array[Rect2] = []
	for team in 2:
		rects.append(_slot(field, Battlefield.CHAMPIONS[team], Battlefield.CHAMPION_RADIUS))
		for p: Vector2 in Battlefield.WARRIORS[team]:
			rects.append(_slot(field, p, Battlefield.WARRIOR_RADIUS))
		for p: Vector2 in Battlefield.PAWNS[team]:
			rects.append(_slot(field, p, Battlefield.PAWN_RADIUS))
	return rects


func _slot(field: Battlefield, center: Vector2, radius: Vector2) -> Rect2:
	var r := field.to_screen(Rect2(center - radius, radius * 2.0))
	return Rect2(field.get_global_rect().position + r.position, r.size)


func _expect(cond: bool, message: String) -> void:
	if not cond:
		failures.append(message)
