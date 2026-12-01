extends SceneTree
## Fluxo visual do confronto, ordem dos golpes e desbloqueio da partida.

const DUEL_PATH := "res://scenes/game.tscn"
const MAX_FRAMES := 1500
var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(15)
	root.size = Vector2i(405, 720)
	var config := root.get_node("GameConfig")
	config.vs_ai = false
	var game = (load(DUEL_PATH) as PackedScene).instantiate()
	game.delay_scale = 0.3
	root.add_child(game)
	await process_frame

	var attacker := Unit.make_warrior(0, 0, "berserker")
	attacker.spd = 30
	var defender := Unit.make_warrior(1, 0, "assassino")
	game.units.assign([attacker, defender])
	await _check_exchange(game, attacker, defender, [defender, attacker])

	attacker = Unit.make_warrior(0, 2, "guardiao")
	defender = Unit.make_warrior(1, 3, "guardiao")
	attacker.runes.assign(["gelo"])
	defender.stacks["gelo"] = 2
	game.units.assign([attacker, defender])
	await _check_exchange(game, attacker, defender, [attacker])
	_expect(defender.frozen and attacker.hp == attacker.max_hp, "Gelo devia impedir o revide")

	attacker = Unit.make_warrior(0, 5, "berserker")
	var champion := Unit.make_champion(1, "ares")
	champion.hp = 1
	game.units.assign([attacker, champion])
	await _check_exchange(game, attacker, champion, [attacker])
	_expect(game.winner == 0 and game.overlay.visible, "O fim do duelo deve aparecer ao concluir a animação")
	game.free()

	await _check_ai_turn()
	if failures.is_empty():
		print("Confronto animado passou.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _check_exchange(game, att: Unit, target: Unit, expected_order: Array) -> void:
	att.critical_chance = 0
	target.critical_chance = 0
	var field: Battlefield = game.field
	var origin_att := field.unit_rect(att)
	var origin_target := field.unit_rect(target)
	var hp := Vector2i(att.hp, target.hp)
	field.unit_pressed.emit(att)
	field.unit_pressed.emit(target)
	_expect(game.preview_target == target and not field.is_confrontation_active(),
		"O primeiro toque no alvo deve abrir a prévia sem mover ninguém")
	field.unit_pressed.emit(target)
	_expect(field.is_confrontation_active() and game.busy, "A confirmação deve iniciar e bloquear o confronto")
	game._on_end_pressed()
	field.unit_pressed.emit(att)
	_expect(game.current_team == 0 and game.selected == null, "O confronto deve bloquear toques e fim de turno")

	var seen: Array[Unit] = []
	var lunges: Dictionary[Unit, bool] = {}
	var both_moved_before_damage := false
	var saw_winner_before_overlay := false
	var frames := 0
	while field.is_confrontation_active() and frames < MAX_FRAMES:
		await process_frame
		frames += 1
		var att_position := field.display_rect(att).get_center()
		var target_position := field.display_rect(target).get_center()
		if Vector2i(att.hp, target.hp) == hp and att_position != origin_att.get_center() \
				and target_position != origin_target.get_center():
			both_moved_before_damage = true
		var striker: Unit = field._striker
		if striker != null:
			if seen.is_empty() or seen.back() != striker:
				seen.append(striker)
			if att_position.distance_to(target_position) < Battlefield.CONFRONTATION_GAP - 4.0:
				lunges[striker] = true
		if game.winner >= 0 and field.is_confrontation_active():
			saw_winner_before_overlay = true
			_expect(not game.overlay.visible, "A vitória deve aguardar a conclusão do golpe")
	_expect(both_moved_before_damage, "As duas unidades devem se mover antes de sofrer dano")
	_expect(seen == expected_order, "A ordem animada deve seguir os golpes executados")
	_expect(lunges.size() == expected_order.size(), "Cada unidade que golpeia deve avançar")
	_expect(not game.busy and not field.is_confrontation_active(), "O duelo permaneceu bloqueado")
	_expect(field.display_rect(att) == origin_att and field.display_rect(target) == origin_target,
		"A animação deve limpar as posições da apresentação")
	if target.kind == Unit.Kind.CHAMPION:
		_expect(saw_winner_before_overlay, "O teste não observou a pausa antes do resultado")


func _check_ai_turn() -> void:
	var game = (load(DUEL_PATH) as PackedScene).instantiate()
	game.delay_scale = 0.06
	root.add_child(game)
	game.ai_controls.assign([true, true])
	var animated := false
	var frames := 0
	while game.turns_started[1] == 0 and frames < MAX_FRAMES:
		await process_frame
		frames += 1
		if game.field.is_confrontation_active():
			animated = true
	_expect(animated and game.turns_started[1] > 0, "A IA deve terminar seus confrontos animados e passar o turno")
	game.free()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)