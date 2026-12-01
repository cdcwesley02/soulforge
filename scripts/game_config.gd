extends Node
## Configuração global compartilhada entre cenas (autoload "GameConfig").

## true = jogador contra IA; false = 2 jogadores no mesmo celular.
var vs_ai := true

## Campeão escolhido por cada time (ids de GameData.CHAMPIONS).
var champions: Array[String] = ["ares", "merlin"]

## Classes dos 6 guerreiros de cada time, na ordem das posições (ids de GameData.CLASSES).
## O draft preenche; o padrão serve para abrir o duelo direto (testes).
var warrior_classes: Array = [
	["guardiao", "assassino", "berserker", "mago", "curandeiro", "berserker"],
	["guardiao", "assassino", "berserker", "mago", "curandeiro", "berserker"],
]

## Time que joga primeiro no duelo (quem perdeu o cara ou coroa do draft).
var first_team := 0

## Protótipo: tamanho da barra de reações elementais (0 = sistema antigo, 3 ou 4 = barra).
var reaction_bar := 0


## Tema base com fontes grandes, para leitura confortável no celular.
func make_theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 28
	return t
