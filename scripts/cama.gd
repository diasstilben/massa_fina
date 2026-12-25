extends Node2D
## A cama do quarto. De noite, dormir pula direto para a manhã.

signal deitou

const DAS := 20.0
const ATE := 7.0


func disponivel() -> bool:
	return Relogio.hora() >= DAS or Relogio.hora() < ATE


func interagir() -> void:
	deitou.emit()


func dica() -> String:
	return "E: dormir até de manhã"
