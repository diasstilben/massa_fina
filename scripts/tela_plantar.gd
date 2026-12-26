class_name TelaPlantar
extends Menu
## Escolher o que plantar no canteiro vazio: cada semente com o tempo e quanto rende.

const LARGURA := 340.0
const TOPO := 40.0
const LINHA := 58.0
const RODAPE := 36.0

var _canteiro: Canteiro
## As que o Paulinho vende e, se ele tiver uma, a muda.
var _sementes: Array[String] = []


func abrir(canteiro: Canteiro) -> void:
	_canteiro = canteiro
	_sementes = Itens.a_venda("semente")
	if Estado.tem("muda") or Estado.tem("muda", Estado.sementes):
		_sementes.push_front("muda")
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
		recado = "Você não tem essa. O Paulinho 24 Horas vende."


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
	_moldura(painel, Color("#3f7a42"), "O que plantar?")
	_redondo(Rect2(painel.position + Vector2(5, TOPO - 5), Vector2(LARGURA - 10, _sementes.size() * LINHA + 4)), Color("#1d3020"), 9)
	for i in _sementes.size():
		_desenhar_linha(i)
	if recado:
		_escrever(recado, Vector2(painel.position.x, painel.end.y - 12), LARGURA, 13, COR_ESCOLHIDO, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		_teclas([["E", "plantar com adubo" if Estado.tem("adubo") else "plantar"], ["Esc", "voltar"]], Vector2(painel.get_center().x, painel.end.y - 25), COR_TEXTO)


func _desenhar_linha(i: int) -> void:
	var dados: Dictionary = Itens.LISTA[_sementes[i]]
	var pacote: String = Itens.LISTA[dados.folha].pacote
	var area := _linha(i)
	var tem := _quantas(i)
	var forca := 1.0 if tem else 0.45
	if i == escolhido:
		_redondo(area.grow(2), Color(COR_ESCOLHIDO, 0.75 + 0.25 * sin(_idade * 6.0)), 10)
	_redondo(area, Color("#34533a") if tem else Color("#2a332c"), 8)
	_redondo(Rect2(area.position + Vector2(6, 6), Vector2(40, 40)), Color(0, 0, 0, 0.28), 7)
	_item(_sementes[i], Rect2(area.position + Vector2(10, 10), Vector2(32, 32)), Color(1, 1, 1, forca))
	_quantos(tem, Rect2(area.position + Vector2(6, 6), Vector2(41, 41)))
	_escrever(dados.nome.trim_prefix("Semente de "), area.position + Vector2(56, 22), 180, 14, Color(COR_TEXTO, forca), HORIZONTAL_ALIGNMENT_LEFT, false)
	# Reloginho com o tempo
	var relogio := area.position + Vector2(62, 36)
	draw_circle(relogio, 5.5, Color(COR_TEXTO, forca))
	draw_polyline(PackedVector2Array([relogio + Vector2(0, -3.5), relogio, relogio + Vector2(2.5, 1)]), Color("#34533a"), 1.5)
	_escrever("%s minutos com água" % Obras.curto(Canteiro.tempo_de(_sementes[i]) / 60.0), area.position + Vector2(72, 40), 150, 11, Color(COR_TEXTO, forca * 0.8), HORIZONTAL_ALIGNMENT_LEFT, false)
	var valor := Rect2(area.end.x - 108, area.position.y + 9, 100, 34)
	_redondo(valor, Color(0, 0, 0, 0.28), 8)
	_item(pacote, Rect2(valor.position + Vector2(5, 5), Vector2(24, 24)), Color(1, 1, 1, forca))
	_escrever(Estado.em_reais(Estado.preco_do_pacote(pacote)), valor.position + Vector2(30, 21), 64, 12, Color(Color("#e2b4f0"), forca), HORIZONTAL_ALIGNMENT_RIGHT, false)
