extends Control
## Soul Forge: duelo tático por turnos.
## Guerreiros atacam no próprio turno, campeões usam habilidades e peões
## atacam automaticamente ao fim do turno. Vence quem derrotar o campeão adversário.

const TEAM_NAMES: Array[String] = ["Azul", "Vermelho"]
const STAT_NAMES := {"atk": "ATK", "def": "DEF", "spd": "SPD", "hp": "Vida"}
const AI_DELAY := 0.6
const PAWN_DELAY := 0.25
const MAX_STORED_DRAWS := 3
const COUNTER_RUNE_MULT := 1.5

# --- Estado ---
var units: Array[Unit] = []
var warrior_respawns: Dictionary[Unit, int] = {}
var current_team := 0
var turns_started: Array[int] = [0, 0]
var selected: Unit = null            # unidade sua escolhida para agir
var preview_target: Unit = null      # inimigo escolhido; toque de novo confirma
var shop_target: Unit = null         # quem recebe runas e power-ups
var gold: Array[int] = [GameData.START_GOLD, GameData.START_GOLD + GameData.SECOND_TEAM_BONUS_GOLD]
var diamonds: Array[int] = [GameData.START_DIAMONDS, GameData.START_DIAMONDS + GameData.SECOND_TEAM_BONUS_DIAMONDS]
var draws: Array[int] = [0, GameData.SECOND_TEAM_BONUS_DRAW]
var hand: Array = [[], []]           # runas puxadas e ainda não equipadas, por time
var choices: Array = [[], []]        # 3 opções de power-up do baú aberto, aguardando escolha
var chests_opened: Array[int] = [0, 0]
var fury_active: Array[bool] = [false, false]
var frozen_this_turn: Array[Unit] = []
var round_num := 0
var winner := -1
var busy := false                    # IA jogando ou peões atacando
var ai_controls: Array[bool] = [false, true]
var delay_scale := 1.0               # testes automatizados usam 0

# --- UI ---
var field: Battlefield
var top_label: Label
var bottom_label: Label
var turn_label: Label
var info_label: Label
var log_label: Label
var ability_btn: Button
var shop_btn: Button
var end_btn: Button
var shop_panel: Control
var shop_resources: Label
var shop_target_label: Label
var chest_header: Label
var draw_btn: Button
var hand_btns: Array[Button] = []
var chest_btns: Array[Button] = []
var choice_header: Label
var choice_btns: Array[Button] = []
var shop_result: Label
var overlay: Control
var overlay_label: Label
var log_lines: Array[String] = []


func _ready() -> void:
	ai_controls = [false, GameConfig.vs_ai]
	theme = GameConfig.make_theme()
	_build_ui()
	_setup_teams()
	_add_log("O duelo começou!")
	_start_turn.call_deferred(0)


func _setup_teams() -> void:
	var champs: Array[String] = [GameConfig.champions[0], GameConfig.champions[1]]
	for team in 2:
		units.append(Unit.make_champion(team, champs[team]))
		for slot in 6:
			units.append(Unit.make_warrior(team, slot))
		@warning_ignore("integer_division")
		var first := (GameData.MAX_PAWNS - GameData.START_PAWNS) / 2
		for i in GameData.START_PAWNS:
			units.append(Unit.make_pawn(team, first + i))


# =========================================================
# Consultas
# =========================================================

func champion_of(team: int) -> Unit:
	for u in units:
		if u.team == team and u.kind == Unit.Kind.CHAMPION:
			return u
	return null


func units_of(team: int, kind: int = -1) -> Array[Unit]:
	var result: Array[Unit] = []
	for u in units:
		if u.team == team and (kind < 0 or u.kind == kind):
			result.append(u)
	return result


## Guerreiros que ainda podem atacar neste turno.
func ready_units(team: int) -> Array[Unit]:
	var result: Array[Unit] = []
	for u in units:
		if u.team == team and u.kind == Unit.Kind.WARRIOR and not u.acted:
			result.append(u)
	return result


## Alvos que o time pode atacar. Peões e guerreiros sempre; o campeão só
## fica exposto quando restam poucos guerreiros protegendo-o.
func valid_targets(team: int) -> Array[Unit]:
	var enemy := 1 - team
	var result: Array[Unit] = []
	result.append_array(units_of(enemy, Unit.Kind.PAWN))
	var warriors := units_of(enemy, Unit.Kind.WARRIOR)
	result.append_array(warriors)
	if warriors.size() <= GameData.CHAMPION_GUARD:
		var champ := champion_of(enemy)
		if champ != null:
			result.append(champ)
	return result


func highlighted_targets() -> Array:
	if selected == null or selected.acted or busy or not _is_human(current_team):
		return []
	return valid_targets(current_team)


func _is_human(team: int) -> bool:
	return not ai_controls[team]


func _can_act_now() -> bool:
	return winner < 0 and not busy and _is_human(current_team)


## Nome curto da unidade com o time, para o registro: "G4 Azul", "Ares Vermelho".
func who(u: Unit) -> String:
	return "%s %s" % [u.short_label(), TEAM_NAMES[u.team]]


func rune_desc(id: String) -> String:
	var r: Dictionary = GameData.RUNES[id]
	if r["category"] == "elemental":
		var e: Dictionary = GameData.ELEMENTS[id]
		return "%d stacks → %s" % [e["threshold"], e["effect"]]
	return r["desc"]


# =========================================================
# Confronto (estilo Wesnoth)
# =========================================================

## Dano que src causaria em dst com um golpe (sem aplicar).
func calc_damage(src: Unit, dst: Unit, counter: bool) -> int:
	var power := _effective_attack(src)
	if counter and src.has_rune("contra"):
		power = int(power * COUNTER_RUNE_MULT)
	var def_value := dst.effective_defense()
	if src.has_rune("penetracao"):
		@warning_ignore("integer_division")
		def_value = def_value / 2
	return maxi(GameData.MIN_DAMAGE, power - def_value)


func _effective_attack(u: Unit) -> int:
	if u.kind == Unit.Kind.WARRIOR and fury_active[u.team]:
		return u.effective_atk() + GameData.ARES_FURY_ATK
	return u.effective_atk()


## Campeões e defensores congelados não revidam.
func can_counter(def: Unit) -> bool:
	return def.kind != Unit.Kind.CHAMPION and not def.frozen


## Quem golpeia primeiro: o mais rápido. Empate favorece quem atacou.
## Se o defensor não pode revidar, só o atacante golpeia.
func strikes_first(att: Unit, def: Unit) -> Unit:
	if can_counter(def) and def.effective_spd() > att.effective_spd():
		return def
	return att


func _blocked(u: Unit) -> bool:
	return u.shield_ready and u.has_rune("protecao")


## Prévia do confronto: ordem, dano de cada lado e se alguém cai.
func preview(att: Unit, def: Unit) -> Dictionary:
	var first := strikes_first(att, def)
	var second := def if first == att else att
	var first_dmg := 0 if _blocked(second) else calc_damage(first, second, first == def)
	var second_dies := first_dmg >= second.hp
	var second_can := second == att or can_counter(def)
	var second_strikes := second_can and not second_dies
	var second_dmg := 0
	if second_strikes and not _blocked(first):
		second_dmg = calc_damage(second, first, second == def)
	return {
		"first": first, "second": second,
		"first_dmg": first_dmg, "second_dmg": second_dmg, "second_strikes": second_strikes,
		"second_dies": second_dies, "first_dies": second_strikes and second_dmg >= first.hp,
	}


## Executa o confronto: o mais rápido golpeia; se o outro sobreviver, revida.
func engage(att: Unit, def: Unit) -> void:
	if att.kind == Unit.Kind.CHAMPION:
		return
	att.acted = true
	var first := strikes_first(att, def)
	var second := def if first == att else att
	var order := "%s ataca primeiro" % who(first) if first == att else "%s é mais rápido e golpeia primeiro" % who(first)
	_add_log("%s enfrenta %s — %s" % [who(att), who(def), order])
	_strike(first, second, first == def)
	if winner >= 0:
		return
	if first.is_alive() and second.is_alive() and (second == att or can_counter(def)):
		_strike(second, first, second == def)


func _strike(src: Unit, dst: Unit, counter: bool) -> void:
	var power := _effective_attack(src)
	if counter and src.has_rune("contra"):
		power = int(power * COUNTER_RUNE_MULT)
	_hit(src, dst, power)


## Aplica um golpe. Dano = ATK − DEF (mínimo 1), salvo quando ignora DEF.
func _hit(att: Unit, target: Unit, power: int, ignore_def := false) -> void:
	if target.shield_ready and target.has_rune("protecao"):
		target.shield_ready = false
		field.add_popup(target, "Bloqueou", GameData.RUNES["protecao"]["color"])
		return

	var def_value := target.effective_defense()
	if att.has_rune("penetracao"):
		@warning_ignore("integer_division")
		def_value = def_value / 2
	var dmg := power if ignore_def else maxi(GameData.MIN_DAMAGE, power - def_value)
	target.take_damage(dmg)
	field.add_popup(target, "-%d" % dmg, Color("ff6b6b"))

	if att.has_rune("vampirismo") and att.is_alive():
		@warning_ignore("integer_division")
		var healed := maxi(1, dmg / 2)
		att.heal(healed)
		field.add_popup(att, "+%d" % healed, Color("46c46e"))

	if target.is_alive():
		for element in att.elemental_runes():
			_apply_stack(att, target, element)
			if not target.is_alive() or winner >= 0:
				break

	if not target.is_alive():
		_on_death(target, att, att.team)


## Soma 1 stack do elemento no alvo e ativa o efeito ao chegar no limite.
func _apply_stack(att: Unit, target: Unit, element: String) -> void:
	if element == "gelo" and target.frozen:
		return  # já congelado: espera o turno passar
	var threshold: int = GameData.ELEMENTS[element]["threshold"]
	if target.add_stack(element) < threshold:
		return
	var color: Color = GameData.RUNES[element]["color"]
	var ename: String = GameData.RUNES[element]["name"]
	_add_log("%s: %s ativou em %s!" % [who(att), ename, who(target)])
	if element != "gelo":
		target.clear_stacks(element)
	match element:
		"fogo":
			target.take_damage(GameData.BURN_DAMAGE)
			field.add_popup(target, "Queimou -%d" % GameData.BURN_DAMAGE, color)
		"gelo":
			target.frozen = true
			field.add_popup(target, "Congelado", color)
		"raio":
			target.take_damage(GameData.SHOCK_DAMAGE)
			field.add_popup(target, "Choque -%d" % GameData.SHOCK_DAMAGE, color)
			for n in units.duplicate():
				if n.team == target.team and n.kind == target.kind and absi(n.slot - target.slot) == 1:
					n.take_damage(GameData.SHOCK_SPLASH_DAMAGE)
					field.add_popup(n, "-%d" % GameData.SHOCK_SPLASH_DAMAGE, color)
					if not n.is_alive():
						_on_death(n, att, att.team)
		"veneno":
			target.poison_rounds = GameData.POISON_ROUNDS
			field.add_popup(target, "Envenenado", color)
		"terra", "vento", "trevas":
			target.elemental_debuffs[element] = turns_started[target.team] + 1
			var stat: String = {"terra": "DEF", "vento": "SPD", "trevas": "ATK"}[element]
			field.add_popup(target, "−%d %s" % [GameData.ELEMENTAL_STAT_PENALTY, stat], color)
		"luz":
			var best: Unit = null
			for a in units_of(att.team):
				if best == null or (a.max_hp - a.hp) > (best.max_hp - best.hp):
					best = a
			if best != null:
				best.heal(GameData.BLESSING_HEAL)
				field.add_popup(best, "+%d" % GameData.BLESSING_HEAL, color)


func _on_death(u: Unit, killer: Unit, killer_team: int) -> void:
	if u not in units:
		return
	units.erase(u)
	if u == selected:
		selected = null
	if u == preview_target:
		preview_target = null
	if u == shop_target:
		shop_target = null
	match u.kind:
		Unit.Kind.PAWN:
			gold[killer_team] += GameData.GOLD_PER_PAWN
			_give_xp(killer, GameData.XP_FOR_PAWN)
		Unit.Kind.WARRIOR:
			u.deaths += 1
			warrior_respawns[u] = GameData.WARRIOR_RESPAWN_TURNS + u.deaths - 1
			diamonds[killer_team] += GameData.DIAMONDS_PER_WARRIOR
			_add_log("%s %s caiu (+%d diamante)" % [u.unit_name, TEAM_NAMES[u.team], GameData.DIAMONDS_PER_WARRIOR])
			_give_xp(killer, GameData.XP_FOR_WARRIOR)
		Unit.Kind.CHAMPION:
			_add_log("%s foi derrotado!" % u.unit_name)
			if winner < 0:
				_game_over(killer_team)


func _give_xp(killer: Unit, amount: int) -> void:
	if killer == null or not killer.is_alive() or killer not in units:
		return
	if killer.gain_xp(amount) > 0:
		_add_log("%s subiu para o nível %d (%d slots)" % [who(killer), killer.level, killer.max_slots()])
		field.add_popup(killer, "Nível %d!" % killer.level, Color("ffd23f"))


func use_champion_ability(u: Unit) -> void:
	u.acted = true
	var d: Dictionary = GameData.CHAMPIONS[u.champion_id]
	u.ability_cooldown = d["cooldown"]
	_add_log("%s usou %s!" % [u.unit_name, d["ability"]])
	match u.champion_id:
		"ares":
			fury_active[u.team] = true
			for w in units_of(u.team, Unit.Kind.WARRIOR):
				field.add_popup(w, "+%d ATK" % GameData.ARES_FURY_ATK, Color("ffd23f"))
		"fenix":
			for a in units_of(u.team):
				a.heal(GameData.PHOENIX_HEAL)
				field.add_popup(a, "+%d" % GameData.PHOENIX_HEAL, Color("46c46e"))
		"merlin":
			var hits: Array[Unit] = units_of(1 - u.team, Unit.Kind.PAWN)
			hits.append_array(units_of(1 - u.team, Unit.Kind.WARRIOR))
			for e in hits:
				if e in units:
					_hit(u, e, GameData.MERLIN_DAMAGE, true)


# =========================================================
# Fluxo de turnos
# =========================================================

func _start_turn(team: int) -> void:
	if winner >= 0:
		return
	current_team = team
	turns_started[team] += 1
	chests_opened[team] = 0
	if team == 1 and round_num == 1:
		for warrior in units_of(team, Unit.Kind.WARRIOR):
			warrior.heal(GameData.SECOND_TEAM_OPENING_HEAL)
		_add_log("Guerreiros do Vermelho recuperam até %d PV no primeiro turno." % GameData.SECOND_TEAM_OPENING_HEAL)
	if team == 0:
		round_num += 1
	draws[team] = mini(MAX_STORED_DRAWS, draws[team] + GameData.RUNE_DRAWS_PER_ROUND)
	if round_num > 1 and (round_num - 1) % GameData.PAWN_SUMMON_INTERVAL == 0:
		_summon_pawns(team, GameData.PAWNS_PER_SUMMON)
	_revive_warriors(team)
	_turn_start_effects(team)
	if winner >= 0:
		return

	frozen_this_turn.clear()
	for u in units_of(team):
		u.acted = false
		if u.frozen:
			u.acted = true  # congelado perde a ação deste turno
			frozen_this_turn.append(u)
			if u.kind != Unit.Kind.PAWN:
				_add_log("%s está congelado e perde a vez" % who(u))
	selected = null
	preview_target = null
	shop_target = null
	_add_log("— Rodada %d · turno do %s —" % [round_num, TEAM_NAMES[team]])
	_update_ui()
	if not _is_human(team):
		_ai_turn()


func _revive_warriors(team: int) -> void:
	for warrior in warrior_respawns.keys():
		if warrior.team != team:
			continue
		warrior_respawns[warrior] -= 1
		if warrior_respawns[warrior] == 0:
			warrior_respawns.erase(warrior)
			warrior.revive()
			units.append(warrior)
			_add_log("%s %s renasceu na Forja." % [warrior.unit_name, TEAM_NAMES[team]])
			field.add_popup(warrior, "Renasceu", Color("46c46e"))


## Início do turno do time: recarga, escudo de Proteção, regeneração e veneno.
func _turn_start_effects(team: int) -> void:
	for u in units_of(team):
		if round_num > 1:
			u.ability_cooldown = maxi(0, u.ability_cooldown - 1)
		if u.has_rune("protecao"):
			u.shield_ready = true
		if u.has_rune("regeneracao") and u.hp < u.max_hp:
			u.heal(GameData.REGEN_HEAL)
			field.add_popup(u, "+%d" % GameData.REGEN_HEAL, Color("46c46e"))
		if u.poison_rounds > 0:
			u.poison_rounds -= 1
			u.take_damage(GameData.POISON_DAMAGE)
			field.add_popup(u, "-%d" % GameData.POISON_DAMAGE, GameData.RUNES["veneno"]["color"])
			if not u.is_alive():
				_on_death(u, null, 1 - u.team)


func end_turn() -> void:
	if winner >= 0:
		return
	selected = null
	preview_target = null
	shop_panel.visible = false
	fury_active[current_team] = false
	await _pawn_phase(current_team)
	if not is_inside_tree() or winner >= 0:
		return
	for u in frozen_this_turn:
		u.frozen = false
		u.clear_stacks("gelo")  # o acúmulo reinicia depois do turno congelado
	frozen_this_turn.clear()
	for u in units_of(current_team):
		for element in u.elemental_debuffs.keys():
			if u.elemental_debuffs[element] <= turns_started[current_team]:
				u.elemental_debuffs.erase(element)
	_start_turn(1 - current_team)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds * delay_scale).timeout


## Peões do time atacam sozinhos alvos inimigos aleatórios (sem revide).
func _pawn_phase(team: int) -> void:
	busy = true
	_update_ui()
	for p in units_of(team, Unit.Kind.PAWN):
		if winner >= 0 or not is_inside_tree():
			break
		if p not in units or p in frozen_this_turn:
			continue
		var targets := valid_targets(team)
		if targets.is_empty():
			break
		_hit(p, targets.pick_random(), p.effective_atk())
		_update_ui()
		await _wait(PAWN_DELAY)
	busy = false


func _summon_pawns(team: int, amount: int) -> void:
	var used := {}
	for p in units_of(team, Unit.Kind.PAWN):
		used[p.slot] = true
	var added := 0
	for slot in GameData.MAX_PAWNS:
		if added >= amount:
			break
		if not used.has(slot):
			units.append(Unit.make_pawn(team, slot))
			added += 1


# ---------- Saquinho de Runas ----------

## Retira uma runa aleatória do saquinho. O jogador não escolhe qual vem.
func draw_rune(team: int) -> String:
	var team_hand: Array = hand[team]
	if draws[team] <= 0 or team_hand.size() >= GameData.MAX_RUNES_IN_HAND:
		return ""
	draws[team] -= 1
	var id: String = GameData.RUNES.keys().pick_random()
	team_hand.append(id)
	return id


func equip_from_hand(team: int, index: int, target: Unit) -> bool:
	var team_hand: Array = hand[team]
	if index >= team_hand.size() or target == null or target.team != team:
		return false
	var id: String = team_hand[index]
	if not target.can_equip(id):
		return false
	team_hand.remove_at(index)
	target.equip_rune(id)
	_add_log("%s equipou a runa %s" % [who(target), GameData.RUNES[id]["name"]])
	return true


# ---------- Baús de power-up ----------

func can_open_chest(team: int, index: int) -> bool:
	if chests_opened[team] >= GameData.CHESTS_PER_TURN:
		return false
	if not (choices[team] as Array).is_empty():
		return false  # escolha o power-up do baú anterior primeiro
	var c: Dictionary = GameData.CHESTS[index]
	var wallet := gold[team] if c["currency"] == "gold" else diamonds[team]
	return wallet >= c["cost"]


## Sorteia a raridade de uma opção pelos pesos do baú.
func _roll_rarity(weights: Dictionary) -> String:
	var total := 0
	for k: String in weights:
		total += int(weights[k])
	var roll := randi() % total
	for k: String in weights:
		roll -= int(weights[k])
		if roll < 0:
			return k
	return weights.keys()[0]


## Abre um baú: paga o custo e sorteia 3 opções de power-up (atributos diferentes).
## O time precisa escolher uma delas com choose_powerup().
func open_chest(team: int, index: int) -> bool:
	if not can_open_chest(team, index):
		return false
	chests_opened[team] += 1
	var c: Dictionary = GameData.CHESTS[index]
	if c["currency"] == "gold":
		gold[team] -= c["cost"]
	else:
		diamonds[team] -= c["cost"]
	var stats: Array[String] = GameData.CHEST_STATS.duplicate()
	stats.shuffle()
	var options: Array = choices[team]
	for i in GameData.CHEST_OPTIONS:
		var rarity := _roll_rarity(c["weights"])
		var value: int = GameData.RARITIES[rarity]["value"]
		var stat := stats[i % stats.size()]
		if stat == "hp":
			value *= GameData.CHEST_HP_MULT
		options.append({"rarity": rarity, "stat": stat, "value": value})
	_add_log("%s abriu um %s" % [TEAM_NAMES[team], c["name"]])
	return true


func powerup_text(p: Dictionary) -> String:
	return "%s: +%d %s" % [GameData.RARITIES[p["rarity"]]["name"], p["value"], STAT_NAMES[p["stat"]]]


## Campeões não atacam nem revidam: ATK e SPD não teriam efeito neles.
func powerup_useful(p: Dictionary, target: Unit) -> bool:
	return not (target.kind == Unit.Kind.CHAMPION and p["stat"] in ["atk", "spd"])


## Aplica a opção escolhida no alvo e descarta as outras duas.
func choose_powerup(team: int, index: int, target: Unit) -> String:
	var options: Array = choices[team]
	if index >= options.size() or target == null or target.team != team:
		return ""
	var p: Dictionary = options[index]
	if not powerup_useful(p, target):
		return ""
	var value: int = p["value"]
	match p["stat"]:
		"atk":
			target.atk += value
		"def":
			target.defense += value
		"spd":
			target.spd += value
		"hp":
			target.max_hp += value
			target.heal(value)
	options.clear()
	var text := "%s recebeu %s" % [who(target), powerup_text(p)]
	field.add_popup(target, "+%d %s" % [value, STAT_NAMES[p["stat"]]], GameData.RARITIES[p["rarity"]]["color"])
	_add_log(text)
	return text


func _game_over(team: int) -> void:
	winner = team
	selected = null
	preview_target = null
	if ai_controls[1] and not ai_controls[0]:
		overlay_label.text = "VITÓRIA!" if team == 0 else "DERROTA"
	else:
		overlay_label.text = "%s venceu!" % TEAM_NAMES[team]
	overlay.visible = true


# =========================================================
# Entrada do jogador
# =========================================================

## Toque numa unidade: sua → seleciona; inimiga → mostra a prévia; mesma inimiga de novo → ataca.
func _on_unit_pressed(u: Unit) -> void:
	if not _can_act_now():
		return
	if u.team == current_team:
		preview_target = null
		if u.kind != Unit.Kind.PAWN:
			shop_target = u
			selected = u if u.kind == Unit.Kind.WARRIOR and not u.acted else null
			if u.kind == Unit.Kind.WARRIOR and u.acted:
				_add_log("%s já agiu neste turno." % u.short_label())
		_update_ui()
		return
	if selected == null:
		_add_log("Escolha primeiro uma unidade sua que ainda não agiu.")
		_update_ui()
		return
	if u not in valid_targets(current_team):
		preview_target = null
		_add_log("Esse alvo está protegido.")
		_update_ui()
		return
	if preview_target != u:
		preview_target = u
		_update_ui()
		return
	var att := selected
	selected = null
	preview_target = null
	engage(att, u)
	_update_ui()


func _on_ability_pressed() -> void:
	if not _can_act_now():
		return
	var champ := champion_of(current_team)
	if champ != null and not champ.acted and champ.ability_cooldown == 0:
		use_champion_ability(champ)
		_update_ui()


func _on_end_pressed() -> void:
	if _can_act_now():
		end_turn()


func _on_shop_pressed() -> void:
	if _can_act_now():
		shop_result.text = ""
		shop_panel.visible = true
		_update_ui()


func _on_draw_pressed() -> void:
	if not _can_act_now():
		return
	var id := draw_rune(current_team)
	if id != "":
		shop_result.text = "Você tirou a runa %s!" % GameData.RUNES[id]["name"]
	_update_ui()


func _on_equip_pressed(index: int) -> void:
	if _can_act_now() and equip_from_hand(current_team, index, shop_target):
		shop_result.text = "Runa equipada em %s." % shop_target.unit_name
	_update_ui()


func _on_chest_pressed(index: int) -> void:
	if not _can_act_now():
		return
	if open_chest(current_team, index):
		shop_result.text = "Escolha 1 dos 3 power-ups para %s." % (shop_target.unit_name if shop_target != null else "uma unidade")
	_update_ui()


func _on_choice_pressed(index: int) -> void:
	if not _can_act_now():
		return
	var text := choose_powerup(current_team, index, shop_target)
	if text != "":
		shop_result.text = text
	_update_ui()


# =========================================================
# IA
# =========================================================

func _ai_turn() -> void:
	busy = true
	_update_ui()
	await _wait(AI_DELAY)
	if not is_inside_tree() or winner >= 0:
		return
	var team := current_team
	_ai_manage(team)

	# Escolhe, uma por vez, a melhor ação entre todas as unidades que ainda podem agir.
	while winner < 0:
		var best := _ai_best_action(team)
		if best.is_empty():
			break
		var u: Unit = best["unit"]
		selected = u
		preview_target = best.get("target")
		_update_ui()
		await _wait(AI_DELAY)
		if not is_inside_tree() or winner >= 0:
			return
		if best["type"] == "ability":
			use_champion_ability(u)
		else:
			engage(u, best["target"])
		selected = null
		preview_target = null
		_update_ui()
		await _wait(0.3)
		if not is_inside_tree():
			return

	busy = false
	if winner < 0:
		end_turn()


func _ai_best_action(team: int) -> Dictionary:
	var best := {}
	var best_score := -INF
	var champ := champion_of(team)
	if champ != null and not champ.acted and champ.ability_cooldown == 0 and _ai_wants_ability(champ):
		if champ.champion_id == "ares":
			return {"unit": champ, "type": "ability"}
		best_score = 9.0 * GameData.STAT_SCALE
		best = {"unit": champ, "type": "ability"}
	for u in ready_units(team):
		for e in valid_targets(team):
			var s := _ai_score_engage(u, e)
			if s > best_score:
				best_score = s
				best = {"unit": u, "type": "attack", "target": e}
	return best


## Valor do confronto: dano causado − dano sofrido, com bônus por abate.
func _ai_score_engage(att: Unit, def: Unit) -> float:
	var p := preview(att, def)
	var att_first: bool = p["first"] == att
	var dealt: int = p["first_dmg"] if att_first else p["second_dmg"]
	var taken: int = p["second_dmg"] if att_first else p["first_dmg"]
	var kills_def: bool = p["second_dies"] if att_first else p["first_dies"]
	var att_dies: bool = p["first_dies"] if att_first else p["second_dies"]
	var k := float(GameData.STAT_SCALE)  # bônus e penalidades acompanham a escala dos danos
	var score := float(mini(dealt, def.hp)) - float(mini(taken, att.hp)) * 0.8
	if kills_def:
		score += 1000.0 * k if def.kind == Unit.Kind.CHAMPION else (12.0 * k if def.kind == Unit.Kind.WARRIOR else 4.0 * k)
	elif def.kind == Unit.Kind.CHAMPION:
		score += 6.0 * k
	if att_dies:
		score -= 10.0 * k
	if dealt > 0 and not kills_def:
		for element in att.elemental_runes():
			if element == "gelo" and def.frozen:
				continue
			var remaining: int = GameData.ELEMENTS[element]["threshold"] - def.get_stacks(element)
			score += 4.0 * k / maxi(1, remaining)
	return score + randf() * 0.5 * k


## Puxa runas, equipa nos guerreiros mais fortes e abre os baús que puder.
func _ai_manage(team: int) -> void:
	while draw_rune(team) != "":
		pass
	var warriors := units_of(team, Unit.Kind.WARRIOR)
	if warriors.is_empty():
		return
	warriors.sort_custom(func(a: Unit, b: Unit) -> bool: return a.effective_atk() + a.effective_spd() > b.effective_atk() + b.effective_spd())
	var team_hand: Array = hand[team]
	var i := 0
	while i < team_hand.size():
		var equipped := false
		for w in warriors:
			if equip_from_hand(team, i, w):
				equipped = true
				break
		if not equipped:
			i += 1
	# Dá preferência ao baú de diamante quando os dois estiverem disponíveis.
	for index in range(GameData.CHESTS.size() - 1, -1, -1):
		if open_chest(team, index):
			var target: Unit = warriors[randi() % mini(3, warriors.size())]
			choose_powerup(team, _ai_pick_choice(team, target), target)
			break


## Pontua a raridade e considera se SPD muda a ordem contra guerreiros vivos.
func _ai_pick_choice(team: int, target: Unit) -> int:
	var options: Array = choices[team]
	var best := 0
	var best_score := -INF
	for i in options.size():
		var p: Dictionary = options[i]
		var score := float(p["value"])
		match p["stat"]:
			"atk":
				score *= 1.15
			"hp":
				score = score / GameData.CHEST_HP_MULT * (1.2 if target.hp < target.max_hp else 0.9)
			"spd":
				var spd := target.effective_spd()
				var upgraded_spd := target.effective_spd(int(p["value"]))
				for enemy in units_of(1 - team, Unit.Kind.WARRIOR):
					var enemy_spd := enemy.effective_spd()
					if spd <= enemy_spd and upgraded_spd > enemy_spd:
						score += 0.25 * GameData.STAT_SCALE
					elif spd < enemy_spd and upgraded_spd == enemy_spd:
						score += 0.15 * GameData.STAT_SCALE
		score += randf() * 0.3 * GameData.STAT_SCALE
		if score > best_score:
			best_score = score
			best = i
	return best


func _ai_wants_ability(u: Unit) -> bool:
	match u.champion_id:
		"ares":
			return units_of(u.team, Unit.Kind.WARRIOR).size() >= 2
		"fenix":
			var missing := 0
			for a in units_of(u.team):
				missing += a.max_hp - a.hp
			return missing >= GameData.AI_PHOENIX_MIN_MISSING_HP
		"merlin":
			return units_of(1 - u.team, Unit.Kind.PAWN).size() + units_of(1 - u.team, Unit.Kind.WARRIOR).size() >= 4
	return false


# =========================================================
# Interface
# =========================================================

func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("12141c")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 36)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	margin.add_child(vbox)

	var top_row := HBoxContainer.new()
	vbox.add_child(top_row)
	top_label = Label.new()
	top_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_label.add_theme_color_override("font_color", Battlefield.TEAM_COLORS[1])
	top_label.add_theme_font_size_override("font_size", 22)
	top_row.add_child(top_label)
	var menu_btn := Button.new()
	menu_btn.text = "Menu"
	menu_btn.custom_minimum_size = Vector2(110, 56)
	menu_btn.pressed.connect(_go_to_menu)
	top_row.add_child(menu_btn)

	field = Battlefield.new()
	field.game = self
	field.size_flags_vertical = Control.SIZE_EXPAND_FILL
	field.custom_minimum_size = Vector2(0, 500)
	field.unit_pressed.connect(_on_unit_pressed)
	field.resized.connect(field.queue_redraw)
	vbox.add_child(field)

	bottom_label = Label.new()
	bottom_label.add_theme_color_override("font_color", Battlefield.TEAM_COLORS[0])
	bottom_label.add_theme_font_size_override("font_size", 22)
	vbox.add_child(bottom_label)

	turn_label = Label.new()
	turn_label.add_theme_font_size_override("font_size", 22)
	turn_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(turn_label)

	info_label = Label.new()
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_label.custom_minimum_size = Vector2(0, 180)
	info_label.add_theme_font_size_override("font_size", 25)
	vbox.add_child(info_label)

	# A habilidade fica na fileira de botões, fora do tabuleiro, para não cobrir a prévia do confronto.
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	vbox.add_child(row)
	ability_btn = _make_button("Habilidade")
	ability_btn.add_theme_font_size_override("font_size", 17)
	ability_btn.clip_text = false
	ability_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ability_btn.pressed.connect(_on_ability_pressed)
	row.add_child(ability_btn)
	shop_btn = _make_button("Runas e Baús")
	shop_btn.pressed.connect(_on_shop_pressed)
	row.add_child(shop_btn)
	end_btn = _make_button("Encerrar turno")
	end_btn.pressed.connect(_on_end_pressed)
	row.add_child(end_btn)

	log_label = Label.new()
	log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_label.add_theme_font_size_override("font_size", 19)
	log_label.add_theme_color_override("font_color", Color("9aa4b2"))
	log_label.custom_minimum_size = Vector2(0, 52)
	vbox.add_child(log_label)

	_build_shop()
	_build_overlay()


func _make_button(text: String, height := 72) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, height)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 21)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.28))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("2a3546")
	normal.set_corner_radius_all(8)
	normal.content_margin_left = 12
	normal.content_margin_right = 12
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("34435a")
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color("181d26")
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", hover)
	b.add_theme_stylebox_override("disabled", disabled)
	b.clip_text = true
	return b


func _header(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 24)
	l.add_theme_color_override("font_color", Color("ffd23f"))
	return l


func _build_shop() -> void:
	var panel := ColorRect.new()
	panel.color = Color(0.04, 0.05, 0.08, 0.97)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.visible = false
	add_child(panel)
	shop_panel = panel

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	panel.add_child(margin)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	margin.add_child(outer)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)

	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 8)
	scroll.add_child(box)

	var title := Label.new()
	title.text = "Runas e Baús"
	title.add_theme_font_size_override("font_size", 34)
	box.add_child(title)
	shop_resources = Label.new()
	shop_resources.add_theme_font_size_override("font_size", 22)
	box.add_child(shop_resources)
	shop_target_label = Label.new()
	shop_target_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	shop_target_label.add_theme_font_size_override("font_size", 20)
	shop_target_label.add_theme_color_override("font_color", Battlefield.SHOP_COLOR)
	box.add_child(shop_target_label)

	box.add_child(_header("Saquinho de Runas"))
	draw_btn = _make_button("", 60)
	draw_btn.pressed.connect(_on_draw_pressed)
	box.add_child(draw_btn)
	for i in GameData.MAX_RUNES_IN_HAND:
		var b := _make_button("", 60)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 18)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.pressed.connect(_on_equip_pressed.bind(i))
		box.add_child(b)
		hand_btns.append(b)

	chest_header = _header("Baús de power-up")
	box.add_child(chest_header)
	for i in GameData.CHESTS.size():
		var b := _make_button("", 76)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.clip_text = false
		b.add_theme_font_size_override("font_size", 19)
		b.add_theme_color_override("font_color", GameData.CHESTS[i]["color"])
		b.pressed.connect(_on_chest_pressed.bind(i))
		box.add_child(b)
		chest_btns.append(b)

	choice_header = _header("Escolha 1 power-up")
	box.add_child(choice_header)
	for i in GameData.CHEST_OPTIONS:
		var b := _make_button("", 64)
		b.add_theme_font_size_override("font_size", 22)
		b.pressed.connect(_on_choice_pressed.bind(i))
		box.add_child(b)
		choice_btns.append(b)

	shop_result = Label.new()
	shop_result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	shop_result.add_theme_font_size_override("font_size", 22)
	shop_result.add_theme_color_override("font_color", Color("ffd23f"))
	outer.add_child(shop_result)

	var close := _make_button("Voltar ao campo")
	close.pressed.connect(func() -> void: shop_panel.visible = false)
	outer.add_child(close)


func _build_overlay() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.75)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.visible = false
	add_child(dim)
	overlay = dim

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 20)
	box.custom_minimum_size = Vector2(500, 0)
	center.add_child(box)

	overlay_label = Label.new()
	overlay_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay_label.add_theme_font_size_override("font_size", 52)
	box.add_child(overlay_label)
	var again := _make_button("Jogar novamente")
	again.pressed.connect(func() -> void: get_tree().reload_current_scene())
	box.add_child(again)
	var menu := _make_button("Menu principal")
	menu.pressed.connect(_go_to_menu)
	box.add_child(menu)


func _go_to_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/menu.tscn")


func _add_log(text: String) -> void:
	log_lines.append(text)
	while log_lines.size() > 2:
		log_lines.pop_front()
	if log_label != null:
		log_label.text = "\n".join(log_lines)


func _side_text(team: int) -> String:
	var champ := champion_of(team)
	var who := TEAM_NAMES[team]
	if ai_controls[1] and not ai_controls[0]:
		who = "Você" if team == 0 else "IA"
	var champ_txt := champ.unit_name if champ != null else "—"
	return "%s · %s · Ouro %d · Diamantes %d · Peões %d/%d" % [
		who, champ_txt, gold[team], diamonds[team], units_of(team, Unit.Kind.PAWN).size(), GameData.MAX_PAWNS,
	]


func _unit_status(u: Unit) -> String:
	var parts: Array[String] = []
	if u.kind == Unit.Kind.WARRIOR:
		parts.append("Nv %d (XP %d) · Slots %d/%d" % [u.level, u.xp, u.runes.size(), u.max_slots()])
	if not u.runes.is_empty():
		var names: Array[String] = []
		for id in u.runes:
			names.append(GameData.RUNES[id]["name"])
		parts.append("Runas: " + ", ".join(names))
	return "  ·  ".join(parts)


## Textos de turno e de prévia do painel abaixo do tabuleiro.
func band_lines() -> Array[String]:
	var who := TEAM_NAMES[current_team]
	if ai_controls[1] and not ai_controls[0]:
		who = "Seu turno" if current_team == 0 else "Turno da IA"
	else:
		who = "Turno do " + who
	var line1 := "Rodada %d  ·  %s  ·  %d unidade(s) para agir" % [round_num, who, ready_units(current_team).size()]
	var line2 := ""
	if selected != null and preview_target != null:
		var p := preview(selected, preview_target)
		var first: Unit = p["first"]
		var second: Unit = p["second"]
		line2 = "%s (SPD %d) golpeia primeiro: −%d em %s" % [who(first), first.effective_spd(), p["first_dmg"], who(second)]
		if p["second_dies"]:
			line2 += " (cai!)"
		elif p["second_strikes"]:
			line2 += "  ·  revide: −%d em %s" % [p["second_dmg"], who(first)]
			if p["first_dies"]:
				line2 += " (cai!)"
		else:
			line2 += "  ·  sem revide"
	return [line1, line2]


func _update_ui() -> void:
	if top_label == null:
		return
	top_label.text = _side_text(1)
	bottom_label.text = _side_text(0)
	var battle_lines := band_lines()
	turn_label.text = battle_lines[0]
	var can := _can_act_now()

	if winner >= 0:
		info_label.text = "Fim de duelo."
	elif busy and not _is_human(current_team):
		info_label.text = "A IA está jogando..."
		if not battle_lines[1].is_empty():
			info_label.text += "\n" + battle_lines[1]
	elif busy:
		info_label.text = "Peões atacando automaticamente..."
	elif preview_target != null:
		info_label.text = "%s\nToque de novo no alvo para atacar." % battle_lines[1]
	elif selected != null:
		var a := selected
		var status := _unit_status(a)
		info_label.text = "%s  ·  PV %d/%d  ATK %d  DEF %d  SPD %d\n%sToque num inimigo para ver a prévia." % [
			a.unit_name, a.hp, a.max_hp, _effective_attack(a), a.effective_defense(), a.effective_spd(),
			(status + "\n") if status != "" else "",
		]
	else:
		var left := ready_units(current_team).size()
		if left > 0:
			info_label.text = "Escolha um guerreiro para atacar. Restam %d." % left
		else:
			info_label.text = "Nenhum guerreiro disponível. Use a habilidade ou encerre o turno."
		if draws[current_team] > 0 and can:
			info_label.text += "\nVocê tem %d runa(s) para puxar do saquinho." % draws[current_team]

	# Habilidade do campeão de quem joga no aparelho (contra a IA, sempre o seu)
	var my_team := current_team if _is_human(current_team) else 0
	var champ := champion_of(my_team)
	if champ != null:
		var d: Dictionary = GameData.CHAMPIONS[champ.champion_id]
		var cd := champ.ability_cooldown
		ability_btn.text = d["ability"] if cd == 0 else "%s (%d)" % [d["ability"], cd]
		ability_btn.tooltip_text = d["desc"]
		ability_btn.disabled = not can or champ.acted or cd > 0 or my_team != current_team
	else:
		ability_btn.text = "Habilidade"
		ability_btn.disabled = true
	shop_btn.disabled = not can
	shop_btn.text = "Runas e Baús"
	if can and not (choices[current_team] as Array).is_empty():
		shop_btn.text = "Escolher power-up"
	elif can and draws[current_team] > 0:
		shop_btn.text = "Runas e Baús (%d)" % draws[current_team]
	end_btn.disabled = not can

	if shop_panel.visible:
		_update_shop()

	field.queue_redraw()


func _update_shop() -> void:
	var team := current_team
	var can := _can_act_now()
	shop_resources.text = "Ouro %d  ·  Diamantes %d" % [gold[team], diamonds[team]]
	chest_header.text = "Baús de power-up (%d/%d neste turno)" % [chests_opened[team], GameData.CHESTS_PER_TURN]
	var t := shop_target
	if t == null:
		shop_target_label.text = "Volte ao campo e toque numa unidade sua para escolher quem recebe."
	else:
		var slots := "slots %d/%d" % [t.runes.size(), t.max_slots()] if t.kind == Unit.Kind.WARRIOR else "não usa runas"
		shop_target_label.text = "Recebe: %s (%s). Para trocar, volte ao campo e toque em outra unidade sua." % [t.unit_name, slots]

	var team_hand: Array = hand[team]
	draw_btn.text = "Puxar runa (%d disponível)" % draws[team]
	draw_btn.disabled = not can or draws[team] <= 0 or team_hand.size() >= GameData.MAX_RUNES_IN_HAND
	for i in hand_btns.size():
		var b := hand_btns[i]
		if i < team_hand.size():
			var id: String = team_hand[i]
			b.visible = true
			b.text = "Equipar %s — %s" % [GameData.RUNES[id]["name"], rune_desc(id)]
			b.add_theme_color_override("font_color", GameData.RUNES[id]["color"])
			b.disabled = not can or t == null or not t.can_equip(id)
		else:
			b.visible = false

	for i in chest_btns.size():
		var c: Dictionary = GameData.CHESTS[i]
		var currency := "ouro" if c["currency"] == "gold" else ("diamante" if c["cost"] == 1 else "diamantes")
		var rarity_names: Array[String] = []
		for r: String in c["weights"]:
			rarity_names.append("%s %d%%" % [GameData.RARITIES[r]["name"], c["weights"][r]])
		chest_btns[i].text = "%s — %d %s\n%s" % [c["name"], c["cost"], currency, ", ".join(rarity_names)]
		chest_btns[i].disabled = not can or not can_open_chest(team, i)

	var options: Array = choices[team]
	choice_header.visible = not options.is_empty()
	for i in choice_btns.size():
		var b := choice_btns[i]
		b.visible = i < options.size()
		if b.visible:
			var p: Dictionary = options[i]
			var useful := t == null or powerup_useful(p, t)
			b.text = powerup_text(p) if useful else "%s (sem efeito no campeão)" % powerup_text(p)
			b.add_theme_color_override("font_color", GameData.RARITIES[p["rarity"]]["color"])
			b.disabled = not can or t == null or not useful
