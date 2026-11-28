class_name Ataque
extends RefCounted
## Ataque de um peregrino, montado em 4 camadas: forma, elemento, gatilho e alvo.
## Os Ex-votos alteram as camadas e os números, na ordem em que foram pegos.

var forma: int = Tipos.Forma.PROJETIL
var elemento: int = Tipos.Elemento.NEUTRO
var gatilho: int = Tipos.Gatilho.TEMPO
var alvo: int = Tipos.Alvo.MAIS_PROXIMO
var dano: float = 5.0
var intervalo: float = 1.0
var alcance: float = 300.0
var raio_area: float = 60.0
var saltos: int = 2


## Monta o ataque final de um peregrino numa fileira, aplicando os Ex-votos que valem para ela.
static func montar(dados: PeregrinoDados, fileira: int, exvotos: Array[ExVoto]) -> Ataque:
	var a := Ataque.new()
	a.forma = dados.forma
	a.elemento = dados.elemento
	a.gatilho = dados.gatilho
	a.alvo = dados.alvo
	a.dano = dados.dano
	a.intervalo = dados.intervalo
	a.alcance = dados.alcance
	a.raio_area = dados.raio_area
	a.saltos = dados.saltos
	for e in exvotos:
		if e.vale_para(fileira):
			e.aplicar(a)
	a.intervalo = maxf(a.intervalo, 0.15)
	return a


func descrever() -> String:
	var extra := ""
	if forma == Tipos.Forma.AREA:
		extra = " · raio %d" % raio_area
	elif forma == Tipos.Forma.CORRENTE:
		extra = " · %d saltos" % saltos
	return "%s · %s · %s · %s\nDano %.1f a cada %.2fs · alcance %d%s" % [
		Tipos.NOME_FORMA[forma], Tipos.NOME_ELEMENTO[elemento],
		Tipos.NOME_GATILHO[gatilho], Tipos.NOME_ALVO[alvo],
		dano, intervalo, alcance, extra,
	]
