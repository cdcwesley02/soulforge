class_name Battlefield
extends Control
## Desenha as unidades sobre as posições da arte e recebe os toques no tabuleiro.

signal unit_pressed(unit: Unit)

const ARENA := preload("res://assets/Arena da Floresta.png")
const ARENA_SIZE := Vector2(1086, 1448)
const CHAMPION_RINGS := [
	preload("res://assets/anel azul do campeao.png"),
	preload("res://assets/anel vermelho do campeao.png"),
]
const WARRIOR_RINGS := [
	preload("res://assets/Anel azul do guerreiro.png"),
	preload("res://assets/Anel vermelho do guerreiro.png"),
]
const WARRIOR_RING_REGION := Rect2(240, 150, 960, 780)
const PAWN_RADIUS := Vector2(28, 22)
const TEAM_COLORS := [Color("3d8bfd"), Color("e5484d")]
const ACTOR_COLOR := Color("ffd23f")
const TARGET_COLOR := Color("ff5a5f")
const SHOP_COLOR := Color("46c46e")
## Tamanho mínimo (em pixels da tela) dos textos dentro das unidades, para leitura no celular.
const MIN_UNIT_FONT := 14
const POPUP_STACK := 28.0   # distância vertical entre avisos da mesma unidade, em pixels da arte

# Coordenadas na arena, da esquerda para a direita em cada formação.
const CHAMPIONS := [Vector2(543, 1217), Vector2(543, 239)]
const WARRIORS := [
	[Vector2(314, 1073), Vector2(395, 1013), Vector2(491, 984),
	 Vector2(595, 984), Vector2(691, 1013), Vector2(773, 1073)],
	[Vector2(319, 373), Vector2(399, 426), Vector2(492, 450),
	 Vector2(593, 450), Vector2(687, 426), Vector2(767, 373)],
]
const PAWNS := [
	[Vector2(264, 971), Vector2(331, 926), Vector2(411, 895), Vector2(498, 878),
	 Vector2(588, 878), Vector2(675, 895), Vector2(754, 926), Vector2(822, 971)],
	[Vector2(264, 465), Vector2(332, 508), Vector2(411, 538), Vector2(497, 553),
	 Vector2(588, 553), Vector2(674, 538), Vector2(754, 508), Vector2(822, 465)],
]

## Área da arte ocupada pelas unidades (com os raios). Ela sempre precisa caber na tela.
const UNIT_BOUNDS := Rect2(236, 177, 614, 1102)
## Folga mínima entre as unidades das pontas e a borda da tela, em pixels.
const SIDE_MARGIN := 12.0

var game: Node
var popups: Array[Dictionary] = []
var drop_hover: Unit = null   # unidade sob a carta que está sendo arrastada


## A arte cobre a tela inteira (cortando as laterais), desde que as unidades continuem visíveis.
func _scale() -> float:
	var cover := maxf(size.x / ARENA_SIZE.x, size.y / ARENA_SIZE.y)
	var fit_units := minf((size.x - SIDE_MARGIN * 2.0) / UNIT_BOUNDS.size.x, size.y / UNIT_BOUNDS.size.y)
	return minf(cover, fit_units)


func _offset() -> Vector2:
	return (size - ARENA_SIZE * _scale()) / 2.0


## Converte um ponto da arte (pixels da imagem da arena) para a tela.
func art_to_screen(p: Vector2) -> Vector2:
	return _offset() + p * _scale()


func to_screen(r: Rect2) -> Rect2:
	var s := _scale()
	return Rect2(_offset() + r.position * s, r.size * s)


func unit_rect(u: Unit) -> Rect2:
	var center: Vector2
	var radius: Vector2
	match u.kind:
		Unit.Kind.CHAMPION:
			center = CHAMPIONS[u.team]
			radius = Vector2(76, 62)
		Unit.Kind.WARRIOR:
			center = WARRIORS[u.team][u.slot]
			radius = Vector2(47, 40)
		_:
			center = PAWNS[u.team][u.slot]
			radius = PAWN_RADIUS
	return Rect2(center - radius, radius * 2.0)


## Aviso flutuante sobre a unidade. Avisos que ainda estão na mesma unidade empurram o novo
## para cima, para não nascerem um em cima do outro (B12).
func add_popup(u: Unit, text: String, color: Color) -> void:
	var r := unit_rect(u)
	var stacked := popups.filter(func(p: Dictionary) -> bool: return p["unit"] == u).size()
	var pos := r.get_center() + Vector2(randf_range(-12, 12), -10 - POPUP_STACK * stacked)
	popups.append({"pos": pos, "text": text, "color": color, "t": 0.9, "unit": u})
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
	var u := unit_at(mb.position)
	if u != null:
		unit_pressed.emit(u)
		accept_event()


## Unidade sob um ponto da tela, ou null.
func unit_at(screen_pos: Vector2) -> Unit:
	var s := _scale()
	if game == null or s <= 0.0:
		return null
	var vp := (screen_pos - _offset()) / s
	for u: Unit in game.units:
		var slot := unit_rect(u)
		if ((vp - slot.get_center()) / (slot.size / 2.0)).length_squared() <= 1.0:
			return u
	return null


## Destaca a unidade que vai receber a carta arrastada (ou nenhuma, com null).
func set_drop_hover(u: Unit) -> void:
	if u != drop_hover:
		drop_hover = u
		queue_redraw()


# ---------- Desenho ----------

func _draw() -> void:
	var s := _scale()
	if game == null or s <= 0.0:
		return
	draw_texture_rect(ARENA, to_screen(Rect2(Vector2.ZERO, ARENA_SIZE)), false)
	var font := ThemeDB.fallback_font
	var targets: Array = game.highlighted_targets()
	for team in PAWNS.size():
		var pawns: Array[Unit] = game.units_of(team, Unit.Kind.PAWN)
		for slot in PAWNS[team].size():
			if not pawns.any(func(pawn: Unit) -> bool: return pawn.slot == slot):
				var empty := Rect2(PAWNS[team][slot] - PAWN_RADIUS, PAWN_RADIUS * 2.0)
				_draw_ring(to_screen(empty), team, false, Color(1, 1, 1, 0.25))
	for u: Unit in game.warrior_respawns:
		var slot := to_screen(unit_rect(u))
		_draw_ring(slot, u.team, false, Color(1, 1, 1, 0.35))
		var label := "Forja · %d" % game.warrior_respawns[u]
		_draw_text(font, Rect2(slot.position, Vector2(slot.size.x, slot.size.y * 0.65)),
				label, int(19 * s), TEAM_COLORS[u.team].lightened(0.5))
	for u: Unit in game.units:
		_draw_unit(u, font, s, u in targets)

	for p in popups:
		var vpos: Vector2 = p["pos"]
		var col: Color = p["color"]
		col.a = clampf(p["t"] / 0.4, 0.0, 1.0)
		var popup := Rect2(vpos - Vector2(100, 26), Vector2(200, 26))
		_draw_text(font, to_screen(popup), p["text"], int(30 * s), col)


func _draw_ring(r: Rect2, team: int, champion: bool, tint: Color) -> void:
	if champion:
		var texture: Texture2D = CHAMPION_RINGS[team]
		var ring_size := texture.get_size() * (r.size.x * 1.3 / texture.get_width())
		draw_texture_rect(texture, Rect2(r.get_center() - ring_size / 2.0, ring_size), false, tint)
	else:
		# A imagem tem uma margem transparente fora da borda luminosa.
		var ring_size := r.size * Vector2(1.26, 1.34)
		var ring := Rect2(r.get_center() - ring_size / 2.0, ring_size)
		draw_texture_rect_region(WARRIOR_RINGS[team], ring, WARRIOR_RING_REGION, tint)


func _draw_unit(u: Unit, font: Font, s: float, is_target: bool) -> void:
	var r := to_screen(unit_rect(u))
	var center := r.get_center()
	var champion := u.kind == Unit.Kind.CHAMPION
	var pawn := u.kind == Unit.Kind.PAWN
	var acted: bool = u.team == game.current_team and not pawn and u.acted
	var tint := Color(0.62, 0.62, 0.62) if acted else Color.WHITE
	_draw_ring(r, u.team, champion, tint)

	var border := Color.TRANSPARENT
	var width := 0.0
	if u == game.selected:
		border = ACTOR_COLOR
		width = 5.0
	elif u == game.preview_target or is_target:
		border = TARGET_COLOR
		width = 5.0 if u == game.preview_target else 3.0
	elif u == drop_hover:
		border = SHOP_COLOR
		width = 5.0
	elif u.team == game.current_team and u.kind == Unit.Kind.WARRIOR and not acted and game.winner < 0:
		border = Color("fff1ca")
		width = 2.0

	if u.frozen or width > 0.0:
		var ellipse := PackedVector2Array()
		for point in 32:
			ellipse.append(center + Vector2.from_angle(TAU * point / 32.0) * r.size / 2.0)
		if u.frozen:
			draw_colored_polygon(ellipse, Color("4aa4ff55"))
		if width > 0.0:
			ellipse.append(ellipse[0])
			draw_polyline(ellipse, border, maxf(width * s, 1.0), true)

	if game.reaction_bar > 0:
		_draw_reaction_bar(u, Vector2(center.x, r.position.y), s)
	var title := unit_title(u)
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
	if u.kind == Unit.Kind.WARRIOR:
		_draw_rune_slots(u, Vector2(center.x, bar.end.y), s)
	var mark := ""
	if u.frozen:
		mark = " ✦"
	elif u.poison_rounds > 0:
		mark = " •"
		hp_col = GameData.RUNES["veneno"]["color"]
	var health_box := Rect2(r.position, Vector2(r.size.x, r.size.y * 0.86))
	var fitted := _fit_health(font, u, mark, health_box.size.x * 0.92, _unit_font(28 if champion else 24, s))
	_draw_text(font, health_box, fitted[0], fitted[1], hp_col, 3)


## Rótulo da unidade no tabuleiro. O nível do guerreiro não entra: os losangos de runa embaixo
## já mostram quantos slots (= nível) ele tem, e o texto maior invadia o vizinho (B9).
func unit_title(u: Unit) -> String:
	return u.short_label()


## Escolhe o texto de vida que cabe na unidade: "160/220", com fonte menor se preciso,
## ou só a vida atual ("160"), porque a barra já mostra quanto falta.
func _fit_health(font: Font, u: Unit, mark: String, max_width: float, font_size: int) -> Array:
	var options: Array[String] = ["%d/%d%s" % [u.hp, u.max_hp, mark], "%d%s" % [u.hp, mark]]
	for label in options:
		var size := font_size
		while size >= MIN_UNIT_FONT:
			if font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x <= max_width:
				return [label, size]
			size -= 1
	return [options[1], MIN_UNIT_FONT]


func _draw_rune_slots(u: Unit, bar_bottom: Vector2, s: float) -> void:
	var slot_count := u.max_slots()
	var radius := 11.0 * s
	var spacing := 24.0 * s
	var center := bar_bottom + Vector2(-spacing * (slot_count - 1) / 2.0, radius + 3.0 * s)
	for i in slot_count:
		var occupied := i < u.runes.size()
		var fill: Color = GameData.RUNES[u.runes[i]]["color"] if occupied else Color("10151c")
		var border := Color("10151c") if occupied else Color("c7ced8")
		var points := PackedVector2Array([
			center + Vector2(0, -radius),
			center + Vector2(radius, 0),
			center + Vector2(0, radius),
			center + Vector2(-radius, 0),
		])
		draw_colored_polygon(points, fill)
		points.append(points[0])
		draw_polyline(points, border, 1.0, true)
		center.x += spacing


## Protótipo: barra de reações acima da unidade, um círculo por espaço, na cor do elemento.
func _draw_reaction_bar(u: Unit, top_center: Vector2, s: float) -> void:
	var size: int = game.reaction_bar
	var colors: Array[Color] = []
	for e: String in u.stacks:
		for i in int(u.stacks[e]):
			colors.append(GameData.RUNES[e]["color"])
	var radius := maxf(4.0, 9.0 * s)
	var spacing := radius * 2.4
	var c := top_center + Vector2(-spacing * (size - 1) / 2.0, -radius - 2.0 * s)
	for i in size:
		if i < colors.size():
			draw_circle(c, radius, colors[i])
			draw_arc(c, radius, 0, TAU, 20, Color("10151c"), 1.5, true)
		else:
			draw_circle(c, radius, Color(0.06, 0.08, 0.11, 0.6))
			draw_arc(c, radius, 0, TAU, 20, Color("c7ced8"), 1.2, true)
		c.x += spacing


## Fonte em unidades da arte, convertida para a tela e nunca menor que MIN_UNIT_FONT.
func _unit_font(arena_size: int, s: float) -> int:
	return maxi(MIN_UNIT_FONT, int(arena_size * s))


## Desenha o texto centralizado na caixa. Nunca corta: se for mais largo, passa um pouco da borda.
func _draw_text(font: Font, box: Rect2, label: String, font_size: int, color: Color, outline := 2) -> void:
	font_size = maxi(1, font_size)
	var text_width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var baseline := Vector2(box.get_center().x - text_width / 2.0, box.end.y)
	draw_string_outline(font, baseline, label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, outline, Color("120e0d"))
	draw_string(font, baseline, label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
