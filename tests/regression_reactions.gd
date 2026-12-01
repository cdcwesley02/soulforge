extends SceneTree
## Reações elementais: barra de 3 stacks por unidade. Quando enche, explode:
## 3 iguais → explosão do elemento; 2+1 → reação com nome; 1+1+1 → Ruptura Elemental.
## Fogo derrete o Gelo da barra (vira Água). A prévia avisa quando o golpe vai explodir.

const DUEL_PATH := "res://scenes/game.tscn"

var failures: Array[String] = []
var game


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(9)
	game = (load(DUEL_PATH) as PackedScene).instantiate()
	game.delay_scale = 0.0
	root.add_child(game)
	game.ai_controls.assign([false, false])
	await process_frame
	var s := GameData.STAT_SCALE

	_expect(GameData.REACTION_BAR == 3, "barra de %d, esperava 3" % GameData.REACTION_BAR)
	_expect(GameData.RUNES.has("agua") and GameData.RUNES["agua"]["category"] == "elemental", "runa de Água ausente")

	# Transformação: Fogo numa barra com Gelo derrete o gelo.
	var t := _target()
	_stack(t, ["gelo", "fogo"])
	_expect(t.get_stacks("agua") == 1 and t.get_stacks("gelo") == 0 and t.get_stacks("fogo") == 1,
			"gelo não virou água: %s" % [t.stacks])

	# Explosão pura: 3 Trevas = Eclipse, −ATK × 1,5, e a barra esvazia.
	t = _target()
	_stack(t, ["trevas", "trevas", "trevas"])
	_expect(_last() == "Eclipse", "3 trevas: %s" % _last())
	_expect(t.stacks.is_empty(), "barra não esvaziou: %s" % [t.stacks])
	_expect(t.effective_atk() == t.atk - 3 * s, "Eclipse tirou %d de ATK, esperava %d" % [t.atk - t.effective_atk(), 3 * s])

	# Par 2+1: Terra + Veneno = Pântano, cada elemento com força proporcional (2/3 e 1/3 de 1,5).
	t = _target()
	_stack(t, ["terra", "terra", "veneno"])
	_expect(_last() == "Pântano", "terra+terra+veneno: %s" % _last())
	_expect(t.effective_defense() == t.defense - 2 * s, "Pântano tirou %d de DEF, esperava %d" % [t.defense - t.effective_defense(), 2 * s])
	_expect(t.poison_rounds == GameData.POISON_ROUNDS and t.poison_damage == 1 * s, "veneno do Pântano: %d rodadas de %d" % [t.poison_rounds, t.poison_damage])

	# Par ★: Gelo + Gelo + Água = Glaciação, os dois efeitos inteiros (congela).
	t = _target()
	_stack(t, ["gelo", "gelo", "agua"])
	_expect(_last() == "Glaciação" and t.frozen, "Glaciação: %s, congelado %s" % [_last(), t.frozen])

	# Derreter e explodir no mesmo golpe: Gelo, Gelo, Fogo = 2 Água + Fogo = Vapor (★).
	t = _target()
	var hp := t.hp
	_stack(t, ["gelo", "gelo", "fogo"])
	_expect(_last() == "Vapor", "gelo+gelo+fogo: %s" % _last())
	_expect(hp - t.hp == roundi(GameData.BURN_DAMAGE * 1.5), "Vapor tirou %d, esperava %d" % [hp - t.hp, roundi(GameData.BURN_DAMAGE * 1.5)])

	# Mistura: Ruptura Elemental, dano que ignora DEF.
	t = _target()
	hp = t.hp
	_stack(t, ["fogo", "raio", "veneno"])
	_expect(_last() == GameData.DEFAULT_REACTION, "mistura: %s" % _last())
	_expect(hp - t.hp == GameData.RUPTURE_PER_ELEMENT * 3, "Ruptura tirou %d" % (hp - t.hp))

	# Mago: 2 stacks por golpe; o que sobra depois da explosão começa a barra nova.
	t = _target()
	var mage := Unit.make_warrior(0, 3, "mago")
	mage.runes.assign(["trevas"])
	game.units.append(mage)
	game._hit(mage, t, game._effective_attack(mage, t))
	_expect(t.get_stacks("trevas") == 2, "1º golpe do Mago: %s" % [t.stacks])
	game._hit(mage, t, game._effective_attack(mage, t))
	_expect(_last() == "Eclipse" and t.get_stacks("trevas") == 1, "2º golpe do Mago: %s, barra %s" % [_last(), t.stacks])

	# Luz pura cura o aliado mais ferido de quem ativou.
	t = _target()
	var att := _attacker()
	var hurt: Unit = game.champion_of(0)
	hurt.hp = hurt.max_hp - 200
	_stack(t, ["luz", "luz", "luz"])
	_expect(hurt.hp == hurt.max_hp - 200 + roundi(GameData.BLESSING_HEAL * 1.5), "Julgamento curou até %d" % hurt.hp)

	# Prévia: avisa quando o golpe enche a barra.
	t = _target()
	att = _attacker()
	att.runes.assign(["fogo"])
	_stack(t, ["fogo", "fogo"])
	_expect(game.predict_reaction(att, t) == "Inferno", "previsão: \"%s\"" % game.predict_reaction(att, t))
	game.current_team = 0
	game.selected = att
	game.preview_target = t
	_expect(game.band_lines()[1].contains("Inferno"), "prévia sem a reação: %s" % game.band_lines()[1])
	t.stacks.clear()
	_expect(game.predict_reaction(att, t) == "", "previu reação com a barra vazia")

	# O saquinho sorteia a Água.
	var seen := false
	for i in 300:
		game.draws[0] = 1
		game.rune_options[0].clear()
		game.open_rune_bag(0)
		if "agua" in game.rune_options[0]:
			seen = true
			break
	_expect(seen, "Água nunca saiu do saquinho")

	game.free()
	if failures.is_empty():
		print("Reações passou.")
		quit(0)
	else:
		for f in failures:
			push_error("Reações falhou: " + f)
		quit(1)


func _attacker() -> Unit:
	return game.units_of(0, Unit.Kind.WARRIOR)[0]


## Alvo novo e resistente, sem stacks.
func _target() -> Unit:
	var t: Unit = game.units_of(1, Unit.Kind.WARRIOR)[1]
	t.max_hp = 99999
	t.hp = 99999
	t.defense = 100   # DEF e ATK altos para as penalidades não esbarrarem no zero
	t.atk = 100
	t.stacks.clear()
	t.elemental_debuffs.clear()
	t.debuff_power.clear()
	t.frozen = false
	t.poison_rounds = 0
	t.poison_damage = GameData.POISON_DAMAGE
	return t


func _stack(t: Unit, elements: Array) -> void:
	for e: String in elements:
		game._apply_stack(_attacker(), t, e)


func _last() -> String:
	return game.last_reaction


func _expect(cond: bool, message: String) -> void:
	if not cond:
		failures.append(message)
