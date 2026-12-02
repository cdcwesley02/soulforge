class_name Unit
extends RefCounted
## Uma unidade da formação: campeão (retaguarda), guerreiro (linha do meio) ou peão (frente).
## Todo bônus (runas, power-ups, níveis) vale só durante o duelo atual.

enum Kind { CHAMPION, WARRIOR, PAWN }

var kind: Kind
var team: int  # 0 = Azul (embaixo), 1 = Vermelho (em cima)
var slot := 0  # posição na linha
var unit_name := ""
var max_hp := 1
var hp := 1
var atk := 0
var defense := 0
var spd := 0
var critical_chance := 0
var critical_bonus := 0
var counter_chance := 0  # % de contra-ataque extra depois de revidar
var champion_id := ""
var class_id := ""  # classe do guerreiro (id de GameData.CLASSES)
var ability_cooldown := 0
var deaths := 0

# Evolução e runas
var level := 1
var xp := 0
var runes: Array[String] = []

# Turno
var acted := false        # já agiu neste turno

# Estados elementais
var stacks := {}          # id do elemento -> quantidade
var elemental_debuffs: Dictionary[String, int] = {} # elemento -> turno próprio em que expira
var frozen := false       # perde a próxima ação
var freeze_immune_through_round := -1
var poison_source: WeakRef # evita ciclos quando dois guerreiros se envenenam
var poison_rounds := 0
var poison_damage := GameData.POISON_DAMAGE   # a explosão da barra pode envenenar mais forte
var debuff_power: Dictionary[String, int] = {}  # elemento -> penalidade (padrão ELEMENTAL_STAT_PENALTY)
var shield_ready := false # runa de Proteção


## Guerreiro da classe escolhida no draft (id de GameData.CLASSES), com os atributos fixos dela.
## O Mago já começa com uma runa elemental aleatória (passiva Arcano).
static func make_warrior(p_team: int, p_slot: int, p_class: String) -> Unit:
	var d: Dictionary = GameData.CLASSES[p_class]
	var u := Unit.new()
	u.kind = Kind.WARRIOR
	u.team = p_team
	u.slot = p_slot
	u.class_id = p_class
	u.unit_name = d["name"]
	u.max_hp = d["hp"]
	u.hp = u.max_hp
	u.atk = d["atk"]
	u.defense = d["def"]
	u.spd = d["spd"]
	u.critical_chance = d["critical_chance"]
	u.critical_bonus = d["critical_bonus"]
	u.counter_chance = d["counter_chance"]
	if p_class == "mago":
		var elementals: Array = GameData.RUNES.keys().filter(
				func(id: String) -> bool: return GameData.RUNES[id]["category"] == "elemental")
		u.equip_rune(elementals.pick_random())
	return u


static func make_pawn(p_team: int, p_slot: int) -> Unit:
	var u := Unit.new()
	u.kind = Kind.PAWN
	u.team = p_team
	u.slot = p_slot
	u.unit_name = "Peão"
	u.max_hp = GameData.PAWN_STATS["hp"]
	u.hp = u.max_hp
	u.atk = GameData.PAWN_STATS["atk"]
	u.defense = GameData.PAWN_STATS["def"]
	u.spd = GameData.PAWN_STATS["spd"]
	return u


static func make_champion(p_team: int, id: String) -> Unit:
	var d: Dictionary = GameData.CHAMPIONS[id]
	var u := Unit.new()
	u.kind = Kind.CHAMPION
	u.team = p_team
	u.champion_id = id
	u.unit_name = d["name"]
	u.max_hp = d["hp"]
	u.hp = u.max_hp
	u.atk = d["atk"]
	u.defense = d["def"]
	u.spd = d["spd"]
	u.ability_cooldown = GameData.CHAMPION_START_COOLDOWN
	return u


## Copia os dados da unidade para resolver uma prévia sem tocar no estado do duelo.
static var _preview_properties: Array[StringName] = []


func copy_for_preview() -> Unit:
	if _preview_properties.is_empty():
		for property in get_property_list():
			if property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
				_preview_properties.append(property["name"])
	var copy := Unit.new()
	for key in _preview_properties:
		var value: Variant = get(key)
		if value is Array or value is Dictionary:
			value = value.duplicate(true)
		copy.set(key, value)
	return copy


func short_label() -> String:
	match kind:
		Kind.CHAMPION:
			return unit_name
		Kind.WARRIOR:
			return "%s%d" % [GameData.CLASSES[class_id]["short"], slot + 1]
	return "P"


func is_alive() -> bool:
	return hp > 0


func revive() -> void:
	hp = max_hp
	stacks.clear()
	elemental_debuffs.clear()
	debuff_power.clear()
	frozen = false
	freeze_immune_through_round = -1
	poison_rounds = 0
	poison_damage = GameData.POISON_DAMAGE
	poison_source = null


func take_damage(amount: int) -> void:
	hp = maxi(0, hp - amount)


func heal(amount: int) -> int:
	var before := hp
	hp = mini(max_hp, hp + amount)
	return hp - before


# ---------- Runas e slots ----------

func max_slots() -> int:
	if kind != Kind.WARRIOR:
		return 0
	return GameData.SLOTS_PER_LEVEL[mini(level, GameData.SLOTS_PER_LEVEL.size()) - 1]


func has_rune(id: String) -> bool:
	return id in runes


func effective_critical_chance() -> int:
	return critical_chance + (GameData.CRITICAL_RUNE_CHANCE if has_rune("critico") else 0)


## Chance de contra-ataque extra: da classe, +COUNTER_RUNE_CHANCE com a runa Contra-ataque.
func effective_counter_chance() -> int:
	if kind != Kind.WARRIOR:
		return 0
	return counter_chance + (GameData.COUNTER_RUNE_CHANCE if has_rune("contra") else 0)


func effective_critical_bonus() -> int:
	return maxi(critical_bonus, GameData.CRITICAL_RUNE_MIN_BONUS) if has_rune("critico") else critical_bonus


func can_equip(id: String) -> bool:
	return kind == Kind.WARRIOR and runes.size() < max_slots() and not has_rune(id)


func equip_rune(id: String) -> void:
	runes.append(id)
	if id == "protecao":
		shield_ready = true


func elemental_runes() -> Array[String]:
	var result: Array[String] = []
	for id in runes:
		if GameData.RUNES[id]["category"] == "elemental":
			result.append(id)
	return result


# ---------- Evolução ----------

## Soma XP e sobe de nível quando possível. Retorna quantos níveis subiu.
## Subir de nível só aumenta a quantidade de slots de runa.
func gain_xp(amount: int) -> int:
	if kind != Kind.WARRIOR:
		return 0
	xp += amount
	var gained := 0
	while level < GameData.LEVEL_XP.size() and xp >= GameData.LEVEL_XP[level]:
		level += 1
		gained += 1
	return gained


# ---------- Stacks elementais ----------

func add_stack(element: String) -> int:
	stacks[element] = int(stacks.get(element, 0)) + 1
	return stacks[element]


func get_stacks(element: String) -> int:
	return stacks.get(element, 0)


func clear_stacks(element: String) -> void:
	stacks.erase(element)


func _penalty(element: String) -> int:
	if not elemental_debuffs.has(element):
		return 0
	return debuff_power.get(element, GameData.ELEMENTAL_STAT_PENALTY)


func effective_atk() -> int:
	var p := _penalty("trevas") + _penalty("vapor")
	return maxi(1, atk - p) if p > 0 else atk


## Água (protótipo da barra) tira DEF e SPD ao mesmo tempo.
func effective_defense() -> int:
	var p := _penalty("terra") + _penalty("agua")
	return maxi(0, defense - p) if p > 0 else defense


func effective_spd(bonus := 0) -> int:
	var total := spd + bonus
	var p := _penalty("vento") + _penalty("agua") + _penalty("lama")
	return maxi(0, total - p) if p > 0 else total
