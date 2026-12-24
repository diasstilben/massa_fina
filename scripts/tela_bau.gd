class_name TelaBau
extends Menu
## Um baú, a despensa ou a estante: em cima os espaços de lá, embaixo a mochila. Leva
## os itens de um para o outro. Só o baú de casa aumenta, com dinheiro limpo.

const COLUNAS := 6
const CELULA := 48.0
const MARGEM := 16.0
const TOPO := 34.0
const ENTRE := 28.0
const RODAPE := 78.0
const COR_MADEIRA := Color("#8a5a34")
const COR_MADEIRA_CLARA := Color("#b07a48")
const COR_ESPACO := Color("#3a2a20")
const COR_ESPACO_MOCHILA := Color("#2c3442")

var _confirmando := false
var _bau: Array[Dictionary] = Estado.bau
var _nome := ""


func abrir(lista: Array[Dictionary], nome: String) -> void:
	_bau = lista
	_nome = nome
	_confirmando = false
	mostrar()


func _aumenta() -> bool:
	return is_same(_bau, Estado.bau)


func _linhas() -> int:
	return _bau.size() / COLUNAS


func _na_mochila() -> bool:
	return escolhido >= _bau.size()


## Lista e posição do espaço escolhido.
func _lista() -> Array[Dictionary]:
	return Estado.mochila if _na_mochila() else _bau


func _posicao() -> int:
	return escolhido - _bau.size() if _na_mochila() else escolhido


func _escolher(i: int) -> void:
	super(i)
	_confirmando = false


func _mover(x: int, y: int) -> void:
	var novo := Vector2i(escolhido % COLUNAS + x, escolhido / COLUNAS + y)
	if novo.x >= 0 and novo.x < COLUNAS and novo.y >= 0 and novo.y <= _linhas():
		_escolher(novo.y * COLUNAS + novo.x)


func _usar() -> void:
	_confirmando = false
	if _lista()[_posicao()].is_empty():
		recado = ""
		return
	var destino := _bau if _na_mochila() else Estado.mochila
	if not Estado.aceita(_lista()[_posicao()].item, destino):
		recado = "Isso não se guarda aqui."
	elif Estado.mover(_lista(), _posicao(), destino):
		recado = ""
	else:
		recado = "Não cabe mais!" if _na_mochila() else "Mochila cheia!"


## Aumenta o baú. Pede para apertar duas vezes, para ninguém gastar sem querer.
func _segunda() -> void:
	if not _aumenta():
		return
	var preco := Estado.preco_do_bau()
	if preco < 0:
		recado = "Já está no máximo!"
	elif Estado.dinheiro_limpo < preco:
		recado = "Falta dinheiro limpo!"
	elif not _confirmando:
		_confirmando = true
		recado = "Q de novo para pagar"
	else:
		_confirmando = false
		var na_mochila := _na_mochila()
		var posicao := _posicao()
		Estado.aumentar_bau()
		# O cursor continua no mesmo espaço, mesmo com o baú maior
		escolhido = _bau.size() + posicao if na_mochila else posicao
		recado = "Baú maior!"


func _painel() -> Rect2:
	var tamanho := Vector2(COLUNAS * CELULA + MARGEM * 2, TOPO + (_linhas() + 1) * CELULA + ENTRE + RODAPE)
	return Rect2(((size - tamanho) / 2.0).round(), tamanho)


func _celula(i: int) -> Rect2:
	var y := i / COLUNAS * CELULA + (ENTRE if i >= _bau.size() else 0.0)
	return Rect2(_painel().position + Vector2(MARGEM + i % COLUNAS * CELULA, TOPO + y), Vector2(CELULA, CELULA))


func _indice_em(ponto: Vector2) -> int:
	for i in _bau.size() + Estado.ESPACOS:
		if _celula(i).has_point(ponto):
			return i
	return -1


func _draw() -> void:
	if jogador == null:
		return
	_escurecer()
	var painel := _painel()
	draw_rect(painel.grow(3), COR_ESCURO)
	draw_rect(painel, COR_MADEIRA)
	draw_rect(Rect2(painel.position, Vector2(painel.size.x, 4)), COR_MADEIRA_CLARA)
	for x: float in [4.0, painel.size.x - 10.0]:
		draw_rect(Rect2(painel.position + Vector2(x, 0), Vector2(6, painel.size.y)), Color("#5a6068"))
	_escrever(_nome, painel.position + Vector2(0, 23), painel.size.x, 15, COR_TEXTO, HORIZONTAL_ALIGNMENT_CENTER)
	_escrever("Mochila", Vector2(painel.position.x + MARGEM, _celula(_bau.size()).position.y - 8), 200, 12, COR_TEXTO)
	for i in _bau.size() + Estado.ESPACOS:
		_espaco(i)
	_rodape(painel)


func _espaco(i: int) -> void:
	var area := _celula(i).grow(-2)
	var mochila := i >= _bau.size()
	draw_rect(area, COR_ESPACO_MOCHILA if mochila else COR_ESPACO)
	draw_rect(area, COR_ESCOLHIDO if i == escolhido else COR_ESCURO, false, 3.0 if i == escolhido else 1.0)
	var guardado: Dictionary = Estado.mochila[i - _bau.size()] if mochila else _bau[i]
	if guardado.is_empty():
		return
	_item(guardado.item, Rect2(area.position + Vector2(6, 4), Vector2(32, 32)))
	if guardado.quantos > 1:
		_escrever("x%d" % guardado.quantos, Vector2(area.position.x, area.end.y - 3), area.size.x - 3, 11, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)


func _rodape(painel: Rect2) -> void:
	var caixa := Rect2(painel.position.x + MARGEM, painel.end.y - RODAPE + 10, painel.size.x - MARGEM * 2, RODAPE - 20)
	draw_rect(caixa.grow(2), COR_ESCURO)
	draw_rect(caixa, COR_FUNDO)
	var x := caixa.position.x + 8
	var largura := caixa.size.x - 16
	var y := caixa.position.y
	var guardado := _lista()[_posicao()]
	if guardado.is_empty():
		_escrever("Espaço vazio", Vector2(x, y + 16), largura, 13, COR_FRACO)
	else:
		var dados: Dictionary = Itens.LISTA[guardado.item]
		_escrever(dados.nome, Vector2(x, y + 16), largura, 13, COR_ESCOLHIDO)
		if dados.has("ilegal"):
			_escrever("ILEGAL", Vector2(x, y + 16), largura, 11, COR_ILEGAL, HORIZONTAL_ALIGNMENT_RIGHT)
		_escrever(dados.texto, Vector2(x, y + 32), largura, 10, COR_TEXTO)
	var preco := Estado.preco_do_bau()
	var ajuda := "E: passar    Esc: fechar" if not _aumenta() else "E: passar" + ("   Q: aumentar (%s)" % Estado.em_reais(preco) if preco >= 0 else "   Tamanho máximo")
	_escrever(recado if recado else ajuda, Vector2(x, y + 50), largura, 10 if recado == "" else 12, COR_FRACO if recado == "" else COR_ESCOLHIDO)
