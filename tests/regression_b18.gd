extends "res://tests/duel_regression.gd"


func check() -> void:
	for mode in ["runes", "chests"]:
		var pair := fighters()
		game._open_choice_panel(mode)
		game.field.unit_pressed.emit(pair[1])
		game.field.unit_pressed.emit(pair[1])
		expect(not pair[0].acted and pair[1].hp == pair[1].max_hp, "Ataque com painel aberto: " + mode)
		game._close_choice_panel()
		game.field.unit_pressed.emit(pair[0])
		game.field.unit_pressed.emit(pair[1])
		expect(game.info_box.visible and not pair[0].acted, "Faltou prévia visível ao sair do painel")
		game.field.unit_pressed.emit(pair[1])
		expect(pair[0].acted, "A confirmação visível deveria executar o ataque")
