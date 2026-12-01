extends SceneTree
## Caça de bugs (fora da suíte): duelos IA contra IA com draft, conferindo regras do sistema
## e o layout do tabuleiro a cada quadro. Imprime cada tipo de problema uma vez, com contagem.
## Uso: godot --headless --path . --script res://tests/hunt_bugs.gd -- [duelos]

const DUEL_PATH := "res://scenes/game.tscn"
const PROBE := "res://tests/probe_game.gd"
const MAX_ROUNDS := 120
const MAX_FRAMES := 40000
const STALL_FRAMES := 3000   # quadros sem mudar de turno = travou

var config: Node
var issues := {}         # assinatura -> {count, example}
var stats := {"duels": 0, "rounds": 0, "engages": 0, "deaths": 0, "revives": 0, "levels": 0}


func _initialize() -> void:
	_run.call_deferred()


func _issue(sig: String, example: String) -> void:
	if not issues.has(sig):
		issues[sig] = {"count": 0, "example": example}
	issues[sig]["count"] += 1


func _run() -> void:
	config = root.get_node("/root/GameConfig")
	root.size = Vector2i(720, 1280)   # viewport do jogo em retrato
	var total := 40
	for a in OS.get_cmdline_user_args():
		if a.is_valid_int():
			total = int(a)
	seed(777)
	for i in total:
		var d := DraftState.new(randi() % 2)
		while d.phase() != "done":
			if d.phase() == "warriors":
				# Metade dos duelos com draft da IA, metade com classes sorteadas (mais variedade).
				if i % 2 == 0:
					d.pick_class(d.ai_class(d.current_team()))
				else:
					var opts: Array = GameData.CLASSES.keys().filter(func(id: String) -> bool: return d.can_pick_class(id))
					d.pick_class(opts.pick_random())
			else:
				d.pick_champion(d.ai_champion())
		d.apply_to(config)
		config.vs_ai = i % 3 != 0   # alguns duelos no modo 2 jogadores (textos diferentes)
		await _duel(i)

	print("=== Caça de bugs: %d duelos, %d rodadas, %d confrontos conferidos ===" % [stats["duels"], stats["rounds"], stats["engages"]])
	if issues.is_empty():
		print("Nenhum problema encontrado.")
	for sig: String in issues:
		print("[%dx] %s\n      ex.: %s" % [issues[sig]["count"], sig, issues[sig]["example"]])
	quit(0)


func _duel(index: int) -> void:
	var game = (load(DUEL_PATH) as PackedScene).instantiate()
	game.set_script(load(PROBE))
	game.delay_scale = 0.0
	root.add_child(game)
	game.ai_controls.assign([true, true])
	var frames := 0
	var last_turn := ""
	var since_change := 0
	var prev_round := 0
	var prev_team := -1
	var first_team: int = config.first_team
	while game.winner < 0 and frames < MAX_FRAMES and game.round_num <= MAX_ROUNDS:
		await process_frame
		frames += 1
		var turn_key := "%d/%d" % [game.round_num, game.current_team]
		if turn_key != last_turn:
			# Ordem dos turnos: alterna os times e a rodada só avança no turno de first_team.
			if prev_team >= 0:
				if game.current_team == prev_team:
					_issue("mesmo time jogou dois turnos seguidos", "duelo %d rodada %d" % [index, game.round_num])
				var expect_round := prev_round + (1 if game.current_team == first_team else 0)
				if game.round_num != expect_round:
					_issue("rodada avançou errado", "duelo %d: %d → %d (time %d, first %d)" % [index, prev_round, game.round_num, game.current_team, first_team])
			elif game.current_team != first_team:
				_issue("primeiro turno do time errado", "duelo %d: começou %d, first_team %d" % [index, game.current_team, first_team])
			prev_team = game.current_team
			prev_round = game.round_num
			last_turn = turn_key
			since_change = 0
			_check_turn_start(game, index)
		else:
			since_change += 1
			if since_change == STALL_FRAMES:
				_issue("turno travado (IA não encerrou)", "duelo %d rodada %d time %d busy=%s" % [index, game.round_num, game.current_team, game.busy])
		_check_state(game, index)
	if game.winner < 0:
		_issue("duelo sem vencedor no limite", "duelo %d: rodada %d, quadros %d" % [index, game.round_num, frames])
	else:
		var loser_champ = game.champion_of(1 - game.winner)
		if loser_champ != null:
			_issue("vencedor declarado com o campeão inimigo vivo", "duelo %d" % index)
		if game.champion_of(game.winner) == null:
			_issue("vencedor sem campeão", "duelo %d" % index)
		if not game.overlay.visible:
			_issue("tela de fim não apareceu", "duelo %d" % index)
		if game.busy or game.hud_turn.text.contains("jogando"):
			_issue("topo continua \"jogando\" depois do fim", "duelo %d: \"%s\"" % [index, game.hud_turn.text])
		var title: String = game.overlay_label.text
		if game.ai_controls[1] and not game.ai_controls[0]:
			pass
		elif not title.contains("venceu"):
			_issue("texto de fim estranho", "duelo %d: \"%s\"" % [index, title])
	for msg: String in game.probe_issues:
		_issue(msg.get_slice(":", 0), msg)
	stats["engages"] += game.engages_checked
	stats["duels"] += 1
	stats["rounds"] += game.round_num
	game.queue_free()
	await process_frame


## Regras que valem a qualquer momento.
func _check_state(game, index: int) -> void:
	var seen := {}
	var slots := {}
	for u: Unit in game.units:
		var tag := "%s (%s)" % [game.who(u), u.class_id if u.class_id != "" else str(u.kind)]
		if seen.has(u):
			_issue("unidade duplicada na lista", "duelo %d %s" % [index, tag])
		seen[u] = true
		if u.hp <= 0:
			_issue("unidade morta continua em campo", "duelo %d %s vida %d" % [index, tag, u.hp])
		if u.hp > u.max_hp:
			_issue("vida acima do máximo", "duelo %d %s %d/%d" % [index, tag, u.hp, u.max_hp])
		var key := "%d/%d/%d" % [u.team, u.kind, u.slot]
		if u.kind != Unit.Kind.CHAMPION:
			if slots.has(key):
				_issue("duas unidades na mesma posição", "duelo %d %s" % [index, key])
			slots[key] = true
		if u.runes.size() > u.max_slots():
			_issue("mais runas que slots", "duelo %d %s %s/%d" % [index, tag, u.runes, u.max_slots()])
		var uniq := {}
		for r in u.runes:
			if uniq.has(r):
				_issue("runa repetida no mesmo guerreiro", "duelo %d %s %s" % [index, tag, u.runes])
			uniq[r] = true
		for e: String in u.stacks:
			var th: int = GameData.ELEMENTS[e]["threshold"]
			if int(u.stacks[e]) >= th and not (e == "gelo" and u.frozen):
				_issue("stacks acima do limite sem ativar", "duelo %d %s %s=%d" % [index, tag, e, u.stacks[e]])
		if u.ability_cooldown < 0:
			_issue("recarga negativa", "duelo %d %s" % [index, tag])
		if u.kind == Unit.Kind.WARRIOR and (u.level < 1 or u.level > 4):
			_issue("nível fora de 1–4", "duelo %d %s nível %d" % [index, tag, u.level])
	for team in 2:
		if game.units_of(team, Unit.Kind.PAWN).size() > GameData.MAX_PAWNS:
			_issue("peões acima do máximo", "duelo %d time %d" % [index, team])
		var alive: int = game.units_of(team, Unit.Kind.WARRIOR).size()
		var waiting := 0
		for w: Unit in game.warrior_respawns:
			if w.team == team:
				waiting += 1
				if w in game.units:
					_issue("guerreiro na Forja e em campo ao mesmo tempo", "duelo %d %s" % [index, game.who(w)])
		if alive + waiting != 6:
			_issue("guerreiro sumiu (nem em campo nem na Forja)", "duelo %d time %d: %d em campo + %d na Forja" % [index, team, alive, waiting])
		if game.gold[team] < 0 or game.diamonds[team] < 0 or game.draws[team] < 0:
			_issue("moeda negativa", "duelo %d time %d ouro %d diam %d puxadas %d" % [index, team, game.gold[team], game.diamonds[team], game.draws[team]])
		if game.draws[team] > game.MAX_STORED_DRAWS:
			_issue("puxadas acima do máximo", "duelo %d time %d: %d" % [index, team, game.draws[team]])
		if game.chests_opened[team] > GameData.CHESTS_PER_TURN:
			_issue("baús demais no turno", "duelo %d time %d" % [index, team])
	if game.field.popups.size() > 200:
		_issue("avisos flutuantes acumulando", "duelo %d: %d" % [index, game.field.popups.size()])


var _field: Battlefield


func _title(u: Unit) -> String:
	return _field.unit_title(u)


## No início de cada turno: textos e layout.
func _check_turn_start(game, index: int) -> void:
	var field: Battlefield = game.field
	_field = field
	var font := ThemeDB.fallback_font
	var s := field._scale()
	var lines: Array[String] = game.band_lines()
	if lines[0].strip_edges() == "":
		_issue("faixa do turno vazia", "duelo %d" % index)
	if game.ai_controls[1] and not game.ai_controls[0]:
		pass
	# Layout: unidades sobrepostas ou fora da tela, e rótulos mais largos que o espaço entre vizinhos.
	var view := Rect2(Vector2.ZERO, field.size)
	for u: Unit in game.units:
		var r := field.to_screen(field.unit_rect(u))
		if not view.encloses(r):
			_issue("unidade fora da tela", "duelo %d %s rect %s tela %s" % [index, game.who(u), r, field.size])
		if u.kind == Unit.Kind.WARRIOR:
			# Rótulos de dois guerreiros vizinhos não podem se encostar (texto centrado na unidade).
			var fs := field._unit_font(28, s)
			var w := font.get_string_size(_title(u), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			for n: Unit in game.units_of(u.team, Unit.Kind.WARRIOR):
				if n.slot != u.slot + 1:
					continue
				var wn := font.get_string_size(_title(n), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
				var cu := field.art_to_screen(Battlefield.WARRIORS[u.team][u.slot])
				var cn := field.art_to_screen(Battlefield.WARRIORS[u.team][n.slot])
				if (w + wn) / 2.0 > absf(cn.x - cu.x) and absf(cn.y - cu.y) < fs:
					_issue("rótulos de guerreiros vizinhos se encostam", "duelo %d \"%s\" e \"%s\" (%.0f + %.0f px, distância %.0f px, fonte %d)" % [index, _title(u), _title(n), w, wn, absf(cn.x - cu.x), fs])
			var fitted: Array = field._fit_health(font, u, "", r.size.x * 0.92, field._unit_font(24, s))
			if font.get_string_size(fitted[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fitted[1]).x > r.size.x:
				_issue("vida não cabe na unidade", "duelo %d %s \"%s\"" % [index, game.who(u), fitted[0]])
	# Sobreposição pelas elipses desenhadas (não pelos retângulos).
	var units: Array = game.units
	for i in units.size():
		for j in range(i + 1, units.size()):
			var a := field.to_screen(field.unit_rect(units[i]))
			var b := field.to_screen(field.unit_rect(units[j]))
			var d := b.get_center() - a.get_center()
			var rx := (a.size.x + b.size.x) / 2.0
			var ry := (a.size.y + b.size.y) / 2.0
			if pow(d.x / rx, 2) + pow(d.y / ry, 2) < 0.81:   # 10% de folga para o contorno
				_issue("unidades sobrepostas", "duelo %d %s e %s" % [index, game.who(units[i]), game.who(units[j])])
