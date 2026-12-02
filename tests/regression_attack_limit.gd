extends SceneTree

const DUEL_PATH := "res://scenes/game.tscn"

var game
var blue: Array[Unit] = []
var red: Array[Unit] = []
var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.get_node("GameConfig").vs_ai = false
	root.size = Vector2i(720, 1280)
	_setup(3)
	await _check_player_turn()
	_setup(3)
	_check_frozen()
	_setup(3)
	await _check_ai_turn()
	_setup(6)
	_check_six()
	_setup(3)
	await _check_interface()
	game.free()
	if failures.is_empty():
		print("Limite de ataques passou.")
	else:
		for failure in failures:
			printerr(failure)
	quit(int(not failures.is_empty()))


func _setup(limit: int) -> void:
	if game != null:
		game.free()
	game = (load(DUEL_PATH) as PackedScene).instantiate()
	game.delay_scale = 0.0
	root.add_child(game)
	if "attacks_per_turn" in game:
		game.attacks_per_turn = limit
	blue.clear()
	red.clear()
	for slot in 6:
		blue.append(_warrior(0, slot))
		red.append(_warrior(1, slot))
	game.units.assign(blue + red)
	game.current_team = 0
	game.first_team = 0
	game.round_num = 1
	game.turns_started.assign([1, 0])


func _warrior(team: int, slot: int) -> Unit:
	var warrior := Unit.make_warrior(team, slot, "assassino")
	warrior.max_hp = 1000
	warrior.hp = 1000
	warrior.critical_chance = 0
	warrior.counter_chance = 0
	return warrior


func _count(team: int) -> int:
	return game.attacks_used[team] if "attacks_used" in game else -1


func _tap_attack(attacker: Unit, target: Unit) -> void:
	game.field.unit_pressed.emit(attacker)
	game.field.unit_pressed.emit(target)
	game.field.unit_pressed.emit(target)


func _check_player_turn() -> void:
	_expect(game.ready_units(0).size() == 6, "1º turno: todos os seis guerreiros começam prontos")
	red[0].counter_chance = 100
	var blue_hp := blue[0].hp
	var retaliate: int = game.calc_damage(red[0], blue[0], true)
	_tap_attack(blue[0], red[0])
	_expect(blue[0].hp == blue_hp - 2 * retaliate, "o revide e o golpe extra chegaram a acontecer")
	_expect(_count(0) == 1 and _count(1) == 0, "só o ataque iniciado gasta limite")
	var hp := red[0].hp
	_tap_attack(blue[0], red[0])
	_expect(red[0].hp == hp, "o mesmo guerreiro não deve atacar duas vezes")
	_tap_attack(blue[1], red[0])
	_tap_attack(blue[2], red[0])
	_expect(game.ready_units(0).is_empty(), "ready_units esvazia após três ataques")
	game.selected = blue[3]
	_expect(game.highlighted_targets().is_empty(), "a prévia não oferece alvos com o limite esgotado")
	game.selected = null
	hp = red[0].hp
	_tap_attack(blue[3], red[0])
	_expect(red[0].hp == hp and not blue[3].acted, "o quarto confronto pelo tabuleiro é recusado")

	var champ := Unit.make_champion(0, "fenix")
	champ.ability_cooldown = 0
	game.units.append(champ)
	game._on_ability_pressed()
	_expect(champ.acted and _count(0) == 3, "a habilidade continua disponível fora do limite")

	await game.end_turn()
	_expect(_count(0) == 3 and _count(1) == 0 and game.ready_units(1).size() == 6,
		"o primeiro turno do outro time começa com o mesmo limite")
	_tap_attack(red[1], blue[0])
	_expect(_count(0) == 3 and _count(1) == 1, "cada time tem o próprio contador")
	await game.end_turn()
	_expect(_count(0) == 0 and _count(1) == 1 and game.ready_units(0).size() == 6,
		"o início do próximo turno zera só o contador do time que joga")


func _check_frozen() -> void:
	blue[5].frozen = true
	game._start_turn(0)
	_expect(game.ready_units(0).size() == 5 and _count(0) == 0, "congelado perde a vez sem gastar ataque")
	for index in 3:
		_tap_attack(blue[index], red[0])
	_expect(not blue[3].acted and _count(0) == 3 and game.ready_units(0).is_empty(),
		"três guerreiros atacam mesmo com outro congelado")


func _check_ai_turn() -> void:
	game.ai_controls[0] = true
	game._ai_turn()
	for frame in 90:
		if game.current_team == 1:
			break
		await process_frame
	var acted := blue.filter(func(unit: Unit) -> bool: return unit.acted).size()
	_expect(game.current_team == 1 and acted == 3 and _count(0) == 3,
		"IA usa somente três ataques e encerra o turno (usou %d)" % acted)


func _check_six() -> void:
	for attacker in blue:
		_tap_attack(attacker, red[0])
	_expect(blue.all(func(unit: Unit) -> bool: return unit.acted) and game.ready_units(0).is_empty(),
		"o limite 6 preserva o turno com seis guerreiros")


func _check_interface() -> void:
	await process_frame
	var normal_accent: Color = game.end_btn.accent
	_expect(game.hud_turn.text.contains("Ataques 0/3"), "a faixa começa em Ataques 0/3")
	for index in 3:
		_tap_attack(blue[index], red[0])
	_expect(game.hud_turn.text.contains("Ataques 3/3") and game.current_team == 0,
		"a faixa mostra a cota completa sem encerrar o turno")
	_expect(not blue[3].acted and game.field.unit_is_unavailable(blue[3]),
		"guerreiro que não atacou fica cinza com a cota completa")
	_expect(game.end_btn.accent != normal_accent and not game.end_btn.disabled,
		"encerrar turno recebe destaque e continua disponível")
	game.field.unit_pressed.emit(blue[3])
	_expect(game.selected == null and game.preview_target == null
		and game.hint_label.text == "Limite de ataques do turno atingido",
		"toque bloqueado não abre a prévia e mostra o aviso")
	_expect(root.get_visible_rect().encloses(game.hud_turn.get_global_rect()),
		"a faixa de ataques cabe no viewport de 720×1280")


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
