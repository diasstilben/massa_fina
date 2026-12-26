class_name MenuDeLinhas
extends Menu
## O que a tela inicial e o menu do Esc têm em comum: linhas para escolher, com a pizza
## marcando a de agora, e as páginas de opções e dos jogos salvos.

enum Pagina { PRINCIPAL, OPCOES, VAGAS }

const LINHA := 33.0
const DENTRO := 6.0 # da borda da caixa até as linhas

@export var pizzas: Texture2D
## arte/hud.png, com o desenho das notas.
@export var dinheiro: Texture2D

var _pagina := Pagina.PRINCIPAL
## O que tem em cada espaço, lido ao abrir a página. Ver Saves.resumos().
var _vagas: Array[Dictionary] = []
## O espaço ocupado que ele escolheu e precisa escolher de novo para apagar, ou -1.
var _confirmando := -1
## O espaço que ele mandou excluir e precisa mandar de novo, ou -1.
var _excluindo := -1


# --- cada tela troca o que precisar ---

## O nome de cada linha da primeira página e o que vai escrito do lado dela.
func _principais() -> Array:
	return []


func _apagada(_i: int) -> bool:
	return false


func _fazer(_i: int) -> void:
	pass


func _usar_vaga(_qual: int) -> void:
	pass


## Dá para escolher esse espaço?
func _vaga_serve(_qual: int) -> bool:
	return true


## Onde ficam as linhas, nas medidas do desenho.
func _caixa() -> Rect2:
	return Rect2()


## De um ponto da tela para as medidas do desenho.
func _no_desenho(ponto: Vector2) -> Vector2:
	return ponto


# --- páginas ---

func linhas() -> Array:
	match _pagina:
		Pagina.OPCOES:
			return [["Música", Som.volume_da_musica], ["Efeitos", Som.volume_dos_efeitos], ["Tela cheia", "sim" if Janela.tela_cheia() else "não"], ["Voltar", ""]]
		Pagina.VAGAS:
			return _vagas.map(func(v: Dictionary) -> Array: return ["Dia %d" % v.dia if v else "Espaço vazio", ""]) + [["Voltar", ""]]
	return _principais()


func _abrir(pagina: Pagina, linha := 0) -> void:
	_pagina = pagina
	_confirmando = -1
	_excluindo = -1
	if pagina == Pagina.VAGAS:
		_vagas = Saves.resumos()
	escolhido = linha
	recado = ""


## A linha da primeira página que levou até esta.
func _de_onde_veio() -> int:
	return 0


func _voltar() -> void:
	_abrir(Pagina.PRINCIPAL, _de_onde_veio())


## Clicar de novo na mesma linha é confirmar, e não escolher outra.
func _escolher(i: int) -> void:
	if i == escolhido:
		return
	super(i)
	_confirmando = -1
	_excluindo = -1


func _mover(x: int, y: int) -> void:
	if y != 0:
		_escolher(posmod(escolhido + y, linhas().size()))
	elif _pagina == Pagina.OPCOES:
		_mudar(x)


func _usar() -> void:
	if _pagina == Pagina.PRINCIPAL:
		_fazer(escolhido)
	elif escolhido == linhas().size() - 1:
		Som.tocar("fechar")
		_voltar()
	elif _pagina == Pagina.OPCOES:
		_mudar(1)
	else:
		_usar_vaga(escolhido + 1)


## Esse espaço tem um jogo que dá para excluir? O que ele está jogando, não.
func _da_para_excluir(qual: int) -> bool:
	return qual <= _vagas.size() and not _vagas[qual - 1].is_empty() and not (_dentro_do_jogo() and qual == Saves.vaga)


## Q ou botão direito em um jogo salvo: exclui, na segunda vez.
func _segunda() -> void:
	var qual := escolhido + 1
	if _pagina != Pagina.VAGAS or qual > _vagas.size():
		return
	_confirmando = -1
	if not _da_para_excluir(qual):
		recado = "Esse espaço já está vazio." if _vagas[qual - 1].is_empty() else "Você está jogando nesse. Exclua pela tela inicial."
		Som.tocar("errado")
		return
	var dia: int = _vagas[qual - 1].dia
	if _excluindo != qual:
		_excluindo = qual
		recado = "Q de novo para excluir o jogo do dia %d. Não tem volta!" % dia
		Som.tocar("tique")
		return
	var certo := Saves.excluir(qual)
	_abrir(Pagina.VAGAS, qual - 1)
	if certo:
		_excluiu()
	recado = "Jogo do dia %d excluído." % dia if certo else "Não deu para excluir esse jogo."
	Som.tocar("certo" if certo else "errado")


## Depois de excluir um jogo, com a lista já relida.
func _excluiu() -> void:
	pass


## Para não apagar um jogo sem querer. Devolve se já dá para seguir.
func _confirmou(qual: int) -> bool:
	_excluindo = -1
	if _vagas[qual - 1].is_empty() or _confirmando == qual:
		return true
	_confirmando = qual
	recado = "E de novo para apagar o jogo do dia %d." % _vagas[qual - 1].dia
	Som.tocar("tique")
	return false


## Aumenta ou diminui a opção. Passando do máximo, volta para o zero.
func _mudar(quanto: int) -> void:
	match escolhido:
		0: Som.volume_da_musica = posmod(Som.volume_da_musica + quanto, Som.MAXIMO + 1)
		1: Som.volume_dos_efeitos = posmod(Som.volume_dos_efeitos + quanto, Som.MAXIMO + 1)
		2: Janela.usar_tela_cheia(not Janela.tela_cheia())
		_: return
	Som.mudo = false
	Som.guardar_opcoes()
	Som.tocar("clique")


func _linha(i: int) -> Rect2:
	return Rect2(_caixa().position + Vector2(DENTRO, DENTRO + i * LINHA), Vector2(_caixa().size.x - DENTRO * 2, LINHA - 3))


func _indice_em(ponto: Vector2) -> int:
	for i in linhas().size():
		if _linha(i).has_point(_no_desenho(ponto)):
			return i
	return -1


# --- desenho ---

func _desenhar_linhas() -> void:
	var todas := linhas()
	for i in todas.size():
		var area := _linha(i)
		var marcada := i == escolhido
		var de_vaga := _pagina == Pagina.VAGAS and i < _vagas.size()
		var apagada := _apagada(i) if _pagina == Pagina.PRINCIPAL else de_vaga and not _vaga_serve(i + 1)
		if marcada and de_vaga and _excluindo == i + 1:
			_redondo(area, Color("#7a1f24"), 7)
			_desenhar_lixeira(area.position + Vector2(9 + roundf(sin(_idade * 18.0)), 4))
		elif marcada:
			_redondo(area, Color("#5a4a48") if apagada else Color("#a8442f"), 7)
			var pulo := roundf(absf(sin(_idade * 4.0)) * 3.0)
			draw_texture_rect_region(pizzas, Rect2(area.position + Vector2(5, 2 - pulo / 2.0), Vector2(26, 26)), Rect2(0, 0, 32, 32))
		if de_vaga:
			_desenhar_vaga(i, area, marcada, apagada)
			continue
		var ao_lado: bool = todas[i][1] is int or todas[i][1] != ""
		_escrever(todas[i][0], area.position + Vector2(40, 21), 200.0 if ao_lado else area.size.x - 48, 17, COR_FRACO if apagada else COR_TEXTO, HORIZONTAL_ALIGNMENT_LEFT, marcada and not apagada)
		if todas[i][1] is int:
			_desenhar_volume(todas[i][1], area)
		elif todas[i][1]:
			_escrever(todas[i][1], area.position + Vector2(180, 20), area.size.x - 192, 13, COR_FRACO if apagada else COR_ESCOLHIDO, HORIZONTAL_ALIGNMENT_RIGHT, false)


## No lugar da pizza, na linha do jogo que ele vai excluir.
func _desenhar_lixeira(onde: Vector2) -> void:
	for parte: Array in [[Rect2(6, 0, 6, 2), "#cfd6e0"], [Rect2(0, 2, 18, 4), "#cfd6e0"], [Rect2(2, 8, 14, 14), "#8d99ae"],
			[Rect2(4, 10, 2, 10), "#4a5264"], [Rect2(8, 10, 2, 10), "#4a5264"], [Rect2(12, 10, 2, 10), "#4a5264"]]:
		draw_rect(Rect2(onde + parte[0].position, parte[0].size), Color(parte[1]))


## Um jogo salvo: o número do espaço, o dia, o tamanho do negócio e o dinheiro.
func _desenhar_vaga(i: int, area: Rect2, marcada: bool, apagada: bool) -> void:
	var v := _vagas[i]
	var x := area.position.x + 40
	if not marcada:
		_redondo(Rect2(area.position + Vector2(8, 4), Vector2(20, 21)), Color(1, 1, 1, 0.12), 6)
		_escrever(str(i + 1), area.position + Vector2(8, 20), 20, 14, COR_FRACO, HORIZONTAL_ALIGNMENT_CENTER, false)
	if v.is_empty():
		_escrever("Espaço %d vazio" % (i + 1), Vector2(x, area.position.y + 20), 200, 14, Color(COR_FRACO, 0.7) if apagada else COR_TEXTO, HORIZONTAL_ALIGNMENT_LEFT, false)
		return
	_escrever("Dia %d" % v.dia, Vector2(x, area.position.y + 14), 90, 14, COR_ESCOLHIDO, HORIZONTAL_ALIGNMENT_LEFT, false)
	_escrever("%s, %s" % [Relogio.SEMANA[(v.dia - 1) % 7], v.hora], Vector2(x + _largura("Dia %d" % v.dia, 14) + 8, area.position.y + 14), 100, 11, COR_TEXTO, HORIZONTAL_ALIGNMENT_LEFT, false)
	_escrever(v.titulo + (", jogando agora" if i + 1 == Saves.vaga and _dentro_do_jogo() else ""), Vector2(x, area.position.y + 26), 200, 11, Color(COR_TEXTO, 0.75), HORIZONTAL_ALIGNMENT_LEFT, false)
	var quais := [["limpo", 48, COR_BOM]] + ([["sujo", 72, Color("#d9a2f2")]] if v.no_esquema else [])
	for k in quais.size():
		var y := area.position.y + (8.0 if quais.size() == 1 else 1.0 + k * 14)
		draw_texture_rect_region(dinheiro, Rect2(area.end.x - 106, y, 14, 14), Rect2(quais[k][1], 0, 24, 24))
		_escrever(Estado.em_reais(v[quais[k][0]]), Vector2(area.end.x - 100, y + 11), 92, 11, quais[k][2], HORIZONTAL_ALIGNMENT_RIGHT, false)


func _dentro_do_jogo() -> bool:
	return false


func _desenhar_volume(valor: int, area: Rect2) -> void:
	for i in Som.MAXIMO:
		var ponto := Rect2(area.end.x - 142 + i * 13, area.position.y + 9, 9, 12)
		draw_rect(ponto, COR_ESCOLHIDO if i < valor else Color(1, 1, 1, 0.16))


## O recado, se tiver, ou as teclas desta página.
func _desenhar_teclas(meio: Vector2) -> void:
	if recado:
		var largura := _largura(recado, 13) + 24.0
		_redondo(Rect2(meio.x - largura / 2.0, meio.y - 4, largura, 22), Color(COR_ESCURO, 0.92), 8)
		_escrever(recado, Vector2(meio.x - largura / 2.0, meio.y + 12), largura, 13, COR_ESCOLHIDO, HORIZONTAL_ALIGNMENT_CENTER, false)
		return
	var teclas := _teclas_da_pagina()
	_redondo(Rect2(meio.x - _caixa().size.x / 2.0, meio.y - 4, _caixa().size.x, 23), Color(COR_ESCURO, 0.7), 8)
	_teclas(teclas, meio, COR_TEXTO)


func _teclas_da_pagina() -> Array:
	var teclas := [["W", ""], ["S", "escolher"], ["E", "entrar"]]
	if _pagina == Pagina.OPCOES:
		teclas = [["A", ""], ["D", "mudar"], ["Esc", "voltar"]]
	elif _pagina == Pagina.VAGAS and _da_para_excluir(escolhido + 1):
		# Com o Q não sobra lugar para a tecla do som
		return teclas + [["Q", "excluir"], ["Esc", "voltar"]]
	elif _pagina == Pagina.VAGAS or _dentro_do_jogo():
		teclas.append(["Esc", "voltar"])
	teclas.append(["M", "ligar o som" if Som.mudo else "sem som"])
	return teclas
