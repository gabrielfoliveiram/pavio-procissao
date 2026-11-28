class_name Hud
extends CanvasLayer
## Interface do protótipo: cera, chama, Ex-votos, peregrino selecionado,
## escolha de Ex-voto entre andares e tela de fim.

signal escolheu(e: ExVoto)

var _info: Label
var _barra_cera: ProgressBar
var _texto_cera: Label
var _chama: Label
var _lista: Label
var _peregrino: Label
var _painel_escolha: PanelContainer
var _titulo_escolha: Label
var _caixa_opcoes: HBoxContainer
var _painel_fim: PanelContainer
var _texto_fim: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var raiz := Control.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)

	var topo := VBoxContainer.new()
	topo.position = Vector2(16, 12)
	topo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(topo)
	_info = _label(topo, 20)
	_barra_cera = ProgressBar.new()
	_barra_cera.custom_minimum_size = Vector2(300, 16)
	_barra_cera.show_percentage = false
	_barra_cera.mouse_filter = Control.MOUSE_FILTER_IGNORE
	topo.add_child(_barra_cera)
	_texto_cera = _label(topo, 14)
	_chama = _label(topo, 14)

	_lista = _label(raiz, 14)
	_lista.position = Vector2(960, 12)
	_lista.custom_minimum_size = Vector2(300, 0)

	_peregrino = _label(raiz, 14)
	_peregrino.position = Vector2(16, 600)

	var ajuda := _label(raiz, 12)
	ajuda.position = Vector2(700, 660)
	ajuda.modulate = Color(1, 1, 1, 0.5)
	ajuda.text = "Clique num peregrino e depois numa vaga para movê-lo · botão direito cancela\n" \
		+ "Q / E ou roda do mouse: intensidade da chama · R: recomeçar"

	_montar_escolha(raiz)
	_montar_fim(raiz)

	Run.cera_mudou.connect(func(_v: float, _m: float) -> void: atualizar())
	Run.intensidade_mudou.connect(func(_v: int) -> void: atualizar())
	Run.exvotos_mudaram.connect(atualizar)
	atualizar()
	mostrar_peregrino(null)


func _label(pai: Node, tamanho: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", tamanho)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pai.add_child(l)
	return l


func _montar_escolha(raiz: Control) -> void:
	_painel_escolha = PanelContainer.new()
	_painel_escolha.position = Vector2(480, 170)
	_painel_escolha.hide()
	raiz.add_child(_painel_escolha)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	_painel_escolha.add_child(v)
	_titulo_escolha = _label(v, 18)
	var dica := _label(v, 12)
	dica.text = "Antes de escolher, você pode reorganizar a procissão."
	dica.modulate = Color(1, 1, 1, 0.6)
	_caixa_opcoes = HBoxContainer.new()
	_caixa_opcoes.add_theme_constant_override("separation", 12)
	v.add_child(_caixa_opcoes)


func _montar_fim(raiz: Control) -> void:
	_painel_fim = PanelContainer.new()
	_painel_fim.position = Vector2(480, 260)
	_painel_fim.custom_minimum_size = Vector2(380, 0)
	_painel_fim.hide()
	raiz.add_child(_painel_fim)
	_texto_fim = _label(_painel_fim, 18)
	_texto_fim.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func atualizar() -> void:
	_info.text = "Andar %d   ·   Abates %d" % [Run.andar, Run.abates]
	_barra_cera.max_value = Run.CERA_MAX
	_barra_cera.value = Run.cera
	_texto_cera.text = "Cera %d / %d   (−%.1f por segundo)" % [Run.cera, Run.CERA_MAX, Run.consumo_por_segundo()]
	_chama.text = "Chama %s%s  %d/%d   (luz %d px · dano ×%.1f)" % [
		"■".repeat(Run.intensidade), "□".repeat(Run.INTENSIDADE_MAX - Run.intensidade),
		Run.intensidade, Run.INTENSIDADE_MAX, Run.raio_luz(), Run.mult_dano_chama(),
	]
	var linhas: Array[String] = ["Ex-votos (%d)" % Run.exvotos.size()]
	for e in Run.exvotos:
		linhas.append("• %s  [%s]" % [e.nome, Tipos.NOME_PORTADOR[e.portador]])
	_lista.text = "\n".join(linhas)


func mostrar_peregrino(p: Peregrino) -> void:
	if p == null or not is_instance_valid(p) or p.ataque == null:
		_peregrino.text = "Clique num peregrino para ver o ataque dele e movê-lo de fileira."
		return
	_peregrino.text = "%s · %s · vida %d/%d%s\n%s" % [
		p.dados.nome, Tipos.NOME_FILEIRA[p.fileira], p.vida, p.vida_max,
		"" if p.na_luz else " · NO ESCURO (ataca mais devagar)",
		p.ataque.descrever(),
	]


func mostrar_escolha(opcoes: Array[ExVoto]) -> void:
	for filho in _caixa_opcoes.get_children():
		filho.queue_free()
	_titulo_escolha.text = "Andar %d vencido. Escolha um Ex-voto." % Run.andar
	for e in opcoes:
		var cartao := PanelContainer.new()
		cartao.custom_minimum_size = Vector2(240, 0)
		_caixa_opcoes.add_child(cartao)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 8)
		cartao.add_child(v)
		var nome := _label(v, 17)
		nome.text = e.nome
		var desc := _label(v, 13)
		desc.text = e.descricao
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.custom_minimum_size = Vector2(220, 0)
		var resumo := _label(v, 12)
		resumo.text = e.resumo()
		resumo.modulate = Color(1, 1, 1, 0.7)
		var botao := Button.new()
		botao.text = "Levar"
		botao.pressed.connect(_escolher.bind(e))
		v.add_child(botao)
	_painel_escolha.show()


func _escolher(e: ExVoto) -> void:
	_painel_escolha.hide()
	escolheu.emit(e)


func mostrar_fim(motivo: String) -> void:
	_texto_fim.text = "%s\n\nChegou ao andar %d com %d abates.\n\n[R] recomeçar" % [motivo, Run.andar, Run.abates]
	_painel_fim.show()


func _process(_delta: float) -> void:
	# Atualiza a vida do peregrino selecionado em tempo real.
	var main := get_parent()
	if main != null and main.get("procissao") != null:
		var p: Peregrino = main.procissao.selecionado
		if p != null and is_instance_valid(p):
			mostrar_peregrino(p)
