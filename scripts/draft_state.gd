class_name DraftState
extends RefCounted
## Regras do draft (GDD, seção Draft), sem interface.
## Guerreiros em serpente: A, B B, A A, B B, A A, B B, A — sendo A quem ganhou o cara ou coroa.
## Depois, cada lado escolhe o campeão: B e então A. Quem escolheu primeiro joga em segundo no duelo.

## Vez de cada escolha de guerreiro, relativa a quem escolhe primeiro (0 = A, 1 = B).
const ORDER := [0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0]
const CHAMPION_ORDER := [1, 0]

var first_picker: int
var classes: Array = [[], []]            # ids de classe por time, na ordem das posições
var champions: Array[String] = ["", ""]
var step := 0                            # escolhas feitas (guerreiros + campeões)


func _init(p_first_picker: int) -> void:
	first_picker = p_first_picker


func phase() -> String:
	if step < ORDER.size():
		return "warriors"
	if step < ORDER.size() + CHAMPION_ORDER.size():
		return "champions"
	return "done"


## Time real da vez (0 Azul, 1 Vermelho), ou -1 quando o draft acabou.
func current_team() -> int:
	var rel: int
	match phase():
		"warriors":
			rel = ORDER[step]
		"champions":
			rel = CHAMPION_ORDER[step - ORDER.size()]
		_:
			return -1
	return first_picker if rel == 0 else 1 - first_picker


## Quantas escolhas seguidas o time da vez ainda tem (incluindo a atual).
func picks_left_in_turn() -> int:
	var team := current_team()
	if team < 0:
		return 0
	var count := 0
	var saved := step
	while current_team() == team and phase() == ("warriors" if saved < ORDER.size() else "champions"):
		count += 1
		step += 1
	step = saved
	return count


func can_pick_class(id: String) -> bool:
	if phase() != "warriors" or not GameData.CLASSES.has(id):
		return false
	return (classes[current_team()] as Array).count(id) < GameData.MAX_SAME_CLASS


func pick_class(id: String) -> bool:
	if not can_pick_class(id):
		return false
	(classes[current_team()] as Array).append(id)
	step += 1
	return true


func pick_champion(id: String) -> bool:
	if phase() != "champions" or not GameData.CHAMPIONS.has(id):
		return false
	champions[current_team()] = id
	step += 1
	return true


func battle_first_team() -> int:
	return 1 - first_picker


## Classe que a IA escolhe para o time: responde ao que o adversário já pegou
## (GameData.CLASS_COUNTERS) e evita ficar sem Guardião ou Curandeiro.
func ai_class(team: int) -> String:
	var own: Array = classes[team]
	var enemy: Array = classes[1 - team]
	var best := ""
	var best_score := -INF
	for id: String in GameData.CLASSES:
		if own.count(id) >= GameData.MAX_SAME_CLASS:
			continue
		var score := randf()
		for e: String in enemy:
			if e in GameData.CLASS_COUNTERS[id]:
				score += 2.0
			if id in GameData.CLASS_COUNTERS[e]:
				score -= 1.5
		if id in ["guardiao", "curandeiro"] and id not in own:
			score += 1.5
		if score > best_score:
			best_score = score
			best = id
	return best


func ai_champion() -> String:
	return GameData.CHAMPIONS.keys().pick_random()


## Grava o resultado no autoload GameConfig para o duelo.
func apply_to(config: Node) -> void:
	config.warrior_classes = classes.duplicate(true)
	config.champions = champions.duplicate()
	config.first_team = battle_first_team()
