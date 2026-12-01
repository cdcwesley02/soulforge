extends "res://scripts/game.gd"
## Versão instrumentada do duelo para a caça de bugs (tests/hunt_bugs.gd).
## Antes de cada confronto, guarda a prévia; depois, compara com o que aconteceu de fato.

var probe_issues: Array[String] = []
var engages_checked := 0


func engage(att: Unit, def: Unit) -> void:
	# Só compara dano direto. As demais interações têm cenários dirigidos na suíte.
	var clean := att.elemental_runes().is_empty() and def.elemental_runes().is_empty() \
			and not att.has_rune("vampirismo") and not def.has_rune("vampirismo")
	var p := preview(att, def) if att.kind != Unit.Kind.CHAMPION and clean else {}
	var att_hp := att.hp
	var def_hp := def.hp
	super.engage(att, def)
	if p.is_empty():
		return
	engages_checked += 1
	var first: Unit = p["first"]
	var second: Unit = p["second"]
	var first_hp := att_hp if first == att else def_hp
	var second_hp := att_hp if second == att else def_hp
	var got_first := first.hp if first in units else 0
	var got_second := second.hp if second in units else 0
	var outcomes: Array = [p]
	outcomes.append_array(p["critical_outcomes"])
	for outcome: Dictionary in outcomes:
		var expected_first := maxi(0, first_hp - int(outcome["second_dmg"]))
		var expected_second := maxi(0, second_hp - int(outcome["first_dmg"]))
		if got_first == expected_first and got_second == expected_second \
				and bool(outcome["second_dies"]) == (second not in units):
			return
	probe_issues.append("prévia ≠ golpe: %s x %s, vida real %d/%d fora dos %d resultados previstos" % [
		who(att), who(def), got_first, got_second, outcomes.size(),
	])
