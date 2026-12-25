class_name Achado
extends Node2D
## Uma coisa da missão, no chão ou em cima de um móvel, para o personagem pegar.

var icone := ""
var texto := ""
var ao_pegar := Callable()
var _folha: Texture2D = load("res://arte/itens.png")


static func novo(onde: Vector2, qual: String, dica_dele: String, pegar: Callable) -> Achado:
	var a := Achado.new()
	a.position = onde
	a.icone = qual
	a.texto = dica_dele
	a.ao_pegar = pegar
	a.z_index = 2
	a.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var forma := RectangleShape2D.new()
	forma.size = Vector2(56, 56)
	var corpo := CollisionShape2D.new()
	corpo.shape = forma
	var area := Area2D.new()
	area.add_child(corpo)
	a.add_child(area)
	return a


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var t := Time.get_ticks_msec() / 300.0
	draw_circle(Vector2(0, 4), 13.0 + sin(t) * 2.0, Color(1.0, 0.85, 0.3, 0.28))
	draw_texture_rect_region(_folha, Rect2(-13, -14 + sin(t) * 2.0, 26, 26), Itens.regiao(icone))


func dica() -> String:
	return "E: " + texto


func interagir() -> void:
	ao_pegar.call()
