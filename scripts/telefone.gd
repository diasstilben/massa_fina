extends Node2D
## O telefone do balcão. Toca quando alguém quer uma entrega.

@export var entregas: Entregas


func _process(_delta: float) -> void:
	if entregas.tocando():
		queue_redraw()


func disponivel() -> bool:
	return entregas.tocando()


func dica() -> String:
	return "E: atender o telefone"


func interagir() -> void:
	entregas.atender()
	queue_redraw()


func _draw() -> void:
	var toca := entregas != null and entregas.tocando()
	var pulo := roundf(sin(Time.get_ticks_msec() / 28.0)) if toca else 0.0
	var contorno := Color("#24181c")
	draw_rect(Rect2(-9, -10, 18, 11), contorno)
	draw_rect(Rect2(-8, -9, 16, 9), Color("#c9372c"))
	draw_rect(Rect2(-8, -9, 16, 2), Color("#ec6a5a"))
	draw_circle(Vector2(0, -4), 3.0, Color("#f4f1e6"))
	draw_circle(Vector2(0, -4), 1.2, contorno)
	draw_rect(Rect2(-11 + pulo, -16, 22, 6), contorno)
	draw_rect(Rect2(-10 + pulo, -15, 20, 4), Color("#a8291f"))
	draw_rect(Rect2(-10 + pulo, -15, 5, 6), Color("#c9372c"))
	draw_rect(Rect2(5 + pulo, -15, 5, 6), Color("#c9372c"))
	if toca:
		for lado: int in [-1, 1]:
			draw_arc(Vector2(lado * 13, -14), 4.0, -PI / 3 if lado > 0 else PI * 2 / 3, PI / 3 if lado > 0 else PI * 4 / 3, 8, Color("#ffd35a"), 1.5)
			draw_arc(Vector2(lado * 13, -14), 8.0, -PI / 3 if lado > 0 else PI * 2 / 3, PI / 3 if lado > 0 else PI * 4 / 3, 8, Color("#ffd35a"), 1.5)
