extends "res://scripts/game.gd"
## Versão instrumentada do duelo para a caça de bugs (tests/hunt_bugs.gd).
## Antes de cada confronto, guarda a prévia; depois, compara com o que aconteceu de fato.

var probe_issues: Array[String] = []
var engages_checked := 0


func engage(att: Unit, def: Unit) -> void:
	# Só compara quando nada fora da prévia mexe na vida: sem runas elementais, Vampirismo,
	# nem passivas automáticas que mudam vida no meio do confronto.
	var clean := att.elemental_runes().is_empty() and def.elemental_runes().is_empty() \
			and not att.has_rune("vampirismo") and not def.has_rune("vampirismo")
	var p := preview(att, def) if att.kind != Unit.Kind.CHAMPION else {}
	var att_hp := att.hp
	var def_hp := def.hp
	super.engage(att, def)
	if p.is_empty() or not clean:
		return
	engages_checked += 1
	var first: Unit = p["first"]
	var second: Unit = p["second"]
	var exp_second := maxi(0, (def_hp if second == def else att_hp) - int(p["first_dmg"]))
	var exp_first := (att_hp if first == att else def_hp)
	if p["second_strikes"]:
		exp_first = maxi(0, exp_first - int(p["second_dmg"]))
	var got_second := second.hp if second in units else 0
	var got_first := first.hp if first in units else 0
	if got_second != exp_second or got_first != exp_first:
		probe_issues.append("prévia ≠ golpe: %s x %s, prévia %s/%s, real %d/%d (classes %s x %s)" % [
			who(att), who(def), exp_first, exp_second, got_first, got_second, att.class_id, def.class_id])
	if bool(p["second_dies"]) != (second not in units):
		probe_issues.append("prévia errou a queda de %s (%s)" % [who(second), second.class_id])
