extends SceneTree
## B14: a prévia deve refletir as reações que o confronto realmente executa.

var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var game = (load("res://scenes/game.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.ai_controls.assign([false, false])
	await process_frame

	_check(game, "bloqueado", "fogo", 100, true, "", true)
	_check(game, "letal direto", "fogo", 30, false, "", false)
	_check(game, "letal elemental", "fogo", 100, false, "Inferno", false)
	_check(game, "congelado", "gelo", 100, false, "Prisão de Gelo", false)
	_check(game, "reação sem impedir revide", "terra", 100, false, "Terremoto", true)
	_check(game, "reação que reduz ATK", "trevas", 100, false, "Eclipse", true)
	_check(game, "reação de quem golpeia na defesa", "fogo", 100, false, "Inferno", false, true)

	game.free()
	if failures.is_empty():
		print("B14 passou.")
		quit(0)
	else:
		for issue in failures:
			push_error("B14 falhou: " + issue)
		quit(1)


func _check(game, label: String, element: String, target_hp: int, blocked: bool,
		reaction: String, second_strikes: bool, defender_is_faster: bool = false) -> void:
	var first := Unit.make_warrior(int(defender_is_faster), 0, "guardiao")
	var second := Unit.make_warrior(1 - first.team, 0, "guardiao")
	first.spd = 100
	first.atk = 70
	second.atk = 70
	first.hp = 100
	second.hp = target_hp
	# Isola as reações: sem crítico nem contra-ataque extra, que têm testes próprios.
	for u: Unit in [first, second]:
		u.critical_chance = 0
		u.counter_chance = 0
	first.runes.assign([element])
	second.stacks[element] = 2
	if blocked:
		second.equip_rune("protecao")
	game.units.assign([first, second])
	var att := second if defender_is_faster else first
	var def := first if defender_is_faster else second
	game.selected = att
	game.preview_target = def
	var count: int = game.reaction_stats["total"]
	var first_hp := first.hp
	var p: Dictionary = game.preview(att, def)
	var line: String = game.band_lines()[1]
	_expect(first.hp == first_hp and second.hp == target_hp and not second.frozen
		and second.get_stacks(element) == 2 and second.shield_ready == blocked
		and game.reaction_stats["total"] == count, label + ": a prévia alterou o duelo")
	_expect(line.contains("reação:") == (reaction != "") and (reaction.is_empty() or line.contains(reaction)),
		label + ": reação na prévia: " + line)
	_expect(p["second_strikes"] == second_strikes, label + ": prévia errou o segundo golpe")
	game.engage(att, def)
	_expect(game.reaction_stats["total"] == count + int(reaction != ""),
		label + ": quantidade de reações inesperada")
	if reaction != "":
		_expect(game.last_reaction == reaction, label + ": reação real inesperada")
	_expect(p["second_dies"] == not second.is_alive(), label + ": prévia errou a queda")
	_expect(first_hp - first.hp == mini(first_hp, p["second_dmg"]), label + ": prévia errou o dano recebido")
	if reaction != "":
		_expect(target_hp - second.hp == mini(target_hp, p["first_dmg"]), label + ": prévia errou o dano com reação")


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
