extends Node
## Estado global da partida (autoload "Run"): chama, cera, andar e Ex-votos.

signal cera_mudou(valor: float, maximo: float)
signal intensidade_mudou(valor: int)
signal exvotos_mudaram

const INTENSIDADE_MIN := 1
const INTENSIDADE_MAX := 5
const INTENSIDADE_INICIAL := 3
const CERA_INICIAL := 100.0
const CERA_MAX := 150.0
const CAMINHO_EXVOTOS := "res://data/exvotos"

var intensidade: int = INTENSIDADE_INICIAL
var cera: float = CERA_INICIAL
var andar: int = 1
var abates: int = 0
var exvotos: Array[ExVoto] = []
var catalogo: Array[ExVoto] = []


func _ready() -> void:
	catalogo.assign(carregar_recursos(CAMINHO_EXVOTOS))


func reiniciar() -> void:
	intensidade = INTENSIDADE_INICIAL
	cera = CERA_INICIAL
	andar = 1
	abates = 0
	exvotos.clear()


## Carrega todos os .tres de uma pasta, em ordem alfabética.
static func carregar_recursos(caminho: String) -> Array[Resource]:
	var lista: Array[Resource] = []
	var dir := DirAccess.open(caminho)
	if dir == null:
		push_error("Pasta não encontrada: " + caminho)
		return lista
	var arquivos := dir.get_files()
	arquivos.sort()
	for arquivo in arquivos:
		var nome := arquivo.trim_suffix(".remap")
		if nome.ends_with(".tres"):
			var res := load(caminho.path_join(nome))
			if res:
				lista.append(res)
	return lista


# --- Chama -------------------------------------------------------------------

func mudar_intensidade(passo: int) -> void:
	var nova := clampi(intensidade + passo, INTENSIDADE_MIN, INTENSIDADE_MAX)
	if nova != intensidade:
		intensidade = nova
		intensidade_mudou.emit(intensidade)


## Raio da luz em pixels. Inimigos fora dela levam metade do dano.
func raio_luz() -> float:
	return 80.0 + 55.0 * intensidade


## Chama mais forte = mais dano.
func mult_dano_chama() -> float:
	return 0.8 + 0.1 * intensidade


# --- Cera --------------------------------------------------------------------

## Chama mais forte = gasta cera bem mais rápido.
func consumo_por_segundo() -> float:
	var mult := 1.0
	for e in exvotos:
		mult *= e.mult_consumo_cera
	return 0.25 * pow(intensidade, 1.5) * mult


func cera_extra_por_abate() -> float:
	var total := 0.0
	for e in exvotos:
		total += e.cera_por_abate
	return total


func consumir(delta: float) -> void:
	alterar_cera(-consumo_por_segundo() * delta)


func alterar_cera(qtd: float) -> void:
	cera = clampf(cera + qtd, 0.0, CERA_MAX)
	cera_mudou.emit(cera, CERA_MAX)


# --- Ex-votos ----------------------------------------------------------------

func adicionar_exvoto(e: ExVoto) -> void:
	exvotos.append(e)
	exvotos_mudaram.emit()


func sortear_opcoes(qtd: int) -> Array[ExVoto]:
	var disponiveis: Array[ExVoto] = []
	for e in catalogo:
		if not exvotos.has(e):
			disponiveis.append(e)
	disponiveis.shuffle()
	var escolhidos: Array[ExVoto] = []
	for i in mini(qtd, disponiveis.size()):
		escolhidos.append(disponiveis[i])
	return escolhidos
