class_name TelaBau
extends Menu
## Um baú, a despensa ou a estante: em cima os espaços de lá, embaixo a mochila. Leva
## os itens de um para o outro. Todos aumentam, com dinheiro limpo, menos a mochila grande,
## que abre no F em qualquer lugar.

const COLUNAS := 6
const CELULA := 48.0
const MARGEM := 16.0
const TOPO := 36.0
const ENTRE := 30.0
const RODAPE := 92.0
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
	return Estado.maior_tamanho(_bau) > 0


func _e_a_bolsa() -> bool:
	return is_same(_bau, Estado.bolsa)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("bolsa"):
		if visible and _e_a_bolsa():
			fechar()
		elif not visible and jogador and not jogador.ocupado and not Prisao.preso():
			if Estado.bolsa:
				abrir(Estado.bolsa, "Mochila grande")
			else:
				Estado.avisou.emit("Você só tem os bolsos.\nA mochila grande está no Feirão, em Coisas.", "mochila_grande", "")
		else:
			return
		get_viewport().set_input_as_handled()


## Madeira no baú de casa, e uma cor para cada lugar de guardar.
func _cor() -> Color:
	if is_same(_bau, Estado.despensa):
		return Color("#a8503a")
	if is_same(_bau, Estado.sementes):
		return Color("#3f7a42")
	if _e_a_bolsa():
		return Color("#3f6f8a")
	if is_same(_bau, Estado.bau_do_bunker):
		return Color("#5d6146")
	return Color("#566274") if is_same(_bau, Estado.estante) else Color("#8a5a34")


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
	var preco := Estado.preco_do_bau(_bau)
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
		Estado.aumentar_bau(_bau)
		# O cursor continua no mesmo espaço, mesmo com o baú maior
		escolhido = _bau.size() + posicao if na_mochila else posicao
		recado = "Cabe mais!"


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
	var cor := _cor()
	_moldura(painel, cor, _nome)
	# Tábuas e os pregos dos cantos
	for y in range(int(TOPO) - 4, int(painel.size.y) - 8, 24):
		draw_rect(Rect2(painel.position + Vector2(4, y), Vector2(painel.size.x - 8, 1)), Color(0, 0, 0, 0.14))
	for canto: Vector2 in [Vector2(9, 11), Vector2(painel.size.x - 9, 11)]:
		draw_circle(painel.position + canto, 3.5, COR_ESCURO)
		draw_circle(painel.position + canto - Vector2(0.5, 0.5), 2.5, Color("#c3ccd4"))
	var ocupados := _bau.filter(func(e: Dictionary) -> bool: return not e.is_empty()).size()
	_escrever("%d/%d" % [ocupados, _bau.size()], painel.position + Vector2(0, 22), painel.size.x - 20, 11, Color(COR_TEXTO, 0.8), HORIZONTAL_ALIGNMENT_RIGHT)

	var primeira := _celula(0).position
	_redondo(Rect2(primeira, Vector2(COLUNAS, _linhas()) * CELULA).grow(3), cor.darkened(0.6), 8)
	var de_baixo := Rect2(_celula(_bau.size()).position, Vector2(COLUNAS * CELULA, CELULA))
	_redondo(de_baixo.grow_individual(3, 22, 3, 3), Color("#1c222d"), 8)
	_escrever("À mão (teclas 1 a 6)" if _e_a_bolsa() else "Mochila", de_baixo.position + Vector2(6, -6), 200, 12, COR_TEXTO, HORIZONTAL_ALIGNMENT_LEFT, false)
	for i in _bau.size() + Estado.ESPACOS:
		_espaco(i)
	_rodape(painel)


func _espaco(i: int) -> void:
	var area := _celula(i).grow(-2.5)
	var mochila := i >= _bau.size()
	var fundo := COR_ESPACO_MOCHILA if mochila else _cor().darkened(0.42)
	if i == escolhido:
		_redondo(area.grow(2.5), Color(COR_ESCOLHIDO, 0.75 + 0.25 * sin(_idade * 6.0)), 8)
	_redondo(area, fundo.darkened(0.35), 6)
	_redondo(area.grow_individual(0, -2, 0, 0), fundo.lightened(0.08) if i == escolhido else fundo, 6)
	var guardado: Dictionary = Estado.mochila[i - _bau.size()] if mochila else _bau[i]
	if guardado.is_empty():
		return
	var grande := 36.0 if i == escolhido else 32.0
	_item(guardado.item, Rect2(area.get_center() - Vector2(grande, grande + 2) / 2.0, Vector2(grande, grande)))
	if Itens.LISTA[guardado.item].has("ilegal"):
		draw_circle(area.position + Vector2(7, 7), 3.5, COR_ILEGAL)
	if guardado.quantos > 1:
		_quantos(guardado.quantos, area)


func _rodape(painel: Rect2) -> void:
	var caixa := Rect2(painel.position.x + MARGEM - 3, painel.end.y - RODAPE + 13, painel.size.x - MARGEM * 2 + 6, RODAPE - 22)
	var guardado := _lista()[_posicao()]
	var teclas := [["E", "guardar" if _na_mochila() else "pegar"]]
	var preco := Estado.preco_do_bau(_bau)
	if _aumenta() and preco >= 0:
		teclas.append(["Q", "aumentar (%s)" % Estado.em_reais(preco)])
	teclas.append(["Esc", "fechar"])
	if guardado.is_empty():
		_ficha(caixa, "Espaço vazio", "", "", COR_FRACO, teclas)
	else:
		var dados: Dictionary = Itens.LISTA[guardado.item]
		_ficha(caixa, dados.nome, dados.texto, "ILEGAL" if dados.has("ilegal") else Itens.efeito(guardado.item), COR_ILEGAL if dados.has("ilegal") else COR_BOM, teclas)
