class_name GameData
## Dados de design do Soul Forge: campeões, runas, elementos, baús e regras ajustáveis.
## Valores marcados como "provisório" cobrem pontos que o documento de design ainda vai definir.

# --- Economia (seção 12) ---
const START_GOLD := 2               # provisório
const SECOND_TEAM_BONUS_GOLD := 3
const SECOND_TEAM_BONUS_DRAW := 1
const START_DIAMONDS := 0
const SECOND_TEAM_BONUS_DIAMONDS := 2
const SECOND_TEAM_OPENING_HEAL := 4
const GOLD_PER_PAWN := 2            # ouro por peão inimigo derrotado (provisório: valor)
const DIAMONDS_PER_WARRIOR := 1     # diamantes por guerreiro inimigo derrotado (provisório: valor)

# --- Peões (seção 7) ---
const MAX_PAWNS := 8
const START_PAWNS := 4              # provisório
const PAWN_SUMMON_INTERVAL := 2     # provisório: invoca peões a cada N rodadas
const PAWNS_PER_SUMMON := 2         # provisório
const PAWN_STATS := {"hp": 8, "atk": 5, "def": 1, "spd": 0}  # provisório

# --- Formação (seção 4) ---
const CHAMPION_GUARD := 3           # provisório: campeão só pode ser alvo com <= N guerreiros inimigos vivos

# --- Guerreiros (seção 6) e evolução ---
const WARRIOR_HP := Vector2i(16, 22)   # faixa aleatória mín/máx (provisório)
const WARRIOR_ATK := Vector2i(5, 7)
const WARRIOR_DEF := Vector2i(1, 3)
const WARRIOR_SPD := Vector2i(4, 7)
const WARRIOR_RESPAWN_TURNS := 2
const XP_FOR_PAWN := 1
const XP_FOR_WARRIOR := 3
const LEVEL_XP: Array[int] = [0, 2, 5, 9]   # XP total para os níveis 1..4 (provisório)
## Subir de nível só aumenta os slots de runa: começa com 1 e ganha +1 por nível (provisório).
const SLOTS_PER_LEVEL: Array[int] = [1, 2, 3, 4]

# --- Saquinho de Runas (seção 10) ---
const RUNE_DRAWS_PER_ROUND := 2     # provisório: puxadas grátis por rodada
const MAX_RUNES_IN_HAND := 4        # provisório

const RUNES := {
	# Runas de efeito
	"vampirismo": {"name": "Vampirismo", "category": "efeito", "color": Color("d23f5e"), "desc": "Cura metade do dano causado"},
	"regeneracao": {"name": "Regeneração", "category": "efeito", "color": Color("46c46e"), "desc": "Recupera 2 PV no início de cada rodada"},
	"contra": {"name": "Contra-ataque", "category": "efeito", "color": Color("e0a050"), "desc": "Ao defender, o revide causa +50% de dano"},
	"protecao": {"name": "Proteção", "category": "efeito", "color": Color("a0a7b4"), "desc": "Bloqueia o primeiro golpe recebido em cada rodada"},
	"penetracao": {"name": "Penetração", "category": "efeito", "color": Color("c08cff"), "desc": "Ignora metade da DEF do alvo"},
	# Runas elementais (o id é o do elemento em ELEMENTS)
	"fogo": {"name": "Fogo", "category": "elemental", "color": Color("ff8a3d"), "desc": "Aplica stacks de fogo"},
	"gelo": {"name": "Gelo", "category": "elemental", "color": Color("7fd4ff"), "desc": "Aplica stacks de gelo"},
	"raio": {"name": "Raio", "category": "elemental", "color": Color("ffe14d"), "desc": "Aplica stacks de raio"},
	"veneno": {"name": "Veneno", "category": "elemental", "color": Color("8bc34a"), "desc": "Aplica stacks de veneno"},
	"terra": {"name": "Terra", "category": "elemental", "color": Color("b08850"), "desc": "Aplica stacks de terra"},
	"vento": {"name": "Vento", "category": "elemental", "color": Color("5ce1e6"), "desc": "Aplica stacks de vento"},
	"luz": {"name": "Luz", "category": "elemental", "color": Color("fff3c4"), "desc": "Aplica stacks de luz"},
	"trevas": {"name": "Trevas", "category": "elemental", "color": Color("7a5cff"), "desc": "Aplica stacks de trevas"},
}

## Stacks elementais (seção 11). Cada golpe de um guerreiro com a runa aplica 1 stack.
## Ao chegar no limite, o efeito ativa e o acúmulo reinicia (provisório: limites e efeitos).
const ELEMENTS := {
	"fogo": {"threshold": 2, "effect": "Queimadura: 6 de dano (ignora DEF)"},
	"gelo": {"threshold": 3, "effect": "Congelamento: perde a próxima ação"},
	"raio": {"threshold": 2, "effect": "Choque: 4 de dano no alvo e 2 nos vizinhos"},
	"veneno": {"threshold": 2, "effect": "Envenenado: perde 2 PV por rodada durante 3 rodadas"},
	"terra": {"threshold": 2, "effect": "Quebra-armadura: −2 DEF até o fim do próximo turno do alvo"},
	"vento": {"threshold": 2, "effect": "Desequilíbrio: −2 SPD até o fim do próximo turno do alvo"},
	"luz": {"threshold": 2, "effect": "Bênção: cura 6 PV do aliado mais ferido de quem atacou"},
	"trevas": {"threshold": 2, "effect": "Maldição: −2 ATK até o fim do próximo turno do alvo"},
}
const ELEMENTAL_STAT_PENALTY := 2
const POISON_DAMAGE := 2
const POISON_ROUNDS := 3

## Atenção: campeões não atacam nem revidam, então "atk" e "spd" hoje não têm efeito
## (não aparecem na tela). Mantidos para quando o campeão ganhar ataque próprio.
const CHAMPIONS := {
	"ares": {
		"name": "Ares", "origin": "Mitologia grega",
		"hp": 40, "atk": 7, "def": 3, "spd": 5,
		"ability": "Fúria da Guerra", "cooldown": 4,
		"desc": "Guerreiros aliados ganham +%d ATK até o fim do turno." % ARES_FURY_ATK,
	},
	"fenix": {
		"name": "Fênix", "origin": "Criatura lendária",
		"hp": 36, "atk": 5, "def": 2, "spd": 7,
		"ability": "Chamas da Renovação", "cooldown": 4,
		"desc": "Cura 6 PV de todos os aliados.",
	},
	"merlin": {
		"name": "Merlin", "origin": "Lenda arturiana",
		"hp": 32, "atk": 6, "def": 2, "spd": 6,
		"ability": "Tempestade Arcana", "cooldown": 5,
		"desc": "4 de dano (ignora DEF) em todos os peões e guerreiros inimigos.",
	},
}
const CHAMPION_START_COOLDOWN := 2
const ARES_FURY_ATK := 2

## Raridades de power-up (seção 13.1). "value" é o bônus no atributo (provisório).
const RARITIES := {
	"comum": {"name": "Comum", "value": 1, "color": Color("c7ced8")},
	"incomum": {"name": "Incomum", "value": 2, "color": Color("46c46e")},
	"raro": {"name": "Raro", "value": 3, "color": Color("3d8bfd")},
	"epico": {"name": "Épico", "value": 4, "color": Color("b07cff")},
	"lendario": {"name": "Lendário", "value": 6, "color": Color("ffb020")},
}

## Baús (seção 12/13): ao abrir, sorteiam 3 opções de power-up e o jogador escolhe 1.
## Cada opção sorteia a própria raridade pelos pesos do baú (provisório: custos e pesos).
const CHESTS := [
	{
		"id": "ouro", "name": "Baú de Ouro", "currency": "gold", "cost": 3,
		"weights": {"comum": 100},
		"color": Color("ffd23f"),
	},
	{
		"id": "diamante", "name": "Baú de Diamante", "currency": "diamond", "cost": 2,
		"weights": {"incomum": 70, "raro": 25, "epico": 4, "lendario": 1},
		"color": Color("7fd4ff"),
	},
]
const CHEST_OPTIONS := 3
const CHESTS_PER_TURN := 1
const CHEST_STATS: Array[String] = ["atk", "def", "spd", "hp"]
const CHEST_HP_MULT := 4   # bônus de vida = valor × 4
