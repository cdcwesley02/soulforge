extends SceneTree
## Uso: godot --headless --path . --script res://tests/analyze_balance.gd --
##       --conjunto referencia arquivo1.jsonl arquivo2.jsonl
##       --conjunto escudo arquivo3.jsonl arquivo4.jsonl --controle referencia
## Arquivos sem --conjunto são agrupados sob o nome "amostra".

const Z_95 := 1.959963984540054
const BOOTSTRAP_SEED := 3972
const BOOTSTRAP_REPLICATES := 5000
const METRICS := ["Quem começa (p.p.)", "Guardião (p.p.)", "Berserker (p.p.)", "Rodadas"]


func _initialize() -> void:
	quit(_run(OS.get_cmdline_user_args()))


func _run(args: PackedStringArray) -> int:
	var files_by_group := {}
	var groups := {}
	var control := ""
	var label := "amostra"
	var index := 0
	while index < args.size():
		var arg := args[index]
		index += 1
		if arg in ["--conjunto", "--controle"]:
			if index == args.size() or args[index].begins_with("--"):
				return _error("Falta o nome após %s." % arg)
			if arg == "--conjunto":
				label = args[index]
				if files_by_group.has(label):
					return _error("Conjunto repetido: %s." % label)
				files_by_group[label] = []
			else:
				control = args[index]
			index += 1
		elif arg.begins_with("--"):
			return _error("Opção desconhecida: %s." % arg)
		else:
			if not files_by_group.has(label):
				files_by_group[label] = []
			files_by_group[label].append(arg)
	if files_by_group.is_empty() or (control != "" and not files_by_group.has(control)):
		return _error("Informe arquivos JSONL e, se usado, um conjunto válido como controle.")
	for name: String in files_by_group:
		if files_by_group[name].is_empty():
			return _error("Conjunto sem arquivos: %s." % name)
		var rows := _read_group(files_by_group[name])
		if rows.is_empty():
			return 1
		groups[name] = rows

	print("| Conjunto | Duelos | Quem começa (IC 95% Wilson) | Guardião | Berserker | Rodadas | Draft IA vs. aleatório |")
	print("| --- | ---: | ---: | ---: | ---: | ---: | ---: |")
	for name: String in groups:
		_print_summary(name, groups[name])
	for name: String in groups:
		_print_details(name, groups[name])
	if control != "":
		print("\n| Conjunto − %s | Métrica | Diferença | IC 95%% pareado |" % control)
		print("| --- | --- | ---: | ---: |")
		for name: String in groups:
			if name != control and not _print_paired(name, groups[control], groups[name]):
				return 1
	return 0


func _read_group(paths: Array) -> Dictionary:
	var rows := {}
	for path: String in paths:
		var input := FileAccess.open(path, FileAccess.READ)
		if input == null:
			_error("Não foi possível abrir %s." % path)
			return {}
		var line_number := 0
		while input.get_position() < input.get_length():
			line_number += 1
			var line := input.get_line()
			if line.strip_edges().is_empty():
				continue
			var row: Variant = JSON.parse_string(line)
			if not _valid_row(row):
				_error("%s:%d não é um duelo válido com vencedor." % [path, line_number])
				return {}
			var key := "%d:%d" % [int(row.seed), int(row.index)]
			if rows.has(key):
				_error("%s:%d repete o cenário %s no conjunto." % [path, line_number, key])
				return {}
			rows[key] = row
	if rows.is_empty():
		_error("Nenhum duelo em %s." % str(paths))
	return rows


func _valid_row(value: Variant) -> bool:
	if not value is Dictionary:
		return false
	for field in ["winner", "first_team", "smart_team", "index", "seed", "rounds"]:
		var number: Variant = value.get(field)
		if not (number is int or (number is float and is_finite(number) and number == floor(number))):
			return false
	return int(value.winner) in [0, 1] and int(value.first_team) in [0, 1] \
		and int(value.smart_team) in [-1, 0, 1] \
		and value.get("classes") is Array and value.classes.size() == 2 \
		and value.classes[0] is Array and value.classes[1] is Array \
		and value.get("champions") is Array and value.champions.size() == 2 \
		and value.index >= 0 and value.rounds >= 1


func _picks(row: Dictionary, team: int) -> Vector2i:
	return Vector2i(row.classes[team].count("guardiao"), row.classes[team].count("berserker"))


func _print_summary(label: String, rows: Dictionary) -> void:
	var first_wins := 0
	var class_wins := Vector2i.ZERO
	var class_picks := Vector2i.ZERO
	var rounds := 0
	var smart_duels := 0
	var smart_wins := 0
	for row: Dictionary in rows.values():
		first_wins += int(row.winner == row.first_team)
		class_wins += _picks(row, int(row.winner))
		class_picks += _picks(row, 0) + _picks(row, 1)
		rounds += int(row.rounds)
		if row.smart_team >= 0:
			smart_duels += 1
			smart_wins += int(row.winner == row.smart_team)
	var n := rows.size()
	var first_rate := float(first_wins) / n
	var interval := _wilson(first_rate, n)
	print("| %s | %d | %.2f%% (%.2f%%–%.2f%%) | %s | %s | %.3f | %s |" % [
		label, n, first_rate * 100.0, interval.x * 100.0, interval.y * 100.0,
		_percent(class_wins.x, class_picks.x), _percent(class_wins.y, class_picks.y),
		float(rounds) / n, _percent(smart_wins, smart_duels),
	])


func _percent(wins: int, total: int) -> String:
	return "%.2f%%" % (100.0 * wins / total) if total > 0 else "—"


func _print_details(label: String, rows: Dictionary) -> void:
	var classes := {}
	var champions := {}
	var reactions := {}
	var reaction_duels := 0
	var exposed_duels := 0
	var exposure_rounds := 0
	for row: Dictionary in rows.values():
		for team in 2:
			var won := int(row.winner) == team
			for class_id: String in row.classes[team]:
				_record_pick(classes, class_id, won)
			_record_pick(champions, row.champions[team], won)
		var exposure: Array = row.get("first_exposed", []).filter(func(round_number): return round_number > 0)
		if not exposure.is_empty():
			exposed_duels += 1
			exposure_rounds += int(exposure.min())
		if row.get("reaction_names") is Dictionary:
			reaction_duels += 1
			for reaction: String in row.reaction_names:
				reactions[reaction] = int(reactions.get(reaction, 0)) + int(row.reaction_names[reaction])

	print("\n| %s | Vitórias | Escolhas | Taxa (IC 95%% Wilson) |" % label)
	print("| --- | ---: | ---: | ---: |")
	for group in [classes, champions]:
		var ids: Array = group.keys()
		ids.sort()
		for id: String in ids:
			var counts: Vector2i = group[id]
			var rate := float(counts.x) / counts.y
			var interval := _wilson(rate, counts.y)
			print("| %s | %d | %d | %.2f%% (%.2f%%–%.2f%%) |" % [
				id, counts.x, counts.y, rate * 100.0, interval.x * 100.0, interval.y * 100.0,
			])
	if exposed_duels > 0:
		print("\nPrimeira exposição do campeão: %.3f rodada em %d/%d duelos." % [
			float(exposure_rounds) / exposed_duels, exposed_duels, rows.size(),
		])
	if reaction_duels > 0:
		var total := 0
		for count: int in reactions.values():
			total += count
		print("\nReações em %d/%d duelos instrumentados: %d (%.3f por duelo)." % [
			reaction_duels, rows.size(), total, float(total) / reaction_duels,
		])
		var names := reactions.keys()
		names.sort()
		for name: String in names:
			print("- %s: %d (%.3f por duelo)" % [name, reactions[name], float(reactions[name]) / reaction_duels])


func _record_pick(picks: Dictionary, id: String, won: bool) -> void:
	picks[id] = picks.get(id, Vector2i.ZERO) + Vector2i(int(won), 1)


func _wilson(rate: float, n: int) -> Vector2:
	var z_squared := Z_95 * Z_95
	var denominator := 1.0 + z_squared / n
	var center := (rate + z_squared / (2.0 * n)) / denominator
	var margin := Z_95 * sqrt(rate * (1.0 - rate) / n + z_squared / (4.0 * n * n)) / denominator
	return Vector2(center - margin, center + margin)


func _print_paired(label: String, base: Dictionary, candidate: Dictionary) -> bool:
	if base.size() != candidate.size():
		_error("O conjunto %s tem tamanho diferente do controle." % label)
		return false
	var keys := base.keys()
	keys.sort()
	var deltas: Array[Vector4] = []
	var totals: Array[Vector4] = []
	var overall_delta := Vector4.ZERO
	var overall_total := Vector4.ZERO
	for key: String in keys:
		var reference: Dictionary = base[key]
		var variant: Dictionary = candidate.get(key, {})
		if variant.is_empty() or reference.first_team != variant.first_team \
				or reference.classes != variant.classes or reference.champions != variant.champions \
				or reference.smart_team != variant.smart_team:
			_error("O cenário %s de %s difere do controle." % [key, label])
			return false
		var picks := _picks(reference, 0) + _picks(reference, 1)
		var class_delta := _picks(variant, int(variant.winner)) - _picks(reference, int(reference.winner))
		var first_delta := int(variant.winner == variant.first_team) - int(reference.winner == reference.first_team)
		var delta := Vector4(first_delta, class_delta.x, class_delta.y, variant.rounds - reference.rounds)
		var total := Vector4(1, picks.x, picks.y, 1)
		deltas.append(delta)
		totals.append(total)
		overall_delta += delta
		overall_total += total

	var samples := _bootstrap(deltas, totals)
	for metric in METRICS.size():
		if overall_total[metric] == 0.0:
			print("| %s | %s | — | — |" % [label, METRICS[metric]])
			continue
		var distribution: PackedFloat64Array = samples[metric]
		distribution.sort()
		var scale := 100.0 if metric < 3 else 1.0
		var precision := "%+.2f" if metric < 3 else "%+.3f"
		var point := precision % (scale * overall_delta[metric] / overall_total[metric])
		var low := precision % (scale * distribution[floori(distribution.size() * 0.025)])
		var high := precision % (scale * distribution[ceili(distribution.size() * 0.975) - 1])
		print("| %s | %s | %s | %s a %s |" % [label, METRICS[metric], point, low, high])
	return true


func _bootstrap(deltas: Array[Vector4], totals: Array[Vector4]) -> Array[PackedFloat64Array]:
	var rng := RandomNumberGenerator.new()
	rng.seed = BOOTSTRAP_SEED
	var samples: Array[PackedFloat64Array] = [[], [], [], []]
	var size := deltas.size()
	for _replicate in BOOTSTRAP_REPLICATES:
		var delta := Vector4.ZERO
		var total := Vector4.ZERO
		for _draw in size:
			var index := rng.randi_range(0, size - 1)
			delta += deltas[index]
			total += totals[index]
		for metric in METRICS.size():
			if total[metric] > 0.0:
				samples[metric].append(delta[metric] / total[metric])
	return samples


func _error(message: String) -> int:
	push_error(message)
	return 1
