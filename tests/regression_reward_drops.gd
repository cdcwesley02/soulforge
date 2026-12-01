extends SceneTree
## Selecionar, derrotar e concluir um confronto deve gerar uma única recompensa visual.

const DUEL_PATH := "res://scenes/game.tscn"
const TIME_LIMIT := 2500
var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(27)
	var config := root.get_node("GameConfig")
	config.vs_ai = false
	var game = (load(DUEL_PATH) as PackedScene).instantiate()
	game.delay_scale = 0.25
	root.add_child(game)
	await process_frame

	var att := Unit.make_warrior(0, 0, "berserker")
	var pawn := Unit.make_pawn(1, 2)
	pawn.hp = 1
	await _check_drop(game, att, pawn, Vector2i(GameData.GOLD_PER_PAWN, 0))

	att = Unit.make_warrior(0, 2, "guardiao")
	att.runes.assign(["fogo"])
	var defender := Unit.make_warrior(1, 2, "guardiao")
	defender.hp = 100
	defender.stacks["fogo"] = 2
	await _check_drop(game, att, defender, Vector2i(0, GameData.DIAMONDS_PER_WARRIOR))

	var champion := Unit.make_champion(1, "ares")
	champion.hp = 1
	game.units.assign([att, champion])
	var before := _wallet(game)
	game.engage(att, champion)
	_expect(game.winner == 0, "O campeão deveria cair")
	_expect(game.field.reward_drops.is_empty() and _wallet(game) == before,
		"O campeão não concede moeda nem diamante")
	game.free()

	if failures.is_empty():
		print("Queda de recompensas passou.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _check_drop(game, att: Unit, target: Unit, gain: Vector2i) -> void:
	var field: Battlefield = game.field
	game.units.assign([att, target])
	var before := _wallet(game)
	field.unit_pressed.emit(att)
	field.unit_pressed.emit(target)
	_expect(field.reward_drops.is_empty() and _wallet(game) == before, "A prévia gerou recompensa")
	field.unit_pressed.emit(target)
	var deadline := Time.get_ticks_msec() + TIME_LIMIT
	while field.reward_drops.is_empty() and Time.get_ticks_msec() < deadline:
		await process_frame
	if field.reward_drops.is_empty():
		_expect(false, "A unidade derrotada não gerou uma queda")
		return

	var drop := field.reward_drops.front() as Battlefield.RewardDrop
	_expect(field.reward_drops.size() == 1 and drop.kind == target.kind and drop.amount == gain.x + gain.y,
		"A recompensa visual deve aparecer uma vez com o tipo e o valor do abate")
	_expect(drop.origin.is_equal_approx(field.display_rect(target).get_center())
		and not drop.origin.is_equal_approx(field.unit_rect(target).get_center()),
		"A queda deve começar na posição animada da unidade")
	_expect(_wallet(game) - before == gain, "O saldo deve receber a recompensa no momento da derrota")
	game._on_death(target, att, 0)
	_expect(field.reward_drops.size() == 1 and _wallet(game) - before == gain,
		"Uma unidade já derrotada gerou outra recompensa")

	var was_airborne := false
	var bounced := false
	var rested := false
	deadline = Time.get_ticks_msec() + TIME_LIMIT
	while not field.reward_drops.is_empty() and Time.get_ticks_msec() < deadline:
		var point := drop.position_in_arena()
		if drop.age < Battlefield.RewardDrop.FALL_TIME:
			was_airborne = was_airborne or point.y < drop.origin.y
		elif drop.age < Battlefield.RewardDrop.FALL_TIME + Battlefield.RewardDrop.BOUNCE_TIME:
			bounced = bounced or point.y < drop.ground.y - 2.0
		else:
			rested = rested or point.is_equal_approx(drop.ground)
		await process_frame
	_expect(was_airborne and bounced and rested and field.reward_drops.is_empty(),
		"A recompensa deve cair, quicar e desaparecer na arena")


func _wallet(game) -> Vector2i:
	return Vector2i(game.gold[0], game.diamonds[0])


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
