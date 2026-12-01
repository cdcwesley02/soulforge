extends "res://tests/duel_regression.gd"


func check() -> void:
	var pawn := Unit.make_pawn(0, 0)
	game.units.append(pawn)
	for stat in ["hp", "atk", "def", "spd"]:
		game.choices[0].assign([{"rarity": "comum", "stat": stat, "value": 10}])
		var data := {"kind": "powerup", "index": 0}
		var key: String = "defense" if stat == "def" else stat
		var before: int = pawn.get(key)
		expect(game.can_drop_on(data, pawn), "Bônus recusado ao peão: " + stat)
		game.drop_on(data, pawn)
		expect(pawn.get(key) == before + 10 and game.choices[0].is_empty(), "Drop não aplicou " + stat)

	# Exercita a interface inteira usando o mesmo fluxo de mouse emulado pelo toque.
	root.size = Vector2i(405, 720)
	game.choices[0].assign([{"rarity": "comum", "stat": "hp", "value": 40}])
	game._on_chest_bag_pressed()
	await process_frame
	await process_frame
	var from: Vector2 = game.choice_cards[0].get_global_rect().get_center()
	var to: Vector2 = game.field.to_screen(game.field.unit_rect(pawn)).get_center()
	var before := pawn.max_hp
	_mouse_button(from, true)
	var motion := InputEventMouseMotion.new()
	motion.position = to
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(motion, true)
	_mouse_button(to, false)
	expect(pawn.max_hp == before + 40 and game.panel_mode == "", "Arrastar o cartão até o peão pelo viewport falhou")


func _mouse_button(pos: Vector2, down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.position = pos
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	root.push_input(event, true)
