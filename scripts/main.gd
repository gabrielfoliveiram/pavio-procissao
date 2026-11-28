extends Node2D
## Monta o andar de teste: procissão, combate, HUD e as ondas de inimigos.

const CAMINHO_PEREGRINOS := "res://data/peregrinos"
const X_SURGIMENTO := 1320.0
const Y_SURGIMENTO := Vector2(230.0, 530.0)

var procissao: Procissao
var combate: Combate
var hud: Hud

## Com "-- --auto" na linha de comando o jogo escolhe Ex-votos sozinho e
## imprime um resumo de cada andar (útil para testar balanceamento).
var auto := OS.get_cmdline_user_args().has("--auto")

var _a_gerar := 0
var _espera_geracao := 0.0
var _fim := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Run.reiniciar()

	procissao = Procissao.new()
	procissao.process_mode = Node.PROCESS_MODE_ALWAYS  # permite reorganizar durante a escolha
	add_child(procissao)
	combate = Combate.new()
	combate.procissao = procissao
	add_child(combate)
	hud = Hud.new()
	add_child(hud)

	hud.escolheu.connect(_ao_escolher)
	procissao.selecao_mudou.connect(hud.mostrar_peregrino)
	procissao.mudou.connect(_recalcular)

	for r in Run.carregar_recursos(CAMINHO_PEREGRINOS):
		var d := r as PeregrinoDados
		if d == null:
			continue
		var p := Peregrino.new()
		p.iniciar(d, combate)
		procissao.adicionar(p, d.fileira_inicial)

	_recalcular()
	_comecar_andar()


func _process(delta: float) -> void:
	if get_tree().paused or _fim:
		return
	Run.consumir(delta)
	_gerar(delta)
	if Run.cera <= 0.0:
		_terminar("A chama se apagou.")
	elif procissao.peregrinos().is_empty():
		_terminar("A procissão se desfez.")
	elif _a_gerar == 0 and combate.inimigos().is_empty():
		_andar_limpo()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_Q:
				Run.mudar_intensidade(-1)
			KEY_E:
				Run.mudar_intensidade(1)
			KEY_R:
				get_tree().paused = false
				get_tree().reload_current_scene()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			Run.mudar_intensidade(1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			Run.mudar_intensidade(-1)


# --- Andares -----------------------------------------------------------------

func _comecar_andar() -> void:
	_a_gerar = 8 + 4 * Run.andar
	_espera_geracao = 1.0
	hud.atualizar()


func _gerar(delta: float) -> void:
	if _a_gerar <= 0:
		return
	_espera_geracao -= delta
	if _espera_geracao > 0.0:
		return
	_espera_geracao = maxf(0.35, 1.5 - 0.1 * Run.andar)
	_a_gerar -= 1
	var e := Inimigo.new()
	e.iniciar(_sortear_tipo(), Run.andar, procissao)
	e.position = Vector2(X_SURGIMENTO, randf_range(Y_SURGIMENTO.x, Y_SURGIMENTO.y))
	e.morreu.connect(_ao_abate)
	combate.add_child(e)


func _sortear_tipo() -> String:
	var r := randf()
	if Run.andar >= 2 and r < 0.12 + 0.03 * Run.andar:
		return "fumo"
	if r < 0.5:
		return "apagado"
	return "oco"


func _andar_limpo() -> void:
	var opcoes := Run.sortear_opcoes(3)
	if opcoes.is_empty():
		_proximo_andar()
		return
	if auto:
		print("Andar %d vencido · cera %.0f · peregrinos %d · levou %s" % [
			Run.andar, Run.cera, procissao.peregrinos().size(), opcoes[0].nome])
		_ao_escolher(opcoes[0])
		return
	get_tree().paused = true
	hud.mostrar_escolha(opcoes)


func _ao_escolher(e: ExVoto) -> void:
	Run.adicionar_exvoto(e)
	_proximo_andar()


func _proximo_andar() -> void:
	Run.andar += 1
	_recalcular()
	for p in procissao.peregrinos():
		p.curar_tudo()
	get_tree().paused = false
	_comecar_andar()


func _terminar(motivo: String) -> void:
	_fim = true
	if auto:
		print("Fim: %s Andar %d, %d abates." % [motivo, Run.andar, Run.abates])
		get_tree().quit()
		return
	get_tree().paused = true
	hud.mostrar_fim(motivo)


# --- Eventos -----------------------------------------------------------------

func _ao_abate(e: Inimigo) -> void:
	Run.abates += 1
	var ganho := e.cera + Run.cera_extra_por_abate()
	if e.lento():
		ganho += 1.0  # inimigo coberto de cera rende cera extra
	Run.alterar_cera(ganho)
	for p in procissao.peregrinos():
		p.ao_abate()


func _recalcular() -> void:
	for p in procissao.peregrinos():
		p.recalcular(Run.exvotos)
	if hud != null:
		hud.atualizar()
		hud.mostrar_peregrino(procissao.selecionado)
