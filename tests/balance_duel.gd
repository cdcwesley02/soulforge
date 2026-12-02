extends "res://scripts/game.gd"
## Instrumentação do duelo para as simulações pareadas.

class SimulationField extends Battlefield:
	func add_popup(_u: Unit, _text: String, _color: Color) -> void:
		# O deslocamento visual consome um valor aleatório no duelo normal.
		randf_range(-12, 12)


var fury_bonus := 2 * GameData.STAT_SCALE
var guard_bonus := GameData.STAT_SCALE
var berserker_base_atk: int = GameData.CLASSES["berserker"]["atk"]
var second_team_gold := GameData.SECOND_TEAM_BONUS_GOLD
var second_team_diamonds := GameData.SECOND_TEAM_BONUS_DIAMONDS
var second_team_draws := GameData.SECOND_TEAM_BONUS_DRAW
var second_team_heal := GameData.SECOND_TEAM_OPENING_HEAL
var resources: Array[Dictionary] = [{}, {}]
var first_exposed := [-1, -1]
var passives := {
	"fury_lethal": 0, "execution_lethal": 0, "assassin_first_lethal": 0,
	"prayer_heal": 0, "prayer_empty": 0, "prayer_opportunities": 0,
	"prayer_targets": 0, "prayer_next_actions": 0,
}
var guard_positions := {
	"centro": {"hits": 0, "prevented": 0, "direct_saves": 0, "next_actions": 0},
	"ponta": {"hits": 0, "prevented": 0, "direct_saves": 0, "next_actions": 0},
}
var mage_openings: Dictionary[Unit, Dictionary] = {}
var protected_survivors: Dictionary[Unit, String] = {}
var healed_targets: Dictionary[Unit, bool] = {}
var strike_counter := false
var defensive_initiative := false


func _new_preview_game():
	var simulation = super()
	simulation.fury_bonus = fury_bonus
	simulation.guard_bonus = guard_bonus
	simulation.second_team_gold = second_team_gold
	simulation.second_team_diamonds = second_team_diamonds
	simulation.second_team_draws = second_team_draws
	simulation.second_team_heal = second_team_heal
	return simulation


func _init_economy() -> void:
	var second := 1 - first_team
	gold[second] += second_team_gold
	diamonds[second] += second_team_diamonds
	draws[second] += second_team_draws


func _second_team_opening_heal() -> int:
	return second_team_heal


func _build_ui() -> void:
	field = SimulationField.new()
	add_child(field)


func _update_ui() -> void:
	pass


func _wait(_seconds: float) -> void:
	pass


func _ai_turn() -> void:
	# Um quadro por turno evita encadear as chamadas síncronas de fim de turno.
	await get_tree().process_frame
	if is_inside_tree() and winner < 0:
		await super._ai_turn()


func _setup_teams() -> void:
	super._setup_teams()
	for u in units_of(0, Unit.Kind.WARRIOR) + units_of(1, Unit.Kind.WARRIOR):
		if u.class_id == "berserker":
			u.atk = berserker_base_atk
		if u.class_id == "mago":
			mage_openings[u] = {
				"team": u.team, "slot": u.slot, "rune": u.runes[0],
				"first_reaction_turn": -1, "died_before_reaction": false,
			}


func _effective_attack(u: Unit, target: Unit = null, u_hp := -1) -> int:
	var power := super._effective_attack(u, target, u_hp)
	var hp := u.hp if u_hp < 0 else u_hp
	if u.class_id == "berserker" and hp * 2 <= u.max_hp:
		return power - GameData.FURY_ATK + fury_bonus
	return power


func defense_of(u: Unit) -> int:
	var value := super.defense_of(u)
	if value > u.effective_defense():
		return value - GameData.GUARD_NEIGHBOR_DEF + guard_bonus
	return value


func engage(att: Unit, def: Unit) -> void:
	_record_action(att)
	defensive_initiative = strikes_first(att, def) == def
	super.engage(att, def)


func use_champion_ability(u: Unit) -> void:
	_record_action(u)
	super.use_champion_ability(u)


func _record_action(u: Unit) -> void:
	if protected_survivors.has(u):
		var position := protected_survivors[u]
		guard_positions[position]["next_actions"] += 1
		protected_survivors.erase(u)
	if healed_targets.erase(u):
		passives["prayer_next_actions"] += 1


func _strike(src: Unit, dst: Unit, counter: bool) -> void:
	strike_counter = counter
	super._strike(src, dst, counter)
	strike_counter = false


func _hit(att: Unit, target: Unit, power: int, ignore_def := false, critical := false, counter := false) -> void:
	if not ignore_def and not _blocked(target):
		var armor := defense_of(target)
		var base_armor := target.effective_defense()
		if att.has_rune("penetracao"):
			@warning_ignore("integer_division")
			armor /= 2
			@warning_ignore("integer_division")
			base_armor /= 2
		var damage := _damage_vs_armor(att, power, armor, counter)
		if critical:
			damage = _critical_damage(att, damage)
		if damage >= target.hp:
			if att.class_id == "assassino":
				if not strike_counter and not defensive_initiative:
					passives["assassin_first_lethal"] += 1
				if target.hp * 2 <= target.max_hp:
					_record_bonus_lethal(att, target, "execution_lethal", GameData.EXECUTE_ATK, armor, critical)
			elif att.class_id == "berserker" and att.hp * 2 <= att.max_hp:
				_record_bonus_lethal(att, target, "fury_lethal", fury_bonus, armor, critical)
		if armor > base_armor:
			var unprotected := _damage_vs_armor(att, power, base_armor, counter)
			_record_guard(target, damage, _critical_damage(att, unprotected) if critical else unprotected)
	super._hit(att, target, power, ignore_def, critical, counter)


func _record_bonus_lethal(att: Unit, target: Unit, key: String, bonus: int, armor: int, critical: bool) -> void:
	var without_bonus := _effective_attack(att, target) - bonus
	var damage := _damage_vs_armor(att, without_bonus, armor, strike_counter)
	if (_critical_damage(att, damage) if critical else damage) < target.hp:
		passives[key] += 1


func _record_guard(target: Unit, damage: int, unprotected: int) -> void:
	for guard in units:
		if guard.team != target.team or guard.class_id != "guardiao" or not guard.is_alive():
			continue
		if absi(guard.slot - target.slot) != 1:
			continue
		var position := "ponta" if guard.slot in [0, 5] else "centro"
		var stats: Dictionary = guard_positions[position]
		stats["hits"] += 1
		stats["prevented"] += unprotected - damage
		if unprotected >= target.hp and damage < target.hp:
			stats["direct_saves"] += 1
			protected_survivors[target] = position
		break


func _prayer(team: int) -> void:
	var before := {}
	var missing: int = 0
	for u in units_of(team):
		if u.kind != Unit.Kind.PAWN:
			before[u] = u.hp
			missing += u.max_hp - u.hp
		if u.class_id == "curandeiro" and u.is_alive():
			passives["prayer_opportunities"] += 1
	if missing == 0:
		for healer in units_of(team, Unit.Kind.WARRIOR):
			if healer.class_id == "curandeiro" and healer.is_alive():
				passives["prayer_empty"] += 1
	super._prayer(team)
	for u: Unit in before:
		var healed: int = u.hp - before[u]
		if healed > 0:
			passives["prayer_heal"] += healed
			passives["prayer_targets"] += 1
			healed_targets[u] = true


func _explode(att: Unit, target: Unit, counts: Dictionary) -> void:
	if mage_openings.has(att) and mage_openings[att]["first_reaction_turn"] < 0:
		mage_openings[att]["first_reaction_turn"] = turns_started[att.team]
	super._explode(att, target, counts)


func _on_death(u: Unit, killer: Unit, killer_team: int) -> void:
	protected_survivors.erase(u)
	healed_targets.erase(u)
	if mage_openings.has(u) and mage_openings[u]["first_reaction_turn"] < 0:
		mage_openings[u]["died_before_reaction"] = true
	super._on_death(u, killer, killer_team)
	if u.kind == Unit.Kind.WARRIOR and first_exposed[u.team] < 0:
		if units_of(u.team, Unit.Kind.WARRIOR).size() <= GameData.CHAMPION_GUARD:
			first_exposed[u.team] = round_num


func equip_rune_option(team: int, index: int, target: Unit) -> bool:
	var equipped := super.equip_rune_option(team, index, target)
	if equipped:
		_record_resource(target, "runes")
	return equipped


func choose_powerup(team: int, index: int, target: Unit) -> String:
	var chosen := super.choose_powerup(team, index, target)
	if not chosen.is_empty():
		_record_resource(target, "chests")
	return chosen


func _record_resource(target: Unit, key: String) -> void:
	if not resources[target.team].has(target.class_id):
		resources[target.team][target.class_id] = {"runes": 0, "chests": 0}
	resources[target.team][target.class_id][key] += 1
