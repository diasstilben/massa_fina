class_name Bagunca
extends Node2D
## Um canto bagunçado da casa. Ele cata um por um, ou varre a sala toda de uma vez se tiver
## uma vassoura. Embaixo de alguns tem coisa perdida.

signal limpou(bagunca: Bagunca)

enum Tipo { CAIXAS, ROUPA, LATAS, JORNAL, POEIRA }

const NOMES := ["as caixas de pizza velhas", "a roupa suja", "as latas", "os jornais", "a poeira"]

@export var tipo := Tipo.CAIXAS
## O que está perdido aqui embaixo: um item, ou centavos em texto.
@export var esconde := ""


func _ready() -> void:
	visible = name in Estado.bagunca


func disponivel() -> bool:
	return visible


func dica() -> String:
	return "E: varrer tudo" if Estado.tem("vassoura") else "E: catar " + NOMES[tipo]


func interagir() -> void:
	limpou.emit(self)


func _draw() -> void:
	var escuro := Color("#24181c")
	match tipo:
		Tipo.CAIXAS:
			for i in 3:
				var canto := Vector2(-14 + i * 3, 5 - i * 6)
				draw_rect(Rect2(canto, Vector2(24, 7)), escuro)
				draw_rect(Rect2(canto + Vector2(1, 1), Vector2(22, 5)), Color("#c79a5e").lightened(i * 0.08))
				draw_rect(Rect2(canto + Vector2(8, 2), Vector2(7, 2)), Color("#c9372c"))
			draw_circle(Vector2(12, 9), 3.0, Color("#e0a94a"))
		Tipo.ROUPA:
			for r: Array in [[-12, 0, 14, 9, "#4f77b8"], [-2, 3, 14, 8, "#c94b3c"], [-7, -4, 12, 7, "#e6d9b8"]]:
				draw_rect(Rect2(r[0] - 1, r[1] - 1, r[2] + 2, r[3] + 2), escuro)
				draw_rect(Rect2(r[0], r[1], r[2], r[3]), Color(r[4]))
				draw_rect(Rect2(r[0], r[1], r[2], 2), Color(r[4]).lightened(0.25))
			draw_rect(Rect2(8, -6, 5, 8), Color("#f4f1e6"))
		Tipo.LATAS:
			for l: Array in [[-11, -2, "#e2b93a"], [-2, 4, "#4b8a3a"], [6, -4, "#c9372c"], [9, 6, "#e2b93a"]]:
				draw_rect(Rect2(l[0] - 1, l[1] - 1, 7, 9), escuro)
				draw_rect(Rect2(l[0], l[1], 5, 7), Color(l[2]))
				draw_rect(Rect2(l[0], l[1], 5, 1), Color("#d5dadb"))
		Tipo.JORNAL:
			for f: Array in [[-13, -3, 0.25], [-3, 2, -0.3], [2, -7, 0.1]]:
				draw_set_transform(Vector2(f[0] + 6, f[1] + 5), f[2])
				draw_rect(Rect2(-8, -6, 16, 12), Color("#8f8a7c"))
				draw_rect(Rect2(-7, -5, 14, 10), Color("#e8e2d0"))
				for y in 3:
					draw_rect(Rect2(-5, -3 + y * 3, 10, 1), Color("#8f8a7c"))
			draw_set_transform(Vector2.ZERO)
		Tipo.POEIRA:
			for c: Array in [[-8, 3, 7.0], [2, 0, 8.0], [9, 5, 6.0]]:
				draw_circle(Vector2(c[0], c[1]), c[2], Color(0.42, 0.38, 0.34, 0.55))
			for c: Array in [[-6, 1], [3, 4], [8, 2], [0, -3]]:
				draw_rect(Rect2(c[0], c[1], 3, 2), Color("#5d544a"))
