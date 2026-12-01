extends SceneTree
## Simulação de equilíbrio (fora da suíte de regressão): duelos IA contra IA com draft.
## Uso: godot --headless --path . --script res://tests/sim_draft.gd -- [duelos] [--vs-random]
##   padrão: draft da IA dos dois lados; mede quem joga primeiro e a vitória por escolha de cada classe.
##   --vs-random: um lado faz o draft da IA e o outro sorteia classes (respeitando o limite).

const DUEL_PATH := "res://scenes/game.tscn"
const MAX_ROUNDS := 300
const MAX_FRAMES := 60000

var config: Node


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	config = root.get_node("/root/GameConfig")
	var args := OS.get_cmdline_user_args()
	var total := 500
	var vs_random := "--vs-random" in args
	for a in args:
		if a.is_valid_int():
			total = int(a)
	seed(2026)

	var first_wins := 0
	var draws := 0
	var smart_wins := 0
	var picks := {}
	var class_wins := {}
	var champ_wins := {}
	var champ_picks := {}
	for id: String in GameData.CLASSES:
		picks[id] = 0
		class_wins[id] = 0
	for id: String in GameData.CHAMPIONS:
		champ_picks[id] = 0
		champ_wins[id] = 0

	var start := Time.get_ticks_msec()
	for i in total:
		var smart_team := i % 2                 # usado só em --vs-random
		@warning_ignore("integer_division")
		var d := DraftState.new((i / 2) % 2)
		while d.phase() != "done":
			var team := d.current_team()
			if d.phase() == "warriors":
				if vs_random and team != smart_team:
					var options: Array = GameData.CLASSES.keys().filter(func(id: String) -> bool: return d.can_pick_class(id))
					d.pick_class(options.pick_random())
				else:
					d.pick_class(d.ai_class(team))
			else:
				d.pick_champion(d.ai_champion())
		d.apply_to(config)
		config.vs_ai = true

		var winner: int = await _duel()
		if winner < 0:
			draws += 1
			continue
		if winner == config.first_team:
			first_wins += 1
		if winner == smart_team:
			smart_wins += 1
		for team in 2:
			for id: String in d.classes[team]:
				picks[id] += 1
				if team == winner:
					class_wins[id] += 1
			champ_picks[d.champions[team]] += 1
			if team == winner:
				champ_wins[d.champions[team]] += 1

	var decided := total - draws
	print("=== %d duelos (%s), %d empates, %.0f s ===" % [total, "vs sorteio" if vs_random else "draft x draft", draws, (Time.get_ticks_msec() - start) / 1000.0])
	print("Quem joga primeiro vence: %.1f%%" % _pct(first_wins, decided))
	if vs_random:
		print("IA de draft vence o time sorteado: %.1f%%" % _pct(smart_wins, decided))
	for id: String in GameData.CLASSES:
		print("  %-11s escolhida %4d vezes · vitória por escolha %.1f%%" % [GameData.CLASSES[id]["name"], picks[id], _pct(class_wins[id], picks[id])])
	for id: String in GameData.CHAMPIONS:
		print("  %-11s campeão %4d vezes · vitória %.1f%%" % [GameData.CHAMPIONS[id]["name"], champ_picks[id], _pct(champ_wins[id], champ_picks[id])])
	quit(0)


func _pct(a: int, b: int) -> float:
	return 100.0 * a / maxi(1, b)


## Roda um duelo IA contra IA e devolve o vencedor (-1 = empate por limite).
func _duel() -> int:
	var game = (load(DUEL_PATH) as PackedScene).instantiate()
	game.delay_scale = 0.0
	root.add_child(game)
	game.ai_controls.assign([true, true])   # _ready() redefine; o 1º turno é adiado
	var frames := 0
	while game.winner < 0 and game.round_num <= MAX_ROUNDS and frames < MAX_FRAMES:
		await process_frame
		frames += 1
	var w: int = game.winner
	game.queue_free()
	await process_frame
	return w
