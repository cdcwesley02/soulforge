extends SceneTree
## Uso: godot --headless --path . --max-fps 1000 --script res://tests/sim_balance.gd
##       -- referencia|furia|escudo|combinado 500 20261201 [--vs-random]
##       [--rotulo nome [--segundo-time ouro=3,diamantes=2,puxada=1,cura=4]]
##       [--sem-extras-estrelas] [--ataques N] [--atk-berserker N] (exigem --rotulo)
## O ATK usa a escala interna do jogo (por exemplo, 85 para 8,5 pontos base).
## A saída JSONL registra uma linha por duelo em .godot.

const SCENE_PATH := "res://scenes/game.tscn"
const SIMULATION_PATH := "res://tests/balance_duel.gd"
const MAX_FRAMES := 600


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var options := _parse_options(args)
	if options.is_empty():
		push_error("Argumentos inválidos para sim_balance.gd.")
		quit(1)
		return
	var positional: Array[String] = options.positional
	var variant := positional[0] if positional.size() > 0 else "referencia"
	var total := int(positional[1]) if positional.size() > 1 else 500
	var initial_seed := int(positional[2]) if positional.size() > 2 else 20261201
	var random_draft: bool = options.random_draft
	var label: String = options.label
	var second_team: Dictionary = options.second_team
	if args.has("--segundo-time") and label.is_empty():
		push_error("--segundo-time exige --rotulo para preservar os arquivos históricos.")
		quit(1)
		return
	if not options.star_extras and label.is_empty():
		push_error("--sem-extras-estrelas exige --rotulo para preservar os arquivos históricos.")
		quit(1)
		return
	if args.has("--ataques") and label.is_empty():
		push_error("--ataques exige --rotulo para preservar os arquivos históricos.")
		quit(1)
		return
	if args.has("--atk-berserker") and label.is_empty():
		push_error("--atk-berserker exige --rotulo para preservar os arquivos históricos.")
		quit(1)
		return
	if variant not in ["referencia", "furia", "escudo", "combinado"] or total <= 0:
		push_error("Variante ou quantidade inválida para sim_balance.gd.")
		quit(1)
		return
	var output_path := "res://.godot/balance-%s-%d%s%s.jsonl" % [
		variant, initial_seed, "-aleatorio" if random_draft else "", "--" + label if label != "" else "",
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
		game.star_extras = options.star_extras
		game.attacks_per_turn = options.attacks_per_turn
		game.berserker_base_atk = options.berserker_base_atk
		game.second_team_gold = second_team.ouro
		game.second_team_diamonds = second_team.diamantes
		game.second_team_draws = second_team.puxada
		game.second_team_heal = roundi(second_team.cura * GameData.STAT_SCALE)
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
			"rotulo": label, "second_team": second_team,
			"reaction_names": game.reaction_stats["names"],
			"attacks_per_turn": game.attacks_per_turn,
			"berserker_base_atk": game.berserker_base_atk,
			"resources": game.resources, "first_exposed": game.first_exposed,
			"passives": game.passives, "guard_positions": game.guard_positions,
			"mage_openings": game.mage_openings.values(),
		}))
		game.queue_free()
		if incomplete > 0 and args.has("--ataques"):
			output.close()
			printerr("Duelo %d (índice %d) sem vencedor: rodada %d, corte após %d quadros." % [
				index + 1, index, game.round_num, frame,
			])
			quit(1)
			return
		await process_frame
		if (index + 1) % 100 == 0:
			output.flush()
			print("%s: %d/%d duelos." % [variant, index + 1, total])
	output.close()
	print("%s: %d duelos, %d sem vencedor. %s" % [variant, total, incomplete, output_path])
	quit(0 if incomplete == 0 else 1)


func _parse_options(args: PackedStringArray) -> Dictionary:
	var positional: Array[String] = []
	var label := ""
	var random_draft := false
	var star_extras := true
	var attacks_limit := 0
	var berserker_atk := 0
	var second_team := {
		"ouro": GameData.SECOND_TEAM_BONUS_GOLD,
		"diamantes": GameData.SECOND_TEAM_BONUS_DIAMONDS,
		"puxada": GameData.SECOND_TEAM_BONUS_DRAW,
		"cura": float(GameData.SECOND_TEAM_OPENING_HEAL) / GameData.STAT_SCALE,
	}
	var label_pattern := RegEx.create_from_string("^[A-Za-z0-9_-]+$")
	var custom_bonus := false
	var index := 0
	while index < args.size():
		var arg := args[index]
		index += 1
		match arg:
			"--vs-random":
				random_draft = true
			"--sem-extras-estrelas":
				star_extras = false
			"--ataques":
				if index >= args.size() or attacks_limit > 0 or not args[index].is_valid_int():
					return {}
				attacks_limit = int(args[index])
				if attacks_limit <= 0:
					return {}
				index += 1
			"--atk-berserker":
				if index >= args.size() or berserker_atk > 0 or not args[index].is_valid_int():
					return {}
				berserker_atk = int(args[index])
				if berserker_atk <= 0:
					return {}
				index += 1
			"--rotulo":
				if index >= args.size() or not label.is_empty() or args[index].begins_with("--") \
						or label_pattern.search(args[index]) == null:
					return {}
				label = args[index]
				index += 1
			"--segundo-time":
				if index >= args.size() or custom_bonus:
					return {}
				var bonus := _parse_second_team(args[index], second_team)
				if bonus.is_empty():
					return {}
				second_team = bonus
				custom_bonus = true
				index += 1
			_:
				if arg.begins_with("--") or positional.size() == 3:
					return {}
				positional.append(arg)
	if positional.size() > 1 and not positional[1].is_valid_int():
		return {}
	if positional.size() > 2 and not positional[2].is_valid_int():
		return {}
	return {
		"positional": positional, "random_draft": random_draft, "label": label,
		"second_team": second_team, "star_extras": star_extras,
		"attacks_per_turn": attacks_limit if attacks_limit > 0 else GameData.ATTACKS_PER_TURN,
		"berserker_base_atk": berserker_atk if berserker_atk > 0 else GameData.CLASSES["berserker"]["atk"],
	}


func _parse_second_team(spec: String, defaults: Dictionary) -> Dictionary:
	var bonus := {}
	for entry in spec.split(","):
		var pair := entry.split("=", true, 1)
		if pair.size() != 2 or not defaults.has(pair[0]) or bonus.has(pair[0]):
			return {}
		if not pair[1].is_valid_int() or int(pair[1]) < 0:
			return {}
		bonus[pair[0]] = int(pair[1])
	return bonus if bonus.size() == defaults.size() else {}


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
