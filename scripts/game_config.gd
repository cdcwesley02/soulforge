extends Node
## Configuração global compartilhada entre cenas (autoload "GameConfig").

## true = jogador contra IA; false = 2 jogadores no mesmo celular.
var vs_ai := true

## Campeão escolhido por cada time (ids de GameData.CHAMPIONS).
var champions: Array[String] = ["ares", "merlin"]


## Tema base com fontes grandes, para leitura confortável no celular.
func make_theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 28
	return t
