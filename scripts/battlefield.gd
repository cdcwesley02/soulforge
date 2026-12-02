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
const CHAMPION_RADIUS := Vector2(84, 68)
const WARRIOR_RADIUS := Vector2(49, 42)
const PAWN_RADIUS := Vector2(28, 22)
const TEAM_COLORS := [Color("3d8bfd"), Color("e5484d")]
const ACTOR_COLOR := Color("ffd23f")
const TARGET_COLOR := Color("ff5a5f")
const SHOP_COLOR := Color("46c46e")
## Tamanho mínimo (em pixels da tela) dos textos dentro das unidades, para leitura no celular.
const MIN_UNIT_FONT := 14
const CONFRONTATION_GAP := 180.0
const CONFRONTATION_SCALE := 1.28
const POPUP_STACK := 28.0   # distância vertical entre avisos da mesma unidade, em pixels da arte

# Coordenadas na arena, da esquerda para a direita em cada formação.
const CHAMPIONS := [Vector2(543, 1217), Vector2(543, 239)]
const WARRIORS := [
	[Vector2(289, 1073), Vector2(379, 1013), Vector2(486, 984),
	 Vector2(600, 984), Vector2(707, 1013), Vector2(798, 1073)],
	[Vector2(294, 373), Vector2(380, 426), Vector2(487, 450),
	 Vector2(598, 450), Vector2(706, 426), Vector2(792, 373)],
]
const PAWNS := [
	[Vector2(264, 971), Vector2(331, 926), Vector2(411, 895), Vector2(498, 878),
	 Vector2(588, 878), Vector2(675, 895), Vector2(754, 926), Vector2(822, 971)],
	[Vector2(264, 465), Vector2(332, 508), Vector2(411, 538), Vector2(497, 553),
	 Vector2(588, 553), Vector2(674, 538), Vector2(754, 508), Vector2(822, 465)],
]

## Área da arte ocupada pelas unidades (com os raios). Ela sempre precisa caber na tela.
const UNIT_BOUNDS := Rect2(
	236, CHAMPIONS[1].y - CHAMPION_RADIUS.y,
	614, CHAMPIONS[0].y - CHAMPIONS[1].y + 2.0 * CHAMPION_RADIUS.y
)
## Folga mínima entre as unidades das pontas e a borda da tela, em pixels.
const SIDE_MARGIN := 12.0

class RewardDrop:
	const FALL_TIME := 0.40
	const BOUNCE_TIME := 0.22
	const LIFETIME := 1.04

	var kind: Unit.Kind
	var amount: int
	var origin: Vector2
	var ground: Vector2
	var age := 0.0

	func position_in_arena() -> Vector2:
		if age < FALL_TIME:
			var progress := age / FALL_TIME
			var height := 4.0 * 42.0 * progress * (1.0 - progress)
			return origin.lerp(ground, progress) - Vector2(0.0, height)
		var bounce := clampf((age - FALL_TIME) / BOUNCE_TIME, 0.0, 1.0)
		return ground - Vector2(0.0, sin(PI * bounce) * 15.0)


var game: Node
var popups: Array[Dictionary] = []
var reward_drops: Array[RewardDrop] = []
var drop_hover: Unit = null   # unidade sob a carta que está sendo arrastada

var _confrontation_positions: Dictionary[Unit, Vector2] = {}
var _focus := 0.0
var _striker: Unit
var _impact_target: Unit
var _impact := 0.0
var _moving_pawn: Unit
var _pawn_position := Vector2.ZERO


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
			radius = CHAMPION_RADIUS
		Unit.Kind.WARRIOR:
			center = WARRIORS[u.team][u.slot]
			radius = WARRIOR_RADIUS
		_:
			center = PAWNS[u.team][u.slot]
			radius = PAWN_RADIUS
	return Rect2(center - radius, radius * 2.0)


func is_confrontation_active() -> bool:
	return not _confrontation_positions.is_empty()


## A animação guarda posições da apresentação em coordenadas da arte.
## Os slots usados pelo toque e pelas regras continuam em unit_rect().
func display_rect(u: Unit) -> Rect2:
	var slot := unit_rect(u)
	if u == _moving_pawn:
		return Rect2(_pawn_position - slot.size / 2.0, slot.size)
	if not _confrontation_positions.has(u):
		return slot
	var radius := slot.size * lerpf(1.0, CONFRONTATION_SCALE, _focus) / 2.0
	return Rect2(_confrontation_positions[u] - radius, radius * 2.0)


func is_pawn_attack_active() -> bool:
	return _moving_pawn != null


func approach_pawn_target(pawn: Unit, target: Unit, approach_time: float, strike_time: float) -> Tween:
	_moving_pawn = pawn
	_pawn_position = unit_rect(pawn).get_center()
	var target_rect := unit_rect(target)
	var back := Vector2.DOWN if pawn.team == 0 else Vector2.UP
	var contact_gap := target_rect.size.y / 2.0 + PAWN_RADIUS.y + 4.0
	var contact := target_rect.get_center() + back * contact_gap
	var ready := contact + back * 24.0
	var tween := create_tween().set_trans(Tween.TRANS_QUAD)
	tween.tween_method(_set_pawn_position, _pawn_position, ready, approach_time).set_ease(Tween.EASE_OUT)
	tween.tween_method(_set_pawn_position, ready, contact, strike_time).set_ease(Tween.EASE_IN)
	return tween


func return_pawn_to_slot(duration: float) -> Tween:
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_method(_set_pawn_position, _pawn_position, unit_rect(_moving_pawn).get_center(), duration)
	tween.finished.connect(_clear_pawn_attack)
	return tween


func _set_pawn_position(position_in_art: Vector2) -> void:
	_pawn_position = position_in_art
	queue_redraw()


func _clear_pawn_attack() -> void:
	_moving_pawn = null
	queue_redraw()


func enter_confrontation(att: Unit, target: Unit, duration: float) -> Tween:
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	for u: Unit in [att, target]:
		_confrontation_positions[u] = unit_rect(u).get_center()
		_move_fighter(tween, u, _confrontation_center(u), duration)
	tween.tween_method(_set_focus, 0.0, 1.0, duration)
	return tween


func approach_for_strike(src: Unit, dst: Unit, duration: float) -> Tween:
	_striker = src
	var start := _confrontation_center(src)
	var direction := start.direction_to(_confrontation_center(dst))
	var gap := (display_rect(src).size.y + display_rect(dst).size.y) / 2.0 + 8.0
	var contact := _confrontation_center(dst) - direction * gap
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_move_fighter(tween, src, contact, duration)
	return tween


func recover_from_strike(src: Unit, dst: Unit, duration: float) -> Tween:
	_impact_target = dst
	_set_impact(1.0)
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_move_fighter(tween, src, _confrontation_center(src), duration)
	tween.tween_method(_set_impact, 1.0, 0.0, duration)
	return tween


func leave_confrontation(duration: float) -> Tween:
	_striker = null
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	for u: Unit in _confrontation_positions.keys():
		if u.is_alive():
			_move_fighter(tween, u, unit_rect(u).get_center(), duration)
	tween.tween_method(_set_focus, _focus, 0.0, duration)
	tween.finished.connect(_clear_confrontation)
	return tween


func _confrontation_center(u: Unit) -> Vector2:
	var team_direction := 1.0 if u.team == 0 else -1.0
	return ARENA_SIZE / 2.0 + Vector2(0, team_direction * CONFRONTATION_GAP / 2.0)


func _move_fighter(tween: Tween, u: Unit, destination: Vector2, duration: float) -> void:
	tween.tween_method(_set_fighter_position.bind(u), _confrontation_positions[u], destination, duration)


func _set_fighter_position(position_in_art: Vector2, u: Unit) -> void:
	_confrontation_positions[u] = position_in_art
	queue_redraw()


func _set_focus(amount: float) -> void:
	_focus = amount
	queue_redraw()


func _set_impact(amount: float) -> void:
	_impact = amount
	queue_redraw()


func _clear_confrontation() -> void:
	_confrontation_positions.clear()
	_impact_target = null
	queue_redraw()


## Aviso flutuante sobre a unidade. Avisos que ainda estão na mesma unidade empurram o novo
## para cima, para não nascerem um em cima do outro (B12).
func add_popup(u: Unit, text: String, color: Color) -> void:
	var r := display_rect(u)
	var stacked := popups.filter(func(p: Dictionary) -> bool: return p["unit"] == u).size()
	var pos := r.get_center() + Vector2(randf_range(-12, 12), -10 - POPUP_STACK * stacked)
	popups.append({"pos": pos, "text": text, "color": color, "t": 0.9, "unit": u})
	queue_redraw()


func add_reward_drop(u: Unit, amount: int) -> void:
	var rect := display_rect(u)
	var drop := RewardDrop.new()
	drop.kind = u.kind
	drop.amount = amount
	drop.origin = rect.get_center()
	var towards_center := 1.0 if drop.origin.x <= ARENA_SIZE.x / 2.0 else -1.0
	drop.ground = drop.origin + Vector2(towards_center * 44.0, rect.size.y / 2.0 + 16.0)
	reward_drops.append(drop)
	queue_redraw()


func _process(delta: float) -> void:
	if popups.is_empty() and reward_drops.is_empty():
		return
	for p in popups:
		p["t"] -= delta
		p["pos"] += Vector2(0, -40 * delta)
	popups = popups.filter(func(p: Dictionary) -> bool: return p["t"] > 0.0)
	for drop in reward_drops:
		drop.age += delta
	reward_drops = reward_drops.filter(func(drop: RewardDrop) -> bool: return drop.age < RewardDrop.LIFETIME)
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
		if _confrontation_positions.has(u):
			continue
		var slot := to_screen(unit_rect(u))
		_draw_ring(slot, u.team, false, Color(1, 1, 1, 0.35))
		var label := "Forja · %d" % game.warrior_respawns[u]
		_draw_text(font, Rect2(slot.position, Vector2(slot.size.x, slot.size.y * 0.65)),
				label, int(19 * s), TEAM_COLORS[u.team].lightened(0.5))
	for u: Unit in game.units:
		if u != _moving_pawn and not _confrontation_positions.has(u):
			_draw_unit(u, font, s, u in targets)
	if is_pawn_attack_active():
		_draw_unit(_moving_pawn, font, s, false)

	if is_confrontation_active():
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.035, 0.045, 0.075, 0.58 * _focus))
		for u: Unit in _confrontation_positions:
			if u.is_alive() or (u == _impact_target and _impact > 0.0):
				_draw_unit(u, font, s, false)
		if _impact > 0.0 and _impact_target != null:
			var impact_rect := to_screen(display_rect(_impact_target))
			var radius := impact_rect.size.x * lerpf(0.42, 0.68, 1.0 - _impact)
			draw_arc(impact_rect.get_center(), radius, 0.0, TAU, 36,
				Color(1.0, 0.88, 0.60, _impact), maxf(1.5, 4.0 * s), true)

	for p in popups:
		var vpos: Vector2 = p["pos"]
		var col: Color = p["color"]
		col.a = clampf(p["t"] / 0.4, 0.0, 1.0)
		var popup := Rect2(vpos - Vector2(100, 26), Vector2(200, 26))
		_draw_text(font, to_screen(popup), p["text"], int(30 * s), col)

	for drop in reward_drops:
		_draw_reward_drop(drop, font, s)


func _draw_reward_drop(drop: RewardDrop, font: Font, s: float) -> void:
	var alpha := clampf((RewardDrop.LIFETIME - drop.age) / 0.24, 0.0, 1.0)
	var radius := maxf(8.0, 18.0 * s)
	var ground := art_to_screen(drop.ground)
	var position_on_screen := art_to_screen(drop.position_in_arena())
	var coin := drop.kind == Unit.Kind.PAWN
	var highlight := Color("ffdb73") if coin else Color("a9f3ff")
	var bounce := (drop.age - RewardDrop.FALL_TIME) / RewardDrop.BOUNCE_TIME

	draw_set_transform(ground + Vector2(0.0, radius * 0.65), 0.0, Vector2(1.0, 0.28))
	draw_circle(Vector2.ZERO, radius * 0.95, Color(0.04, 0.07, 0.12, 0.54 * alpha), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
	if bounce >= 0.0 and bounce < 1.0:
		draw_arc(ground, radius * lerpf(0.62, 1.65, bounce), 0.0, TAU, 24,
			Color(highlight, (1.0 - bounce) * 0.8), maxf(1.0, 2.4 * s), true)

	if coin:
		var spin := lerpf(0.45, 1.0, absf(cos(drop.age / RewardDrop.FALL_TIME * TAU)))
		draw_set_transform(position_on_screen, 0.0, Vector2(spin if bounce < 1.0 else 1.0, 1.0))
		_draw_coin(radius, alpha)
	else:
		var tilt := -0.26 * sin(clampf(drop.age / RewardDrop.FALL_TIME, 0.0, 1.0) * PI)
		draw_set_transform(position_on_screen, tilt, Vector2.ONE)
		_draw_diamond(radius, alpha)
	draw_set_transform(Vector2.ZERO)

	if bounce >= 0.0:
		var amount_box := Rect2(ground + Vector2(-radius * 2.0, radius), Vector2(radius * 4.0, radius * 1.6))
		_draw_text(font, amount_box, "+%d" % drop.amount, _unit_font(21, s), Color(highlight, alpha), 2)


func _draw_coin(radius: float, alpha: float) -> void:
	draw_circle(Vector2.ZERO, radius, Color(Color("643819"), alpha), true, -1.0, true)
	draw_circle(Vector2(0, -radius * 0.06), radius * 0.89,
		Color(Color("ffc34d"), alpha), true, -1.0, true)
	draw_arc(Vector2.ZERO, radius * 0.64, 0.0, TAU, 24,
		Color(Color("ac5d22"), alpha), maxf(1.0, radius * 0.10), true)
	draw_arc(Vector2.ZERO, radius * 0.76, PI * 1.05, PI * 1.76, 16,
		Color(Color("fff0a4"), alpha), maxf(1.0, radius * 0.14), true)
	var crest := PackedVector2Array([
		Vector2(0, -0.38) * radius, Vector2(0.26, 0) * radius,
		Vector2(0, 0.37) * radius, Vector2(-0.26, 0) * radius,
	])
	draw_colored_polygon(crest, Color(Color("fff0a4"), alpha))


func _draw_diamond(radius: float, alpha: float) -> void:
	var crown_left := Vector2(-0.64, -0.63) * radius
	var crown_right := Vector2(0.64, -0.63) * radius
	var waist_left := Vector2(-1.0, -0.13) * radius
	var waist_right := Vector2(1.0, -0.13) * radius
	var tip := Vector2(0.0, 0.97) * radius
	var middle := Vector2(0.0, -0.13) * radius
	var outline := PackedVector2Array([waist_left, crown_left, crown_right, waist_right, tip])
	draw_colored_polygon(outline, Color(Color("3ccbe9"), alpha))
	draw_colored_polygon(PackedVector2Array([waist_left, crown_left, crown_right, waist_right]),
		Color(Color("c1fcff"), alpha))
	draw_colored_polygon(PackedVector2Array([middle, waist_right, tip]), Color(Color("168bbf"), alpha))
	draw_line(crown_left, middle, Color(Color("f2ffff"), alpha), maxf(1.0, radius * 0.09), true)
	draw_line(middle, crown_right, Color(Color("f2ffff"), alpha), maxf(1.0, radius * 0.09), true)
	outline.append(waist_left)
	draw_polyline(outline, Color(Color("065574"), alpha), maxf(1.0, radius * 0.10), true)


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


func unit_is_unavailable(u: Unit) -> bool:
	return u.team == game.current_team and u.kind != Unit.Kind.PAWN and (u.acted \
			or (u.kind == Unit.Kind.WARRIOR and game.attacks_remaining(u.team) == 0))


func _draw_unit(u: Unit, font: Font, s: float, is_target: bool) -> void:
	var r := to_screen(display_rect(u))
	var center := r.get_center()
	var champion := u.kind == Unit.Kind.CHAMPION
	var pawn := u.kind == Unit.Kind.PAWN
	var unavailable := unit_is_unavailable(u)
	var tint := Color(0.62, 0.62, 0.62) if unavailable else Color.WHITE
	_draw_ring(r, u.team, champion, tint)

	var border := Color.TRANSPARENT
	var width := 0.0
	if u == _moving_pawn or u == _striker or u == game.selected:
		border = ACTOR_COLOR
		width = 5.0
	elif u == game.preview_target or is_target:
		border = TARGET_COLOR
		width = 5.0 if u == game.preview_target else 3.0
	elif u == drop_hover:
		border = SHOP_COLOR
		width = 5.0
	elif u.team == game.current_team and u.kind == Unit.Kind.WARRIOR and not unavailable and game.winner < 0:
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

	_draw_reaction_bar(u, Vector2(center.x, r.position.y), s)
	var title := unit_title(u)
	var text_color := Color("c1b9ab") if unavailable else Color("fff1d5")
	var title_size := _unit_font(34 if champion else 28, s)
	var show_title := not pawn or font.get_height(title_size) <= r.size.y * 0.40
	if show_title:
		_draw_text(font, Rect2(r.position, Vector2(r.size.x, r.size.y * 0.46)),
				title, title_size, text_color, 3)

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
	if not show_title:
		health_box.size.y = r.size.y / 2.0 + (font.get_ascent(fitted[1]) - font.get_descent(fitted[1])) / 2.0
	if not mark.is_empty() and not str(fitted[0]).ends_with(mark):
		draw_circle(Vector2(r.end.x, center.y), maxf(3, 4 * s), Color("92d9ff") if u.frozen else hp_col)
	var text_width := font.get_string_size(fitted[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fitted[1]).x
	# Uma vida muito alta ainda cabe com todos os algarismos e a altura legível.
	var width_scale := minf(1.0, health_box.size.x * 0.92 / maxf(1.0, text_width))
	draw_set_transform(Vector2(health_box.get_center().x, 0), 0, Vector2(width_scale, 1))
	health_box.position.x = -health_box.size.x / 2.0
	_draw_text(font, health_box, fitted[0], fitted[1], hp_col, 3)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)


## Rótulo da unidade no tabuleiro. O nível do guerreiro não entra: os losangos de runa embaixo
## já mostram quantos slots (= nível) ele tem, e o texto maior invadia o vizinho (B9).
func unit_title(u: Unit) -> String:
	return u.short_label()


## Escolhe o texto de vida que cabe na unidade: "160/220", com fonte menor se preciso,
## ou só a vida atual ("160"), porque a barra já mostra quanto falta.
func _fit_health(font: Font, u: Unit, mark: String, max_width: float, font_size: int) -> Array:
	var options: Array[String] = ["%d/%d%s" % [u.hp, u.max_hp, mark], "%d%s" % [u.hp, mark]]
	var minimum := _minimum_unit_font()
	for label in options:
		var size := maxi(font_size, minimum)
		while size >= minimum:
			if font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x <= max_width:
				return [label, size]
			size -= 1
	return [str(u.hp), minimum]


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


## Barra de reações acima da unidade: um círculo por espaço, na cor do elemento acumulado.
func _draw_reaction_bar(u: Unit, top_center: Vector2, s: float) -> void:
	var size: int = GameData.REACTION_BAR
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
			draw_circle(c, radius, Color(0.06, 0.08, 0.11, 0.24))
			draw_arc(c, radius, 0, TAU, 20, Color("c7ced86b"), 1.2, true)
		c.x += spacing


## Fonte em unidades da arte, convertida para a tela e nunca menor que MIN_UNIT_FONT.
func _unit_font(arena_size: int, s: float) -> int:
	return maxi(_minimum_unit_font(), int(arena_size * s))


func _minimum_unit_font() -> int:
	var scale_to_screen := get_viewport().get_final_transform().get_scale().y
	return ceili(MIN_UNIT_FONT / maxf(0.01, scale_to_screen))


## Desenha o texto centralizado na caixa. Nunca corta: se for mais largo, passa um pouco da borda.
func _draw_text(font: Font, box: Rect2, label: String, font_size: int, color: Color, outline := 2) -> void:
	font_size = maxi(1, font_size)
	var text_width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var baseline := Vector2(box.get_center().x - text_width / 2.0, box.end.y)
	draw_string_outline(font, baseline, label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, outline, Color(Color("120e0d"), color.a))
	draw_string(font, baseline, label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
