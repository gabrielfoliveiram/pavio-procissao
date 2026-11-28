class_name Projetil
extends Node2D
## Projétil teleguiado simples. Some se o alvo morrer antes de chegar.

const VELOCIDADE := 700.0

var alvo: Inimigo
var ao_chegar: Callable
var cor := Color.WHITE


func lancar(origem: Vector2, a: Inimigo, callback: Callable, c: Color) -> void:
	global_position = origem
	alvo = a
	ao_chegar = callback
	cor = c


func _process(delta: float) -> void:
	if not is_instance_valid(alvo) or not alvo.vivo():
		queue_free()
		return
	var destino := alvo.global_position
	var passo := VELOCIDADE * delta
	if global_position.distance_to(destino) <= passo:
		ao_chegar.call()
		queue_free()
	else:
		global_position = global_position.move_toward(destino, passo)
	queue_redraw()


func _draw() -> void:
	draw_circle(Vector2.ZERO, 4.0, cor)
