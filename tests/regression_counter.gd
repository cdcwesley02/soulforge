extends SceneTree
## Contra-ataque extra: depois da troca de golpes, o defensor que sobreviveu e pode revidar
## tem uma chance (por classe, +15 p.p. com a runa Contra-ataque) de golpear de novo.
## A prévia e a IA consideram essa chance.

const DUEL_PATH := "res://scenes/game.tscn"

var failures: Array[String] = []
var game


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(12)
	game = (load(DUEL_PATH) as PackedScene).instantiate()
	game.delay_scale = 0.0
	root.add_child(game)
	game.ai_controls.assign([false, false])
	await process_frame

	# Tabela por classe e runa.
	var expected := {"guardiao": 15, "assassino": 5, "berserker": 10, "mago": 5, "curandeiro": 10}
	for id: String in expected:
		var u := Unit.make_warrior(0, 0, id)
		u.runes.clear()
		_expect(GameData.CLASSES[id]["counter_chance"] == expected[id], "%s com %d%%" % [id, GameData.CLASSES[id]["counter_chance"]])
		_expect(u.effective_counter_chance() == expected[id], "%s: chance efetiva %d" % [id, u.effective_counter_chance()])
		u.equip_rune("contra")
		_expect(u.effective_counter_chance() == expected[id] + GameData.COUNTER_RUNE_CHANCE, "%s com a runa: %d" % [id, u.effective_counter_chance()])
	_expect(Unit.make_pawn(0, 0).effective_counter_chance() == 0, "peão com chance de contra-ataque")

	# Chance de 100%: o atacante leva o revide e o contra-ataque extra.
	var pair := _duo(100)
	var att: Unit = pair[0]
	var def: Unit = pair[1]
	var revide: int = game.calc_damage(def, att, true)
	var hp := att.hp
	game.log_lines.clear()
	game.engage(att, def)
	_expect(hp - att.hp == revide * 2, "com 100%%: atacante perdeu %d, esperava %d" % [hp - att.hp, revide * 2])
	_expect(game.log_lines.any(func(l: String) -> bool: return l.contains("contra-ataca")), "registro sem o contra-ataque extra")

	# Chance 0: só o revide.
	pair = _duo(0)
	att = pair[0]
	def = pair[1]
	hp = att.hp
	game.engage(att, def)
	_expect(hp - att.hp == revide, "com 0%%: atacante perdeu %d, esperava %d" % [hp - att.hp, revide])

	# Sem contra-ataque extra: defensor congelado, campeão, peão, ou alguém caiu na troca.
	pair = _duo(100)
	pair[1].frozen = true
	hp = pair[0].hp
	game.engage(pair[0], pair[1])
	_expect(pair[0].hp == hp, "defensor congelado golpeou")
	pair = _duo(100)
	pair[1].hp = 1   # cai no primeiro golpe
	hp = pair[0].hp
	game.engage(pair[0], pair[1])
	_expect(pair[0].hp == hp, "defensor caído contra-atacou")
	pair = _duo(0)
	var pawn := Unit.make_pawn(1, 3)
	game.units.append(pawn)
	var pawn_hit: int = game.calc_damage(pawn, pair[0], true)
	hp = pair[0].hp
	game.engage(pair[0], pawn)
	_expect(hp - pair[0].hp == pawn_hit, "peão deve revidar uma única vez")

	# Frequência: 15% em 2.000 confrontos fica entre 12% e 18%.
	var extras := 0
	for i in 2000:
		pair = _duo(15)
		hp = pair[0].hp
		game.engage(pair[0], pair[1])
		if hp - pair[0].hp > revide:
			extras += 1
	_expect(extras >= 240 and extras <= 360, "contra-ataques extras: %d em 2.000 (esperava 12%%–18%%)" % extras)

	# Prévia: os resultados somam 100% e incluem o contra-ataque extra com a chance certa.
	pair = _duo(25)
	att = pair[0]
	def = pair[1]
	var p: Dictionary = game.preview(att, def)
	var outcomes: Array = [p]
	outcomes.append_array(p["critical_outcomes"])
	var total := 0.0
	var extra_prob := 0.0
	for o: Dictionary in outcomes:
		total += float(o["probability"])
		if o.get("extra_counter", false):
			extra_prob += float(o["probability"])
			_expect(int(o["second_dmg"]) == revide * 2, "resultado com contra-ataque extra: −%d" % o["second_dmg"])
	_expect(absf(total - 1.0) < 0.001, "probabilidades somam %.3f" % total)
	_expect(absf(extra_prob - 0.25) < 0.001, "chance do contra-ataque extra na prévia: %.3f" % extra_prob)
	game.current_team = 0
	game.selected = att
	game.preview_target = def
	var line: String = game.band_lines()[1]
	_expect(line.contains("Contra-ataque extra (25%)"), "prévia sem o contra-ataque extra: %s" % line)

	# IA: um defensor com 100% de contra-ataque vale menos para atacar do que um com 0%.
	var score_safe := 0.0
	var score_risky := 0.0
	for i in 20:
		pair = _duo(0)
		score_safe += game._ai_score_engage(pair[0], pair[1])
		pair = _duo(100)
		score_risky += game._ai_score_engage(pair[0], pair[1])
	_expect(score_risky < score_safe, "IA não considerou o contra-ataque: %.0f x %.0f" % [score_risky, score_safe])

	game.free()
	if failures.is_empty():
		print("Contra-ataque passou.")
		quit(0)
	else:
		for f in failures:
			push_error("Contra-ataque falhou: " + f)
		quit(1)


## Atacante e defensor Guardiões resistentes, sem crítico e sem runas, defensor com a chance dada.
func _duo(chance: int) -> Array:
	var champs: Array[Unit] = [game.champion_of(0), game.champion_of(1)]
	game.units.clear()
	game.units.append_array(champs)
	var att := Unit.make_warrior(0, 0, "guardiao")
	var def := Unit.make_warrior(1, 0, "guardiao")
	for u: Unit in [att, def]:
		u.runes.clear()
		u.critical_chance = 0
		u.max_hp = 5000
		u.hp = 5000
	def.counter_chance = chance
	att.counter_chance = 0
	game.units.append_array([att, def])
	return [att, def]


func _expect(cond: bool, message: String) -> void:
	if not cond:
		failures.append(message)
