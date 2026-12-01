extends SceneTree
## B6: tocar num campeão protegido cancela a confirmação do alvo anterior.

const DUEL_PATH := "res://scenes/game.tscn"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(6)
	var duel := load(DUEL_PATH) as PackedScene
	var game = duel.instantiate()
	if not game.has_method("units_of"):
		game.free()
		push_error("B6: o script do duelo não carregou.")
		quit(1)
		return
	game.delay_scale = 0.0
	root.add_child(game)
	await process_frame

	var warrior: Unit = game.units_of(0, Unit.Kind.WARRIOR)[0]
	var pawn: Unit = game.units_of(1, Unit.Kind.PAWN)[0]
	var champion: Unit = game.champion_of(1)
	var initial_hp := pawn.hp

	game.field.unit_pressed.emit(warrior)
	game.field.unit_pressed.emit(pawn)
	var showed_preview: bool = game.preview_target == pawn
	game.field.unit_pressed.emit(champion)
	var cleared_preview: bool = game.preview_target == null and game.selected == warrior
	game.field.unit_pressed.emit(pawn)
	var requires_confirmation: bool = game.preview_target == pawn and not warrior.acted and pawn.hp == initial_hp
	game.field.unit_pressed.emit(pawn)
	var confirmed: bool = game.preview_target == null and warrior.acted and pawn.hp < initial_hp

	game.free()
	if not (showed_preview and cleared_preview and requires_confirmation and confirmed):
		push_error("B6 falhou: prévia=%s, cancelamento=%s, nova confirmação=%s, ataque=%s" % [
			showed_preview, cleared_preview, requires_confirmation, confirmed,
		])
		quit(1)
		return
	print("B6 passou.")
	quit(0)
