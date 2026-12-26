extends Node2D
## O alçapão da sala dos fundos e a escada do bunker: um desce, a outra sobe.

signal usada(desce: bool)

@export var desce := false


## O alçapão só abre depois que o Paulinho conta do bunker e entrega a chave.
func trancado() -> bool:
	return desce and not Estado.no_esquema


func interagir() -> void:
	if trancado():
		Som.tocar("cadeado", 0.0, 0.8)
	else:
		usada.emit(desce)


func dica() -> String:
	if trancado():
		return "Alçapão trancado. De quem será a chave?"
	return "E: descer para o bunker" if desce else "E: subir para a pizzaria"
