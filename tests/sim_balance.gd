extends SceneTree
## Uso: godot --headless --path . --max-fps 1000 --script res://tests/sim_balance.gd
##       -- referencia|furia|escudo|combinado 500 20261201 [--vs-random]
## A saída JSONL registra uma linha por duelo em .godot.

const SCENE_PATH := "res://scenes/game.tscn"
const SIMULATION_PATH := "res://tests/balance_duel.gd"
const MAX_FRAMES := 600


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var variant := args[0] if args.size() > 0 else "referencia"
	var total := int(args[1]) if args.size() > 1 else 500
	var initial_seed := int(args[2]) if args.size() > 2 else 20261201
	var random_draft := "--vs-random" in args
	if variant not in ["referencia", "furia", "escudo", "combinado"] or total <= 0:
		push_error("Argumentos inválidos para sim_balance.gd.")
		quit(1)
		return
	var output_path := "res://.godot/balance-%s-%d%s.jsonl" % [
		variant, initial_seed, "-aleatorio" if random_draft else "",
	]
	var output := FileAccess.open(output_path, FileAccess.WRITE)
	var scene := load(SCENE_PATH) as PackedScene
	var simulation := load(SIMULATION_PATH) as Script
	if output == null or scene == null or simulation == null or not simulation.can_instantiate():
		push_error("Falha ao preparar a simulação de balanceamento.")
		quit(1)
		return

	var config := root.get_node("GameConfig")
	var incomplete := 0
	for index in total:
		var scenario_seed := initial_seed + index * 7919
		var smart_team := (index >> 1) % 2 if random_draft else -1
		var draft := _draft(index, scenario_seed, smart_team)
		draft.apply_to(config)
		config.vs_ai = true
		seed(scenario_seed + 1)
		var game := scene.instantiate()
		game.set_script(simulation)
		game.delay_scale = 0.0
		if variant in ["furia", "combinado"]:
			game.fury_bonus = GameData.STAT_SCALE
		if variant in ["escudo", "combinado"]:
			game.guard_bonus = 2 * GameData.STAT_SCALE
		root.add_child(game)
		game.ai_controls.assign([true, true])
		var frame := 0
		while game.winner < 0 and frame < MAX_FRAMES:
			await process_frame
			frame += 1
		if game.winner < 0:
			incomplete += 1
		output.store_line(JSON.stringify({
			"index": index, "seed": scenario_seed, "classes": draft.classes,
			"champions": draft.champions, "first_team": draft.battle_first_team(),
			"winner": game.winner, "rounds": game.round_num, "smart_team": smart_team,
			"fury_bonus": game.fury_bonus, "guard_bonus": game.guard_bonus,
			"resources": game.resources, "first_exposed": game.first_exposed,
			"passives": game.passives, "guard_positions": game.guard_positions,
			"mage_openings": game.mage_openings.values(),
		}))
		game.queue_free()
		await process_frame
		if (index + 1) % 100 == 0:
			output.flush()
			print("%s: %d/%d duelos." % [variant, index + 1, total])
	output.close()
	print("%s: %d duelos, %d sem vencedor. %s" % [variant, total, incomplete, output_path])
	quit(0 if incomplete == 0 else 1)


func _draft(index: int, scenario_seed: int, smart_team: int) -> DraftState:
	seed(scenario_seed)
	var draft := DraftState.new(1 - index % 2)
	while draft.phase() == "warriors":
		var team := draft.current_team()
		if smart_team >= 0 and team != smart_team:
			var options := GameData.CLASSES.keys().filter(
				func(id: String) -> bool: return draft.can_pick_class(id)
			)
			draft.pick_class(options.pick_random())
		else:
			draft.pick_class(draft.ai_class(team))
	var champions := GameData.CHAMPIONS.keys()
	# Combinações ordenadas de campeões, cruzadas com os dois primeiros times.
	var pair_index := index >> 1
	@warning_ignore("integer_division")
	var champion_indices := [pair_index % champions.size(), (pair_index / 3) % champions.size()]
	while draft.phase() == "champions":
		draft.pick_champion(champions[champion_indices[draft.current_team()]])
	return draft
