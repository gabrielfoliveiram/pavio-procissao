class_name ExVoto
extends Resource
## Um item. Cada Ex-voto é um arquivo .tres em data/exvotos.
## Nas camadas, 0 significa "manter"; os outros valores trocam a camada do ataque.

@export var nome := ""
@export_multiline var descricao := ""
@export var portador: Tipos.Portador = Tipos.Portador.TODOS

@export_group("Camadas (0 = manter)")
@export_enum("Manter", "Projétil", "Área", "Corrente") var forma := 0
@export_enum("Manter", "Neutro", "Fogo", "Cera", "Sombra") var elemento := 0
@export_enum("Manter", "A cada X s", "Ao ser atingido", "Ao matar") var gatilho := 0
@export_enum("Manter", "Mais próximo", "Mais fraco", "Mais forte", "Aleatório") var alvo := 0

@export_group("Números")
@export var mult_dano := 1.0
@export var mult_intervalo := 1.0
@export var bonus_alcance := 0.0
@export var bonus_area := 0.0
@export var bonus_saltos := 0
@export var bonus_vida := 0.0
@export var mult_consumo_cera := 1.0
@export var cera_por_abate := 0.0


func vale_para(fileira: int) -> bool:
	return portador == Tipos.Portador.TODOS or portador - 1 == fileira


func aplicar(a: Ataque) -> void:
	if forma > 0:
		a.forma = forma - 1
	if elemento > 0:
		a.elemento = elemento - 1
	if gatilho > 0:
		a.gatilho = gatilho - 1
	if alvo > 0:
		a.alvo = alvo - 1
	a.dano *= mult_dano
	a.intervalo *= mult_intervalo
	a.alcance += bonus_alcance
	a.raio_area += bonus_area
	a.saltos += bonus_saltos


## Texto curto com o que o Ex-voto muda, para a tela de escolha.
func resumo() -> String:
	var partes: Array[String] = ["Portador: " + Tipos.NOME_PORTADOR[portador]]
	if forma > 0:
		partes.append("Forma → " + Tipos.NOME_FORMA[forma - 1])
	if elemento > 0:
		partes.append("Elemento → " + Tipos.NOME_ELEMENTO[elemento - 1])
	if gatilho > 0:
		partes.append("Gatilho → " + Tipos.NOME_GATILHO[gatilho - 1])
	if alvo > 0:
		partes.append("Alvo → " + Tipos.NOME_ALVO[alvo - 1])
	if mult_dano != 1.0:
		partes.append("Dano ×%.2f" % mult_dano)
	if mult_intervalo != 1.0:
		partes.append("Intervalo ×%.2f" % mult_intervalo)
	if bonus_alcance != 0.0:
		partes.append("Alcance %+d" % bonus_alcance)
	if bonus_area != 0.0:
		partes.append("Raio de área %+d" % bonus_area)
	if bonus_saltos != 0:
		partes.append("Saltos %+d" % bonus_saltos)
	if bonus_vida != 0.0:
		partes.append("Vida %+d" % bonus_vida)
	if mult_consumo_cera != 1.0:
		partes.append("Consumo de cera ×%.2f" % mult_consumo_cera)
	if cera_por_abate != 0.0:
		partes.append("Cera por abate %+.0f" % cera_por_abate)
	return "\n".join(partes)
