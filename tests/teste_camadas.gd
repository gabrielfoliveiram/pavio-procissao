extends SceneTree
## Testes do sistema de camadas. Rodar com:
##   godot --headless --path . -s res://tests/teste_camadas.gd

var _falhas := 0


func _init() -> void:
	var acolito := load("res://data/peregrinos/03_acolito.tres") as PeregrinoDados
	var penitente := load("res://data/peregrinos/01_penitente.tres") as PeregrinoDados
	var rosario := load("res://data/exvotos/rosario_de_brasa.tres") as ExVoto
	var mao := load("res://data/exvotos/mao_de_cera.tres") as ExVoto
	var olho := load("res://data/exvotos/olho_votivo.tres") as ExVoto
	var espinho := load("res://data/exvotos/espinho_de_cirio.tres") as ExVoto
	var sem: Array[ExVoto] = []

	var base := Ataque.montar(acolito, Tipos.Fileira.MEIO, sem)
	_checar(base.forma == Tipos.Forma.PROJETIL, "acólito começa com projétil")
	_checar(base.elemento == Tipos.Elemento.NEUTRO, "acólito começa neutro")

	var lista: Array[ExVoto] = [rosario]
	var no_meio := Ataque.montar(acolito, Tipos.Fileira.MEIO, lista)
	var na_frente := Ataque.montar(acolito, Tipos.Fileira.FRENTE, lista)
	_checar(no_meio.elemento == Tipos.Elemento.FOGO, "Rosário dá fogo a quem está no Meio")
	_checar(na_frente.elemento == Tipos.Elemento.NEUTRO, "Rosário não vale na Frente")

	lista = [mao, olho]
	var p := Ataque.montar(penitente, Tipos.Fileira.FRENTE, lista)
	_checar(p.forma == Tipos.Forma.AREA and p.elemento == Tipos.Elemento.CERA, "Mão de Cera: área + cera na Frente")
	_checar(p.alvo == Tipos.Alvo.MAIS_FRACO, "Olho Votivo vale para todos")
	_checar(is_equal_approx(p.dano, penitente.dano * 1.1), "multiplicador de dano aplicado")
	_checar(is_equal_approx(p.raio_area, penitente.raio_area + 20.0), "bônus de área aplicado")

	# A ordem importa: o último Ex-voto que mexe numa camada é o que vale.
	lista = [olho, espinho]
	var ordem := Ataque.montar(acolito, Tipos.Fileira.MEIO, lista)
	_checar(ordem.alvo == Tipos.Alvo.MAIS_FORTE, "Ex-voto pego depois sobrescreve a camada")

	var todos := DirAccess.get_files_at("res://data/exvotos")
	_checar(todos.size() >= 8, "pelo menos 8 Ex-votos no catálogo")
	for arquivo in todos:
		var e := load("res://data/exvotos/" + arquivo.trim_suffix(".remap")) as ExVoto
		_checar(e != null and e.nome != "", "Ex-voto válido: " + arquivo)

	if _falhas == 0:
		print("OK: todos os testes passaram")
	quit(1 if _falhas > 0 else 0)


func _checar(cond: bool, nome: String) -> void:
	if not cond:
		_falhas += 1
		printerr("FALHOU: " + nome)
