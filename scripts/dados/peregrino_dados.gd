class_name PeregrinoDados
extends Resource
## Ficha de um peregrino. Cada peregrino é um arquivo .tres em data/peregrinos.

@export var nome := "Peregrino"
@export_multiline var descricao := ""
@export var vida_max := 40.0
@export var cor := Color(0.7, 0.7, 0.7)
@export var fileira_inicial: Tipos.Fileira = Tipos.Fileira.FRENTE

@export_group("Ataque base")
@export var forma: Tipos.Forma = Tipos.Forma.PROJETIL
@export var elemento: Tipos.Elemento = Tipos.Elemento.NEUTRO
@export var gatilho: Tipos.Gatilho = Tipos.Gatilho.TEMPO
@export var alvo: Tipos.Alvo = Tipos.Alvo.MAIS_PROXIMO
@export var dano := 5.0
@export var intervalo := 1.0
@export var alcance := 300.0
@export var raio_area := 60.0
@export var saltos := 2
