class_name TelaPlantar
extends Menu
## Escolher o que plantar no canteiro vazio: cada semente com o tempo e quanto rende.

const LARGURA := 340.0
const TOPO := 40.0
const LINHA := 58.0
const RODAPE := 32.0

var _canteiro: Canteiro
var _sementes := Itens.a_venda("semente")


func abrir(canteiro: Canteiro) -> void:
	_canteiro = canteiro
	mostrar()
	# Já começa em uma que ele tenha
	for i in _sementes.size():
		if _quantas(i) > 0:
			escolhido = i
			return


func _quantas(i: int) -> int:
	return Estado.quantos_tem(_sementes[i], Estado.sementes) + Estado.quantos_tem(_sementes[i])


func _mover(_x: int, y: int) -> void:
	_escolher(clampi(escolhido + y, 0, _sementes.size() - 1))


func _usar() -> void:
	if _canteiro.plantar(_sementes[escolhido]):
		fechar()
	else:
		recado = "Você não tem essa. O Zé do Beco vende."


func _painel() -> Rect2:
	var tamanho := Vector2(LARGURA, TOPO + _sementes.size() * LINHA + RODAPE)
	return Rect2(((size - tamanho) / 2.0).round(), tamanho)


func _linha(i: int) -> Rect2:
	return Rect2(_painel().position + Vector2(10, TOPO + i * LINHA), Vector2(LARGURA - 20, LINHA - 6))


func _indice_em(ponto: Vector2) -> int:
	for i in _sementes.size():
		if _linha(i).has_point(ponto):
			return i
	return -1


func _draw() -> void:
	if jogador == null:
		return
	_escurecer()
	var painel := _painel()
	draw_rect(painel.grow(3), COR_ESCURO)
	draw_rect(painel, COR_FUNDO)
	draw_rect(Rect2(painel.position, Vector2(LARGURA, 4)), Color("#4f9a45"))
	_escrever("O que plantar?", painel.position + Vector2(0, 27), LARGURA, 16, COR_TEXTO, HORIZONTAL_ALIGNMENT_CENTER)
	for i in _sementes.size():
		_desenhar_linha(i)
	var ajuda := "E: plantar%s    Esc: voltar" % (" com adubo" if Estado.tem("adubo") else "")
	_escrever(recado if recado else ajuda, Vector2(painel.position.x, painel.end.y - 12), LARGURA, 12, COR_ESCOLHIDO if recado else COR_FRACO, HORIZONTAL_ALIGNMENT_CENTER)


func _desenhar_linha(i: int) -> void:
	var dados: Dictionary = Itens.LISTA[_sementes[i]]
	var pacote: String = Itens.LISTA[dados.folha].pacote
	var area := _linha(i)
	var tem := _quantas(i)
	var forca := 1.0 if tem else 0.45
	draw_rect(area, COR_ESCOLHIDO if i == escolhido else COR_ESCURO)
	draw_rect(area.grow(-2), Color("#2c3a30") if tem else Color("#2a2d36"))
	_item(_sementes[i], Rect2(area.position + Vector2(8, 10), Vector2(32, 32)), Color(1, 1, 1, forca))
	_escrever("x%d" % tem, area.position + Vector2(8, 46), 34, 11, COR_TEXTO if tem else COR_ILEGAL, HORIZONTAL_ALIGNMENT_RIGHT)
	_escrever(dados.nome, area.position + Vector2(52, 21), 180, 14, Color(COR_TEXTO, forca))
	_escrever("Cresce em %d min" % roundi(dados.crescer / 60.0), area.position + Vector2(52, 39), 180, 11, Color(COR_FRACO, forca))
	_item(pacote, Rect2(area.end.x - 104, area.position.y + 13, 26, 26), Color(1, 1, 1, forca))
	_escrever(Estado.em_reais(Itens.LISTA[pacote].venda), Vector2(area.end.x - 76, area.position.y + 31), 70, 12, Color(Color("#d9a6e8"), forca), HORIZONTAL_ALIGNMENT_RIGHT)
