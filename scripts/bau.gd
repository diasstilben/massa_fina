class_name Bau
extends Node2D
## O baú da casa. O que está guardado fica em Estado.bau.

signal abriu


func interagir() -> void:
	abriu.emit()


func dica() -> String:
	return "E: abrir baú"
