extends Control
## Menu principal do Soul Forge: modo de jogo, escolha de campeão e regras.

var rules_text := """[b]Objetivo[/b]
Derrotar o [b]campeão[/b] adversário usando guerreiros, peões, runas, power-ups e habilidades.

[b]Formação[/b]
Três linhas: peões na frente, 6 guerreiros no meio e o campeão na retaguarda.
O campeão fica protegido enquanto o adversário tiver mais de %d guerreiros vivos.

[b]Turnos e confrontos[/b]
Os lados jogam em turnos alternados. No seu turno, cada guerreiro pode atacar uma vez.
Toque num guerreiro seu e depois num inimigo para ver a prévia no meio do campo. Toque de novo no inimigo para atacar.
Quando o defensor pode revidar, [b]quem tem mais SPD golpeia primeiro[/b] (empate: quem atacou). Campeões e unidades congeladas não revidam.
Ao encerrar o turno, seus [b]peões atacam sozinhos[/b] alvos inimigos aleatórios.

[b]Dano[/b]
Dano = ATK − DEF (mínimo %d).

[b]Saquinho de Runas[/b]
A cada turno seu você ganha %d puxadas. Toque no saquinho (canto inferior direito): cada puxada mostra %d runas aleatórias. Arraste uma até um guerreiro com slot livre; as outras são descartadas.
Runas de efeito: Vampirismo, Regeneração, Contra-ataque, Proteção e Penetração.
Runas elementais: cada golpe soma 1 stack do elemento no alvo. Ao completar, o efeito ativa e o acúmulo reinicia (ex.: Gelo %d/%d congela o alvo por um turno).

[b]Evolução[/b]
Guerreiros ganham XP derrotando inimigos. Cada nível dá +1 slot de runa (começa com 1).

[b]Ressurreição na Forja[/b]
Guerreiros derrotados voltam à mesma posição com vida cheia. A espera começa em %d turnos do próprio time e aumenta em um a cada derrota do mesmo guerreiro.

[b]Ouro, diamantes e baús[/b]
Ouro: +%d por peão inimigo derrotado. Abre o Baú de Ouro (power-ups Comuns).
Diamantes: +%d por guerreiro inimigo derrotado. Abrem o Baú de Diamante, com chance de power-ups Incomuns, Raros, Épicos e Lendários.
Toque nos baús (canto inferior esquerdo). Você pode abrir %d baú por turno; arraste um dos 3 bônus até uma unidade sua. Abrir baús e equipar runas não gasta a ação.
Quem joga em segundo começa com %d de ouro, %d diamantes e %d puxada de runa a mais.
No primeiro turno do segundo time, seus guerreiros vivos recuperam até %d PV.

[b]Peões[/b]
Começam %d por lado e chegam mais %d a cada %d rodadas (máx. %d).

[b]Campeões[/b]
O campeão só age por meio da sua habilidade exclusiva. Toque no círculo da lateral direita durante seu turno. O número no círculo mostra quantos turnos próprios faltam para recarregar.

Todo progresso vale só para este duelo: cada partida é uma nova jornada.""" % [
	GameData.CHAMPION_GUARD, GameData.MIN_DAMAGE, GameData.RUNE_DRAWS_PER_ROUND, GameData.RUNE_OPTIONS,
	GameData.ELEMENTS["gelo"]["threshold"], GameData.ELEMENTS["gelo"]["threshold"],
	GameData.WARRIOR_RESPAWN_TURNS, GameData.GOLD_PER_PAWN, GameData.DIAMONDS_PER_WARRIOR,
	GameData.CHESTS_PER_TURN, GameData.SECOND_TEAM_BONUS_GOLD, GameData.SECOND_TEAM_BONUS_DIAMONDS,
	GameData.SECOND_TEAM_BONUS_DRAW, GameData.SECOND_TEAM_OPENING_HEAL,
	GameData.START_PAWNS, GameData.PAWNS_PER_SUMMON, GameData.PAWN_SUMMON_INTERVAL, GameData.MAX_PAWNS,
]

var main_box: Control
var pick_box: VBoxContainer
var pick_title: Label
var rules_panel: Control
var picking_team := 0


func _ready() -> void:
	theme = GameConfig.make_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var bg := ColorRect.new()
	bg.color = Color("12141c")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	_build_main()
	_build_pick()
	_build_rules()


func _centered_box() -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(560, 0)
	box.add_theme_constant_override("separation", 22)
	center.add_child(box)
	return box


func _build_main() -> void:
	var box := _centered_box()
	main_box = box.get_parent()

	var title := Label.new()
	title.text = "SOUL FORGE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 72)
	title.add_theme_color_override("font_color", Color("ffd23f"))
	box.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Estratégia tática por turnos"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_color_override("font_color", Color("9aa4b2"))
	box.add_child(subtitle)

	box.add_child(_spacer(40))
	box.add_child(_button("Jogar contra IA", _choose_mode.bind(true)))
	box.add_child(_button("2 Jogadores (mesmo celular)", _choose_mode.bind(false)))
	box.add_child(_button("Como jogar", func() -> void: rules_panel.visible = true))


func _build_pick() -> void:
	pick_box = _centered_box()
	pick_box.get_parent().visible = false

	pick_title = Label.new()
	pick_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pick_title.add_theme_font_size_override("font_size", 40)
	pick_box.add_child(pick_title)

	for id: String in GameData.CHAMPIONS:
		var d: Dictionary = GameData.CHAMPIONS[id]
		var b := Button.new()
		# Campeões não atacam nem revidam, então só PV e DEF importam para eles.
		b.text = "%s  (%s)\nPV %d  DEF %d\n%s: %s" % [
			d["name"], d["origin"], d["hp"], d["def"], d["ability"], d["desc"],
		]
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 22)
		b.custom_minimum_size = Vector2(0, 160)
		b.pressed.connect(_pick_champion.bind(id))
		pick_box.add_child(b)

	pick_box.add_child(_button("Voltar", _back_to_main))


func _spacer(h: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	return c


func _button(text: String, callback: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 96)
	b.pressed.connect(callback)
	return b


func _choose_mode(vs_ai: bool) -> void:
	GameConfig.vs_ai = vs_ai
	picking_team = 0
	_show_pick()


func _show_pick() -> void:
	main_box.visible = false
	pick_box.get_parent().visible = true
	if GameConfig.vs_ai:
		pick_title.text = "Escolha seu campeão"
		pick_title.add_theme_color_override("font_color", Color.WHITE)
	else:
		pick_title.text = "%s, escolha seu campeão" % ["Azul", "Vermelho"][picking_team]
		pick_title.add_theme_color_override("font_color", Battlefield.TEAM_COLORS[picking_team])


func _back_to_main() -> void:
	pick_box.get_parent().visible = false
	main_box.visible = true


func _pick_champion(id: String) -> void:
	GameConfig.champions[picking_team] = id
	if GameConfig.vs_ai:
		GameConfig.champions[1] = GameData.CHAMPIONS.keys().pick_random()
	elif picking_team == 0:
		picking_team = 1
		_show_pick()
		return
	get_tree().change_scene_to_file("res://scenes/game.tscn")


func _build_rules() -> void:
	var panel := ColorRect.new()
	panel.color = Color(0.05, 0.06, 0.09, 0.97)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.visible = false
	add_child(panel)
	rules_panel = panel

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 32)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	margin.add_child(vbox)

	var text := RichTextLabel.new()
	text.bbcode_enabled = true
	text.text = rules_text
	text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for key: String in ["normal_font_size", "bold_font_size", "italics_font_size"]:
		text.add_theme_font_size_override(key, 24)
	vbox.add_child(text)

	vbox.add_child(_button("Voltar", func() -> void: rules_panel.visible = false))
