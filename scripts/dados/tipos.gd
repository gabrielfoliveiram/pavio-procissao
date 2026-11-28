class_name Tipos
extends RefCounted
## Enums e nomes compartilhados pelo jogo.

enum Fileira { FRENTE, MEIO, TRAS }
enum Forma { PROJETIL, AREA, CORRENTE }
enum Elemento { NEUTRO, FOGO, CERA, SOMBRA }
enum Gatilho { TEMPO, AO_SER_ATINGIDO, AO_MATAR }
enum Alvo { MAIS_PROXIMO, MAIS_FRACO, MAIS_FORTE, ALEATORIO }
## Quem recebe o efeito de um Ex-voto.
enum Portador { TODOS, FRENTE, MEIO, TRAS }

const NOME_FILEIRA: Array[String] = ["Frente", "Meio", "Trás"]
const NOME_FORMA: Array[String] = ["Projétil", "Área", "Corrente"]
const NOME_ELEMENTO: Array[String] = ["Neutro", "Fogo", "Cera", "Sombra"]
const NOME_GATILHO: Array[String] = ["A cada X s", "Ao ser atingido", "Ao matar"]
const NOME_ALVO: Array[String] = ["Mais próximo", "Mais fraco", "Mais forte", "Aleatório"]
const NOME_PORTADOR: Array[String] = ["Todos", "Frente", "Meio", "Trás"]

const COR_ELEMENTO: Array[Color] = [
	Color(0.85, 0.85, 0.85),
	Color(1.0, 0.55, 0.2),
	Color(0.95, 0.9, 0.6),
	Color(0.6, 0.45, 0.8),
]
