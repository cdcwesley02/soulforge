class_name ChoiceCard
extends Control
## Carta de escolha (runa ou power-up). Ao ser pressionada, avisa o jogo (sinal drag_started)
## e o jogo cuida do arrasto até uma unidade do tabuleiro.

signal drag_started(card: ChoiceCard)

var payload := {}         # {"kind": "rune" | "powerup", "index": int}
var title := ""
var detail := ""
var color := Color.WHITE


func setup(new_payload: Dictionary, new_title: String, new_detail: String, new_color: Color) -> void:
	payload = new_payload
	title = new_title
	detail = new_detail
	color = new_color
	tooltip_text = "%s\n%s" % [title, detail]
	queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP


func _gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and not payload.is_empty():
		drag_started.emit(self)
		accept_event()


func _draw() -> void:
	var box := Rect2(Vector2.ZERO, size)
	draw_rect(box, Color(0.07, 0.06, 0.05, 0.92))
	draw_rect(box, color, false, 3.0)
	var gem_center := Vector2(size.x / 2.0, 30.0)
	draw_circle(gem_center, 20.0, color)
	draw_arc(gem_center, 20.0, 0.0, TAU, 32, Color("120e0d"), 2.0, true)
	var font := ThemeDB.fallback_font
	draw_multiline_string(font, Vector2(6, 72), title, HORIZONTAL_ALIGNMENT_CENTER, size.x - 12, 17, 1, color.lightened(0.35))
	draw_multiline_string(font, Vector2(6, 94), detail, HORIZONTAL_ALIGNMENT_CENTER, size.x - 12, 13, 3, Color("d8d0c0"))
