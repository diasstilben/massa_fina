extends Node2D
## A bancada da cozinha: mostra quantas porções de cada ingrediente restam.

@export var pizzaria: Pizzaria


func interagir() -> void:
	var partes: Array[String] = []
	for item in Estado.despensa:
		partes.append("%s %d" % [Itens.LISTA[item].nome.get_slice(" ", 0), Estado.despensa[item]])
	pizzaria.avisou.emit("   ".join(partes), 6.0)


func dica() -> String:
	return "E: ver ingredientes"
