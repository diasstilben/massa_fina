extends Node2D
## Transforma folhas em pacotes, que vão para a estante do lado.

const FOLHAS_POR_PACOTE := 2

@export var bunker: Bunker


func interagir() -> void:
	var feitos := 0
	while Estado.quantos_tem("folha") >= FOLHAS_POR_PACOTE:
		for i in FOLHAS_POR_PACOTE:
			Estado.gastar("folha")
		feitos += 1
	if feitos == 0:
		# Sem folha para embalar, serve para devolver o que está na mochila
		while Estado.gastar("pacote"):
			feitos += 1
	Estado.pacotes += feitos
	if feitos:
		bunker.avisou.emit("+%d pacote%s na estante" % [feitos, "" if feitos == 1 else "s"], 3.0)


func dica() -> String:
	if Estado.quantos_tem("folha") >= FOLHAS_POR_PACOTE:
		return "E: embalar as folhas"
	return "E: guardar os pacotes" if Estado.tem("pacote") else "Traga 2 folhas para embalar"
