class_name TelaGeladeira
extends Menu
## A geladeira aberta: mostra as comidas nas prateleiras e deixa escolher.

const COLUNAS := 4
const LINHAS := 2
const CELULA := Vector2(82, 88)
const MARGEM := 14.0
const TOPO := 34.0
const RODAPE := 84.0
const ICONE := 64.0

const COR_PORTA := Color("#cfd6d8")
const COR_PORTA_SOMBRA := Color("#98a3a8")
const COR_DENTRO := Color("#e6f2f5")
const COR_DENTRO_SOMBRA := Color("#c3dbe2")
const COR_PRATELEIRA := Color("#8fb4c0")

var _geladeira: Geladeira
var _itens: Array[String] = []


func abrir(geladeira: Geladeira) -> void:
	_geladeira = geladeira
	_itens.assign(geladeira.estoque.keys())
	mostrar()


func _mover(x: int, y: int) -> void:
	var novo := Vector2i(escolhido % COLUNAS + x, escolhido / COLUNAS + y)
	var ultima_linha := (_itens.size() - 1) / COLUNAS
	if novo.x >= 0 and novo.x < COLUNAS and novo.y >= 0 and novo.y <= ultima_linha:
		# Em uma fileira incompleta, para no último item
		_escolher(mini(novo.y * COLUNAS + novo.x, _itens.size() - 1))


func _usar() -> void:
	recado = _geladeira.comer(_itens[escolhido])


func _segunda() -> void:
	recado = _geladeira.pegar(_itens[escolhido])


func _painel() -> Rect2:
	var tamanho := Vector2(COLUNAS * CELULA.x + MARGEM * 2, TOPO + LINHAS * CELULA.y + RODAPE)
	return Rect2(((size - tamanho) / 2.0).round(), tamanho)


func _celula(i: int) -> Rect2:
	return Rect2(_painel().position + Vector2(MARGEM, TOPO) + Vector2(i % COLUNAS, i / COLUNAS) * CELULA, CELULA)


func _indice_em(ponto: Vector2) -> int:
	for i in _itens.size():
		if _celula(i).has_point(ponto):
			return i
	return -1

func _draw() -> void:
	if _geladeira == null:
		return
	_escurecer()
	var painel := _painel()
	draw_rect(painel.grow(3), COR_ESCURO)
	draw_rect(painel, COR_PORTA)
	draw_rect(Rect2(painel.position.x, painel.end.y - 6, painel.size.x, 6), COR_PORTA_SOMBRA)
	_escrever(_geladeira.titulo, painel.position + Vector2(0, 23), painel.size.x, 15, Color("#2b3a42"), HORIZONTAL_ALIGNMENT_CENTER, false)

	var dentro := Rect2(painel.position + Vector2(MARGEM, TOPO), Vector2(COLUNAS, LINHAS) * CELULA)
	draw_rect(dentro.grow(3), COR_ESCURO)
	for linha in LINHAS:
		var prateleira := Rect2(dentro.position + Vector2(0, linha * CELULA.y), Vector2(dentro.size.x, CELULA.y))
		draw_rect(prateleira, COR_DENTRO_SOMBRA)
		draw_rect(prateleira.grow_individual(0, 0, 0, -CELULA.y / 2.0), COR_DENTRO)
		draw_rect(Rect2(prateleira.position.x, prateleira.end.y - 14, prateleira.size.x, 14), COR_PRATELEIRA)
		draw_rect(Rect2(prateleira.position.x, prateleira.end.y - 14, prateleira.size.x, 2), Color.WHITE)
	for i in _itens.size():
		_desenhar_item(i)
	_desenhar_rodape(painel)


func _desenhar_item(i: int) -> void:
	var area := _celula(i)
	var quantos: int = _geladeira.estoque[_itens[i]]
	if i == escolhido:
		draw_rect(area.grow(-3), Color(COR_ESCOLHIDO, 0.35))
		draw_rect(area.grow(-3), COR_ESCOLHIDO, false, 3.0)
	var onde := Rect2(area.position + Vector2((area.size.x - ICONE) / 2.0, 9), Vector2(ICONE, ICONE))
	_item(_itens[i], onde, Color.WHITE if quantos > 0 else Color(0.2, 0.3, 0.35, 0.3))
	var texto := "x%d" % quantos if quantos > 0 else "acabou"
	_escrever(texto, Vector2(area.position.x, area.end.y - 6), area.size.x - 8, 12, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)


func _desenhar_rodape(painel: Rect2) -> void:
	var caixa := Rect2(painel.position.x + MARGEM, painel.end.y - RODAPE + 10, painel.size.x - MARGEM * 2, RODAPE - 22)
	draw_rect(caixa.grow(3), COR_ESCURO)
	draw_rect(caixa, Color("#23262f"))
	var dados: Dictionary = Itens.LISTA[_itens[escolhido]]
	var esquerda := caixa.position.x + 8
	var largura := caixa.size.x - 16
	_escrever(dados.nome, Vector2(esquerda, caixa.position.y + 17), largura, 14, COR_ESCOLHIDO, HORIZONTAL_ALIGNMENT_LEFT)
	_escrever(Itens.efeito(_itens[escolhido]), Vector2(esquerda, caixa.position.y + 17), largura, 12, Color("#a5e39a"), HORIZONTAL_ALIGNMENT_RIGHT)
	_escrever(dados.texto, Vector2(esquerda, caixa.position.y + 35), largura, 11, COR_TEXTO, HORIZONTAL_ALIGNMENT_LEFT)
	_escrever("E: comer   Q: levar   Esc: fechar", Vector2(esquerda, caixa.position.y + 54), largura, 11, Color("#8d99ae"), HORIZONTAL_ALIGNMENT_LEFT)
	_escrever(recado, Vector2(esquerda, caixa.position.y + 54), largura, 12, COR_ESCOLHIDO, HORIZONTAL_ALIGNMENT_RIGHT)
