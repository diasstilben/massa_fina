class_name TelaMercado
extends Menu
## A prateleira do mercadinho ou da feira.

const COLUNAS := 6
const CELULA := Vector2(58, 68)
const MARGEM := 16.0
const TOPO := 62.0
const RODAPE := 92.0

var _mercado: Mercado


func abrir(mercado: Mercado) -> void:
	_mercado = mercado
	mostrar()


func _itens() -> Array:
	return Mercado.LOJAS[_mercado.loja].itens.filter(Pizzaria.ja_usa)


func _usar() -> void:
	var compra := _mercado.comprar(_itens()[escolhido])
	recado = compra.recado
	if not compra.certo:
		Som.tocar("errado")


func _mover(x: int, y: int) -> void:
	var novo := escolhido + x + y * COLUNAS
	if novo >= 0 and novo < _itens().size() and (y or novo / COLUNAS == escolhido / COLUNAS):
		_escolher(novo)


func _painel() -> Rect2:
	var linhas := ceili(_itens().size() / float(COLUNAS))
	var tamanho := Vector2(COLUNAS * CELULA.x + MARGEM * 2, TOPO + linhas * CELULA.y + RODAPE)
	return Rect2(((size - tamanho) / 2.0).round(), tamanho)


func _celula(i: int) -> Rect2:
	return Rect2(_painel().position + Vector2(MARGEM, TOPO) + Vector2(i % COLUNAS, i / COLUNAS) * CELULA, CELULA)


func _indice_em(ponto: Vector2) -> int:
	for i in _itens().size():
		if _celula(i).has_point(ponto):
			return i
	return -1


func _draw() -> void:
	if jogador == null or _mercado == null:
		return
	_escurecer()
	var painel := _painel()
	var loja: Dictionary = Mercado.LOJAS[_mercado.loja]
	_moldura(painel, loja.cor, loja.titulo)
	var faixa := Rect2(painel.position + Vector2(MARGEM, 34), Vector2(painel.size.x - MARGEM * 2, 21))
	_redondo(faixa, COR_ESCURO, 6)
	_escrever("Dinheiro limpo", faixa.position + Vector2(8, 15), faixa.size.x, 11, COR_BOM, HORIZONTAL_ALIGNMENT_LEFT, false)
	_escrever(Estado.em_reais(Estado.dinheiro_limpo), faixa.position + Vector2(0, 15), faixa.size.x - 8, 12, COR_BOM, HORIZONTAL_ALIGNMENT_RIGHT, false)
	var primeira := _celula(0).position
	_redondo(Rect2(primeira, Vector2(COLUNAS * CELULA.x, painel.size.y - TOPO - RODAPE)).grow(3), loja.cor.darkened(0.6), 8)
	for i in _itens().size():
		_produto(i)
	var item: String = _itens()[escolhido]
	var dados: Dictionary = Itens.LISTA[item]
	var teclas := [["E", "comprar"], ["Esc", "sair"]]
	_ficha(Rect2(painel.position.x + MARGEM - 3, painel.end.y - RODAPE + 13, painel.size.x - MARGEM * 2 + 6, RODAPE - 22), dados.nome, dados.texto,
		"vêm %d" % dados.porcoes if dados.has("porcoes") else Itens.efeito(item), COR_BOM, teclas)


func _produto(i: int) -> void:
	var item: String = _itens()[i]
	var area := _celula(i).grow(-2.5)
	if i == escolhido:
		_redondo(area.grow(2.5), Color(COR_ESCOLHIDO, 0.75 + 0.25 * sin(_idade * 6.0)), 8)
	_redondo(area, Mercado.LOJAS[_mercado.loja].cor.darkened(0.4), 6)
	_item(item, Rect2(area.position + Vector2((area.size.x - 36) / 2.0, 4), Vector2(36, 36)))
	var preco := _mercado.preco(item)
	var fiado := _mercado.vende_fiado(item)
	var tem_dinheiro := preco <= Estado.dinheiro_limpo or fiado
	var etiqueta := Rect2(area.position + Vector2(3, 43), Vector2(area.size.x - 6, 16))
	_redondo(etiqueta, Color("#a9b4bf") if Estado.ja_tem(item) else Color("#ffd35a"), 3)
	var ja_tem := Estado.ja_tem(item)
	_escrever("tem" if ja_tem else "fiado" if fiado else Estado.em_reais(preco).trim_prefix("R$ ").trim_suffix(",00"), etiqueta.position + Vector2(0, 12), etiqueta.size.x, 12, COR_ESCURO if tem_dinheiro else Color("#a8322a"), HORIZONTAL_ALIGNMENT_CENTER, false)
