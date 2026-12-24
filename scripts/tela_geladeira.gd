class_name TelaGeladeira
extends Menu
## A geladeira aberta: mostra as comidas nas prateleiras e deixa escolher.

const COLUNAS := 4
const LINHAS := 2
const CELULA := Vector2(82, 88)
const MARGEM := 14.0
const TOPO := 38.0
const RODAPE := 92.0
const ICONE := 64.0

const COR_PORTA := Color("#cfd6d8")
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
	_moldura(painel, COR_PORTA, _geladeira.titulo, Color("#2b3a42"))
	# Puxador e os ímãs da porta
	_redondo(Rect2(painel.end.x + 7, painel.position.y + 60, 7, 90), COR_ESCURO, 3)
	_redondo(Rect2(painel.end.x + 7, painel.position.y + 60, 5, 88), Color("#b9c3c8"), 3)
	for ima: Array in [[16.0, "#e23b2e"], [30.0, "#ffd35a"], [44.0, "#3f8fc4"]]:
		_redondo(Rect2(painel.position + Vector2(ima[0], 12), Vector2(9, 9)), Color(ima[1]), 3)

	var dentro := Rect2(painel.position + Vector2(MARGEM, TOPO), Vector2(COLUNAS, LINHAS) * CELULA)
	_redondo(dentro.grow(4), Color("#6f8087"), 8)
	_redondo(dentro.grow(2), COR_DENTRO_SOMBRA, 7)
	for linha in LINHAS:
		var prateleira := Rect2(dentro.position + Vector2(0, linha * CELULA.y), Vector2(dentro.size.x, CELULA.y))
		# A luz de dentro vem de cima
		for faixa in 6:
			draw_rect(Rect2(prateleira.position + Vector2(0, faixa * 12), Vector2(prateleira.size.x, 12)), COR_DENTRO.lerp(COR_DENTRO_SOMBRA, faixa / 5.0))
		draw_rect(Rect2(prateleira.position.x, prateleira.end.y - 14, prateleira.size.x, 14), COR_PRATELEIRA)
		draw_rect(Rect2(prateleira.position.x, prateleira.end.y - 14, prateleira.size.x, 2), Color.WHITE)
		draw_rect(Rect2(prateleira.position.x, prateleira.end.y - 3, prateleira.size.x, 3), Color(0, 0, 0, 0.12))
	_redondo(Rect2(dentro.get_center().x - 34, dentro.position.y, 68, 4), Color("#fffbe0"), 2)
	for i in _itens.size():
		_desenhar_item(i)
	_desenhar_rodape(painel)


func _desenhar_item(i: int) -> void:
	var area := _celula(i)
	var quantos: int = _geladeira.estoque[_itens[i]]
	var icone := ICONE
	if i == escolhido:
		icone += 6.0
		_redondo(area.grow(-3), Color(COR_ESCOLHIDO, 0.8 + 0.2 * sin(_idade * 6.0)), 9)
		_redondo(area.grow(-6), Color("#fff6d6"), 7)
	_redondo(Rect2(area.position + Vector2(18, area.size.y - 19), Vector2(area.size.x - 36, 6)), Color(0, 0, 0, 0.14), 3)
	var onde := Rect2(area.position + Vector2((area.size.x - icone) / 2.0, 73 - icone), Vector2(icone, icone))
	_item(_itens[i], onde, Color.WHITE if quantos > 0 else Color(0.2, 0.3, 0.35, 0.3))
	if quantos > 0:
		_quantos(quantos, area.grow(-7))
	else:
		_escrever("acabou", Vector2(area.position.x, area.end.y - 10), area.size.x, 11, Color("#5d6f78"), HORIZONTAL_ALIGNMENT_CENTER, false)


func _desenhar_rodape(painel: Rect2) -> void:
	var caixa := Rect2(painel.position.x + MARGEM - 2, painel.end.y - RODAPE + 13, painel.size.x - MARGEM * 2 + 4, RODAPE - 22)
	var dados: Dictionary = Itens.LISTA[_itens[escolhido]]
	_ficha(caixa, dados.nome, dados.texto, Itens.efeito(_itens[escolhido]), COR_BOM, [["E", "comer"], ["Q", "levar"], ["Esc", "fechar"]])
