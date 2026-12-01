extends SceneTree
## Passivas das classes: Escudo vizinho, Execução, Fúria, Arcano e Prece.
## A prévia, o golpe e a IA usam as mesmas funções, então a prévia não pode mentir.

const DUEL_PATH := "res://scenes/game.tscn"

var failures: Array[String] = []
var game


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(6)
	game = (load(DUEL_PATH) as PackedScene).instantiate()
	game.ai_controls.assign([false, false])
	game.delay_scale = 0.0
	root.add_child(game)
	await process_frame

	_test_guard()
	_test_execute()
	_test_fury()
	_test_matchups()
	_test_mage()
	_test_prayer()

	game.free()
	if failures.is_empty():
		print("Passivas passou.")
		quit(0)
	else:
		for f in failures:
			push_error("Passivas falhou: " + f)
		quit(1)


## Limpa o tabuleiro e deixa só os campeões, para cada caso montar suas unidades.
func _reset() -> void:
	var champs: Array[Unit] = [game.champion_of(0), game.champion_of(1)]
	game.units.clear()
	game.units.append_array(champs)
	game.fury_active.assign([false, false])


func _w(team: int, slot: int, class_id: String) -> Unit:
	var u := Unit.make_warrior(team, slot, class_id)
	u.runes.clear()
	u.critical_chance = 0
	game.units.append(u)
	return u


func _test_guard() -> void:
	_reset()
	var left := _w(0, 0, "berserker")
	var guard := _w(0, 1, "guardiao")
	var right := _w(0, 2, "berserker")
	_expect(game.defense_of(left) == 20, "BER ao lado do GUA: DEF %d, esperava 20" % game.defense_of(left))
	_expect(game.defense_of(guard) == 40, "GUA ganhou o próprio bônus: DEF %d" % game.defense_of(guard))
	var guard2 := _w(0, 3, "guardiao")
	_expect(game.defense_of(right) == 20, "BER entre dois GUA: DEF %d, esperava 20 (não soma)" % game.defense_of(right))
	_expect(game.defense_of(guard2) == 40, "GUA ao lado de GUA: DEF %d, esperava 40" % game.defense_of(guard2))
	var enemy := _w(1, 1, "berserker")
	_expect(game.defense_of(enemy) == 10, "inimigo ganhou o escudo do Azul: DEF %d" % game.defense_of(enemy))
	game.units.erase(guard)
	game.units.erase(guard2)
	_expect(game.defense_of(right) == 10, "escudo continuou sem Guardião: DEF %d" % game.defense_of(right))


func _test_execute() -> void:
	_reset()
	var asa := _w(0, 0, "assassino")
	var mag := _w(1, 0, "mago")
	_expect(game.calc_damage(asa, mag, false) == 70, "ASA em MAG cheio: %d, esperava 70" % game.calc_damage(asa, mag, false))
	mag.hp = 70
	_expect(game.calc_damage(asa, mag, false) == 90, "ASA em MAG na metade: %d, esperava 90" % game.calc_damage(asa, mag, false))


func _test_fury() -> void:
	_reset()
	var ber := _w(0, 0, "berserker")
	ber.hp = 110
	var asa := _w(1, 0, "assassino")
	var p: Dictionary = game.preview(asa, ber)
	_expect(p["first"] == asa and p["first_dmg"] == 70, "ASA deveria golpear primeiro com 70: %s" % [p])
	_expect(p["second_dmg"] == 100, "revide do BER na prévia: %d, esperava 100 (Fúria)" % p["second_dmg"])
	var asa_hp := asa.hp
	game.engage(asa, ber)
	_expect(ber.hp == 40, "BER deveria ficar com 40, ficou %d" % ber.hp)
	_expect(asa_hp - asa.hp == p["second_dmg"], "ASA perdeu %d, a prévia dizia %d" % [asa_hp - asa.hp, p["second_dmg"]])


## Duelo um contra um, sem runas, alternando quem ataca. Devolve o vencedor.
func _duel(a: Unit, b: Unit) -> Unit:
	var att := a
	var def := b
	for i in 20:
		att.acted = false
		game.engage(att, def)
		if not a.is_alive() or a not in game.units:
			return b
		if not b.is_alive() or b not in game.units:
			return a
		var t := att
		att = def
		def = t
	return null


func _test_matchups() -> void:
	_reset()
	var ber := _w(0, 0, "berserker")
	var asa := _w(1, 0, "assassino")
	_expect(_duel(asa, ber) == ber, "BER deveria vencer o ASA na troca")

	_reset()
	var asa2 := _w(0, 0, "assassino")
	var mag := _w(1, 0, "mago")
	game.engage(asa2, mag)
	asa2.acted = false
	if mag in game.units:
		game.engage(asa2, mag)
	_expect(mag not in game.units, "ASA deveria derrubar o MAG em 2 golpes (vida %d)" % mag.hp)

	_reset()
	var gua := _w(0, 0, "guardiao")
	var ber2 := _w(1, 0, "berserker")
	_expect(game.calc_damage(ber2, gua, false) == 50, "BER em GUA: %d, esperava 50" % game.calc_damage(ber2, gua, false))


func _test_mage() -> void:
	_reset()
	var mag := _w(0, 0, "mago")
	mag.equip_rune("fogo")
	var gua := _w(1, 0, "guardiao")
	# Barra de 3: o 1º golpe põe 2 stacks; o 2º enche (Inferno) e o stack que sobra começa a barra nova.
	var before := gua.hp
	game._hit(mag, gua, game._effective_attack(mag, gua))
	_expect(before - gua.hp == 10 and gua.get_stacks("fogo") == 2, "1º golpe do MAG com fogo: -%d, barra %s" % [before - gua.hp, gua.stacks])
	before = gua.hp
	game._hit(mag, gua, game._effective_attack(mag, gua))
	var inferno := roundi(GameData.BURN_DAMAGE * GameData.REACTION_POWER)
	_expect(before - gua.hp == 10 + inferno, "2º golpe tirou %d, esperava %d (10 + Inferno %d)" % [before - gua.hp, 10 + inferno, inferno])
	_expect(gua.get_stacks("fogo") == 1, "barra depois do Inferno: %s" % [gua.stacks])

	_reset()
	var mag2 := _w(0, 0, "mago")
	mag2.equip_rune("gelo")
	var gua2 := _w(1, 0, "guardiao")
	game._hit(mag2, gua2, game._effective_attack(mag2, gua2))
	_expect(gua2.get_stacks("gelo") == 2 and not gua2.frozen, "1º golpe de gelo: %d stacks, congelado %s" % [gua2.get_stacks("gelo"), gua2.frozen])
	game._hit(mag2, gua2, game._effective_attack(mag2, gua2))
	_expect(gua2.frozen and gua2.get_stacks("gelo") == 1, "2º golpe de gelo: congelado %s, barra %s" % [gua2.frozen, gua2.stacks])
	# Golpear o congelado continua enchendo a barra, sem erro, e ele segue congelado.
	game._hit(mag2, gua2, game._effective_attack(mag2, gua2))
	_expect(gua2.frozen and _total(gua2) < GameData.REACTION_BAR, "golpe no congelado: barra %s" % [gua2.stacks])


func _total(u: Unit) -> int:
	var t := 0
	for e: String in u.stacks:
		t += int(u.stacks[e])
	return t


func _test_prayer() -> void:
	_reset()
	var cur := _w(0, 0, "curandeiro")
	var ber := _w(0, 1, "berserker")
	ber.hp = 100
	game._turn_start_effects(0)
	_expect(ber.hp == 130, "Prece: BER com %d, esperava 130" % ber.hp)
	_expect(cur.hp == cur.max_hp, "Curandeiro perdeu vida")

	ber.hp = ber.max_hp
	for u: Unit in game.units_of(0):
		u.hp = u.max_hp
	var popups_before: int = game.field.popups.size()
	game._turn_start_effects(0)
	var new_heals := 0
	for i in range(popups_before, game.field.popups.size()):
		if str(game.field.popups[i]["text"]) == "+%d" % GameData.PRAYER_HEAL:
			new_heals += 1
	_expect(new_heals == 0, "Prece curou alguém de vida cheia (%d avisos)" % new_heals)


func _expect(cond: bool, message: String) -> void:
	if not cond:
		failures.append(message)
