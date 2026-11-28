class_name Peregrino
extends Node2D
## Um peregrino na procissão. Ataca sozinho, conforme as 4 camadas do seu Ataque.

signal morreu(p: Peregrino)

const TAMANHO := Vector2(34, 46)
## Espera mínima entre disparos causados por gatilho de evento.
const RECARGA_EVENTO := 0.25
## Peregrinos com gatilho de evento ainda disparam sozinhos, só que bem mais devagar.
const MULT_INTERVALO_EVENTO := 3.0
## Fora da luz, o peregrino ataca mais devagar.
const MULT_INTERVALO_ESCURO := 1.6

var dados: PeregrinoDados
var ataque: Ataque
var combate: Combate
var fileira: int = Tipos.Fileira.FRENTE
var vida: float = 1.0
var vida_max: float = 1.0
var na_luz := true
var selecionado := false

var _espera := 0.5
var _recarga_evento := 0.0
var _piscar := 0.0
var _morto := false


func iniciar(d: PeregrinoDados, c: Combate) -> void:
	dados = d
	combate = c
	vida_max = d.vida_max
	vida = vida_max
	process_mode = Node.PROCESS_MODE_PAUSABLE


func vivo() -> bool:
	return not _morto


## Remonta o ataque e a vida máxima. Chamado ao mudar de fileira ou ganhar um Ex-voto.
func recalcular(exvotos: Array[ExVoto]) -> void:
	ataque = Ataque.montar(dados, fileira, exvotos)
	var bonus := 0.0
	for e in exvotos:
		if e.vale_para(fileira):
			bonus += e.bonus_vida
	var novo_max := dados.vida_max + bonus
	vida = clampf(vida + maxf(novo_max - vida_max, 0.0), 1.0, novo_max)
	vida_max = novo_max
	queue_redraw()


func curar_tudo() -> void:
	vida = vida_max


func intervalo_efetivo() -> float:
	var i := ataque.intervalo
	if not na_luz:
		i *= MULT_INTERVALO_ESCURO
	if ataque.gatilho != Tipos.Gatilho.TEMPO:
		i *= MULT_INTERVALO_EVENTO
	return i


func _process(delta: float) -> void:
	if _morto or ataque == null:
		return
	_recarga_evento = maxf(_recarga_evento - delta, 0.0)
	_piscar = maxf(_piscar - delta, 0.0)
	_espera -= delta
	if _espera <= 0.0:
		_espera = intervalo_efetivo() if combate.disparar(self) else 0.1
	queue_redraw()


func receber_dano(qtd: float) -> void:
	if _morto:
		return
	vida -= qtd
	_piscar = 0.12
	if vida <= 0.0:
		_morto = true
		morreu.emit(self)
		queue_free()
		return
	if ataque.gatilho == Tipos.Gatilho.AO_SER_ATINGIDO:
		_disparar_por_evento()


## Chamado sempre que a procissão mata um inimigo.
func ao_abate() -> void:
	if not _morto and ataque != null and ataque.gatilho == Tipos.Gatilho.AO_MATAR:
		_disparar_por_evento()


func _disparar_por_evento() -> void:
	if _recarga_evento > 0.0:
		return
	# A recarga vem antes do disparo, porque um abate dentro dele pode chamar ao_abate de novo.
	_recarga_evento = RECARGA_EVENTO
	if not combate.disparar(self):
		_recarga_evento = 0.0


func _draw() -> void:
	if dados == null:
		return
	var r := Rect2(-TAMANHO / 2.0, TAMANHO)
	var cor := dados.cor
	if not na_luz:
		cor = cor.darkened(0.55)
	if _piscar > 0.0:
		cor = Color(1.0, 0.8, 0.8)
	draw_rect(r, cor)
	if selecionado:
		draw_rect(r.grow(4.0), Color(1.0, 0.85, 0.4), false, 2.0)

	var largura := TAMANHO.x
	var topo := -TAMANHO.y / 2.0 - 9.0
	draw_rect(Rect2(-largura / 2.0, topo, largura, 4), Color(0.15, 0.15, 0.15))
	draw_rect(Rect2(-largura / 2.0, topo, largura * clampf(vida / vida_max, 0.0, 1.0), 4), Color(0.8, 0.8, 0.75))

	draw_string(ThemeDB.fallback_font, Vector2(-TAMANHO.x / 2.0, 6), dados.nome.substr(0, 1),
		HORIZONTAL_ALIGNMENT_CENTER, TAMANHO.x, 18, Color(0.08, 0.08, 0.08))
	if ataque != null:
		draw_circle(Vector2(TAMANHO.x / 2.0 - 6, TAMANHO.y / 2.0 - 6), 4.0, Tipos.COR_ELEMENTO[ataque.elemento])
