extends SceneTree
## Protótipo: compara o sistema de reações (barra de 0 = antigo, 3 ou 4 stacks) em duelos IA contra IA.
## Uso: godot --headless --path . --script res://tests/sim_reacoes.gd -- <barra> [duelos]
## Imprime uma linha "RESULTADO {json}" com as métricas, para o comparativo.

const DUEL_PATH := "res://scenes/game.tscn"
const MAX_ROUNDS := 200
const MAX_FRAMES := 60000

var config: Node


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	config = root.get_node("/root/GameConfig")
	var args := OS.get_cmdline_user_args()
	var bar := int(args[0]) if args.size() > 0 else 3
	var total := int(args[1]) if args.size() > 1 else 100
	config.reaction_bar = bar
	if bar > 0 and not await _sanity(bar):
		quit(1)
		return

	seed(4242)   # mesmos drafts para as três versões
	var m := {
		"bar": bar, "duels": 0, "draws": 0, "rounds": 0, "first_wins": 0,
		"reactions": 0, "pure": 0, "pair": 0, "special": 0, "default": 0, "transform": 0,
		"reaction_damage": 0, "reaction_heal": 0, "duels_with_reaction": 0, "names": {},
		"class_picks": {}, "class_wins": {}, "agua_runes": 0, "elemental_runes": 0, "round_hist": {},
	}
	for id: String in GameData.CLASSES:
		m["class_picks"][id] = 0
		m["class_wins"][id] = 0
	for i in total:
		var d := DraftState.new(i % 2)
		while d.phase() != "done":
			if d.phase() == "warriors":
				d.pick_class(d.ai_class(d.current_team()))
			else:
				d.pick_champion(d.ai_champion())
		d.apply_to(config)
		config.vs_ai = true
		var game = (load(DUEL_PATH) as PackedScene).instantiate()
		game.delay_scale = 0.0
		root.add_child(game)
		game.ai_controls.assign([true, true])
		var frames := 0
		while game.winner < 0 and game.round_num <= MAX_ROUNDS and frames < MAX_FRAMES:
			await process_frame
			frames += 1
		var st: Dictionary = game.reaction_stats
		m["duels"] += 1
		m["rounds"] += game.round_num
		var rb: int = mini(game.round_num, 16)
		m["round_hist"][rb] = int(m["round_hist"].get(rb, 0)) + 1
		for k in ["pure", "pair", "special", "default", "transform"]:
			m[k] += st[k]
		m["reactions"] += st["total"]
		m["reaction_damage"] += st["damage"]
		m["reaction_heal"] += st["heal"]
		if st["total"] > 0:
			m["duels_with_reaction"] += 1
		for n: String in st["names"]:
			m["names"][n] = int(m["names"].get(n, 0)) + int(st["names"][n])
		for u: Unit in game.units + game.warrior_respawns.keys():
			for r in u.runes:
				if GameData.RUNES[r]["category"] == "elemental":
					m["elemental_runes"] += 1
					if r == "agua":
						m["agua_runes"] += 1
		if game.winner < 0:
			m["draws"] += 1
		else:
			if game.winner == config.first_team:
				m["first_wins"] += 1
			for team in 2:
				for id: String in d.classes[team]:
					m["class_picks"][id] += 1
					if team == game.winner:
						m["class_wins"][id] += 1
		game.queue_free()
		await process_frame
	print("RESULTADO " + JSON.stringify(m))
	quit(0)


## Confere as regras da barra num duelo montado à mão antes de simular.
func _sanity(bar: int) -> bool:
	var game = (load(DUEL_PATH) as PackedScene).instantiate()
	game.delay_scale = 0.0
	root.add_child(game)
	game.ai_controls.assign([false, false])
	await process_frame
	var ok := true
	var att: Unit = game.units_of(0, Unit.Kind.WARRIOR)[0]
	var tgt: Unit = game.units_of(1, Unit.Kind.WARRIOR)[0]
	tgt.max_hp = 99999
	tgt.hp = 99999
	# Gelo, gelo e depois fogo: o gelo vira água.
	game._apply_stack(att, tgt, "gelo")
	game._apply_stack(att, tgt, "gelo")
	if bar == 4:
		game._apply_stack(att, tgt, "fogo")
		ok = ok and tgt.get_stacks("agua") == 2 and tgt.get_stacks("fogo") == 1 and game.reaction_stats["transform"] == 1
		game._apply_stack(att, tgt, "fogo")   # 2 água + 2 fogo = Vapor (par ★)
		ok = ok and game.reaction_stats["special"] == 1 and game.reaction_stats["names"].get("Vapor", 0) == 1
	else:
		game._apply_stack(att, tgt, "fogo")   # vira 2 água + 1 fogo e enche: Vapor
		ok = ok and game.reaction_stats["transform"] == 1 and game.reaction_stats["names"].get("Vapor", 0) == 1
	ok = ok and tgt.stacks.is_empty()
	# Três iguais: explosão pura.
	for i in 3:
		game._apply_stack(att, tgt, "trevas")
	if bar == 4:
		game._apply_stack(att, tgt, "raio")
	ok = ok and game.reaction_stats["names"].get("Eclipse", 0) == 1 and tgt.elemental_debuffs.has("trevas")
	# Mistura: Ruptura.
	for e in (["fogo", "raio", "veneno"] if bar == 3 else ["fogo", "fogo", "raio", "veneno"]):
		game._apply_stack(att, tgt, e)
	ok = ok and game.reaction_stats["default"] == 1
	game.free()
	print("Checagem da barra %d: %s" % [bar, "ok" if ok else "FALHOU"])
	return ok
