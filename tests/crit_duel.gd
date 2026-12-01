extends "res://tests/balance_duel.gd"
## Instrumentação do crítico para tests/sim_critical.gd.
## crit_enabled = false desliga a chance crítica e tira a runa Impacto Crítico do saquinho
## (braço de comparação "sem crítico").

var collect_metrics := true
var crit_enabled := true
var counter_enabled := true
var crit := {
	"extra_counters": {}, "extra_kills": 0, "engages_vs_warrior": 0,
	"strikes": {}, "crits": {}, "counter_crits": 0, "attack_crits": 0,
	"crit_kills": {"pawn": 0, "warrior": 0, "champion": 0},
	"crit_damage_bonus": 0,
	"decisions": 0, "decisions_changed": 0, "gambles": 0, "gamble_wins": 0,
	"rune_offered": 0, "rune_taken": {}, "rune_skipped": 0,
}
var _pending_gamble: Dictionary = {}
var _extra_seen := false


func _new_preview_game():
	var simulation = super()
	simulation.collect_metrics = false
	simulation.crit_enabled = crit_enabled
	simulation.counter_enabled = counter_enabled
	return simulation


func _add_log(text: String) -> void:
	if text.contains("contra-ataca"):
		_extra_seen = true
	super(text)


func _critical_chance(src: Unit, dst: Unit) -> float:
	return super(src, dst) if crit_enabled else 0.0


func _counter_chance(def: Unit) -> float:
	return super(def) if counter_enabled else 0.0


func open_rune_bag(team: int) -> bool:
	if crit_enabled:
		return super(team)
	if not (rune_options[team] as Array).is_empty():
		return true
	if draws[team] <= 0:
		return false
	draws[team] -= 1
	var ids: Array = GameData.RUNES.keys().filter(func(id: String) -> bool: return id != "critico")
	ids.shuffle()
	(rune_options[team] as Array).assign(ids.slice(0, GameData.RUNE_OPTIONS))
	return true


func equip_rune_option(team: int, index: int, target: Unit) -> bool:
	var options: Array = rune_options[team]
	if "critico" in options:
		crit["rune_offered"] += 1
		if index < options.size() and options[index] == "critico":
			crit["rune_taken"][target.class_id] = int(crit["rune_taken"].get(target.class_id, 0)) + 1
		else:
			crit["rune_skipped"] += 1
	return super(team, index, target)


func _resolve_strike(src: Unit, dst: Unit, counter: bool, critical: bool) -> void:
	if not collect_metrics:
		super(src, dst, counter, critical)
		return
	var cls := src.class_id if src.kind == Unit.Kind.WARRIOR else ""
	if cls != "":
		crit["strikes"][cls] = int(crit["strikes"].get(cls, 0)) + 1
	var hp_before := dst.hp
	var normal := _preview_hit_damage(src, dst, counter, false)
	var boosted := _preview_hit_damage(src, dst, counter, true) if critical else normal
	var normal_kills := normal >= hp_before
	if critical and not normal_kills and predict_reaction(src, dst) != "":
		var comparison = _copy_for_strikes(src, dst)
		var target: Unit = comparison.units[units.find(dst)]
		comparison._resolve_strike(comparison.units[units.find(src)], target, counter, false)
		normal_kills = not target.is_alive()
		comparison.free()
	super(src, dst, counter, critical)
	if not critical or cls == "":
		return
	crit["crits"][cls] = int(crit["crits"].get(cls, 0)) + 1
	crit["counter_crits" if counter else "attack_crits"] += 1
	crit["crit_damage_bonus"] += mini(boosted, hp_before) - mini(normal, hp_before)
	var died := dst not in units or dst.hp <= 0
	if died and not normal_kills:
		var kind := "champion" if dst.kind == Unit.Kind.CHAMPION else ("warrior" if dst.kind == Unit.Kind.WARRIOR else "pawn")
		crit["crit_kills"][kind] += 1


## Mede as decisões da IA: quantas mudam por causa do crítico e quantas apostam num abate
## que só acontece com crítico.
func _ai_best_action(team: int) -> Dictionary:
	var best := super(team)
	if not crit_enabled or best.is_empty() or best.get("type") != "attack":
		return best
	var best_ev := {}
	var best_normal := {}
	var top_ev := -INF
	var top_normal := -INF
	for u in ready_units(team):
		for e in valid_targets(team):
			var outcomes := _combat_outcomes(u, e)
			var normal := _ai_score_outcome(u, e, outcomes[0])
			var ev := 0.0
			for o in outcomes:
				ev += _ai_score_outcome(u, e, o) * float(o["probability"])
			if ev > top_ev:
				top_ev = ev
				best_ev = {"unit": u, "target": e}
			if normal > top_normal:
				top_normal = normal
				best_normal = {"unit": u, "target": e}
	crit["decisions"] += 1
	if best_ev != best_normal:
		crit["decisions_changed"] += 1
	# Aposta: o ataque escolhido só abate o alvo se sair crítico.
	var att: Unit = best["unit"]
	var def: Unit = best["target"]
	var outcomes := _combat_outcomes(att, def)
	var att_first: bool = outcomes[0]["first"] == att
	var kills_normally: bool = outcomes[0]["second_dies"] if att_first else outcomes[0]["first_dies"]
	var crit_kill := false
	for o in outcomes:
		var kills: bool = o["second_dies"] if att_first else o["first_dies"]
		if kills and (o["first_critical"] or o["second_critical"]):
			crit_kill = true
	if crit_kill and not kills_normally:
		crit["gambles"] += 1
		_pending_gamble = {"target": def}
	return best


func engage(att: Unit, def: Unit) -> void:
	var gamble := _pending_gamble
	_pending_gamble = {}
	if def.kind == Unit.Kind.WARRIOR:
		crit["engages_vs_warrior"] += 1
	_extra_seen = false
	super(att, def)
	var extra := _extra_seen
	if extra:
		crit["extra_counters"][def.class_id] = int(crit["extra_counters"].get(def.class_id, 0)) + 1
		if att not in units or att.hp <= 0:
			crit["extra_kills"] += 1
	if not gamble.is_empty() and gamble["target"] == def and (def not in units or def.hp <= 0):
		crit["gamble_wins"] += 1
