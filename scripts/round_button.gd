class_name RoundButton
extends Control
## Botão redondo da tela de duelo (saquinho, baús, habilidade, encerrar turno).
## Usa a imagem de icon_path se ela existir; senão, desenha um círculo com placeholder_text.

signal pressed

@export var icon_path := ""
@export var placeholder_text := ""
@export var accent := Color("bc935e")

var badge := ""           # número ou marca no canto (ex.: puxadas, recarga)
var caption := ""         # texto curto embaixo do círculo
var disabled := false:
	set(value):
		disabled = value
		queue_redraw()

var _icon: Texture2D = null
var _down := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_icon(icon_path)


## Troca a imagem do botão. Se o arquivo não existir, volta ao desenho provisório.
func set_icon(path: String) -> void:
	icon_path = path
	_icon = load(path) if path != "" and ResourceLoader.exists(path) else null
	queue_redraw()


func refresh(new_badge: String, new_caption: String, is_disabled: bool) -> void:
	badge = new_badge
	caption = new_caption
	disabled = is_disabled
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb == null or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	if mb.pressed:
		_down = _inside(mb.position)
		queue_redraw()
	elif _down:
		_down = false
		queue_redraw()
		if _inside(mb.position) and not disabled:
			pressed.emit()
	accept_event()


func _inside(pos: Vector2) -> bool:
	return pos.distance_to(_circle_center()) <= _radius()


func _radius() -> float:
	return minf(size.x, size.y) / 2.0


func _circle_center() -> Vector2:
	return Vector2(size.x / 2.0, _radius())


func _draw() -> void:
	var r := _radius()
	var c := _circle_center()
	var alpha := 0.45 if disabled else 1.0
	var press_scale := 0.94 if _down and not disabled else 1.0
	var radius := r * press_scale
	draw_circle(c, radius, Color(0.06, 0.05, 0.04, 0.82 * alpha))
	if _icon != null:
		var icon_size := Vector2.ONE * radius * 1.7
		draw_texture_rect(_icon, Rect2(c - icon_size / 2.0, icon_size), false, Color(1, 1, 1, alpha))
	else:
		_draw_centered(placeholder_text, c + Vector2(0, radius * 0.18), int(radius * 0.5), Color(1, 0.95, 0.85, alpha))
	draw_arc(c, radius - 2.0, 0.0, TAU, 48, Color(accent, alpha), 4.0, true)
	if badge != "":
		var bc := c + Vector2(radius * 0.72, -radius * 0.72)
		var br := maxf(14.0, radius * 0.32)
		draw_circle(bc, br, Color("c0392b") if not disabled else Color("555555"))
		_draw_centered(badge, bc + Vector2(0, br * 0.38), int(br * 1.1), Color.WHITE)
	if caption != "":
		_draw_centered(caption, Vector2(size.x / 2.0, size.y - 4.0), 15, Color(1, 0.95, 0.85, alpha))


func _draw_centered(text: String, baseline_center: Vector2, font_size: int, color: Color) -> void:
	var font := ThemeDB.fallback_font
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var pos := Vector2(baseline_center.x - w / 2.0, baseline_center.y)
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 4, Color("120e0d"))
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
