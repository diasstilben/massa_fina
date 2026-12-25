class_name Cama
extends Node2D
## A cama do quarto. De noite, dormir pula direto para a manhã. De dia, só um cochilo, e
## só com sono.

signal deitou

const DAS := 20.0
const ATE := 7.0
## Abaixo desta energia, dá para cochilar de dia.
const CANSADO := 40.0


static func de_noite() -> bool:
	return Relogio.hora() >= DAS or Relogio.hora() < ATE


func disponivel() -> bool:
	return de_noite() or Estado.energia < CANSADO


func interagir() -> void:
	deitou.emit()


func dica() -> String:
	return "E: dormir até de manhã" if de_noite() else "E: tirar um cochilo"
