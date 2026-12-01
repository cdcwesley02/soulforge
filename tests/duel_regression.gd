extends SceneTree

var game
var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.get_node("GameConfig").vs_ai = false
	game = load("res://scenes/game.tscn").instantiate()
	game.delay_scale = 0.0
	root.add_child(game)
	await process_frame
	await check()
	game.free()
	for failure in failures:
		push_error(failure)
	if failures.is_empty():
		print(get_script().resource_path.get_file().get_basename() + " passou.")
	quit(int(not failures.is_empty()))


func check() -> void:
	pass


func fighters(att_class := "guardiao", def_class := "guardiao") -> Array[Unit]:
	var att := Unit.make_warrior(0, 0, att_class)
	var def := Unit.make_warrior(1, 0, def_class)
	game.units.assign([att, def])
	for u: Unit in [att, def]:
		u.runes.clear()
		u.critical_chance = 0
		u.counter_chance = 0
	game.selected = att
	game.preview_target = def
	return [att, def]


func expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
