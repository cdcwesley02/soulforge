class_name Battlefield
extends Control
## Desenha as unidades sobre as posições da arte e recebe os toques no tabuleiro.

signal unit_pressed(unit: Unit)

const ARENA := preload("res://assets/Tabuleiro Soul Forge_ Arena da Floresta.png")
const ARENA_SIZE := Vector2(1086, 1448)
const TEAM_COLORS := [Color("3d8bfd"), Color("e5484d")]
const ACTOR_COLOR := Color("ffd23f")
const TARGET_COLOR := Color("ff5a5f")
const SHOP_COLOR := Color("46c46e")
## Tamanho mínimo (em pixels da tela) dos textos dentro das unidades, para leitura no celular.
const MIN_UNIT_FONT := 14

# Coordenadas na arte original, da esquerda para a direita em cada formação.
const CHAMPIONS := [Vector2(543, 1220), Vector2(547, 240)]
const WARRIORS := [
	[Vector2(312, 1103), Vector2(390, 1039), Vector2(490, 1008),
	 Vector2(596, 1008), Vector2(694, 1039), Vector2(773, 1103)],
	[Vector2(325, 355), Vector2(396, 408), Vector2(491, 433),
	 Vector2(592, 433), Vector2(687, 408), Vector2(760, 355)],
]
const PAWNS := [
	[Vector2(194, 1065), Vector2(269, 981), Vector2(369, 927), Vector2(484, 901),
	 Vector2(603, 901), Vector2(716, 927), Vector2(813, 981), Vector2(889, 1065)],
	[Vector2(219, 398), Vector2(281, 466), Vector2(369, 513), Vector2(482, 535),
	 Vector2(602, 535), Vector2(712, 513), Vector2(803, 466), Vector2(866, 398)],
]

var game: Node
var popups: Array[Dictionary] = []


func _scale() -> float:
	return minf(size.x / ARENA_SIZE.x, size.y / ARENA_SIZE.y)


func _offset() -> Vector2:
	return (size - ARENA_SIZE * _scale()) / 2.0


func to_screen(r: Rect2) -> Rect2:
	var s := _scale()
	return Rect2(_offset() + r.position * s, r.size * s)


func unit_rect(u: Unit) -> Rect2:
	var center: Vector2
	var radius: Vector2
	match u.kind:
		Unit.Kind.CHAMPION:
			center = CHAMPIONS[u.team]
			radius = Vector2(76, 53)
		Unit.Kind.WARRIOR:
			center = WARRIORS[u.team][u.slot]
			radius = Vector2(43, 32)
		_:
			center = PAWNS[u.team][u.slot]
			radius = Vector2(39, 30)
	return Rect2(center - radius, radius * 2.0)


func add_popup(u: Unit, text: String, color: Color) -> void:
	var r := unit_rect(u)
	popups.append({"pos": r.get_center() + Vector2(randf_range(-12, 12), -10), "text": text, "color": color, "t": 0.9})
	queue_redraw()


func _process(delta: float) -> void:
	if popups.is_empty():
		return
	for p in popups:
		p["t"] -= delta
		p["pos"] += Vector2(0, -40 * delta)
	popups = popups.filter(func(p: Dictionary) -> bool: return p["t"] > 0.0)
	queue_redraw()


# ---------- Entrada ----------

func _gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb == null or not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT or game == null:
		return
	var s := _scale()
	if s <= 0.0:
		return
	var vp := (mb.position - _offset()) / s
	for u: Unit in game.units:
		var slot := unit_rect(u)
		if ((vp - slot.get_center()) / (slot.size / 2.0)).length_squared() <= 1.0:
			unit_pressed.emit(u)
			accept_event()
			return


# ---------- Desenho ----------

func _draw() -> void:
	var s := _scale()
	if game == null or s <= 0.0:
		return
	draw_texture_rect(ARENA, to_screen(Rect2(Vector2.ZERO, ARENA_SIZE)), false)
	var font := ThemeDB.fallback_font
	var targets: Array = game.highlighted_targets()
	for u: Unit in game.warrior_respawns:
		var slot := to_screen(unit_rect(u))
		var label := "Forja · %d" % game.warrior_respawns[u]
		_draw_text(font, Rect2(slot.position, Vector2(slot.size.x, slot.size.y * 0.65)),
				label, int(19 * s), TEAM_COLORS[u.team].lightened(0.5))
	for u: Unit in game.units:
		_draw_unit(u, font, s, u in targets)
	_draw_queue(font, s)

	for p in popups:
		var vpos: Vector2 = p["pos"]
		var col: Color = p["color"]
		col.a = clampf(p["t"] / 0.4, 0.0, 1.0)
		var popup := Rect2(vpos - Vector2(100, 26), Vector2(200, 26))
		_draw_text(font, to_screen(popup), p["text"], int(30 * s), col)


func _draw_unit(u: Unit, font: Font, s: float, is_target: bool) -> void:
	var r := to_screen(unit_rect(u))
	var center := r.get_center()
	var champion := u.kind == Unit.Kind.CHAMPION
	var pawn := u.kind == Unit.Kind.PAWN
	var team_col: Color = TEAM_COLORS[u.team]
	var acted: bool = u.team == game.current_team and not pawn and u.acted
	var fill := Color("10151ce8") if acted else Color("10151cbb")
	if u.frozen:
		fill = Color("204565e8")

	var border := team_col.lightened(0.28)
	var width := 2.0
	if u == game.selected:
		border = ACTOR_COLOR
		width = 5.0
	elif u == game.preview_target or is_target:
		border = TARGET_COLOR
		width = 5.0 if u == game.preview_target else 3.0
	elif u == game.shop_target:
		border = SHOP_COLOR
		width = 4.0
	elif u.team == game.current_team and u.kind == Unit.Kind.WARRIOR and not acted and game.winner < 0:
		border = Color("fff1ca")

	var ellipse := PackedVector2Array()
	for point in 32:
		ellipse.append(center + Vector2.from_angle(TAU * point / 32.0) * r.size / 2.0)
	draw_colored_polygon(ellipse, fill)
	ellipse.append(ellipse[0])
	draw_polyline(ellipse, border, maxf(width * s, 1.0), true)

	var title := u.short_label()
	if u.kind == Unit.Kind.WARRIOR and u.level > 1:
		title += " · %d" % u.level
	var text_color := Color("c1b9ab") if acted else Color("fff1d5")
	_draw_text(font, Rect2(r.position, Vector2(r.size.x, r.size.y * 0.46)),
			title, _unit_font(34 if champion else 28, s), text_color, 3)

	# Barra de vida na borda de baixo, para não passar por cima do número de vida.
	var bar_width := r.size.x * 0.66
	var bar_height := maxf(3.0, 6 * s)
	var bar := Rect2(Vector2(center.x - bar_width / 2.0, r.end.y - bar_height * 0.5), Vector2(bar_width, bar_height))
	draw_rect(bar, Color("151217"))
	var ratio := clampf(float(u.hp) / float(u.max_hp), 0.0, 1.0)
	var hp_col := Color("70d491") if ratio > 0.5 else (ACTOR_COLOR if ratio > 0.25 else TARGET_COLOR)
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * ratio, bar.size.y)), hp_col)
	var health := "%d/%d" % [u.hp, u.max_hp]
	if u.frozen:
		health += " ✦"
	elif u.poison_rounds > 0:
		health += " •"
		hp_col = GameData.RUNES["veneno"]["color"]
	_draw_text(font, Rect2(r.position, Vector2(r.size.x, r.size.y * 0.86)),
			health, _unit_font(28 if champion else 24, s), hp_col, 3)


## Fonte em unidades da arte, convertida para a tela e nunca menor que MIN_UNIT_FONT.
func _unit_font(arena_size: int, s: float) -> int:
	return maxi(MIN_UNIT_FONT, int(arena_size * s))


func _draw_text(font: Font, box: Rect2, label: String, font_size: int, color: Color, outline := 2) -> void:
	font_size = maxi(1, font_size)
	var baseline := box.position + Vector2(0, box.size.y)
	draw_string_outline(font, baseline, label, HORIZONTAL_ALIGNMENT_CENTER, box.size.x,
			font_size, outline, Color("120e0d"))
	draw_string(font, baseline, label, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, font_size, color)


func _draw_queue(font: Font, s: float) -> void:
	var lines: Array[String] = game.band_lines()
	var turn := to_screen(Rect2(170, 589, 746, 35))
	var banner := Rect2(turn.position - Vector2(0, 8 * s), Vector2(turn.size.x, 54 * s))
	draw_rect(banner, Color("1c160ed9"))
	draw_rect(banner, Color("bc935e"), false, maxf(1.0, s))
	var turn_col: Color = TEAM_COLORS[game.current_team]
	_draw_text(font, turn, lines[0], int(25 * s), turn_col.lightened(0.55))

	if lines[1] != "":
		var preview := to_screen(Rect2(120, 766, 846, 78))
		draw_rect(preview, Color("1c160ee8"))
		draw_rect(preview, Color("bc935e"), false, maxf(1.0, s))
		draw_multiline_string(font, preview.position + Vector2(18, 30) * s, lines[1],
				HORIZONTAL_ALIGNMENT_CENTER, preview.size.x - 36 * s, maxi(1, int(24 * s)), 2, ACTOR_COLOR)
