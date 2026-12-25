class_name Texto
## Texto nítido em qualquer tamanho de tela. Na tela esticada, a linha pode cair no meio de
## um pixel, e aí some um pedaço das letras. Aqui ela sempre começa em um pixel inteiro.


static func no_pixel(quem: CanvasItem, onde: Vector2) -> Vector2:
	var ate_a_tela := quem.get_viewport().get_final_transform() * quem.get_global_transform_with_canvas()
	return ate_a_tela.affine_inverse() * (ate_a_tela * onde).round()


## Igual a draw_multiline_string, com cada linha em um pixel inteiro.
static func varias_linhas(quem: CanvasItem, onde: Vector2, texto: String, lado: HorizontalAlignment, largura: float, tamanho: int, no_maximo: int, cor: Color) -> void:
	var fonte := ThemeDB.fallback_font
	var bloco := TextParagraph.new()
	bloco.width = largura
	bloco.add_string(texto, fonte, tamanho)
	for i in bloco.get_line_count() if no_maximo < 0 else mini(bloco.get_line_count(), no_maximo):
		var parte := bloco.get_line_range(i)
		quem.draw_string(fonte, no_pixel(quem, onde + Vector2(0, i * fonte.get_height(tamanho))), texto.substr(parte.x, parte.y - parte.x).strip_edges(), lado, largura, tamanho, cor)
