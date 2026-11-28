class_name Efeito
extends Node2D
## Clarão rápido para mostrar um golpe de área ou de corrente.

var pontos := PackedVector2Array()
var raio := 0.0
var cor := Color.WHITE
var duracao := 0.18
var _t := 0.0


static func linha(pai: Node, pts: PackedVector2Array, c: Color) -> void:
	var e := Efeito.new()
	e.pontos = pts
	e.cor = c
	pai.add_child(e)


static func circulo(pai: Node, centro: Vector2, r: float, c: Color) -> void:
	var e := Efeito.new()
	e.position = centro
	e.raio = r
	e.cor = c
	pai.add_child(e)


func _process(delta: float) -> void:
	_t += delta
	if _t >= duracao:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var a := clampf(1.0 - _t / duracao, 0.0, 1.0)
	if raio > 0.0:
		draw_circle(Vector2.ZERO, raio, Color(cor, 0.2 * a))
		draw_arc(Vector2.ZERO, raio, 0.0, TAU, 32, Color(cor, a), 2.0)
	elif pontos.size() >= 2:
		draw_polyline(pontos, Color(cor, a), 3.0)
