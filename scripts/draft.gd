extends Control
## Tela do draft (GDD, seção Draft): cara ou coroa, guerreiros em serpente e campeões no fim.
## Tocar numa carta mostra o detalhe; tocar de novo na mesma carta escolhe.
## Ao terminar, grava o resultado no GameConfig e abre o duelo.

const TEAM_NAMES: Array[String] = ["Azul", "Vermelho"]
const DUEL_PATH := "res://scenes/game.tscn"
const COIN_TIME := 1.5

var state: DraftState                # os testes podem definir antes de entrar na árvore
var ai_delay := 0.5                  # pausa entre escolhas da IA (testes usam 0)
var auto_start := true               # false nos testes: não troca de cena ao terminar
var ai_busy := false                 # IA escolhendo: toques do jogador não valem
var coin_showing := false            # cara ou coroa na tela: toques não valem
var pending_id := ""                 # carta tocada uma vez, aguardando o segundo toque

var side_labels: Array[Label] = []   # [Azul, Vermelho]
var title: Label
var card_box: GridContainer
var detail: Label
var coin_label: Label


func _ready() -> void:
	theme = GameConfig.make_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	var intro := state == null
	if intro:
		state = DraftState.new(randi() % 2)
	_refresh()
	if intro and ai_delay > 0.0:
		await _show_coin()
	_continue()


# =========================================================
# Regras da tela
# =========================================================

func _is_ai(team: int) -> bool:
	return GameConfig.vs_ai and team == 1


## Toque numa carta: o primeiro mostra o detalhe, o segundo na mesma carta escolhe.
func card_pressed(id: String) -> void:
	if ai_busy or coin_showing or state.phase() == "done" or _is_ai(state.current_team()):
		return
	if state.phase() == "warriors" and not state.can_pick_class(id):
		return
	if pending_id != id:
		pending_id = id
		_refresh()
		return
	pending_id = ""
	if state.phase() == "warriors":
		state.pick_class(id)
	else:
		state.pick_champion(id)
	_refresh()
	_continue()


## Depois de cada escolha: a IA joga a vez dela ou o draft termina.
## Só uma vez da IA roda por vez: uma segunda chamada (por exemplo, o fim do cara ou coroa)
## sai logo, e a vez é conferida de novo depois de cada pausa.
func _continue() -> void:
	if ai_busy:
		return
	if state.phase() != "done" and _is_ai(state.current_team()):
		ai_busy = true
		_refresh()
		while state.phase() != "done" and _is_ai(state.current_team()):
			if ai_delay > 0.0:
				await get_tree().create_timer(ai_delay).timeout
			else:
				await get_tree().process_frame
			if not is_inside_tree():
				return
			if state.phase() == "done" or not _is_ai(state.current_team()):
				break
			if state.phase() == "warriors":
				state.pick_class(state.ai_class(state.current_team()))
			else:
				state.pick_champion(state.ai_champion())
			_refresh()
		ai_busy = false
		_refresh()
	if state.phase() == "done":
		_finish()


func _finish() -> void:
	state.apply_to(GameConfig)
	if auto_start:
		get_tree().change_scene_to_file(DUEL_PATH)


## Linha de um lado: siglas das 6 posições e o campeão.
func sides_text(team: int) -> String:
	var parts: Array[String] = []
	var picked: Array = state.classes[team]
	for i in 6:
		parts.append(GameData.CLASSES[picked[i]]["short"] if i < picked.size() else "—")
	var champ := state.champions[team]
	var champ_name: String = GameData.CHAMPIONS[champ]["name"] if champ != "" else "?"
	return "%s:  %s\nCampeão: %s" % [TEAM_NAMES[team], "  ".join(parts), champ_name]


# =========================================================
# Interface
# =========================================================

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("12141c")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	margin.add_child(box)

	side_labels = [_side_label(0), _side_label(1)]
	box.add_child(side_labels[1])

	title = Label.new()
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	box.add_child(title)

	card_box = GridContainer.new()
	card_box.columns = 2
	card_box.add_theme_constant_override("h_separation", 12)
	card_box.add_theme_constant_override("v_separation", 12)
	box.add_child(card_box)

	detail = Label.new()
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.custom_minimum_size = Vector2(0, 110)
	detail.add_theme_font_size_override("font_size", 24)
	detail.add_theme_color_override("font_color", Color("fff1d5"))
	box.add_child(detail)

	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(fill)

	box.add_child(side_labels[0])

	var back := Button.new()
	back.text = "Voltar ao menu"
	back.custom_minimum_size = Vector2(0, 80)
	back.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/menu.tscn"))
	box.add_child(back)

	coin_label = Label.new()
	coin_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	coin_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coin_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	coin_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	coin_label.add_theme_font_size_override("font_size", 38)
	coin_label.add_theme_color_override("font_color", Color("ffd23f"))
	coin_label.add_theme_constant_override("outline_size", 8)
	coin_label.add_theme_color_override("font_outline_color", Color("12141c"))
	coin_label.visible = false
	add_child(coin_label)


func _side_label(team: int) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 26)
	l.add_theme_color_override("font_color", Battlefield.TEAM_COLORS[team])
	return l


func _show_coin() -> void:
	var first := TEAM_NAMES[state.first_picker]
	coin_label.text = "Cara ou coroa!\n%s escolhe primeiro\ne joga em segundo." % first
	coin_label.visible = true
	coin_label.mouse_filter = Control.MOUSE_FILTER_STOP   # o aviso bloqueia toques nas cartas
	coin_showing = true
	_refresh()
	await get_tree().create_timer(COIN_TIME).timeout
	if is_inside_tree():
		coin_label.visible = false
		coin_showing = false
		_refresh()


func _refresh() -> void:
	for team in 2:
		side_labels[team].text = sides_text(team)
	var team := state.current_team()
	if state.phase() == "done":
		title.text = "Draft completo!"
		title.add_theme_color_override("font_color", Color.WHITE)
	else:
		var what := "guerreiro" if state.phase() == "warriors" else "campeão"
		var left := state.picks_left_in_turn()
		var count := "%d escolha%s" % [left, "s" if left > 1 else ""]
		if GameConfig.vs_ai:
			title.text = ("Sua vez — %s (%s)" % [count, what]) if team == 0 else "A IA está escolhendo…"
		else:
			title.text = "Vez do %s — %s (%s)" % [TEAM_NAMES[team], count, what]
		title.add_theme_color_override("font_color", Battlefield.TEAM_COLORS[team])
	_build_cards()
	detail.text = _detail_text(pending_id)


func _build_cards() -> void:
	for c in card_box.get_children():
		card_box.remove_child(c)
		c.queue_free()
	var champions := state.phase() == "champions"
	var ids: Array = GameData.CHAMPIONS.keys() if champions else GameData.CLASSES.keys()
	var human_turn := state.phase() != "done" and not ai_busy and not coin_showing and not _is_ai(state.current_team())
	for id: String in ids:
		var b := Button.new()
		b.set_meta("id", id)
		b.text = _champion_card(id) if champions else _class_card(id)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 22)
		b.custom_minimum_size = Vector2(320, 120)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = not human_turn or (not champions and not state.can_pick_class(id))
		if id == pending_id:
			b.add_theme_color_override("font_color", Color("ffd23f"))
		b.pressed.connect(card_pressed.bind(id))
		card_box.add_child(b)


func _class_card(id: String) -> String:
	var d: Dictionary = GameData.CLASSES[id]
	return "%s (%s)\nVida %d · ATK %d · DEF %d · SPD %d\n%s" % [
		d["name"], d["short"], d["hp"], d["atk"], d["def"], d["spd"], d["passive"],
	]


## Campeões não atacam nem revidam: a carta mostra só PV, DEF e a habilidade (B4).
func _champion_card(id: String) -> String:
	var d: Dictionary = GameData.CHAMPIONS[id]
	return "%s (%s)\nPV %d  DEF %d\n%s: %s" % [d["name"], d["origin"], d["hp"], d["def"], d["ability"], d["desc"]]


func _detail_text(id: String) -> String:
	if id == "":
		return "Toque numa carta para ver os detalhes; toque de novo para escolher."
	if GameData.CLASSES.has(id):
		var d: Dictionary = GameData.CLASSES[id]
		return "%s — %s: %s\nCrítico %d%% de chance · +%d%% de dano · Contra-ataque extra %d%%\nToque de novo para escolher." % [
			d["name"], d["passive"], d["passive_desc"], d["critical_chance"], d["critical_bonus"], d["counter_chance"],
		]
	var c: Dictionary = GameData.CHAMPIONS[id]
	return "%s — %s: %s\nToque de novo para escolher." % [c["name"], c["ability"], c["desc"]]
