extends SceneTree
## Exercita a barra pelo golpe real, incluindo vizinhos, expiração e recompensas.

const DUEL_PATH := "res://scenes/game.tscn"

var failures: Array[String] = []
var game
var attacker: Unit
var target: Unit
var left: Unit
var right: Unit


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for extras: bool in [true, false]:
		await _magma(extras)
		_incendio(extras)
		await _vapor(extras)
		await _glaciacao(extras)
		_eletrocussao(extras)
		await _lama(extras)
		await _legacy(extras)
		for pair: Array in [
			["fogo", "terra", "Magma"], ["fogo", "vento", "Incêndio"],
			["agua", "fogo", "Vapor"], ["gelo", "agua", "Glaciação"],
			["agua", "raio", "Eletrocussão"], ["agua", "terra", "Lama"],
		]:
			_preview_pair(pair, extras)
		await _preview_after_immunity(extras)
	_preview_extra_splash("vento", "fogo", "Incêndio", 45)
	_preview_extra_splash("agua", "raio", "Eletrocussão", 30)
	_preview_splash_before_extra()
	game.free()
	if failures.is_empty():
		print("Pares estrela passou.")
		quit(0)
	else:
		for failure in failures:
			printerr(failure)
		quit(1)


func _setup(extras: bool) -> void:
	if game != null:
		game.free()
	game = (load(DUEL_PATH) as PackedScene).instantiate()
	game.delay_scale = 0.0
	root.add_child(game)
	game.ai_controls.assign([false, false])
	# Na fase vermelha do teste, o jogo ainda não oferece a chave.
	if "star_extras" in game:
		game.star_extras = extras
	attacker = _warrior(0, 1)
	left = _warrior(1, 0)
	target = _warrior(1, 1)
	right = _warrior(1, 2)
	game.units.assign([attacker, left, target, right])
	game.first_team = 0
	game.current_team = 0
	game.turns_started.assign([1, 0])
	game.round_num = 1


func _warrior(team: int, slot: int) -> Unit:
	var unit := Unit.make_warrior(team, slot, "assassino")
	unit.max_hp = 600
	unit.hp = 600
	unit.atk = 170
	unit.defense = 100
	unit.spd = 100
	unit.critical_chance = 0
	unit.counter_chance = 0
	return unit


func _trigger(base: String, last: String, reaction: String) -> int:
	target.stacks = {base: 2}
	attacker.runes.assign([last])
	var direct: int = game.calc_damage(attacker, target, false)
	var hp := target.hp
	game._resolve_strike(attacker, target, false, false)
	_expect(game.last_reaction == reaction, reaction + ": nome da reação incorreto")
	return hp - target.hp - direct


func _magma(extras: bool) -> void:
	_setup(extras)
	_expect(_trigger("fogo", "terra", "Magma") == 90, "Magma: dano de Fogo")
	_expect(target.effective_defense() == 70, "Magma: DEF inicial")
	await game.end_turn()
	await game.end_turn()
	_expect(target.effective_defense() == (70 if extras else 100), "Magma: DEF após o primeiro turno, extras=%s" % extras)
	await game.end_turn()
	await game.end_turn()
	_expect(target.effective_defense() == 100, "Magma: DEF após o segundo turno")


func _incendio(extras: bool) -> void:
	_setup(extras)
	right.hp = 40
	var diamonds: int = game.diamonds[0]
	_expect(_trigger("fogo", "vento", "Incêndio") == 90, "Incêndio: dano de Fogo")
	_expect(target.effective_spd() == 70, "Incêndio: Vento no alvo")
	_expect(left.hp == (555 if extras else 600), "Incêndio: dano em vizinho ignora DEF, extras=%s" % extras)
	_expect((right not in game.units) == extras, "Incêndio: morte de vizinho, extras=%s" % extras)
	_expect(game.diamonds[0] == diamonds + (GameData.DIAMONDS_PER_WARRIOR if extras else 0),
		"Incêndio: recompensa pela morte, extras=%s" % extras)
	_expect(attacker.xp == (GameData.XP_FOR_WARRIOR if extras else 0), "Incêndio: XP pela morte, extras=%s" % extras)


func _vapor(extras: bool) -> void:
	_setup(extras)
	_expect(_trigger("agua", "fogo", "Vapor") == 90, "Vapor: dano de Fogo")
	_expect(target.effective_atk() == (155 if extras else 170), "Vapor: ATK penalizado, extras=%s" % extras)
	_expect(target.effective_defense() == 85 and target.effective_spd() == 85, "Vapor: efeitos de Água")
	game._resolve_strike(target, attacker, false, false)
	_expect(attacker.hp == (545 if extras else 530), "Vapor: dano do golpe seguinte, extras=%s" % extras)
	await game.end_turn()
	_expect(target.effective_atk() == (155 if extras else 170), "Vapor: penalidade durante o turno, extras=%s" % extras)
	await game.end_turn()
	_expect(target.effective_atk() == 170, "Vapor: ATK após seu turno")


func _glaciacao(extras: bool) -> void:
	_setup(extras)
	_trigger("gelo", "agua", "Glaciação")
	_expect(target.frozen, "Glaciação: congelamento inicial")
	_expect(target.effective_defense() == 85 and target.effective_spd() == 85, "Glaciação: efeitos de Água")
	await game.end_turn()
	await game.end_turn()
	_expect(not target.frozen, "Glaciação: congelamento inicial consome uma ação")
	_trigger("gelo", "gelo", "Prisão de Gelo")
	_expect(target.frozen != extras, "Glaciação: imunidade na rodada seguinte, extras=%s" % extras)
	await game.end_turn()
	await game.end_turn()
	_trigger("gelo", "gelo", "Prisão de Gelo")
	_expect(target.frozen != extras, "Glaciação: imunidade na segunda rodada, extras=%s" % extras)
	await game.end_turn()
	await game.end_turn()
	_trigger("gelo", "gelo", "Prisão de Gelo")
	_expect(target.frozen, "Glaciação: congelamento volta após as duas rodadas")


func _eletrocussao(extras: bool) -> void:
	_setup(extras)
	left.stacks["agua"] = 1
	_expect(_trigger("agua", "raio", "Eletrocussão") == 60, "Eletrocussão: dano de Raio no alvo")
	_expect(left.hp == (540 if extras else 570), "Eletrocussão: choque em vizinho com Água, extras=%s" % extras)
	_expect(right.hp == 570, "Eletrocussão: choque em vizinho sem Água")
	_expect(target.effective_defense() == 85 and target.effective_spd() == 85, "Eletrocussão: efeitos de Água")


func _lama(extras: bool) -> void:
	_setup(extras)
	_trigger("agua", "terra", "Lama")
	_expect(target.effective_defense() == 55, "Lama: DEF combina Terra e Água")
	_expect(target.effective_spd() == (70 if extras else 85), "Lama: SPD combinado, extras=%s" % extras)
	await game.end_turn()
	await game.end_turn()
	_expect(target.effective_defense() == 100 and target.effective_spd() == 100, "Lama: expiração dos debuffs")


func _legacy(extras: bool) -> void:
	_setup(extras)
	left.stacks["agua"] = 1
	_expect(_trigger("fogo", "raio", "Plasma") == 80, "Plasma: dano de Fogo e Raio")
	_expect(left.hp == 590 and right.hp == 590, "Plasma: choque de 1 nos dois vizinhos")
	_expect(_trigger("fogo", "gelo", "Choque Térmico") == 60, "Choque Térmico: dano de Fogo")
	_expect(target.frozen, "Choque Térmico: congelamento")
	await game.end_turn()
	await game.end_turn()
	_trigger("gelo", "gelo", "Prisão de Gelo")
	_expect(target.frozen, "Prisão de Gelo após Choque Térmico: congelamento ainda disponível")
	_expect(_trigger("fogo", "fogo", "Inferno") == 90, "Inferno: dano de Fogo")
	_expect(_trigger("terra", "terra", "Terremoto") == 0 and target.effective_defense() == 70, "Terremoto: DEF")
	await game.end_turn()
	await game.end_turn()
	_expect(target.effective_defense() == 100, "Terremoto: DEF após um turno")


func _preview_pair(pair: Array, extras: bool) -> void:
	_setup(extras)
	var name: String = pair[2]
	game.round_num = 5
	target.stacks = {pair[0]: 2}
	attacker.runes.assign([pair[1]])
	left.stacks["agua"] = 1
	right.hp = 20
	var preview: Dictionary = game.preview(attacker, target)
	_expect(left.hp == 600 and right.hp == 20 and target.hp == 600 and target.elemental_debuffs.is_empty(),
		name + ": prévia alterou o estado real")
	game.engage(attacker, target)
	_expect(name in preview["reactions"] and game.last_reaction == name, name + ": reação na prévia")
	_expect(preview["first_dmg"] == 600 - target.hp and preview["second_dmg"] == 600 - attacker.hp,
		name + ": dano da prévia divergiu da execução")
	_expect(preview["second_dies"] == not target.is_alive() and preview["defender_frozen"] == target.frozen,
		name + ": queda ou congelamento na prévia")
	_expect(preview["defender_elemental_debuffs"] == target.elemental_debuffs and
		preview["defender_debuff_power"] == target.debuff_power and
		preview["defender_freeze_immune_through_round"] == target.freeze_immune_through_round,
		name + ": estados na prévia")
	if extras and name in ["Incêndio", "Eletrocussão"]:
		var neighbors: Dictionary = preview.get("neighbor_damage", {})
		_expect(neighbors.get(left, 0) == 600 - left.hp and neighbors.get(right, 0) == 20 - right.hp and
			right not in game.units, name + ": dano e queda dos vizinhos na prévia")


func _preview_after_immunity(extras: bool) -> void:
	_setup(extras)
	game.round_num = 4
	_trigger("gelo", "agua", "Glaciação")
	await game.end_turn()
	await game.end_turn()
	target.stacks = {"gelo": 2}
	attacker.runes.assign(["gelo"])
	var preview: Dictionary = game.preview(attacker, target)
	game.engage(attacker, target)
	_expect(preview["defender_frozen"] == target.frozen and target.frozen != extras,
		"Prisão de Gelo após Glaciação: prévia=%s execução=%s extras=%s, rodada %d" %
		[preview["defender_frozen"], target.frozen, extras, game.round_num])


func _preview_extra_splash(stored: String, rune: String, reaction: String, neighbor_damage: int) -> void:
	_setup(true)
	var survivor := _warrior(0, 0)
	var fallen := _warrior(0, 2)
	fallen.hp = 40
	if reaction == "Eletrocussão":
		fallen.stacks["agua"] = 1
	game.units.append_array([survivor, fallen])
	attacker.stacks[stored] = 1
	target.runes.assign([rune])
	target.counter_chance = 25
	game.selected = attacker
	game.preview_target = target
	var preview: Dictionary = game.preview(attacker, target)
	var line: String = game.band_lines()[1]
	_expect(reaction not in preview["reactions"] and not preview.has("neighbor_damage"),
		reaction + ": vizinhos só são atingidos no contra-ataque extra")
	_expect(survivor.hp == 600 and fallen.hp == 40, reaction + ": faixa alterou o duelo")
	var extras: Array = preview["critical_outcomes"].filter(func(outcome): return outcome.get("extra_counter", false))
	_expect(extras.size() == 1, reaction + ": esperava um resultado com contra-ataque extra")
	if extras.size() != 1:
		return
	var damage: Dictionary = extras[0].get("neighbor_damage", {})
	_expect(extras[0]["extra_reaction"] == reaction and damage.get(survivor) == neighbor_damage
		and damage.get(fallen) == 40, reaction + ": dano previsto no contra-ataque extra")
	var extra_start := line.find("Contra-ataque extra (25%)")
	_expect(extra_start >= 0 and line.substr(extra_start).contains("%s −%d" % [game.who(survivor), neighbor_damage])
		and line.substr(extra_start).contains("%s −40 (pode cair)" % game.who(fallen)),
		reaction + ": falta mostrar dano e queda condicional de vizinhos na faixa")
	target.counter_chance = 100
	game.engage(attacker, target)
	_expect(game.last_reaction == reaction and damage.get(survivor) == 600 - survivor.hp
		and damage.get(fallen) == 40 - fallen.hp and fallen not in game.units,
		reaction + ": o contra-ataque extra divergiu da execução")


func _preview_splash_before_extra() -> void:
	_setup(true)
	var survivor := _warrior(0, 0)
	var fallen := _warrior(0, 2)
	survivor.stacks["agua"] = 1
	fallen.hp = 25
	game.units.append_array([survivor, fallen])
	attacker.stacks["raio"] = 2
	target.runes.assign(["raio", "agua"])
	target.counter_chance = 25
	game.selected = attacker
	game.preview_target = target
	var line: String = game.band_lines()[1]
	var extra_start := line.find("Contra-ataque extra (25%)")
	_expect(extra_start >= 0, "Tempestade e Eletrocussão: faltou a linha do golpe extra")
	if extra_start < 0:
		return
	var normal_line := line.left(extra_start)
	var extra_line := line.substr(extra_start)
	_expect(normal_line.contains("Tempestade") and normal_line.contains("%s −30" % game.who(survivor))
		and normal_line.contains("%s −25 (cai!)" % game.who(fallen)),
		"Tempestade: os danos e a queda certa devem aparecer no revide normal")
	_expect(extra_line.contains("Eletrocussão") and extra_line.contains("%s −60" % game.who(survivor))
		and not extra_line.contains(game.who(fallen)),
		"Eletrocussão: o extra deve mostrar só os 60 adicionais e omitir a queda já certa")
	target.counter_chance = 100
	game.engage(attacker, target)
	_expect(game.last_reaction == "Eletrocussão" and survivor.hp == 510 and fallen not in game.units,
		"Tempestade e Eletrocussão: dano total ou queda divergiu no golpe real")


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
