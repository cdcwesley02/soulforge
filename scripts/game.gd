extends Control
## Soul Forge: duelo tático por turnos.
## Guerreiros atacam no próprio turno, campeões usam habilidades e peões
## atacam automaticamente ao fim do turno. Vence quem derrotar o campeão adversário.

const TEAM_NAMES: Array[String] = ["Azul", "Vermelho"]
const STAT_NAMES := {"atk": "ATK", "def": "DEF", "spd": "SPD", "hp": "Vida"}
const AI_DELAY := 0.6
const PAWN_DELAY := 0.25
const PAWN_APPROACH := 0.14
const PAWN_STRIKE := 0.08
const PAWN_RETURN := 0.17
const CONFRONTATION_ENTER := 0.24
const CONFRONTATION_LUNGE := 0.13
const CONFRONTATION_RECOVERY := 0.19
const CONFRONTATION_RETURN := 0.21
const MAX_STORED_DRAWS := 3
const COUNTER_RUNE_MULT := 1.5
const END_TURN_COLOR := Color("46c46e")
const ATTACK_LIMIT_NOTICE := "Limite de ataques do turno atingido"

# --- Estado ---
var units: Array[Unit] = []
var warrior_respawns: Dictionary[Unit, int] = {}
var current_team := 0
var first_team := 0                  # quem joga primeiro (vem do draft, em GameConfig)
var turns_started: Array[int] = [0, 0]
var attacks_per_turn := GameData.ATTACKS_PER_TURN
var attacks_used: Array[int] = [0, 0]
var selected: Unit = null            # unidade sua escolhida para agir
var preview_target: Unit = null      # inimigo escolhido; toque de novo confirma
var gold: Array[int] = [GameData.START_GOLD, GameData.START_GOLD]
var diamonds: Array[int] = [GameData.START_DIAMONDS, GameData.START_DIAMONDS]
var draws: Array[int] = [0, 0]
var rune_options: Array = [[], []]   # runas sorteadas no saquinho, aguardando o jogador arrastar uma
var choices: Array = [[], []]        # 3 opções de power-up do baú aberto, aguardando escolha
var chests_opened: Array[int] = [0, 0]
var fury_active: Array[bool] = [false, false]
var frozen_this_turn: Array[Unit] = []
var round_num := 0
var winner := -1
var busy := false                    # IA, peões ou confronto em andamento
var ai_controls: Array[bool] = [false, true]
var delay_scale := 1.0               # testes automatizados usam 0
var star_extras := true              # desligado apenas para testes e medições da referência
var last_reaction := ""              # última reação elemental que explodiu (registro e testes)
var reaction_stats := {"total": 0, "pure": 0, "pair": 0, "special": 0, "default": 0,
		"transform": 0, "damage": 0, "heal": 0, "names": {}}

# --- UI ---
const UI_ICONS := "res://assets/ui/"   # imagens dos círculos (opcionais)
const CIRCLE_SIZE := Vector2(112, 134)  # círculo + legenda embaixo

var field: Battlefield
var hud_turn: Label
var hud_wallet: Label
var ability_btn: RoundButton
var rune_btn: RoundButton
var chest_btn: RoundButton
var end_btn: RoundButton
var info_box: PanelContainer      # prévia do confronto / guerreiro escolhido, na faixa do meio
var info_scroll: ScrollContainer
var info_label: Label
var hint_label: Label             # aviso rápido ("Esse alvo está protegido.")
var hint_tween: Tween
var choice_panel: PanelContainer  # runas sorteadas ou baús, na faixa do meio
var choice_title: Label
var chest_row: HBoxContainer
var chest_btns: Array[Button] = []
var card_row: HBoxContainer
var choice_cards: Array[ChoiceCard] = []
var panel_mode := ""              # "", "runes" ou "chests"
var drag_payload := {}            # carta sendo arrastada ({} quando nenhuma)
var drag_ghost: Panel             # marca colorida que segue o dedo durante o arrasto
var overlay: Control
var overlay_label: Label
var log_lines: Array[String] = []


func _ready() -> void:
	ai_controls = [false, GameConfig.vs_ai]
	theme = GameConfig.make_theme()
	first_team = GameConfig.first_team
	_build_ui()
	_setup_teams()
	_init_economy()
	_add_log("O duelo começou!")
	_start_turn.call_deferred(first_team)


## Quem joga em segundo começa com ouro, diamantes e uma puxada a mais (compensação do D6).
func _init_economy() -> void:
	var second := 1 - first_team
	gold[second] += GameData.SECOND_TEAM_BONUS_GOLD
	diamonds[second] += GameData.SECOND_TEAM_BONUS_DIAMONDS
	draws[second] += GameData.SECOND_TEAM_BONUS_DRAW


func _setup_teams() -> void:
	var champs: Array[String] = [GameConfig.champions[0], GameConfig.champions[1]]
	for team in 2:
		units.append(Unit.make_champion(team, champs[team]))
		for slot in 6:
			units.append(Unit.make_warrior(team, slot, GameConfig.warrior_classes[team][slot]))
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
	if attacks_remaining(team) == 0:
		return result
	for u in units:
		if u.team == team and u.kind == Unit.Kind.WARRIOR and not u.acted:
			result.append(u)
	return result


func attacks_remaining(team: int) -> int:
	return maxi(0, attacks_per_turn - attacks_used[team])


func _can_initiate_attack(u: Unit) -> bool:
	return u != null and u.team == current_team and u.kind == Unit.Kind.WARRIOR \
			and not u.acted and attacks_remaining(current_team) > 0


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
	if not _can_initiate_attack(selected) or busy or not _is_human(current_team):
		return []
	return valid_targets(current_team)


func _is_human(team: int) -> bool:
	return not ai_controls[team]


func _can_act_now() -> bool:
	return winner < 0 and not busy and _is_human(current_team)


## Nome curto da unidade com o time, para o registro: "ASA4 Azul", "Ares Vermelho".
## O espaço não separável impede a quebra de linha entre a unidade e o time (B11).
func who(u: Unit) -> String:
	return "%s %s" % [u.short_label(), TEAM_NAMES[u.team]]


func rune_desc(id: String) -> String:
	var r: Dictionary = GameData.RUNES[id]
	if r["category"] == "elemental":
		return "1 stack por golpe · 3 iguais: %s (%s)" % [GameData.PURE_REACTIONS[id], GameData.ELEMENTS[id]["effect"]]
	return r["desc"]


# =========================================================
# Confronto (estilo Wesnoth)
# =========================================================

## Dano normal de um golpe, com a vida projetada do atacante quando informada.
func calc_damage(src: Unit, dst: Unit, counter: bool, src_hp := -1) -> int:
	return _damage_after_defense(src, dst, _effective_attack(src, dst, src_hp), counter)


func _damage_vs_armor(src: Unit, power: int, armor: int, counter: bool) -> int:
	var damage := maxi(GameData.MIN_DAMAGE, power - armor)
	return int(damage * COUNTER_RUNE_MULT) if counter and src.has_rune("contra") else damage


func _damage_after_defense(src: Unit, dst: Unit, power: int, counter: bool) -> int:
	var armor := defense_of(dst)
	if src.has_rune("penetracao"):
		@warning_ignore("integer_division")
		armor /= 2
	return _damage_vs_armor(src, power, armor, counter)


func _critical_chance(src: Unit, dst: Unit) -> float:
	if src.kind != Unit.Kind.WARRIOR or _blocked(dst):
		return 0.0
	return src.effective_critical_chance() / 100.0


## Chance de o defensor golpear de novo depois da troca (contra-ataque extra).
func _counter_chance(def: Unit) -> float:
	if def.kind != Unit.Kind.WARRIOR or not can_counter(def):
		return 0.0
	return def.effective_counter_chance() / 100.0


static func _critical_damage(src: Unit, damage: int) -> int:
	return roundi(damage * (100 + src.effective_critical_bonus()) / 100.0)


func _preview_hit_damage(src: Unit, dst: Unit, counter: bool, critical: bool, src_hp := -1) -> int:
	if _blocked(dst):
		return 0
	var damage := calc_damage(src, dst, counter, src_hp)
	return _critical_damage(src, damage) if critical else damage


## ATK do golpe: Fúria da Guerra de Ares, Execução do Assassino e Fúria do Berserker.
func _effective_attack(u: Unit, target: Unit = null, u_hp := -1) -> int:
	var power := u.effective_atk()
	if u.kind != Unit.Kind.WARRIOR:
		return power
	if fury_active[u.team]:
		power += GameData.ARES_FURY_ATK
	match u.class_id:
		"assassino":
			if target != null and target.hp * 2 <= target.max_hp:
				power += GameData.EXECUTE_ATK
		"berserker":
			var hp := u.hp if u_hp < 0 else u_hp
			if hp * 2 <= u.max_hp:
				power += GameData.FURY_ATK
	return power


## DEF de quem recebe o golpe, com o Escudo vizinho de um Guardião aliado ao lado.
## Dois Guardiões vizinhos não somam.
func defense_of(u: Unit) -> int:
	var value := u.effective_defense()
	if u.kind != Unit.Kind.WARRIOR:
		return value
	for n in units:
		if n.team == u.team and n.kind == Unit.Kind.WARRIOR and n.class_id == "guardiao" \
				and n.is_alive() and absi(n.slot - u.slot) == 1:
			return value + GameData.GUARD_NEIGHBOR_DEF
	return value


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


## A prévia enumera os resultados possíveis sem sortear o crítico.
func preview(att: Unit, def: Unit) -> Dictionary:
	var outcomes := _combat_outcomes(att, def)
	var result := outcomes[0].duplicate()
	result["critical_outcomes"] = outcomes.slice(1)
	return result


func _combat_outcomes(att: Unit, def: Unit) -> Array[Dictionary]:
	var def_hits := 2 if _counter_chance(def) > 0.0 else 1
	if att.has_rune("vampirismo") or def.has_rune("vampirismo") or (_blocked(att) and def_hits == 2) \
			or predict_reaction(att, def) != "" or predict_reaction(def, att, def_hits) != "":
		return _critical_outcomes(att, def, _preview_with_effects)
	return _critical_outcomes(att, def, _preview_direct)


func _critical_outcomes(att: Unit, def: Unit, resolve: Callable) -> Array[Dictionary]:
	var normal: Dictionary = resolve.call(att, def, false, false)
	var first: Unit = normal["first"]
	var second: Unit = normal["second"]
	var chance_first := _critical_chance(first, second)
	var chance_second := _critical_chance(second, first)
	var outcomes: Array[Dictionary] = []
	_add_second_outcomes(outcomes, normal, att, def, resolve, false, 1.0 - chance_first, chance_second)
	if chance_first > 0.0:
		var critical: Dictionary = resolve.call(att, def, true, false)
		_add_second_outcomes(outcomes, critical, att, def, resolve, true, chance_first, chance_second)
	return _add_extra_counter_outcomes(outcomes, att, def, resolve)


## Contra-ataque extra: em cada resultado em que os dois sobrevivem, o defensor pode golpear
## de novo (chance da classe), com ou sem crítico. Divide a probabilidade do resultado.
func _add_extra_counter_outcomes(outcomes: Array[Dictionary], att: Unit, def: Unit, resolve: Callable) -> Array[Dictionary]:
	var chance := _counter_chance(def)
	if chance <= 0.0:
		return outcomes
	var result: Array[Dictionary] = []
	for o: Dictionary in outcomes:
		if o["first_dies"] or o["second_dies"] or o.get("defender_frozen", false):
			result.append(o)
			continue
		var crit_chance: float = o.get("extra_crit_chance", _critical_chance(def, att))
		var base_prob: float = o["probability"]
		o["probability"] = base_prob * (1.0 - chance)
		result.append(o)
		for crit_extra in ([false, true] if crit_chance > 0.0 else [false]):
			var extra: Dictionary = resolve.call(att, def, o["first_critical"], o["second_critical"], 2 if crit_extra else 1)
			extra["first_critical"] = o["first_critical"]
			extra["second_critical"] = o["second_critical"]
			extra["extra_counter"] = true
			extra["extra_critical"] = crit_extra
			extra["probability"] = base_prob * chance * (crit_chance if crit_extra else 1.0 - crit_chance)
			result.append(extra)
	return result


func _add_second_outcomes(outcomes: Array[Dictionary], first_result: Dictionary, att: Unit,
		def: Unit, resolve: Callable, first_critical: bool, weight: float, chance: float) -> void:
	var second_chance := chance if first_result["second_strikes"] else 0.0
	first_result["first_critical"] = first_critical
	first_result["second_critical"] = false
	first_result["probability"] = weight * (1.0 - second_chance)
	outcomes.append(first_result)
	if second_chance > 0.0:
		var result: Dictionary = resolve.call(att, def, first_critical, true)
		result["first_critical"] = first_critical
		result["second_critical"] = true
		result["probability"] = weight * second_chance
		outcomes.append(result)


func _new_preview_game():
	var simulation = get_script().new()
	simulation.star_extras = star_extras
	simulation.round_num = round_num
	return simulation


func _can_spread_fire(att: Unit, def: Unit) -> bool:
	return (att.has_rune("fogo") and (def.stacks.has("vento") or att.has_rune("vento"))) \
			or (att.has_rune("vento") and def.stacks.has("fogo"))


## Copia quem pode sofrer dano, cura ou XP. Os demais só participam da consulta de DEF.
func _copy_for_strikes(att: Unit, def: Unit):
	var simulation = _new_preview_game()
	simulation.turns_started.assign(turns_started)
	simulation.fury_active.assign(fury_active)
	var copy_allies := att.has_rune("luz") or def.stacks.has("luz") or def.has_rune("raio") or att.stacks.has("raio")
	var copy_enemies := def.has_rune("luz") or att.stacks.has("luz") or att.has_rune("raio") or def.stacks.has("raio")
	if star_extras:
		copy_allies = copy_allies or _can_spread_fire(def, att)
		copy_enemies = copy_enemies or _can_spread_fire(att, def)
	for u in units:
		if u == att or u == def or (copy_allies if u.team == att.team else copy_enemies):
			simulation.units.append(u.copy_for_preview())
		else:
			simulation.units.append(u)
	return simulation


func _preview_with_effects(att: Unit, def: Unit, first_critical: bool, second_critical: bool, extra := 0) -> Dictionary:
	var first := strikes_first(att, def)
	var second := def if first == att else att
	var simulation = _copy_for_strikes(att, def)
	# A resolução pode remover unidades derrotadas do array.
	var copies: Array = simulation.units.duplicate() if star_extras else []
	var first_copy: Unit = simulation.units[units.find(first)]
	var second_copy: Unit = simulation.units[units.find(second)]
	var att_copy := first_copy if first == att else second_copy
	var def_copy := second_copy if first == att else first_copy
	var first_hit: int = simulation._preview_hit_damage(first_copy, second_copy, first == def, first_critical)
	simulation._resolve_strike(first_copy, second_copy, first == def, first_critical)
	var first_damage := second.hp - second_copy.hp
	var first_hp_after_strike := first_copy.hp
	var second_strikes: bool = simulation.winner < 0 and simulation._can_strike_second(
		first_copy, second_copy, second == att
	)
	var second_hit := 0
	if second_strikes:
		second_hit = simulation._preview_hit_damage(second_copy, first_copy, second == def, second_critical)
		simulation._resolve_strike(second_copy, first_copy, second == def, second_critical)
	var second_damage := first_hp_after_strike - first_copy.hp
	var extra_hit := 0
	var extra_reaction := ""
	var extra_star_splash := false
	var extra_crit_chance: float = simulation._critical_chance(def_copy, att_copy)
	var att_hp_before_extra := att_copy.hp
	var reaction_names: Dictionary = simulation.reaction_stats["names"]
	if extra > 0 and simulation.winner < 0 and att_copy.is_alive() and def_copy.is_alive() and simulation.can_counter(def_copy):
		var splash_count := _star_splash_count(reaction_names) if star_extras else 0
		simulation.last_reaction = ""
		simulation._resolve_strike(def_copy, att_copy, true, extra == 2)
		extra_hit = att_hp_before_extra - att_copy.hp
		extra_reaction = simulation.last_reaction
		extra_star_splash = star_extras and _star_splash_count(reaction_names) > splash_count
	var result := {
		"first": first, "second": second,
		"first_dmg": second.hp - second_copy.hp, "second_dmg": first.hp - first_copy.hp,
		"first_impact": first_damage, "second_impact": second_damage,
		"extra_reaction": extra_reaction, "extra_crit_chance": extra_crit_chance,
		"defender_frozen": def_copy.frozen,
		"defender_freeze_immune_through_round": def_copy.freeze_immune_through_round,
		"defender_elemental_debuffs": def_copy.elemental_debuffs,
		"defender_debuff_power": def_copy.debuff_power,
		"first_hit": first_hit, "second_hit": second_hit,
		"second_strikes": second_strikes,
		"second_dies": not second_copy.is_alive(), "first_dies": not first_copy.is_alive(),
		"reactions": reaction_names.keys(),
		"extra_hit": extra_hit,
		"star_splash": star_extras and _star_splash_count(reaction_names) > 0,
		"extra_star_splash": extra_star_splash,
	}
	# Inclui dano de outras reações no revide normal para isolar o dano do golpe extra.
	if star_extras and not reaction_names.is_empty():
		var splash := {}
		for i in units.size():
			var unit := units[i]
			var copy: Unit = copies[i]
			if unit != att and unit != def and copy.hp < unit.hp:
				splash[unit] = unit.hp - copy.hp
		result["neighbor_damage"] = splash
	simulation.free()
	return result


func _star_splash_count(reaction_names: Dictionary) -> int:
	return int(reaction_names.get("Incêndio", 0)) + int(reaction_names.get("Eletrocussão", 0))


## Estimativa do golpe direto usada pela IA para pontuar candidatos.
func _preview_direct(att: Unit, def: Unit, first_critical := false, second_critical := false, extra := 0) -> Dictionary:
	var first := strikes_first(att, def)
	var second := def if first == att else att
	var first_dmg := _preview_hit_damage(first, second, first == def, first_critical)
	var second_dies := first_dmg >= second.hp
	var second_can := second == att or can_counter(def)
	var second_strikes := second_can and not second_dies
	var second_dmg := 0
	if second_strikes:
		second_dmg = _preview_hit_damage(second, first, second == def, second_critical, second.hp - first_dmg)
	var result := {
		"first": first, "second": second,
		"first_dmg": first_dmg, "second_dmg": second_dmg, "second_strikes": second_strikes,
		"first_hit": first_dmg, "second_hit": second_dmg,
		"second_dies": second_dies, "first_dies": second_strikes and second_dmg >= first.hp,
		"reactions": [], "extra_hit": 0,
	}
	if extra > 0 and not result["second_dies"] and not result["first_dies"] and can_counter(def):
		# Vida de cada um depois da troca, para Fúria e Execução valerem no golpe extra.
		var att_after: int = att.hp - (second_dmg if att == first else first_dmg)
		var def_after: int = def.hp - (second_dmg if def == first else first_dmg)
		var saved := att.hp
		att.hp = att_after
		var hit := _preview_hit_damage(def, att, true, extra == 2, def_after)
		att.hp = saved
		result["extra_hit"] = hit
		if def == second:
			result["second_dmg"] = second_dmg + hit
			result["first_dies"] = hit >= att_after
		else:
			result["first_dmg"] = first_dmg + hit
			result["second_dies"] = hit >= att_after
	return result


## Executa o confronto: o mais rápido golpeia; se o outro sobreviver, revida.
func engage(att: Unit, def: Unit) -> void:
	if att.kind == Unit.Kind.CHAMPION:
		return
	if att.kind == Unit.Kind.WARRIOR and att.team == current_team and not att.acted:
		attacks_used[att.team] += 1
	att.acted = true
	var first := strikes_first(att, def)
	var second := def if first == att else att
	var order := "%s ataca primeiro" % who(first) if first == att else "%s é mais rápido e golpeia primeiro" % who(first)
	_add_log("%s enfrenta %s — %s" % [who(att), who(def), order])
	await _strike_in_confrontation(first, second, first == def)
	if winner >= 0:
		return
	if _can_strike_second(first, second, second == att):
		await _strike_in_confrontation(second, first, second == def)
	if winner >= 0 or not att.is_alive() or not def.is_alive():
		return
	# Contra-ataque extra: o defensor que sobreviveu tem chance de golpear de novo.
	var chance := _counter_chance(def)
	if chance > 0.0 and randf() < chance:
		_add_log("%s contra-ataca de novo!" % who(def))
		_combat_popup(def, "Contra-ataque!", GameData.RUNES["contra"]["color"])
		await _strike_in_confrontation(def, att, true)


func _play_confrontation(att: Unit, target: Unit) -> void:
	if not _can_initiate_attack(att):
		return
	selected = null
	preview_target = null
	if delay_scale <= 0.0:
		engage(att, target)
		_update_ui()
		return

	var was_busy := busy
	busy = true
	_close_choice_panel()
	var entering := field.enter_confrontation(att, target, CONFRONTATION_ENTER * delay_scale)
	_update_ui()
	await entering.finished
	await engage(att, target)
	await field.leave_confrontation(CONFRONTATION_RETURN * delay_scale).finished
	busy = was_busy and winner < 0
	if winner >= 0:
		_show_result()
	_update_ui()


func _strike_in_confrontation(src: Unit, dst: Unit, counter: bool) -> void:
	if field == null or not field.is_confrontation_active():
		_strike(src, dst, counter)
		return

	await field.approach_for_strike(src, dst, CONFRONTATION_LUNGE * delay_scale).finished
	_strike(src, dst, counter)
	_update_ui()
	await field.recover_from_strike(src, dst, CONFRONTATION_RECOVERY * delay_scale).finished


func _can_strike_second(first: Unit, second: Unit, second_is_attacker: bool) -> bool:
	return first.is_alive() and second.is_alive() and (second_is_attacker or can_counter(second))


func _combat_popup(u: Unit, message: String, color: Color) -> void:
	if field != null:
		field.add_popup(u, message, color)


func _strike(src: Unit, dst: Unit, counter: bool) -> void:
	var chance := _critical_chance(src, dst)
	var critical := chance > 0.0 and randf() < chance
	_resolve_strike(src, dst, counter, critical)


func _resolve_strike(src: Unit, dst: Unit, counter: bool, critical: bool) -> void:
	_hit(src, dst, _effective_attack(src, dst), false, critical, counter)


## Aplica um golpe. Dano = ATK − DEF (mínimo 1), salvo quando ignora DEF.
func _hit(att: Unit, target: Unit, power: int, ignore_def := false, critical := false, counter := false) -> void:
	if target.shield_ready and target.has_rune("protecao"):
		target.shield_ready = false
		_combat_popup(target, "Bloqueou", GameData.RUNES["protecao"]["color"])
		return

	var dmg := power if ignore_def else _damage_after_defense(att, target, power, counter)
	if critical:
		dmg = _critical_damage(att, dmg)
		_add_log("%s acertou um crítico de %d em %s." % [who(att), dmg, who(target)])
		_combat_popup(target, "Crítico −%d" % dmg, GameData.RUNES["critico"]["color"])
	else:
		_combat_popup(target, "-%d" % dmg, Color("ff6b6b"))
	var removed_hp := mini(dmg, target.hp)
	target.take_damage(dmg)

	if att.has_rune("vampirismo") and att.is_alive():
		@warning_ignore("integer_division")
		_heal_with_popup(att, removed_hp / 2)

	if target.is_alive():
		# Arcano: cada runa elemental do Mago aplica MAGE_STACKS stacks por golpe.
		var repeats := GameData.MAGE_STACKS if att.class_id == "mago" else 1
		for element in att.elemental_runes():
			for i in repeats:
				_apply_stack(att, target, element)
				if not target.is_alive() or winner >= 0:
					break
			if not target.is_alive() or winner >= 0:
				break

	if not target.is_alive():
		_on_death(target, att, att.team)


## Põe 1 stack do elemento na barra do alvo (GameData.REACTION_BAR espaços).
## Fogo derrete o Gelo que já estava na barra (vira Água). Quando a barra enche, explode e esvazia.
func _apply_stack(att: Unit, target: Unit, element: String) -> void:
	if _melt_into(target.stacks, element) > 0:
		reaction_stats["transform"] += 1
		_combat_popup(target, "Derreteu", GameData.RUNES["agua"]["color"])
	target.add_stack(element)
	if _bar_total(target.stacks) >= GameData.REACTION_BAR:
		var counts: Dictionary = target.stacks.duplicate()
		target.stacks.clear()
		_explode(att, target, counts)


## Transformação: Fogo chegando numa barra com Gelo transforma o Gelo em Água. Devolve quantos mudaram.
static func _melt_into(stacks: Dictionary, element: String) -> int:
	var melted := int(stacks.get("gelo", 0))
	if element != "fogo" or melted == 0:
		return 0
	stacks.erase("gelo")
	stacks["agua"] = int(stacks.get("agua", 0)) + melted
	return melted


static func _bar_total(stacks: Dictionary) -> int:
	var total := 0
	for e: String in stacks:
		total += int(stacks[e])
	return total


## Classifica a barra cheia: {"kind": pure|pair|special|default, "name", "parts": elemento -> força, "top"}.
## 3 iguais → explosão do elemento; 2+1 → reação com nome; 1+1+1 → Ruptura Elemental.
static func classify_reaction(counts: Dictionary) -> Dictionary:
	var power: float = GameData.REACTION_POWER
	var elements: Array = counts.keys()
	elements.sort_custom(func(a: String, b: String) -> bool: return counts[a] > counts[b])
	var top: String = elements[0]
	if elements.size() == 1:
		return {"kind": "pure", "name": GameData.PURE_REACTIONS[top], "parts": {top: power}, "top": top}
	if elements.size() == 2:
		var pair: Array = [elements[0], elements[1]]
		pair.sort()
		var key := "%s+%s" % pair
		var special: bool = key in GameData.SPECIAL_PAIRS
		var parts := {}
		for e: String in pair:
			parts[e] = power if special else power * float(counts[e]) / GameData.REACTION_BAR
		return {
			"kind": "special" if special else "pair", "name": GameData.PAIR_REACTIONS[key],
			"parts": parts, "top": top, "pair": key,
		}
	return {"kind": "default", "name": GameData.DEFAULT_REACTION, "parts": {}, "top": top, "distinct": elements.size()}


## Reação que o próximo golpe de att em dst faria explodir (para a prévia), ou "" se nenhuma.
func predict_reaction(att: Unit, dst: Unit, hits := 1) -> String:
	var stacks: Dictionary = dst.stacks.duplicate()
	var elements := att.elemental_runes()
	var repeats := GameData.MAGE_STACKS if att.class_id == "mago" else 1
	for hit in hits:
		for element in elements:
			for i in repeats:
				_melt_into(stacks, element)
				stacks[element] = int(stacks.get(element, 0)) + 1
				if _bar_total(stacks) >= GameData.REACTION_BAR:
					return classify_reaction(stacks)["name"]
	return ""


## Aplica a reação da barra cheia.
func _explode(att: Unit, target: Unit, counts: Dictionary) -> void:
	var r := classify_reaction(counts)
	var kind: String = r["kind"]
	var name: String = r["name"]
	last_reaction = name
	reaction_stats["total"] += 1
	reaction_stats[kind] += 1
	reaction_stats["names"][name] = int(reaction_stats["names"].get(name, 0)) + 1
	_add_log("%s: %s em %s!" % [who(att), name, who(target)])
	_combat_popup(target, name, GameData.RUNES[r["top"]]["color"] if kind != "default" else Color("e8e1d0"))
	if kind == "default":
		_reaction_damage(att, target, GameData.RUPTURE_PER_ELEMENT * int(r["distinct"]))
		return
	var parts: Dictionary = r["parts"]
	var star_pair: String = r["pair"] if star_extras and kind == "special" else ""
	for e: String in parts:
		if not target.is_alive() or target not in units or winner >= 0:
			break
		_element_effect(att, target, e, parts[e], star_pair)
	if star_pair == "fogo+vento" and winner < 0:
		var splash := roundi(roundi(GameData.BURN_DAMAGE * parts["fogo"]) * GameData.STAR_INCENDIO_SPLASH_FRACTION)
		for neighbor in _reaction_neighbors(target):
			_reaction_damage(att, neighbor, splash)
			_star_notice(neighbor, "Incêndio se alastrou", "fogo")
	if not target.is_alive():
		return
	match star_pair:
		"fogo+terra":
			var duration := GameData.STAR_MAGMA_DEBUFF_TURNS
			target.elemental_debuffs["terra"] = turns_started[target.team] + duration
			_star_notice(target, "DEF reduzida por %d turno%s" % [duration, "s" if duration != 1 else ""], "terra")
		"agua+fogo":
			_set_elemental_debuff(target, "vapor", GameData.STAR_VAPOR_ATK_PENALTY)
			_star_notice(target, "ATK reduzido", "agua")
		"agua+terra":
			_set_elemental_debuff(target, "lama", GameData.STAR_LAMA_EXTRA_SPD_PENALTY)
			_star_notice(target, "SPD ainda menor", "terra")


func _reaction_neighbors(target: Unit) -> Array[Unit]:
	var neighbors: Array[Unit] = []
	for u in units:
		if u != target and u.team == target.team and u.kind == target.kind and absi(u.slot - target.slot) == 1:
			neighbors.append(u)
	return neighbors


func _star_notice(target: Unit, message: String, element: String) -> void:
	_add_log("%s: %s." % [who(target), message])
	_combat_popup(target, message, GameData.RUNES[element]["color"])


func _set_elemental_debuff(target: Unit, key: String, penalty: int) -> void:
	target.elemental_debuffs[key] = turns_started[target.team] + 1
	target.debuff_power[key] = penalty


func _reaction_damage(att: Unit, target: Unit, dmg: int) -> void:
	if dmg <= 0:
		return
	target.take_damage(dmg)
	reaction_stats["damage"] += dmg
	_combat_popup(target, "-%d" % dmg, Color("ff6b6b"))
	if not target.is_alive():
		_on_death(target, att, att.team)


## Efeito de um elemento na explosão, com a força dada (1,0 = efeito antigo do elemento).
func _element_effect(att: Unit, target: Unit, e: String, f: float, star_pair := "") -> void:
	var color: Color = GameData.RUNES[e]["color"]
	match e:
		"fogo":
			_reaction_damage(att, target, roundi(GameData.BURN_DAMAGE * f))
		"gelo":
			if f >= 0.5 and round_num > target.freeze_immune_through_round:
				target.frozen = true
				_combat_popup(target, "Congelado", color)
				if star_pair == "agua+gelo":
					target.freeze_immune_through_round = round_num + GameData.STAR_GLACIACAO_IMMUNE_ROUNDS
					_star_notice(target, "Imune ao Gelo", "gelo")
		"raio":
			var splash := roundi(GameData.SHOCK_SPLASH_DAMAGE * f)
			var shock := roundi(GameData.SHOCK_DAMAGE * f)
			for neighbor in _reaction_neighbors(target):
				if star_pair == "agua+raio" and neighbor.get_stacks("agua") > 0:
					_reaction_damage(att, neighbor, roundi(shock * GameData.STAR_ELETROCUSSAO_SHOCK_FRACTION))
					_star_notice(neighbor, "Água conduziu o choque", "raio")
				else:
					_reaction_damage(att, neighbor, splash)
			if target in units:
				_reaction_damage(att, target, shock)
		"veneno":
			var dmg := roundi(GameData.POISON_DAMAGE * f)
			# Um veneno novo substitui o antigo só se for mais forte.
			if target.poison_rounds == 0 or dmg >= target.poison_damage:
				target.poison_damage = dmg
				target.poison_source = weakref(att)
			target.poison_rounds = GameData.POISON_ROUNDS
			_combat_popup(target, "Envenenado", color)
		"terra", "vento", "trevas", "agua":
			var base := GameData.WATER_PENALTY if e == "agua" else GameData.ELEMENTAL_STAT_PENALTY
			_set_elemental_debuff(target, e, maxi(1, roundi(base * f)))
		"luz":
			var best: Unit = null
			for a in units_of(att.team):
				if best == null or (a.max_hp - a.hp) > (best.max_hp - best.hp):
					best = a
			if best != null:
				var heal := mini(roundi(GameData.BLESSING_HEAL * f), best.max_hp - best.hp)
				best.heal(heal)
				reaction_stats["heal"] += heal
				if heal > 0:
					_combat_popup(best, "+%d" % heal, color)


func _on_death(u: Unit, killer: Unit, killer_team: int) -> void:
	if u not in units:
		return
	units.erase(u)
	if u == selected:
		selected = null
	if u == preview_target:
		preview_target = null
	var reward := 0
	match u.kind:
		Unit.Kind.PAWN:
			reward = GameData.GOLD_PER_PAWN
			gold[killer_team] += reward
			_give_xp(killer, GameData.XP_FOR_PAWN)
		Unit.Kind.WARRIOR:
			u.deaths += 1
			warrior_respawns[u] = GameData.WARRIOR_RESPAWN_TURNS + u.deaths - 1
			reward = GameData.DIAMONDS_PER_WARRIOR
			diamonds[killer_team] += reward
			_add_log("%s %s caiu (+%d diamante)" % [u.unit_name, TEAM_NAMES[u.team], reward])
			_give_xp(killer, GameData.XP_FOR_WARRIOR)
		Unit.Kind.CHAMPION:
			_add_log("%s foi derrotado!" % u.unit_name)
			if winner < 0:
				_game_over(killer_team)
	if reward > 0 and field != null and delay_scale > 0.0:
		field.add_reward_drop(u, reward)


func _give_xp(killer: Unit, amount: int) -> void:
	if killer == null or (killer not in units and not warrior_respawns.has(killer)):
		return
	if killer.gain_xp(amount) > 0:
		_add_log("%s subiu para o nível %d (%d slots)" % [who(killer), killer.level, killer.max_slots()])
		if killer in units:
			_combat_popup(killer, "Nível %d!" % killer.level, Color("ffd23f"))


func _heal_with_popup(u: Unit, amount: int) -> void:
	var healed := u.heal(amount)
	if healed > 0:
		_combat_popup(u, "+%d" % healed, Color("46c46e"))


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
				_heal_with_popup(a, GameData.PHOENIX_HEAL)
		"merlin":
			var hits: Array[Unit] = units_of(1 - u.team, Unit.Kind.PAWN)
			hits.append_array(units_of(1 - u.team, Unit.Kind.WARRIOR))
			for e in hits:
				if e in units:
					_hit(u, e, GameData.MERLIN_DAMAGE, true)


# =========================================================
# Fluxo de turnos
# =========================================================

func _second_team_opening_heal() -> int:
	return GameData.SECOND_TEAM_OPENING_HEAL


func _start_turn(team: int) -> void:
	if winner >= 0:
		return
	current_team = team
	attacks_used[team] = 0
	turns_started[team] += 1
	chests_opened[team] = 0
	if team != first_team and round_num == 1:
		var opening_heal := _second_team_opening_heal()
		for warrior in units_of(team, Unit.Kind.WARRIOR):
			warrior.heal(opening_heal)
		_add_log("Guerreiros do %s recuperam até %d PV no primeiro turno." % [TEAM_NAMES[team], opening_heal])
	if team == first_team:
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
	_close_choice_panel()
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
			_heal_with_popup(u, GameData.REGEN_HEAL)
		if u.poison_rounds > 0:
			var source: Unit = u.poison_source.get_ref() if u.poison_source != null else null
			u.poison_rounds -= 1
			u.take_damage(u.poison_damage)
			field.add_popup(u, "-%d" % u.poison_damage, GameData.RUNES["veneno"]["color"])
			if u.poison_rounds == 0:
				u.poison_damage = GameData.POISON_DAMAGE
				u.poison_source = null
			if not u.is_alive():
				_on_death(u, source, 1 - u.team)
				if winner >= 0:
					return
	_prayer(team)


## Prece: cada Curandeiro vivo cura o aliado (guerreiro ou campeão) com mais vida faltando.
func _prayer(team: int) -> void:
	for healer in units_of(team, Unit.Kind.WARRIOR):
		if healer.class_id != "curandeiro" or not healer.is_alive():
			continue
		var best: Unit = null
		for a in units_of(team):
			if a.kind == Unit.Kind.PAWN or a.hp >= a.max_hp:
				continue
			if best == null or (a.max_hp - a.hp) > (best.max_hp - best.hp):
				best = a
		if best != null:
			var healed := mini(GameData.PRAYER_HEAL, best.max_hp - best.hp)
			best.heal(healed)
			field.add_popup(best, "+%d" % healed, GameData.CLASSES["curandeiro"]["color"])


func end_turn() -> void:
	if winner >= 0:
		return
	selected = null
	preview_target = null
	_close_choice_panel()
	fury_active[current_team] = false
	await _pawn_phase(current_team)
	if not is_inside_tree() or winner >= 0:
		return
	for u in frozen_this_turn:
		u.frozen = false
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
		await _play_pawn_attack(p, targets.pick_random())
	busy = false


func _play_pawn_attack(pawn: Unit, target: Unit) -> void:
	var animated := delay_scale > 0.0
	if animated:
		var approach := field.approach_pawn_target(
			pawn, target, PAWN_APPROACH * delay_scale, PAWN_STRIKE * delay_scale
		)
		await approach.finished
	_hit(pawn, target, pawn.effective_atk())
	_update_ui()
	if not animated:
		await _wait(PAWN_DELAY)
		return
	await field.return_pawn_to_slot(PAWN_RETURN * delay_scale).finished
	if winner >= 0:
		_show_result()
		_update_ui()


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

## Abre o saquinho: gasta 1 puxada e sorteia RUNE_OPTIONS runas diferentes.
## As opções ficam guardadas até o time equipar uma delas (fechar o painel não sorteia de novo).
func open_rune_bag(team: int) -> bool:
	if not (rune_options[team] as Array).is_empty():
		return true
	if draws[team] <= 0:
		return false
	draws[team] -= 1
	var ids: Array = GameData.RUNES.keys()
	ids.shuffle()
	(rune_options[team] as Array).assign(ids.slice(0, GameData.RUNE_OPTIONS))
	return true


## Equipa a opção escolhida no guerreiro e descarta as outras.
func equip_rune_option(team: int, index: int, target: Unit) -> bool:
	var options: Array = rune_options[team]
	if index < 0 or index >= options.size() or target == null or target.team != team or target not in units:
		return false
	var id: String = options[index]
	if not target.can_equip(id):
		return false
	options.clear()
	target.equip_rune(id)
	field.add_popup(target, GameData.RUNES[id]["name"], GameData.RUNES[id]["color"])
	_add_log("%s equipou a runa %s" % [who(target), GameData.RUNES[id]["name"]])
	return true


# ---------- Baús de power-up ----------

func can_open_chest(team: int, index: int) -> bool:
	if index < 0 or index >= GameData.CHESTS.size() or chests_opened[team] >= GameData.CHESTS_PER_TURN:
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
	if index < 0 or index >= options.size() or target == null or target.team != team or target not in units:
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
	busy = false   # o duelo pode acabar no meio do turno da IA ou dos peões (B10)
	if field != null and (field.is_confrontation_active() or field.is_pawn_attack_active()):
		return
	_show_result()
	_update_ui()


func _show_result() -> void:
	if overlay == null:
		return
	if ai_controls[1] and not ai_controls[0]:
		overlay_label.text = "VITÓRIA!" if winner == 0 else "DERROTA"
	else:
		overlay_label.text = "%s venceu!" % TEAM_NAMES[winner]
	overlay.visible = true


# =========================================================
# Entrada do jogador
# =========================================================

## Toque numa unidade: sua → seleciona; inimiga → mostra a prévia; mesma inimiga de novo → ataca.
func _on_unit_pressed(u: Unit) -> void:
	if not _can_act_now() or panel_mode != "":
		return
	if u.team == current_team:
		preview_target = null
		if u.kind != Unit.Kind.PAWN:
			selected = u if _can_initiate_attack(u) else null
			if u.kind == Unit.Kind.WARRIOR and u.acted:
				_hint("%s já agiu neste turno." % u.short_label())
			elif u.kind == Unit.Kind.WARRIOR and attacks_remaining(current_team) == 0:
				_hint(ATTACK_LIMIT_NOTICE)
		_update_ui()
		return
	if not _can_initiate_attack(selected):
		selected = null
		preview_target = null
		_hint("Escolha primeiro um guerreiro seu que ainda não agiu.")
		_update_ui()
		return
	if u not in valid_targets(current_team):
		preview_target = null
		_hint("Esse alvo está protegido.")
		_update_ui()
		return
	if preview_target != u:
		preview_target = u
		_update_ui()
		return
	await _play_confrontation(selected, u)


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


## Círculo do saquinho: abre (ou fecha) o painel com as runas sorteadas.
func _on_rune_bag_pressed() -> void:
	if not _can_act_now():
		return
	if panel_mode == "runes":
		_close_choice_panel()
	elif open_rune_bag(current_team):
		_open_choice_panel("runes")
	else:
		_hint("Sem puxadas neste turno.")
	_update_ui()


## Círculo dos baús: abre (ou fecha) o painel dos baús e dos power-ups.
func _on_chest_bag_pressed() -> void:
	if not _can_act_now():
		return
	if panel_mode == "chests":
		_close_choice_panel()
	else:
		_open_choice_panel("chests")
	_update_ui()


func _on_chest_pressed(index: int) -> void:
	if _can_act_now() and open_chest(current_team, index):
		_update_ui()


## O Battlefield pergunta se a carta arrastada pode ser solta nesta unidade.
func can_drop_on(data: Dictionary, u: Unit) -> bool:
	if not _can_act_now() or u == null or u not in units or u.team != current_team:
		return false
	var index: int = data.get("index", -1)
	match data.get("kind", ""):
		"rune":
			var options: Array = rune_options[current_team]
			return index >= 0 and index < options.size() and u.can_equip(options[index])
		"powerup":
			var choices_now: Array = choices[current_team]
			return index >= 0 and index < choices_now.size() and powerup_useful(choices_now[index], u)
	return false


## Aplica a carta solta na unidade e fecha o painel.
func drop_on(data: Dictionary, u: Unit) -> void:
	if not can_drop_on(data, u):
		return
	var index: int = data["index"]
	if data["kind"] == "rune":
		equip_rune_option(current_team, index, u)
	else:
		choose_powerup(current_team, index, u)
	_close_choice_panel()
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
			await _play_confrontation(u, best["target"])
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
	var score := 0.0
	for outcome in _combat_outcomes(att, def):
		score += _ai_score_outcome(att, def, outcome) * float(outcome["probability"])
	return score + randf() * 0.5 * GameData.STAT_SCALE


func _ai_score_outcome(att: Unit, def: Unit, p: Dictionary) -> float:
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
		# Barra de reações: o golpe vale mais quanto mais perto de explodir.
		var adds := att.elemental_runes().size() * (GameData.MAGE_STACKS if att.class_id == "mago" else 1)
		if adds > 0:
			var left := GameData.REACTION_BAR - _bar_total(def.stacks) - adds + 1
			score += 4.0 * k * GameData.REACTION_POWER / maxi(1, left)
	return score


## Puxa runas, equipa nos guerreiros mais fortes e abre os baús que puder.
func _ai_manage(team: int) -> void:
	var warriors := units_of(team, Unit.Kind.WARRIOR)
	if warriors.is_empty():
		return
	warriors.sort_custom(func(a: Unit, b: Unit) -> bool: return a.effective_atk() + a.effective_spd() > b.effective_atk() + b.effective_spd())
	while _ai_has_free_slot(warriors) and open_rune_bag(team):
		if not _ai_equip_rune_option(team, warriors):
			break
	# Dá preferência ao baú de diamante quando os dois estiverem disponíveis.
	for index in range(GameData.CHESTS.size() - 1, -1, -1):
		if open_chest(team, index):
			var target: Unit = warriors[randi() % mini(3, warriors.size())]
			choose_powerup(team, _ai_pick_choice(team, target), target)
			break


func _ai_has_free_slot(warriors: Array[Unit]) -> bool:
	return warriors.any(func(w: Unit) -> bool: return w.runes.size() < w.max_slots())


## Escolhe uma das runas sorteadas para o guerreiro mais forte com slot livre.
## Prefere runas elementais que o guerreiro já combina com aliados (mais stacks no mesmo alvo).
func _ai_equip_rune_option(team: int, warriors: Array[Unit]) -> bool:
	var options: Array = rune_options[team]
	for w in warriors:
		var best := -1
		var best_score := -INF
		for i in options.size():
			var id: String = options[i]
			if not w.can_equip(id):
				continue
			var score := randf()
			for ally in warriors:
				if ally != w and ally.has_rune(id) and GameData.RUNES[id]["category"] == "elemental":
					score += 0.5
			if score > best_score:
				best_score = score
				best = i
		if best >= 0:
			return equip_rune_option(team, best, w)
	return false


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
# O tabuleiro ocupa a tela inteira. Por cima dele ficam: uma faixa fina no topo,
# os círculos (baús, saquinho, encerrar turno, habilidade), a caixa de prévia e o
# painel de escolhas, os dois na faixa vazia do meio do campo.

func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("12141c")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	field = Battlefield.new()
	field.game = self
	field.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	field.unit_pressed.connect(_on_unit_pressed)
	field.resized.connect(_on_field_resized)
	add_child(field)

	_build_top_bar()
	_build_circles()
	_build_info_box()
	_build_choice_panel()
	_build_overlay()


func _build_top_bar() -> void:
	var bar := PanelContainer.new()
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	bar.offset_bottom = 60
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.03, 0.03, 0.05, 0.55)
	style.content_margin_left = 14
	style.content_margin_right = 8
	bar.add_theme_stylebox_override("panel", style)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(row)
	hud_turn = _hud_label(Color("fff1d5"))
	hud_turn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(hud_turn)
	hud_wallet = _hud_label(Color("ffd23f"))
	row.add_child(hud_wallet)
	var menu_btn := Button.new()
	menu_btn.text = "Menu"
	menu_btn.custom_minimum_size = Vector2(84, 44)
	menu_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	menu_btn.add_theme_font_size_override("font_size", 18)
	menu_btn.pressed.connect(_go_to_menu)
	row.add_child(menu_btn)


func _hud_label(color: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", 20)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color("120e0d"))
	l.add_theme_constant_override("outline_size", 4)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l


func _build_circles() -> void:
	chest_btn = _circle("bau.png", "Baús", Color("ffd23f"), _on_chest_bag_pressed)
	_anchor_circle(chest_btn, Vector2(0, 1), Vector2(18, -18))
	rune_btn = _circle("saquinho.png", "Runas", Color("b07cff"), _on_rune_bag_pressed)
	_anchor_circle(rune_btn, Vector2(1, 1), Vector2(-18, -18))
	end_btn = _circle("encerrar_turno.png", "Fim", END_TURN_COLOR, _on_end_pressed)
	_anchor_circle(end_btn, Vector2(1, 1), Vector2(-18 - CIRCLE_SIZE.x - 12, -18))
	ability_btn = _circle("", "Hab.", Color("3d8bfd"), _on_ability_pressed)
	_anchor_circle(ability_btn, Vector2(1, 0.5), Vector2(-14, 0))


func _circle(icon_file: String, placeholder: String, accent: Color, on_press: Callable) -> RoundButton:
	var b := RoundButton.new()
	b.icon_path = UI_ICONS + icon_file if icon_file != "" else ""
	b.placeholder_text = placeholder
	b.accent = accent
	b.custom_minimum_size = CIRCLE_SIZE
	b.size = CIRCLE_SIZE
	b.pressed.connect(on_press)
	add_child(b)
	return b


## Prende o círculo num ponto da tela (anchor 0..1) com um deslocamento em pixels.
## O deslocamento aponta para dentro da tela a partir do canto ou da borda.
func _anchor_circle(b: Control, anchor: Vector2, offset: Vector2) -> void:
	b.anchor_left = anchor.x
	b.anchor_right = anchor.x
	b.anchor_top = anchor.y
	b.anchor_bottom = anchor.y
	var pos := offset - CIRCLE_SIZE * anchor
	if anchor.y == 0.5:
		pos.y = -CIRCLE_SIZE.y / 2.0
	b.offset_left = pos.x
	b.offset_top = pos.y
	b.offset_right = pos.x + CIRCLE_SIZE.x
	b.offset_bottom = pos.y + CIRCLE_SIZE.y


func _panel_style(alpha: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.05, 0.03, alpha)
	style.border_color = Color("bc935e")
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style


func _build_info_box() -> void:
	info_box = PanelContainer.new()
	info_box.add_theme_stylebox_override("panel", _panel_style(0.86))
	info_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_box.visible = false
	add_child(info_box)
	info_scroll = ScrollContainer.new()
	info_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	info_scroll.follow_focus = false
	info_box.add_child(info_scroll)
	info_label = Label.new()
	info_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_label.add_theme_font_size_override("font_size", 25)  # ~14 px reais em 405 × 720 (B5)
	info_label.add_theme_color_override("font_color", Color("ffd23f"))
	info_scroll.add_child(info_label)

	hint_label = _hud_label(Color("fff1d5"))
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.add_theme_font_size_override("font_size", 25)  # ~14 px reais em 405 × 720 (B5)
	hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_label.modulate.a = 0.0
	add_child(hint_label)


func _build_choice_panel() -> void:
	choice_panel = PanelContainer.new()
	choice_panel.add_theme_stylebox_override("panel", _panel_style(0.94))
	choice_panel.visible = false
	add_child(choice_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	choice_panel.add_child(box)

	var head := HBoxContainer.new()
	box.add_child(head)
	choice_title = Label.new()
	choice_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choice_title.add_theme_font_size_override("font_size", 19)
	choice_title.add_theme_color_override("font_color", Color("ffd23f"))
	head.add_child(choice_title)
	var close := Button.new()
	close.text = "X"
	close.custom_minimum_size = Vector2(44, 40)
	close.pressed.connect(func() -> void:
		_close_choice_panel()
		_update_ui())
	head.add_child(close)

	chest_row = HBoxContainer.new()
	chest_row.add_theme_constant_override("separation", 10)
	box.add_child(chest_row)
	for i in GameData.CHESTS.size():
		var b := _make_button("", 92)
		b.clip_text = false
		b.add_theme_font_size_override("font_size", 17)
		b.add_theme_color_override("font_color", GameData.CHESTS[i]["color"])
		b.pressed.connect(_on_chest_pressed.bind(i))
		chest_row.add_child(b)
		chest_btns.append(b)

	card_row = HBoxContainer.new()
	card_row.add_theme_constant_override("separation", 10)
	card_row.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(card_row)
	for i in maxi(GameData.RUNE_OPTIONS, GameData.CHEST_OPTIONS):
		var card := ChoiceCard.new()
		card.custom_minimum_size = Vector2(168, 150)
		card.drag_started.connect(_on_card_drag_started)
		card_row.add_child(card)
		choice_cards.append(card)

	drag_ghost = Panel.new()
	var ghost_style := StyleBoxFlat.new()
	ghost_style.set_corner_radius_all(32)
	ghost_style.border_color = Color("120e0d")
	ghost_style.set_border_width_all(3)
	drag_ghost.add_theme_stylebox_override("panel", ghost_style)
	drag_ghost.size = Vector2(64, 64)
	drag_ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	drag_ghost.visible = false
	add_child(drag_ghost)


# ---------- Arrastar cartas até as unidades ----------

func _on_card_drag_started(card: ChoiceCard) -> void:
	if not _can_act_now():
		return
	drag_payload = card.payload.duplicate()
	var style := drag_ghost.get_theme_stylebox("panel") as StyleBoxFlat
	style.bg_color = Color(card.color, 0.9)
	drag_ghost.position = card.get_global_rect().get_center() - drag_ghost.size / 2.0
	drag_ghost.visible = true


## Durante o arrasto, a marca segue o dedo; ao soltar, a carta vai para a unidade embaixo dele.
func _input(event: InputEvent) -> void:
	if drag_payload.is_empty():
		return
	var motion := event as InputEventMouseMotion
	if motion != null:
		drag_ghost.position = motion.position - drag_ghost.size / 2.0
		field.set_drop_hover(_drop_target_at(motion.position))
		return
	var mb := event as InputEventMouseButton
	if mb != null and mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed:
		var target := _drop_target_at(mb.position)
		var data := drag_payload
		_end_drag()
		if target != null:
			drop_on(data, target)
		get_viewport().set_input_as_handled()


func _drop_target_at(screen_pos: Vector2) -> Unit:
	var u := field.unit_at(field.get_global_transform().affine_inverse() * screen_pos)
	return u if u != null and can_drop_on(drag_payload, u) else null


func _end_drag() -> void:
	drag_payload = {}
	drag_ghost.visible = false
	field.set_drop_hover(null)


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
	again.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/draft.tscn"))
	box.add_child(again)
	var menu := _make_button("Menu principal")
	menu.pressed.connect(_go_to_menu)
	box.add_child(menu)


func _go_to_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/menu.tscn")


# ---------- Faixa do meio: prévia, avisos e painel de escolhas ----------

## Retângulo da tela entre os peões dos dois times, onde não há unidades.
## Deixa livre a lateral direita, onde fica o círculo da habilidade.
func _middle_band() -> Rect2:
	var top := field.art_to_screen(Vector2(0, 590))
	var bottom := field.art_to_screen(Vector2(0, 845))
	var margin := 10.0
	var right_free := CIRCLE_SIZE.x + 18.0
	return Rect2(Vector2(margin, top.y), Vector2(size.x - margin - right_free, bottom.y - top.y))


func _on_field_resized() -> void:
	field.queue_redraw()
	_layout_middle()


func _layout_middle() -> void:
	if choice_panel == null:
		return
	var band := _middle_band()
	var info_width := minf(band.size.x, 600.0)
	# A largura do texto precisa ser fixada antes de medir a altura: com quebra de linha
	# automática e largura zero, o Label quebra letra por letra e a caixa fica gigante.
	var style := info_box.get_theme_stylebox("panel")
	var padding := style.get_minimum_size()
	info_label.size.x = info_width - padding.x
	var available_height := maxf(1.0, floorf(band.size.y - padding.y))
	var text_height := info_label.get_minimum_size().y
	info_scroll.custom_minimum_size.y = minf(text_height, available_height)
	info_box.size = Vector2(info_width, info_scroll.custom_minimum_size.y + padding.y)
	info_box.position = Vector2(band.get_center().x - info_width / 2.0, band.get_center().y - info_box.size.y / 2.0)
	hint_label.size = Vector2(band.size.x, 40)
	hint_label.position = Vector2(band.position.x, band.position.y - 6)
	var panel_size := choice_panel.get_combined_minimum_size()
	var width := minf(band.size.x, 620.0)
	choice_panel.size = Vector2(width, panel_size.y)
	choice_panel.position = Vector2(band.get_center().x - width / 2.0, band.get_center().y - panel_size.y / 2.0)


## Aviso curto no meio do campo, que some sozinho.
func _hint(text: String) -> void:
	_add_log(text)
	if hint_label == null:
		return
	hint_label.text = text
	_layout_middle()
	if hint_tween != null:
		hint_tween.kill()
	hint_label.modulate.a = 1.0
	hint_tween = create_tween()
	hint_tween.tween_interval(1.4 * maxf(delay_scale, 0.01))
	hint_tween.tween_property(hint_label, "modulate:a", 0.0, 0.4)


func _open_choice_panel(mode: String) -> void:
	preview_target = null
	panel_mode = mode
	choice_panel.visible = true


func _close_choice_panel() -> void:
	panel_mode = ""
	if choice_panel != null:
		choice_panel.visible = false
	if drag_ghost != null and not drag_payload.is_empty():
		_end_drag()


func _add_log(text: String) -> void:
	log_lines.append(text)
	while log_lines.size() > 30:
		log_lines.pop_front()


func _unit_status(u: Unit) -> String:
	var parts: Array[String] = ["ATK %d · DEF %d · SPD %d" % [_effective_attack(u), defense_of(u), u.effective_spd()]]
	if u.kind == Unit.Kind.WARRIOR:
		parts.push_front(GameData.CLASSES[u.class_id]["name"])
		parts.append("Crít. %d%% · +%d%% dano · Contra %d%%" % [u.effective_critical_chance(), u.effective_critical_bonus(), u.effective_counter_chance()])
		parts.append("Nv %d · runas %d/%d" % [u.level, u.runes.size(), u.max_slots()])
	return "  ·  ".join(parts)


## Textos de turno e de prévia do confronto.
func band_lines() -> Array[String]:
	var who := TEAM_NAMES[current_team]
	if winner >= 0:
		who = "fim do duelo"
	elif ai_controls[1] and not ai_controls[0]:
		who = "Seu turno" if current_team == 0 else "Turno da IA"
	else:
		who = "Turno do " + who
	var line1 := "Rodada %d · %s" % [round_num, who]
	line1 += _attacks_indicator()
	var line2 := ""
	if selected != null and preview_target != null:
		var p := preview(selected, preview_target)
		var first: Unit = p["first"]
		var second: Unit = p["second"]
		# who() mostra o time ("G4 Azul"): sem isso, "G4 golpeia G4" fica ambíguo (B3).
		var critical_outcomes: Array = p["critical_outcomes"]
		var first_damage: int = p.get("first_impact", p["first_hit"])
		line2 = "%s golpeia 1º: −%d em %s" % [who(first), first_damage, who(second)]
		if p["second_dies"]:
			line2 += " (cai!)"
		elif p["second_strikes"]:
			var second_damage: int = p.get("second_impact", p["second_hit"])
			line2 += " · revide −%d" % second_damage
			if p["first_dies"]:
				line2 += " (cai!)"
		else:
			line2 += " · sem revide"
		var reactions: Array = p["reactions"]
		if not reactions.is_empty():
			line2 += " · reação: %s" % ", ".join(PackedStringArray(reactions))
		line2 += _critical_preview_text(p, critical_outcomes)
	return [line1, line2]


func _attacks_indicator() -> String:
	if winner >= 0 or not _is_human(current_team):
		return ""
	return " · Ataques %d/%d" % [attacks_used[current_team], attacks_per_turn]


func _neighbor_preview_text(outcome: Dictionary, previous: Dictionary = {}, conditional := false) -> String:
	var text := ""
	var neighbors: Dictionary = outcome.get("neighbor_damage", {})
	for neighbor: Unit in neighbors:
		var total: int = neighbors[neighbor]
		var damage := total - int(previous.get(neighbor, 0))
		if damage <= 0:
			continue
		var fall := ""
		if total >= neighbor.hp:
			fall = " (pode cair)" if conditional else " (cai!)"
		text += "\n%s −%d%s" % [who(neighbor), damage, fall]
	return text


func _critical_preview_text(normal: Dictionary, outcomes: Array) -> String:
	var first: Unit = normal["first"]
	var second: Unit = normal["second"]
	var text := ""
	var second_low := -1
	var second_high := 0
	var second_can_kill := false
	var second_changes_reaction := false
	var without_second_critical := normal
	var extra_line := ""
	var show_normal_neighbors: bool = normal.get("star_splash", false)
	for outcome: Dictionary in outcomes:
		if outcome.get("extra_counter", false):
			if extra_line == "" and not outcome["extra_critical"] and not outcome["first_critical"] and not outcome["second_critical"]:
				var defender: Unit = preview_target if preview_target != null else (second if first == selected else first)
				extra_line = "\nContra-ataque extra (%d%%) −%d" % [defender.effective_counter_chance(), outcome["extra_hit"]]
				if outcome.get("extra_reaction", "") != "":
					extra_line += " · " + str(outcome["extra_reaction"])
				var attacker_dies: bool = outcome["first_dies"] if outcome["first"] == selected else outcome["second_dies"]
				if attacker_dies:
					extra_line += " · pode derrubar"
				if outcome.get("extra_star_splash", false):
					show_normal_neighbors = true
					extra_line += _neighbor_preview_text(outcome, normal.get("neighbor_damage", {}), true)
			continue
		if outcome["second_critical"]:
			var dmg: int = outcome["second_hit"]
			second_low = dmg if second_low < 0 else mini(second_low, dmg)
			second_high = maxi(second_high, dmg)
			second_can_kill = second_can_kill or outcome["first_dies"]
			second_changes_reaction = second_changes_reaction 				or outcome["reactions"] != without_second_critical["reactions"]
		elif outcome["first_critical"]:
			without_second_critical = outcome
			text += "\nCrítico 1º (%d%%) −%d" % [first.effective_critical_chance(), outcome["first_hit"]]
			if outcome["second_dies"] and not normal["second_dies"]:
				text += " · alvo cai, sem revide"
			elif normal["second_strikes"] and not outcome["second_strikes"]:
				text += " · sem revide"
			elif outcome["second_strikes"] and outcome["second_hit"] != normal["second_hit"]:
				text += " · revide −%d" % outcome["second_hit"]
			if outcome["reactions"] != normal["reactions"]:
				var names := PackedStringArray(outcome["reactions"])
				text += " · sem reação" if names.is_empty() else " · " + ", ".join(names)
	if second_low >= 0:
		var damage_range := "−%d" % second_low if second_low == second_high else "−%d a −%d" % [second_low, second_high]
		text += "\nCrítico 2º (%d%%) %s" % [second.effective_critical_chance(), damage_range]
		if second_can_kill and not normal["first_dies"]:
			text += " · pode derrubar"
		if second_changes_reaction:
			text += " · reação pode mudar"
	var normal_neighbors := _neighbor_preview_text(normal) if show_normal_neighbors else ""
	return normal_neighbors + text + extra_line


# ---------- Atualização ----------

func _update_ui() -> void:
	if hud_turn == null:
		return
	var lines := band_lines()
	var can := _can_act_now()
	var team := current_team if _is_human(current_team) else 0
	hud_turn.text = lines[0]
	if field.is_confrontation_active():
		hud_turn.text = ("Rodada %d · Confronto" % round_num) + _attacks_indicator()
	elif busy and not _is_human(current_team):
		hud_turn.text = "Rodada %d · IA jogando..." % round_num
	elif busy:
		hud_turn.text = ("Rodada %d · peões atacando..." % round_num) + _attacks_indicator()
	hud_wallet.text = "Ouro %d · Diam. %d" % [gold[team], diamonds[team]]

	_update_info_box(lines[1])
	_update_circles(can)
	if panel_mode != "" and not can:
		_close_choice_panel()
	if panel_mode != "":
		_update_choice_panel(can)
	_layout_middle()
	field.queue_redraw()


func _update_info_box(preview_line: String) -> void:
	var text := ""
	if winner < 0 and preview_target != null and preview_line != "":
		text = preview_line
		if _can_act_now():
			text += "\nToque de novo no alvo para atacar."
	elif winner < 0 and selected != null and _can_act_now():
		text = "%s  ·  %s" % [selected.short_label(), _unit_status(selected)]
	if info_label.text != text:
		info_scroll.scroll_vertical = 0
		info_label.text = text
	info_box.visible = text != "" and panel_mode == ""


func _update_circles(can: bool) -> void:
	var team := current_team
	var my_team := current_team if _is_human(current_team) else 0
	var champ := champion_of(my_team)
	if champ != null:
		var d: Dictionary = GameData.CHAMPIONS[champ.champion_id]
		var cd := champ.ability_cooldown
		ability_btn.placeholder_text = champ.unit_name
		ability_btn.accent = Battlefield.TEAM_COLORS[my_team]
		if ability_btn.icon_path != UI_ICONS + "habilidade_%s.png" % champ.champion_id:
			ability_btn.set_icon(UI_ICONS + "habilidade_%s.png" % champ.champion_id)
		ability_btn.tooltip_text = "%s: %s" % [d["ability"], d["desc"]]
		ability_btn.refresh(str(cd) if cd > 0 else "", d["ability"],
				not can or champ.acted or cd > 0 or my_team != current_team)
	else:
		ability_btn.refresh("", "", true)

	var pending_runes := not (rune_options[team] as Array).is_empty()
	var rune_badge := "!" if pending_runes else (str(draws[team]) if draws[team] > 0 else "")
	rune_btn.refresh(rune_badge if can else "", "", not can or (draws[team] <= 0 and not pending_runes))

	var pending_choice := not (choices[team] as Array).is_empty()
	var can_open := can_open_chest(team, 0) or can_open_chest(team, 1)
	chest_btn.refresh("!" if can and (pending_choice or can_open) else "", "", not can)
	end_btn.accent = Color("ffd23f") if can and attacks_remaining(team) == 0 else END_TURN_COLOR
	end_btn.refresh("", "", not can)


func _update_choice_panel(can: bool) -> void:
	var team := current_team
	var showing_cards: Array = []
	if panel_mode == "runes":
		var options: Array = rune_options[team]
		choice_title.text = "Arraste uma runa até um guerreiro  ·  puxadas: %d" % draws[team]
		for id: String in options:
			showing_cards.append({"kind": "rune", "title": GameData.RUNES[id]["name"],
					"detail": rune_desc(id), "color": GameData.RUNES[id]["color"]})
		chest_row.visible = false
	else:
		var options: Array = choices[team]
		chest_row.visible = options.is_empty()
		if options.is_empty():
			choice_title.text = "Baús  ·  %d/%d neste turno" % [chests_opened[team], GameData.CHESTS_PER_TURN]
			_update_chest_buttons(can)
		else:
			choice_title.text = "Arraste um power-up até uma unidade sua"
			for p: Dictionary in options:
				showing_cards.append({"kind": "powerup", "title": STAT_NAMES[p["stat"]] + " +%d" % p["value"],
						"detail": GameData.RARITIES[p["rarity"]]["name"], "color": GameData.RARITIES[p["rarity"]]["color"]})
	card_row.visible = not showing_cards.is_empty()
	for i in choice_cards.size():
		var card := choice_cards[i]
		card.visible = i < showing_cards.size()
		if card.visible:
			var c: Dictionary = showing_cards[i]
			card.setup({"kind": c["kind"], "index": i}, c["title"], c["detail"], c["color"])


func _update_chest_buttons(can: bool) -> void:
	var team := current_team
	for i in chest_btns.size():
		var c: Dictionary = GameData.CHESTS[i]
		var currency := "ouro" if c["currency"] == "gold" else "diam."
		var best: String = c["weights"].keys().back()
		chest_btns[i].text = "%s\n%d %s · até %s" % [c["name"], c["cost"], currency, GameData.RARITIES[best]["name"]]
		chest_btns[i].disabled = not can or not can_open_chest(team, i)
