class_name GameData
## Dados de design do Soul Forge: campeões, runas, elementos, baús e regras ajustáveis.
## Valores marcados como "provisório" cobrem pontos que o documento de design ainda vai definir.

## Escala dos atributos: vida, ATK, DEF, SPD, dano, cura e bônus valem o valor base × STAT_SCALE.
## Os números do GDD são valores base. Mudar só este número reescala o jogo inteiro.
const STAT_SCALE := 10
const MIN_DAMAGE := 1 * STAT_SCALE   # dano mínimo de um golpe

# Efeitos fixos (valor base × STAT_SCALE)
const BURN_DAMAGE := 6 * STAT_SCALE            # Queimadura (Fogo)
const SHOCK_DAMAGE := 4 * STAT_SCALE           # Choque (Raio): alvo
const SHOCK_SPLASH_DAMAGE := 2 * STAT_SCALE    # Choque (Raio): vizinhos
const BLESSING_HEAL := 6 * STAT_SCALE          # Bênção (Luz)
const POISON_DAMAGE := 2 * STAT_SCALE
const ELEMENTAL_STAT_PENALTY := 2 * STAT_SCALE # Terra, Vento e Trevas
const REGEN_HEAL := 2 * STAT_SCALE             # runa Regeneração
const ARES_FURY_ATK := 2 * STAT_SCALE
const PHOENIX_HEAL := 6 * STAT_SCALE
const MERLIN_DAMAGE := 4 * STAT_SCALE
const AI_PHOENIX_MIN_MISSING_HP := 12 * STAT_SCALE  # a IA só usa a Fênix com este total de vida perdida

# --- Economia (seção 12) ---
const START_GOLD := 2               # provisório
const SECOND_TEAM_BONUS_GOLD := 3
const SECOND_TEAM_BONUS_DRAW := 1
const START_DIAMONDS := 0
const SECOND_TEAM_BONUS_DIAMONDS := 2
const SECOND_TEAM_OPENING_HEAL := 4 * STAT_SCALE
const GOLD_PER_PAWN := 2            # ouro por peão inimigo derrotado (provisório: valor)
const DIAMONDS_PER_WARRIOR := 1     # diamantes por guerreiro inimigo derrotado (provisório: valor)

# --- Peões (seção 7) ---
const MAX_PAWNS := 8
const START_PAWNS := 4              # provisório
const PAWN_SUMMON_INTERVAL := 2     # provisório: invoca peões a cada N rodadas
const ATTACKS_PER_TURN := 6        # provisório: escolhido depois da medição
const PAWNS_PER_SUMMON := 2         # provisório
const PAWN_STATS := {"hp": 8 * STAT_SCALE, "atk": 5 * STAT_SCALE, "def": 1 * STAT_SCALE, "spd": 0}  # provisório

# --- Formação (seção 4) ---
const CHAMPION_GUARD := 3           # provisório: campeão só pode ser alvo com <= N guerreiros inimigos vivos

# --- Guerreiros (seção 6) e evolução ---
const WARRIOR_RESPAWN_TURNS := 2

# --- Classes dos guerreiros (escolhidas no draft) ---
const MAX_SAME_CLASS := 2                    # guerreiros da mesma classe por lado
const GUARD_NEIGHBOR_DEF := 1 * STAT_SCALE   # Guardião: Escudo vizinho
const EXECUTE_ATK := 2 * STAT_SCALE          # Assassino: Execução
const FURY_ATK := 2 * STAT_SCALE             # Berserker: Fúria
const MAGE_STACKS := 2                       # Mago: stacks por golpe de runa elemental
const PRAYER_HEAL := 3 * STAT_SCALE          # Curandeiro: Prece

const CLASSES := {
	"guardiao": {
		"name": "Guardião", "short": "GUA", "color": Color("a0a7b4"),
		"hp": 24 * STAT_SCALE, "atk": 4 * STAT_SCALE, "def": 4 * STAT_SCALE, "spd": 3 * STAT_SCALE,
		"critical_chance": 5, "critical_bonus": 30, "counter_chance": 15,
		"passive": "Escudo vizinho",
		"passive_desc": "Guerreiros aliados ao lado ganham +%d DEF." % GUARD_NEIGHBOR_DEF,
	},
	"assassino": {
		"name": "Assassino", "short": "ASA", "color": Color("c08cff"),
		"hp": 14 * STAT_SCALE, "atk": 8 * STAT_SCALE, "def": 1 * STAT_SCALE, "spd": 9 * STAT_SCALE,
		"critical_chance": 10, "critical_bonus": 40, "counter_chance": 5,
		"passive": "Execução",
		"passive_desc": "+%d ATK contra alvos com metade da vida ou menos." % EXECUTE_ATK,
	},
	"berserker": {
		"name": "Berserker", "short": "BER", "color": Color("d23f5e"),
		"hp": 20 * STAT_SCALE, "atk": roundi(8.5 * STAT_SCALE), "def": 1 * STAT_SCALE, "spd": 5 * STAT_SCALE,
		"critical_chance": 5, "critical_bonus": 40, "counter_chance": 10,
		"passive": "Fúria",
		"passive_desc": "+%d ATK enquanto estiver com metade da vida ou menos." % FURY_ATK,
	},
	"mago": {
		"name": "Mago", "short": "MAG", "color": Color("7fd4ff"),
		"hp": 14 * STAT_SCALE, "atk": 5 * STAT_SCALE, "def": 1 * STAT_SCALE, "spd": 5 * STAT_SCALE,
		"critical_chance": 5, "critical_bonus": 35, "counter_chance": 5,
		"passive": "Arcano",
		"passive_desc": "Começa com 1 runa elemental e cada golpe aplica %d stacks." % MAGE_STACKS,
	},
	"curandeiro": {
		"name": "Curandeiro", "short": "CUR", "color": Color("46c46e"),
		"hp": 18 * STAT_SCALE, "atk": 4 * STAT_SCALE, "def": 2 * STAT_SCALE, "spd": 4 * STAT_SCALE,
		"critical_chance": 5, "critical_bonus": 30, "counter_chance": 10,
		"passive": "Prece",
		"passive_desc": "No início do seu turno, cura %d PV do aliado mais ferido." % PRAYER_HEAL,
	},
}

## Quem cada classe vence (pedra-papel-tesoura). Base da IA do draft.
const CLASS_COUNTERS := {
	"berserker": ["assassino"],
	"assassino": ["mago", "curandeiro"],
	"guardiao": ["berserker"],
	"mago": ["guardiao"],
	"curandeiro": [],
}
const XP_FOR_PAWN := 1
const XP_FOR_WARRIOR := 3
const LEVEL_XP: Array[int] = [0, 2, 5, 9]   # XP total para os níveis 1..4 (provisório)
## Subir de nível só aumenta os slots de runa: começa com 1 e ganha +1 por nível (provisório).
const SLOTS_PER_LEVEL: Array[int] = [1, 2, 3, 4]

# --- Saquinho de Runas (seção 10) ---
const RUNE_DRAWS_PER_ROUND := 2     # provisório: puxadas grátis por rodada
const CRITICAL_RUNE_CHANCE := 15     # pontos percentuais de chance adicionados pela runa
const CRITICAL_RUNE_MIN_BONUS := 40  # bônus crítico mínimo com a runa
const COUNTER_RUNE_CHANCE := 15     # pontos percentuais de contra-ataque extra somados pela runa Contra-ataque
const RUNE_OPTIONS := 3             # provisório: runas sorteadas por puxada; o jogador escolhe 1

const RUNES := {
	"critico": {"name": "Impacto Crítico", "category": "efeito", "color": Color("ffd780"),
		"desc": "+%d p.p. de chance crítica e pelo menos +%d%% de dano crítico." % [
			CRITICAL_RUNE_CHANCE, CRITICAL_RUNE_MIN_BONUS]},
	# Runas de efeito
	"vampirismo": {"name": "Vampirismo", "category": "efeito", "color": Color("d23f5e"), "desc": "Recupera metade dos PV retirados pelo golpe"},
	"regeneracao": {"name": "Regeneração", "category": "efeito", "color": Color("46c46e"), "desc": "Recupera %d PV no início de cada rodada" % REGEN_HEAL},
	"contra": {"name": "Contra-ataque", "category": "efeito", "color": Color("e0a050"), "desc": "Ao defender, o revide causa +50%% de dano após a DEF e soma +%d p.p. de chance de contra-ataque extra" % COUNTER_RUNE_CHANCE},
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
	"agua": {"name": "Água", "category": "elemental", "color": Color("2f7bff"), "desc": "Aplica stacks de água"},
}

## Efeito base de cada elemento numa explosão (força 1,0). A explosão pura (3 iguais) usa REACTION_POWER;
## nas reações de par, cada elemento entra com a sua parte da força.
const ELEMENTS := {
	"fogo": {"effect": "Queimadura: dano que ignora DEF"},
	"gelo": {"effect": "Congelamento: perde a próxima ação"},
	"raio": {"effect": "Choque: dano no alvo e nos vizinhos"},
	"veneno": {"effect": "Veneno: perde vida por %d rodadas" % POISON_ROUNDS},
	"terra": {"effect": "Quebra-armadura: −DEF até o fim do próximo turno do alvo"},
	"vento": {"effect": "Desequilíbrio: −SPD até o fim do próximo turno do alvo"},
	"luz": {"effect": "Bênção: cura o aliado mais ferido de quem atacou"},
	"trevas": {"effect": "Maldição: −ATK até o fim do próximo turno do alvo"},
	"agua": {"effect": "Encharcado: −DEF e −SPD até o fim do próximo turno do alvo"},
}
const POISON_ROUNDS := 3

# --- Barra de reações elementais ---
# Cada golpe com runa elemental põe 1 stack na barra do alvo. Quando a barra enche, explode e esvazia:
#   3 iguais → explosão do elemento; 2+1 → reação com nome; 1+1+1 → Ruptura Elemental.
# Fogo chegando numa barra com Gelo transforma o Gelo em Água.
const REACTION_BAR := 3
## Força da explosão em relação ao efeito base de cada elemento.
const REACTION_POWER := 1.5
const WATER_PENALTY := 1 * STAT_SCALE     # Água pura: −DEF e −SPD (× força)
const RUPTURE_PER_ELEMENT := 2 * STAT_SCALE  # Ruptura: dano por elemento diferente, ignora DEF

const PURE_REACTIONS := {
	"fogo": "Inferno", "gelo": "Prisão de Gelo", "raio": "Tempestade", "veneno": "Praga",
	"terra": "Terremoto", "vento": "Ciclone", "luz": "Julgamento", "trevas": "Eclipse", "agua": "Maremoto",
}
## Reações de par (chave em ordem alfabética "a+b"). Pares ★ aplicam os dois efeitos inteiros.
const PAIR_REACTIONS := {
	"fogo+gelo": "Choque Térmico", "fogo+raio": "Plasma", "fogo+veneno": "Fumaça Tóxica",
	"fogo+terra": "Magma", "fogo+vento": "Incêndio", "fogo+luz": "Chama Sagrada",
	"fogo+trevas": "Fogo Negro", "agua+fogo": "Vapor",
	"gelo+raio": "Estilhaço", "gelo+veneno": "Geada Venenosa", "gelo+terra": "Permafrost",
	"gelo+vento": "Nevasca", "gelo+luz": "Prisma", "gelo+trevas": "Inverno Eterno", "agua+gelo": "Glaciação",
	"raio+veneno": "Neurotoxina", "raio+terra": "Magnetismo", "raio+vento": "Tempestade Seca",
	"luz+raio": "Relâmpago Divino", "raio+trevas": "Raio Sombrio", "agua+raio": "Eletrocussão",
	"terra+veneno": "Pântano", "veneno+vento": "Nuvem Tóxica", "luz+veneno": "Purificação",
	"trevas+veneno": "Peste", "agua+veneno": "Contaminação",
	"terra+vento": "Tempestade de Areia", "luz+terra": "Fortaleza", "terra+trevas": "Abismo", "agua+terra": "Lama",
	"luz+vento": "Aurora", "trevas+vento": "Vendaval Sombrio", "agua+vento": "Furacão",
	"luz+trevas": "Crepúsculo", "agua+luz": "Bênção das Águas", "agua+trevas": "Maré Negra",
}
const SPECIAL_PAIRS := ["fogo+terra", "fogo+vento", "agua+fogo", "agua+gelo", "agua+raio", "agua+terra"]
## Valores provisórios dos efeitos próprios dos pares ★.
const STAR_MAGMA_DEBUFF_TURNS := 2
const STAR_INCENDIO_SPLASH_FRACTION := 0.5
const STAR_VAPOR_ATK_PENALTY := 15 * STAT_SCALE / 10
const STAR_GLACIACAO_IMMUNE_ROUNDS := 2
const STAR_ELETROCUSSAO_SHOCK_FRACTION := 1.0
const STAR_LAMA_EXTRA_SPD_PENALTY := 15 * STAT_SCALE / 10
const DEFAULT_REACTION := "Ruptura Elemental"

## Atenção: campeões não atacam nem revidam, então "atk" e "spd" hoje não têm efeito
## (não aparecem na tela). Mantidos para quando o campeão ganhar ataque próprio.
const CHAMPIONS := {
	"ares": {
		"name": "Ares", "origin": "Mitologia grega",
		"hp": 40 * STAT_SCALE, "atk": 7 * STAT_SCALE, "def": 3 * STAT_SCALE, "spd": 5 * STAT_SCALE,
		"ability": "Fúria da Guerra", "cooldown": 4,
		"desc": "Guerreiros aliados ganham +%d ATK até o fim do turno." % ARES_FURY_ATK,
	},
	"fenix": {
		"name": "Fênix", "origin": "Criatura lendária",
		"hp": 36 * STAT_SCALE, "atk": 5 * STAT_SCALE, "def": 2 * STAT_SCALE, "spd": 7 * STAT_SCALE,
		"ability": "Chamas da Renovação", "cooldown": 4,
		"desc": "Cura %d PV de todos os aliados." % PHOENIX_HEAL,
	},
	"merlin": {
		"name": "Merlin", "origin": "Lenda arturiana",
		"hp": 32 * STAT_SCALE, "atk": 6 * STAT_SCALE, "def": 2 * STAT_SCALE, "spd": 6 * STAT_SCALE,
		"ability": "Tempestade Arcana", "cooldown": 5,
		"desc": "%d de dano (ignora DEF) em todos os peões e guerreiros inimigos." % MERLIN_DAMAGE,
	},
}
const CHAMPION_START_COOLDOWN := 2

## Raridades de power-up (seção 13.1). "value" é o bônus no atributo (provisório).
const RARITIES := {
	"comum": {"name": "Comum", "value": 1 * STAT_SCALE, "color": Color("c7ced8")},
	"incomum": {"name": "Incomum", "value": 2 * STAT_SCALE, "color": Color("46c46e")},
	"raro": {"name": "Raro", "value": 3 * STAT_SCALE, "color": Color("3d8bfd")},
	"epico": {"name": "Épico", "value": 4 * STAT_SCALE, "color": Color("b07cff")},
	"lendario": {"name": "Lendário", "value": 6 * STAT_SCALE, "color": Color("ffb020")},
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
