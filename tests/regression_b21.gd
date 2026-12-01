extends "res://tests/duel_regression.gd"


func check() -> void:
	var field: Battlefield = game.field
	var font := ThemeDB.fallback_font
	for window_size: Vector2i in [Vector2i(405, 720), Vector2i(360, 800), Vector2i(720, 1280)]:
		root.size = window_size
		await process_frame
		await process_frame
		var scale_to_screen := float(window_size.x) / root.get_visible_rect().size.x
		for u: Unit in game.units:
			var width := field.to_screen(field.unit_rect(u)).size.x
			for mark in ["", " ✦", " •"]:
				var fitted := field._fit_health(font, u, mark, width * 0.92, field._unit_font(24, field._scale()))
				expect(fitted[1] * scale_to_screen >= 13.99, "Vida abaixo de 14 px em %s para %s" % [window_size, u.short_label()])
				expect(font.get_string_size(fitted[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fitted[1]).x <= width, "Vida invade outra unidade")
