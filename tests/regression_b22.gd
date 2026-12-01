extends "res://tests/duel_regression.gd"


func check() -> void:
	# Use uma cena atual de verdade para exercer o sinal do botão e a troca de cena.
	change_scene_to_file("res://scenes/game.tscn")
	await scene_changed
	current_scene._game_over(0)
	var found := false
	for button: Button in current_scene.overlay.find_children("*", "Button", true, false):
		if button.text == "Jogar novamente":
			found = true
			button.pressed.emit()
			break
	expect(found, "Botão Jogar novamente ausente")
	if found:
		await scene_changed
		expect(current_scene.scene_file_path == "res://scenes/draft.tscn", "Nova partida deve começar pelo draft")
