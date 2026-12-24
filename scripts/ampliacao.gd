class_name Ampliacao
## Obra que muda o mapa. Cada etapa já vem pronta de ferramentas/montar_cidade.gd:
## recorte é a área que ela troca, e camadas diz o que fica em cada quadro de lá.


static func aplicar(etapa: Dictionary, raiz: Node) -> void:
	var recorte: Rect2i = etapa.recorte
	for nome: String in etapa.camadas:
		var camada: TileMapLayer = raiz.get_node(nome)
		var celulas: Dictionary = etapa.camadas[nome]
		for y in range(recorte.position.y, recorte.end.y):
			for x in range(recorte.position.x, recorte.end.x):
				var celula := Vector2i(x, y)
				if celulas.has(celula):
					camada.set_cell(celula, 0, celulas[celula])
				else:
					camada.erase_cell(celula)
