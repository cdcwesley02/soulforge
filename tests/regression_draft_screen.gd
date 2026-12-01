extends SceneTree
## Tela do draft: dois toques para escolher, toques durante a vez da IA não valem,
## classe no limite fica desabilitada e o resultado vai para o GameConfig.

const DRAFT_PATH := "res://scenes/draft.tscn"

var failures: Array[String] = []
var draft


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(8)
	var config := root.get_node("/root/GameConfig")
	var old_vs_ai: bool = config.vs_ai
	config.vs_ai = true
	draft = (load(DRAFT_PATH) as PackedScene).instantiate()
	draft.ai_delay = 0.0
	draft.auto_start = false
	draft.state = DraftState.new(0)   # Azul escolhe primeiro
	root.add_child(draft)
	await process_frame

	# Um toque só mostra o detalhe; o segundo escolhe.
	draft.card_pressed("guardiao")
	_expect(draft.state.classes[0].is_empty(), "um toque já escolheu")
	_expect(draft.detail.text.contains("5% de chance") and draft.detail.text.contains("+30% de dano"),
		"O detalhe do Guardião deve exibir os atributos críticos da classe")
	draft.card_pressed("guardiao")
	_expect(draft.state.classes[0] == ["guardiao"], "dois toques não escolheram: %s" % [draft.state.classes[0]])

	# Agora é a vez da IA: toques do jogador não valem.
	var step: int = draft.state.step
	for i in 5:
		draft.card_pressed("mago")
	_expect(draft.state.classes[0] == ["guardiao"], "toque na vez da IA escolheu pelo Azul: %s" % [draft.state.classes[0]])
	_expect(draft.state.step <= step + 2, "toques pularam a vez")

	await _wait_human()
	_expect(draft.state.classes[1].size() == 2, "IA fez %d escolhas, esperava 2" % draft.state.classes[1].size())
	_expect(draft.sides_text(1).contains(GameData.CLASSES[draft.state.classes[1][0]]["short"]), "lado da IA sem as siglas: %s" % draft.sides_text(1))

	# Segundo Guardião do Azul: o terceiro fica desabilitado.
	draft.card_pressed("guardiao")
	draft.card_pressed("guardiao")
	_expect(draft.state.classes[0] == ["guardiao", "guardiao"], "2º guardião: %s" % [draft.state.classes[0]])
	_expect(_card("guardiao") != null and _card("guardiao").disabled, "carta do 3º guardião habilitada")

	# Termina escolhendo sempre a primeira carta habilitada.
	var guard := 0
	while draft.state.phase() != "done" and guard < 40:
		guard += 1
		await _wait_human()
		if draft.state.phase() == "done":
			break
		var b := _first_enabled()
		if b == null:
			failures.append("nenhuma carta habilitada na vez do Azul")
			break
		draft.card_pressed(b.get_meta("id"))
		draft.card_pressed(b.get_meta("id"))
	_expect(draft.state.phase() == "done", "draft não terminou")
	_expect(config.warrior_classes[0].size() == 6 and config.warrior_classes[1].size() == 6, "classes no GameConfig: %s" % [config.warrior_classes])
	_expect(config.champions[0] != "" and config.champions[1] != "", "campeões no GameConfig: %s" % [config.champions])
	_expect(config.first_team == 1, "first_team = %d, esperava 1" % config.first_team)

	draft.free()

	await _test_double_continue()
	await _test_coin_blocks_taps()

	config.vs_ai = old_vs_ai
	config.first_team = 0
	if failures.is_empty():
		print("Tela do draft passou.")
		quit(0)
	else:
		for f in failures:
			push_error("Tela do draft falhou: " + f)
		quit(1)


## Duas chamadas de _continue() ao mesmo tempo (o fim do cara ou coroa e um toque) não podem
## fazer a IA escolher pelo jogador.
func _test_double_continue() -> void:
	draft = (load(DRAFT_PATH) as PackedScene).instantiate()
	draft.ai_delay = 0.05
	draft.auto_start = false
	draft.state = DraftState.new(1)   # Vermelho (IA) escolhe primeiro
	root.add_child(draft)
	draft._continue()
	await _wait_human()
	for i in 10:
		await process_frame
	_expect(draft.state.classes[0].is_empty(), "IA escolheu pelo Azul: %s" % [draft.state.classes[0]])
	_expect(draft.state.classes[1].size() == 1, "IA fez %d escolhas na 1ª vez, esperava 1" % draft.state.classes[1].size())
	draft.free()


## Durante o cara ou coroa, tocar nas cartas não escolhe nada.
func _test_coin_blocks_taps() -> void:
	seed(1)
	draft = (load(DRAFT_PATH) as PackedScene).instantiate()
	draft.ai_delay = 0.05
	draft.auto_start = false
	root.add_child(draft)   # sem state: sorteia e mostra o cara ou coroa
	await process_frame
	_expect(draft.coin_showing, "o cara ou coroa não apareceu")
	var step: int = draft.state.step
	for id: String in ["guardiao", "guardiao", "mago", "mago"]:
		draft.card_pressed(id)
	_expect(draft.state.step == step and draft.pending_id == "", "toque durante o cara ou coroa valeu (step %d)" % draft.state.step)
	draft.free()


func _wait_human() -> void:
	for i in 60:
		if draft.state.phase() == "done" or (draft.state.current_team() == 0 and not draft.ai_busy):
			return
		await process_frame


func _cards() -> Array[Button]:
	var result: Array[Button] = []
	for c in draft.card_box.get_children():
		if c is Button and c.has_meta("id"):
			result.append(c)
	return result


func _card(id: String) -> Button:
	for b in _cards():
		if b.get_meta("id") == id:
			return b
	return null


func _first_enabled() -> Button:
	for b in _cards():
		if not b.disabled:
			return b
	return null


func _expect(cond: bool, message: String) -> void:
	if not cond:
		failures.append(message)
