extends SceneTree
## Runa Impacto Crítico: dano, sorteio e prévia sem efeitos colaterais.

const DUEL_PATH := "res://scenes/game.tscn"
var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var config := root.get_node("GameConfig")
	config.first_team = 0
	config.vs_ai = false
	var game = (load(DUEL_PATH) as PackedScene).instantiate()
	game.delay_scale = 0.0
	root.add_child(game)
	await process_frame

	await _check_preview_and_hit(game)
	await _check_second_strike(game)
	_check_shop(game)
	game.free()
	_check_chance()
	if failures.is_empty():
		print("Impacto Crítico passou.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _fighters(game) -> Array[Unit]:
	var att := Unit.make_warrior(0, 0, "assassino")
	var def := Unit.make_warrior(1, 0, "assassino")
	def.hp = 90
	# Este teste isola o crítico: o contra-ataque extra tem teste próprio (regression_counter).
	att.counter_chance = 0
	def.counter_chance = 0
	game.units.assign([att, def])
	return [att, def]


func _check_preview_and_hit(game) -> void:
	var fighters := _fighters(game)
	var att := fighters[0]
	var def := fighters[1]
	var base: Dictionary = game.preview(att, def)
	_expect(is_equal_approx(float(base["probability"]), 0.81),
		"Os dois Assassinos devem ter 10% de chance crítica sem runa")
	_expect(_outcome(base, true, false).get("first_hit") == 98,
		"O crítico natural do Assassino deve causar 98 PV")
	att.equip_rune("critico")
	game.field.unit_pressed.emit(att)
	game.field.unit_pressed.emit(def)
	await process_frame

	seed(17)
	var expected_rng := randi()
	seed(17)
	var preview: Dictionary = game.preview(att, def)
	var critical: Dictionary = _outcome(preview, true, false)
	_expect(randi() == expected_rng and def.hp == 90 and not att.acted, "A prévia consumiu sorteio ou mudou o duelo")
	_expect(preview["first_dmg"] == 70 and preview["second_strikes"], "Golpe normal deveria causar 70 e permitir revide")
	_expect(critical.get("first_hit") == 98 and critical.get("second_dies") and not critical.get("second_strikes"),
		"O crítico deveria causar 98 e impedir o revide")
	_expect(game.info_label.text.contains("25%") and game.info_label.text.contains("−98")
		and game.info_label.text.contains("sem revide"), "A interface não mostrou a chance e o risco de abate")

	_seed_for_result(true, att.effective_critical_chance())
	game.field.unit_pressed.emit(def)
	_expect(not def.is_alive() and att.hp == att.max_hp, "A execução do golpe crítico deixou o alvo revidar")
	_expect(game.field.popups.any(func(p: Dictionary) -> bool: return p["text"] == "Crítico −98"),
		"O crítico não mostrou seu dano")

	fighters = _fighters(game)
	att = fighters[0]
	def = fighters[1]
	att.equip_rune("critico")
	_seed_for_result(false, att.effective_critical_chance())
	game.engage(att, def)
	_expect(def.hp == 20 and att.hp < att.max_hp, "Um golpe normal com a runa deve permitir revide")

	def.equip_rune("protecao")
	var blocked: Dictionary = game.preview(att, def)
	_expect(blocked["first_dmg"] == 0 and _outcome(blocked, true, false).is_empty(), "Proteção deve impedir crítico")


func _check_second_strike(game) -> void:
	var fighters := _fighters(game)
	var att := fighters[0]
	var def := fighters[1]
	def.hp = def.max_hp
	att.hp = 70
	def.equip_rune("critico")
	def.equip_rune("contra")
	var p: Dictionary = game.preview(att, def)
	var counter := _outcome(p, false, true)
	_expect(counter.get("second_hit") == 196 and counter.get("first_dies"),
		"Contra-ataque e Execução devem entrar antes do multiplicador crítico")
	att.equip_rune("critico")
	p = game.preview(att, def)
	var probability: float = p["probability"]
	for outcome: Dictionary in p["critical_outcomes"]:
		probability += outcome["probability"]
	var critical_only: Array = p["critical_outcomes"].filter(func(o: Dictionary) -> bool: return not o.get("extra_counter", false))
	_expect(is_equal_approx(probability, 1.0) and critical_only.size() == 3,
		"Dois guerreiros com a runa devem ter quatro resultados possíveis")

	# Com elemental, o ramo crítico letal não aplica stacks depois da derrota.
	def.hp = 90
	att.hp = att.max_hp
	att.runes.assign(["critico", "fogo"])
	def.runes.clear()
	def.stacks["fogo"] = 2
	p = game.preview(att, def)
	_expect(p["reactions"].has("Inferno") and _outcome(p, true, false).get("reactions") == [],
		"Os ramos de crítico e reação devem respeitar a ordem do golpe")
	_expect(def.get_stacks("fogo") == 2 and def.hp == 90, "A prévia elemental alterou o alvo")


func _check_shop(game) -> void:
	var att: Unit = game.units_of(0, Unit.Kind.WARRIOR)[0]
	att.runes.clear()
	var offered := false
	seed(246)
	for i in 200:
		game.rune_options[0].clear()
		game.draws[0] = 1
		game.open_rune_bag(0)
		var index: int = game.rune_options[0].find("critico")
		if index >= 0:
			offered = game.equip_rune_option(0, index, att)
			break
	_expect(offered and att.has_rune("critico") and not att.can_equip("critico"),
		"A runa deve sair no saquinho e ocupar um slot de guerreiro")


func _check_chance() -> void:
	var game = load("res://scripts/game.gd").new()
	var att := Unit.make_warrior(0, 0, "guardiao")
	var def := Unit.make_warrior(1, 0, "guardiao")
	game.units.assign([att, def])
	_expect(att.effective_critical_chance() == 5 and att.effective_critical_bonus() == 30,
		"O Guardião deve ter 5% e +30% sem runa")
	var natural := _count_criticals(game, att, def, 13)
	_expect(natural >= 70 and natural <= 135, "Taxa de crítico natural fora da faixa em 2.000 golpes")
	att.equip_rune("critico")
	_expect(att.effective_critical_chance() == 20 and att.effective_critical_bonus() == 40,
		"A runa deve somar 15 pontos de chance e elevar o bônus mínimo para +40%")
	var equipped := _count_criticals(game, att, def, 14)
	_expect(equipped >= 340 and equipped <= 460, "Taxa com runa fora da faixa em 2.000 golpes")
	print("Críticos do Guardião no ensaio: %d/2000 sem runa e %d/2000 com runa." % [natural, equipped])
	var pawn := Unit.make_pawn(0, 0)
	pawn.runes.assign(["critico"])
	_expect(game._critical_chance(pawn, def) == 0.0, "Peões ficam fora do crítico")
	game.free()


func _count_criticals(game, att: Unit, def: Unit, critical_damage: int) -> int:
	seed(932)
	var count := 0
	for i in 2000:
		def.hp = def.max_hp
		game._strike(att, def, false)
		if def.max_hp - def.hp == critical_damage:
			count += 1
	return count


func _outcome(p: Dictionary, first_critical: bool, second_critical: bool) -> Dictionary:
	for outcome: Dictionary in p["critical_outcomes"]:
		if outcome.get("extra_counter", false):
			continue
		if outcome["first_critical"] == first_critical and outcome["second_critical"] == second_critical:
			return outcome
	return {}


func _seed_for_result(critical: bool, chance: int) -> void:
	for candidate in 100:
		seed(candidate)
		if (randf() < chance / 100.0) == critical:
			seed(candidate)
			return


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
