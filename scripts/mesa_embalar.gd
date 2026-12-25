extends Node2D
## Transforma folhas em pacotes, que vão para a estante do lado.

const FOLHAS_POR_PACOTE := 2

@export var bunker: Bunker


## Tipos de folha que já dão para fechar um pacote.
func _prontas() -> Array:
	return Itens.LISTA.keys().filter(func(item: String) -> bool:
		return Itens.LISTA[item].has("pacote") and Estado.quantos_tem(item) >= FOLHAS_POR_PACOTE)


func interagir() -> void:
	for folha: String in _prontas():
		var pacote: String = Itens.LISTA[folha].pacote
		var feitos := 0
		while Estado.quantos_tem(folha) >= FOLHAS_POR_PACOTE and Estado.guardar(pacote, Estado.estante):
			for i in FOLHAS_POR_PACOTE:
				Estado.gastar(folha)
			feitos += 1
		if feitos:
			Estado.contar("embalar", feitos)
			Som.tocar("embalar")
			bunker.avisou.emit("+%d %s na estante" % [feitos, "pacote" if feitos == 1 else "pacotes"], 3.0, pacote, "bom")
		else:
			bunker.avisou.emit("A estante está cheia!", 3.0, pacote, "ruim")


func dica() -> String:
	return "E: embalar as folhas" if _prontas() else "Traga 2 folhas iguais para embalar"
