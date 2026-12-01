extends SceneTree
## Comparação pareada do crítico: os mesmos drafts e sementes com e sem crítico.
## Uso: godot --headless --path . --max-fps 1000 --script res://tests/sim_critical.gd -- 500 20261210 [critico|contra]
## Imprime um resumo e grava "res://.godot/critico-<semente>.json".

const SCENE_PATH := "res://scenes/game.tscn"
const SIMULATION_PATH := "res://tests/crit_duel.gd"
const MAX_FRAMES := 2000


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var total := int(args[0]) if args.size() > 0 else 500
	var initial_seed := int(args[1]) if args.size() > 1 else 20261210
	# Modo: "critico" compara com e sem crítico; "contra" compara com e sem contra-ataque extra.
	var mode := args[2] if args.size() > 2 else "critico"
	var scene := load(SCENE_PATH) as PackedScene
	var simulation := load(SIMULATION_PATH) as Script
	var config := root.get_node("GameConfig")
	var arms := {"com": _empty_arm(), "sem": _empty_arm()}
	var flips := 0
	for index in total:
		var scenario_seed := initial_seed + index * 7919
		var draft := _draft(index, scenario_seed)
		var winners := {}
		for arm: String in ["com", "sem"]:
			draft.apply_to(config)
			config.vs_ai = true
			seed(scenario_seed + 1)
			var game := scene.instantiate()
			game.set_script(simulation)
			game.delay_scale = 0.0
			game.crit_enabled = arm == "com" or mode == "contra"
			game.counter_enabled = arm == "com" or mode == "critico"
			root.add_child(game)
			game.ai_controls.assign([true, true])
			var frame := 0
			while game.winner < 0 and frame < MAX_FRAMES:
				await process_frame
				frame += 1
			winners[arm] = game.winner
			_collect(arms[arm], game, draft)
			game.queue_free()
			await process_frame
		if winners["com"] != winners["sem"]:
			flips += 1
		if (index + 1) % 100 == 0:
			print("%d/%d cenários" % [index + 1, total])
	var result := {"total": total, "seed": initial_seed, "flips": flips, "arms": arms}
	result["mode"] = mode
	var f := FileAccess.open("res://.godot/%s-%d.json" % [mode, initial_seed], FileAccess.WRITE)
	f.store_string(JSON.stringify(result))
	f.close()
	print("RESULTADO " + JSON.stringify(result))
	quit(0)


func _empty_arm() -> Dictionary:
	var arm := {"duels": 0, "incomplete": 0, "rounds": 0, "first_wins": 0, "picks": {}, "wins": {},
		"strikes": {}, "crits": {}, "counter_crits": 0, "attack_crits": 0,
		"crit_kills": {"pawn": 0, "warrior": 0, "champion": 0}, "crit_damage_bonus": 0,
		"decisions": 0, "decisions_changed": 0, "gambles": 0, "gamble_wins": 0,
		"rune_offered": 0, "rune_taken": {}, "rune_skipped": 0,
		"extra_counters": {}, "extra_kills": 0, "engages_vs_warrior": 0}
	for id: String in GameData.CLASSES:
		arm["picks"][id] = 0
		arm["wins"][id] = 0
	return arm


func _collect(arm: Dictionary, game, draft: DraftState) -> void:
	arm["duels"] += 1
	arm["rounds"] += game.round_num
	if game.winner < 0:
		arm["incomplete"] += 1
		return
	if game.winner == draft.battle_first_team():
		arm["first_wins"] += 1
	for team in 2:
		for id: String in draft.classes[team]:
			arm["picks"][id] += 1
			if team == game.winner:
				arm["wins"][id] += 1
	var c: Dictionary = game.crit
	for key in ["counter_crits", "attack_crits", "crit_damage_bonus", "decisions", "decisions_changed",
			"gambles", "gamble_wins", "rune_offered", "rune_skipped", "extra_kills", "engages_vs_warrior"]:
		arm[key] += c[key]
	for group in ["strikes", "crits", "rune_taken", "crit_kills", "extra_counters"]:
		for k: String in c[group]:
			arm[group][k] = int(arm[group].get(k, 0)) + int(c[group][k])


## Mesmo draft do sim_balance.gd: IA nos dois lados e todas as combinações ordenadas de campeões.
func _draft(index: int, scenario_seed: int) -> DraftState:
	seed(scenario_seed)
	var draft := DraftState.new(1 - index % 2)
	while draft.phase() == "warriors":
		draft.pick_class(draft.ai_class(draft.current_team()))
	var champions := GameData.CHAMPIONS.keys()
	var pair_index := index >> 1
	@warning_ignore("integer_division")
	var champion_indices := [pair_index % champions.size(), (pair_index / 3) % champions.size()]
	while draft.phase() == "champions":
		draft.pick_champion(champions[champion_indices[draft.current_team()]])
	return draft
