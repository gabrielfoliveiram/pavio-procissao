class_name Combate
extends Node2D
## Resolve os ataques: acha alvos, aplica forma, elemento e o efeito da luz.
## Os inimigos, projéteis e efeitos ficam como filhos deste nó.

const RAIO_SALTO := 170.0
const FATOR_SALTO := 0.8
const MULT_ESCURO := 0.5
const MULT_SOMBRA_LUZ := 0.75
const MULT_SOMBRA_ESCURO := 1.5

var procissao: Procissao


func _init() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE


func inimigos() -> Array[Inimigo]:
	var lista: Array[Inimigo] = []
	for n in get_tree().get_nodes_in_group("inimigos"):
		var e := n as Inimigo
		if e != null and e.vivo():
			lista.append(e)
	return lista


func na_luz(pos: Vector2) -> bool:
	return pos.distance_to(procissao.centro_luz()) <= Run.raio_luz()


## Faz o peregrino atacar. Devolve false se não havia ninguém ao alcance.
func disparar(p: Peregrino) -> bool:
	var a := p.ataque
	var origem := p.global_position
	var candidatos: Array[Inimigo] = []
	for e in inimigos():
		if origem.distance_to(e.global_position) <= a.alcance + e.raio:
			candidatos.append(e)
	if candidatos.is_empty():
		return false

	var alvo := escolher(candidatos, a.alvo, origem)
	var dano := a.dano * Run.mult_dano_chama()
	var elemento := a.elemento
	var cor: Color = Tipos.COR_ELEMENTO[elemento]

	match a.forma:
		Tipos.Forma.PROJETIL:
			var proj := Projetil.new()
			add_child(proj)
			proj.lancar(origem, alvo, func() -> void: golpear(alvo, dano, elemento), cor)
		Tipos.Forma.AREA:
			var centro := alvo.global_position
			for e in inimigos():
				if e.global_position.distance_to(centro) <= a.raio_area + e.raio:
					golpear(e, dano, elemento)
			Efeito.circulo(self, centro, a.raio_area, cor)
		Tipos.Forma.CORRENTE:
			var atingidos: Array[Inimigo] = [alvo]
			var pontos := PackedVector2Array([origem, alvo.global_position])
			var atual_pos := alvo.global_position
			var d := dano
			golpear(alvo, d, elemento)
			for i in a.saltos:
				var prox := _mais_proximo_de(atual_pos, atingidos)
				if prox == null:
					break
				d *= FATOR_SALTO
				atual_pos = prox.global_position
				atingidos.append(prox)
				pontos.append(atual_pos)
				golpear(prox, d, elemento)
			Efeito.linha(self, pontos, cor)
	return true


func escolher(candidatos: Array[Inimigo], modo: int, origem: Vector2) -> Inimigo:
	match modo:
		Tipos.Alvo.ALEATORIO:
			return candidatos.pick_random()
		Tipos.Alvo.MAIS_FRACO:
			return _melhor(candidatos, func(e: Inimigo) -> float: return -e.vida)
		Tipos.Alvo.MAIS_FORTE:
			return _melhor(candidatos, func(e: Inimigo) -> float: return e.vida)
		_:
			return _melhor(candidatos, func(e: Inimigo) -> float: return -origem.distance_to(e.global_position))


## Devolve o candidato com a maior nota.
func _melhor(candidatos: Array[Inimigo], nota: Callable) -> Inimigo:
	var melhor: Inimigo = candidatos[0]
	var maior: float = nota.call(melhor)
	for e in candidatos:
		var n: float = nota.call(e)
		if n > maior:
			maior = n
			melhor = e
	return melhor


func _mais_proximo_de(pos: Vector2, excluir: Array[Inimigo]) -> Inimigo:
	var melhor: Inimigo = null
	var menor := RAIO_SALTO
	for e in inimigos():
		if excluir.has(e):
			continue
		var d := pos.distance_to(e.global_position)
		if d <= menor:
			menor = d
			melhor = e
	return melhor


func golpear(e: Inimigo, dano: float, elemento: int) -> void:
	if not is_instance_valid(e) or not e.vivo():
		return
	var luz := na_luz(e.global_position)
	var mult := 1.0 if luz else MULT_ESCURO
	if elemento == Tipos.Elemento.SOMBRA:
		mult = MULT_SOMBRA_LUZ if luz else MULT_SOMBRA_ESCURO
	e.receber(dano * mult, elemento)
