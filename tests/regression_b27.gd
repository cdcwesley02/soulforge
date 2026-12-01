extends "res://tests/duel_regression.gd"


func check() -> void:
	root.size = Vector2i(405, 720)
	await process_frame
	var att: Unit = game.units_of(0, Unit.Kind.WARRIOR)[0]
	var def: Unit = game.units_of(1, Unit.Kind.WARRIOR)[3]
	att.level = 2
	att.runes.assign(["vampirismo", "protecao"])
	def.level = 2
	def.runes.assign(["fogo", "contra"])
	game.field.unit_pressed.emit(att)
	game.field.unit_pressed.emit(def)
	await process_frame
	await process_frame
	expect(game.info_label.text.contains("Inferno"), "Faltou a prévia longa do terceiro golpe")
	var band: Rect2 = game._middle_band()
	expect(band.grow(0.1).encloses(game.info_box.get_rect()), "A prévia comprida invade as formações")
	if game.info_label.size.y > game.info_box.size.y:
		var scroll = game.info_label.get_parent()
		expect(scroll is ScrollContainer, "As últimas linhas devem ficar acessíveis")
		if scroll is ScrollContainer:
			scroll.scroll_vertical = 1000
			expect(scroll.scroll_vertical > 0, "Não é possível ler o fim da prévia")
