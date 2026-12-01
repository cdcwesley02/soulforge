extends SceneTree
## O peão ataca no fim do turno diante do alvo e volta ao slot.

const DUEL_PATH := "res://scenes/game.tscn"
const FRAME_LIMIT := 1800
var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(41)
	await _check_attack(Unit.make_pawn(0, 0), Unit.make_pawn(1, 4))
	await _check_attack(Unit.make_pawn(1, 7), Unit.make_warrior(0, 2, "assassino"))
	var champion := Unit.make_champion(1, "ares")
	champion.hp = 1
	await _check_attack(Unit.make_pawn(0, 2), champion)
	if failures.is_empty():
		print("Ataques animados dos peões passaram.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _check_attack(pawn: Unit, target: Unit) -> void:
	var config := root.get_node("GameConfig")
	config.first_team = pawn.team
	config.vs_ai = false
	var game = (load(DUEL_PATH) as PackedScene).instantiate()
	game.delay_scale = 0.65
	root.add_child(game)
	await process_frame
	game.units.assign([pawn, target])
	await process_frame
	var field: Battlefield = game.field
	var pawn_slot := field.unit_rect(pawn)
	var target_slot := field.unit_rect(target)
	var target_hp := target.hp
	var pawn_hp := pawn.hp
	var damage: int = game.calc_damage(pawn, target, false)
	var side := 1.0 if pawn.team == 0 else -1.0
	var contact := target_slot.get_center() + Vector2(
		0.0, side * (target_slot.size.y / 2.0 + pawn_slot.size.y / 2.0 + 4.0)
	)

	game._on_end_pressed()
	_expect(field.is_pawn_attack_active() and game.busy, "Encerrar turno deve iniciar o avanço do peão")
	_expect(game.current_team == pawn.team, "O turno passou antes do golpe")
	var moved_before_damage := false
	var hit_in_front := false
	var observed_hp := target_hp
	var target_stayed := true
	var victory_on_return := false
	var frames := 0
	while field.is_pawn_attack_active() and frames < FRAME_LIMIT:
		await process_frame
		frames += 1
		var pawn_position := field.display_rect(pawn).get_center()
		if target.hp == target_hp and pawn_position != pawn_slot.get_center():
			moved_before_damage = true
		observed_hp = mini(observed_hp, target.hp)
		if target.hp < target_hp and pawn_position.distance_to(contact) < 5.0:
			hit_in_front = true
		target_stayed = target_stayed and field.display_rect(target) == target_slot
		if target.kind == Unit.Kind.CHAMPION and game.winner >= 0 and field.is_pawn_attack_active():
			victory_on_return = true
			_expect(not game.overlay.visible, "A vitória deve aguardar o retorno do peão")

	_expect(moved_before_damage and hit_in_front, "O golpe deve ocorrer após o avanço diante do alvo")
	_expect(target_stayed, "O alvo deve permanecer no slot durante a animação")
	_expect(pawn.hp == pawn_hp and observed_hp == maxi(0, target_hp - damage),
		"O ataque automático deve dar um golpe sem revide")
	_expect(not game.busy and field.display_rect(pawn) == pawn_slot, "O peão deve voltar ao slot e encerrar o ataque")
	if target.kind == Unit.Kind.CHAMPION:
		_expect(victory_on_return and game.winner == pawn.team and game.overlay.visible,
			"O campeão caiu, então a tela de vitória deve abrir após o retorno")
	else:
		_expect(game.current_team == target.team, "O próximo turno deve começar depois do retorno")
	game.free()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
