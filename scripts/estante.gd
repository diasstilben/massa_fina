extends Node2D
## Onde os pacotes prontos esperam. Melhor aqui do que na mochila perto da polícia.

@export var bunker: Bunker


func interagir() -> void:
	if Estado.pacotes == 0:
		return
	if Estado.guardar("pacote"):
		Estado.pacotes -= 1
	else:
		bunker.avisou.emit("Mochila cheia!", 3.0)


func dica() -> String:
	return "E: pegar um pacote (tem %d)" % Estado.pacotes if Estado.pacotes else "Nenhum pacote pronto"
