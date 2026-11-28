class_name Procissao
extends Node2D
## A formação: 3 fileiras (Frente, Meio, Trás) com até 4 vagas cada.
## A chama fica no centro da fileira do Meio, que está sempre na luz.
## Clique num peregrino e depois numa vaga para movê-lo (troca se estiver ocupada).

signal mudou
signal selecao_mudou(p: Peregrino)

const VAGAS := 4
## Posição x de cada fileira, na ordem do enum Tipos.Fileira (Frente, Meio, Trás).
const X_FILEIRA: Array[float] = [400.0, 300.0, 200.0]
const Y_CENTRO := 380.0
const ESPACO_Y := 80.0
const TAMANHO_VAGA := Vector2(56, 64)

var vagas: Array = []  # vagas[fileira][indice] -> Peregrino ou null
var selecionado: Peregrino = null


func _init() -> void:
	for f in 3:
		var linha: Array = []
		linha.resize(VAGAS)
		vagas.append(linha)


func _process(_delta: float) -> void:
	var centro := centro_luz()
	var raio := Run.raio_luz()
	for p in peregrinos():
		p.na_luz = p.global_position.distance_to(centro) <= raio
	queue_redraw()


func posicao_vaga(f: int, i: int) -> Vector2:
	return Vector2(X_FILEIRA[f], Y_CENTRO + (i - (VAGAS - 1) / 2.0) * ESPACO_Y)


func centro_luz() -> Vector2:
	return global_position + Vector2(X_FILEIRA[Tipos.Fileira.MEIO], Y_CENTRO)


## Ordem em que as vagas são preenchidas: as do centro primeiro.
const ORDEM_VAGAS: Array[int] = [1, 2, 0, 3]


func adicionar(p: Peregrino, f: int) -> bool:
	for i in ORDEM_VAGAS:
		if vagas[f][i] == null:
			add_child(p)
			_colocar(p, f, i)
			p.morreu.connect(_ao_morrer)
			return true
	push_warning("Fileira cheia, peregrino não adicionado: " + p.dados.nome)
	return false


func peregrinos() -> Array[Peregrino]:
	var lista: Array[Peregrino] = []
	for linha in vagas:
		for p in linha:
			if p != null and is_instance_valid(p) and p.vivo():
				lista.append(p)
	return lista


func fileira_mais_a_frente() -> int:
	for f in [Tipos.Fileira.FRENTE, Tipos.Fileira.MEIO, Tipos.Fileira.TRAS]:
		for p in vagas[f]:
			if p != null and is_instance_valid(p) and p.vivo():
				return f
	return -1


## Até onde os inimigos andam antes de começar a bater.
func borda_frontal() -> float:
	var f := fileira_mais_a_frente()
	if f < 0:
		f = Tipos.Fileira.TRAS
	return global_position.x + X_FILEIRA[f] + TAMANHO_VAGA.x / 2.0


## Inimigos sempre batem na fileira mais à frente, no peregrino mais alinhado com eles.
func alvo_para_inimigo(pos: Vector2) -> Peregrino:
	var f := fileira_mais_a_frente()
	if f < 0:
		return null
	var melhor: Peregrino = null
	var menor := INF
	for p in vagas[f]:
		if p != null and is_instance_valid(p) and p.vivo():
			var d := absf(p.global_position.y - pos.y)
			if d < menor:
				menor = d
				melhor = p
	return melhor


# --- Posicionamento ----------------------------------------------------------

func _colocar(p: Peregrino, f: int, i: int) -> void:
	vagas[f][i] = p
	p.fileira = f
	p.position = posicao_vaga(f, i)


func vaga_de(p: Peregrino) -> Vector2i:
	for f in 3:
		for i in VAGAS:
			if vagas[f][i] == p:
				return Vector2i(f, i)
	return Vector2i(-1, -1)


func vaga_em(pos_global: Vector2) -> Vector2i:
	var local := pos_global - global_position
	for f in 3:
		for i in VAGAS:
			var r := Rect2(posicao_vaga(f, i) - TAMANHO_VAGA / 2.0, TAMANHO_VAGA)
			if r.has_point(local):
				return Vector2i(f, i)
	return Vector2i(-1, -1)


func mover(p: Peregrino, f: int, i: int) -> void:
	var origem := vaga_de(p)
	if origem.x < 0:
		return
	var ocupante: Peregrino = vagas[f][i]
	vagas[origem.x][origem.y] = null
	if ocupante != null:
		_colocar(ocupante, origem.x, origem.y)
	_colocar(p, f, i)
	mudou.emit()


func selecionar(p: Peregrino) -> void:
	if selecionado != null and is_instance_valid(selecionado):
		selecionado.selecionado = false
	selecionado = p
	if p != null:
		p.selecionado = true
	selecao_mudou.emit(p)


func _unhandled_input(event: InputEvent) -> void:
	var clique := event as InputEventMouseButton
	if clique == null or not clique.pressed:
		return
	if clique.button_index == MOUSE_BUTTON_RIGHT:
		selecionar(null)
		return
	if clique.button_index != MOUSE_BUTTON_LEFT:
		return
	var vaga := vaga_em(get_global_mouse_position())
	if vaga.x < 0:
		selecionar(null)
		return
	var ocupante: Peregrino = vagas[vaga.x][vaga.y]
	if selecionado == null:
		if ocupante != null:
			selecionar(ocupante)
	elif ocupante == selecionado:
		selecionar(null)
	else:
		var p := selecionado
		mover(p, vaga.x, vaga.y)
		selecionar(p)
	get_viewport().set_input_as_handled()


func _ao_morrer(p: Peregrino) -> void:
	var vaga := vaga_de(p)
	if vaga.x >= 0:
		vagas[vaga.x][vaga.y] = null
	if selecionado == p:
		selecionar(null)
	mudou.emit()


# --- Desenho -----------------------------------------------------------------

func _draw() -> void:
	var centro := centro_luz() - global_position
	var raio := Run.raio_luz()
	draw_circle(centro, raio, Color(1.0, 0.95, 0.8, 0.05))
	draw_circle(centro, raio * 0.6, Color(1.0, 0.95, 0.8, 0.04))
	draw_arc(centro, raio, 0.0, TAU, 64, Color(1.0, 0.95, 0.8, 0.18), 1.0)

	var fonte := ThemeDB.fallback_font
	for f in 3:
		for i in VAGAS:
			var pos := posicao_vaga(f, i)
			draw_rect(Rect2(pos - TAMANHO_VAGA / 2.0, TAMANHO_VAGA), Color(1, 1, 1, 0.1), false, 1.0)
		var base := posicao_vaga(f, VAGAS - 1) + Vector2(0, TAMANHO_VAGA.y / 2.0 + 18)
		draw_string(fonte, base - Vector2(28, 0), Tipos.NOME_FILEIRA[f], HORIZONTAL_ALIGNMENT_CENTER, 56, 13, Color(1, 1, 1, 0.4))

	# A chama, no centro do Meio.
	var tam := 4.0 + 1.5 * Run.intensidade
	draw_circle(centro, tam + 3.0, Color(1.0, 0.8, 0.4, 0.25))
	draw_colored_polygon(PackedVector2Array([
		centro + Vector2(0, -tam * 1.8), centro + Vector2(tam * 0.7, 0), centro + Vector2(-tam * 0.7, 0),
	]), Color(1.0, 0.85, 0.5))
	draw_circle(centro, tam * 0.7, Color(1.0, 0.85, 0.5))
