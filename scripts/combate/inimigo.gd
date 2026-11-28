class_name Inimigo
extends Node2D
## Inimigo básico: anda para a esquerda até a procissão e bate na fileira da frente.

signal morreu(e: Inimigo)

const TIPOS := {
	"oco": {"vida": 18.0, "vel": 55.0, "dano": 4.0, "recarga": 1.0, "raio": 14.0, "cera": 3.0, "cor": Color(0.36, 0.34, 0.34)},
	"apagado": {"vida": 10.0, "vel": 90.0, "dano": 3.0, "recarga": 0.7, "raio": 10.0, "cera": 2.0, "cor": Color(0.3, 0.3, 0.36)},
	"fumo": {"vida": 60.0, "vel": 28.0, "dano": 10.0, "recarga": 1.6, "raio": 22.0, "cera": 6.0, "cor": Color(0.42, 0.4, 0.38)},
}

const DURACAO_QUEIMA := 3.0
const FRACAO_QUEIMA := 0.3  # dano por segundo da queimadura, em fração do golpe
const DURACAO_LENTO := 2.0

var tipo := "oco"
var vida := 1.0
var vida_max := 1.0
var velocidade := 40.0
var dano := 4.0
var recarga := 1.0
var raio := 14.0
var cera := 3.0
var cor := Color.GRAY
var procissao: Procissao

var _espera := 0.0
var _queima_dps := 0.0
var _queima_tempo := 0.0
var _lento := 0.0
var _piscar := 0.0
var _morto := false


func iniciar(t: String, andar: int, p: Procissao) -> void:
	var d: Dictionary = TIPOS[t]
	tipo = t
	procissao = p
	vida_max = d["vida"] * (1.0 + 0.25 * (andar - 1))
	vida = vida_max
	velocidade = d["vel"]
	dano = d["dano"] * (1.0 + 0.15 * (andar - 1))
	recarga = d["recarga"]
	raio = d["raio"]
	cera = d["cera"]
	cor = d["cor"]


func _ready() -> void:
	add_to_group("inimigos")


func vivo() -> bool:
	return not _morto


func lento() -> bool:
	return _lento > 0.0


func _process(delta: float) -> void:
	if _morto:
		return
	_piscar = maxf(_piscar - delta, 0.0)
	if _queima_tempo > 0.0:
		_queima_tempo -= delta
		_tomar(_queima_dps * delta)
		if _morto:
			return
	_lento = maxf(_lento - delta, 0.0)
	var ritmo := 0.5 if lento() else 1.0

	var limite := procissao.borda_frontal() + raio
	if global_position.x > limite:
		global_position.x = maxf(limite, global_position.x - velocidade * ritmo * delta)
	else:
		_espera -= delta * ritmo
		if _espera <= 0.0:
			var alvo := procissao.alvo_para_inimigo(global_position)
			if alvo != null:
				alvo.receber_dano(dano)
			_espera = recarga
	queue_redraw()


func receber(qtd: float, elemento: int) -> void:
	if _morto:
		return
	_piscar = 0.1
	match elemento:
		Tipos.Elemento.FOGO:
			_queima_dps = maxf(_queima_dps if _queima_tempo > 0.0 else 0.0, qtd * FRACAO_QUEIMA)
			_queima_tempo = DURACAO_QUEIMA
		Tipos.Elemento.CERA:
			_lento = DURACAO_LENTO
	_tomar(qtd)


func _tomar(qtd: float) -> void:
	if _morto:
		return
	vida -= qtd
	if vida <= 0.0:
		_morto = true
		morreu.emit(self)
		queue_free()


func _draw() -> void:
	var na_luz := global_position.distance_to(procissao.centro_luz()) <= Run.raio_luz()
	var c := cor if na_luz else cor.darkened(0.6)
	if _piscar > 0.0:
		c = Color(0.9, 0.9, 0.9)
	draw_circle(Vector2.ZERO, raio, c)
	draw_arc(Vector2.ZERO, raio, 0.0, TAU, 24, Color(1, 1, 1, 0.15), 1.0)
	if _queima_tempo > 0.0:
		draw_arc(Vector2.ZERO, raio + 3.0, 0.0, TAU, 24, Tipos.COR_ELEMENTO[Tipos.Elemento.FOGO], 2.0)
	if lento():
		draw_arc(Vector2.ZERO, raio + 6.0, 0.0, TAU, 24, Tipos.COR_ELEMENTO[Tipos.Elemento.CERA], 2.0)
	var largura := raio * 2.0
	draw_rect(Rect2(-raio, -raio - 8.0, largura, 3), Color(0.15, 0.15, 0.15))
	draw_rect(Rect2(-raio, -raio - 8.0, largura * clampf(vida / vida_max, 0.0, 1.0), 3), Color(0.75, 0.3, 0.3))
