class_name TelaSuborno
extends Menu
## Conversa com um policial: escolher quanto oferecer, vendo a chance de ele aceitar.

const LARGURA := 340.0
const TOPO := 88.0
const LINHA := 44.0
const RODAPE := 54.0

## arte/hud.png, com o desenho das notas, e arte/gente.png, com o rosto dele.
@export var dinheiro: Texture2D
@export var gente: Texture2D

var policia: Policia
var _policial: Pessoa


func abrir(policial: Pessoa) -> void:
	_policial = policial
	_policial.conversando = true
	mostrar()


func fechar() -> void:
	if is_instance_valid(_policial):
		_policial.conversando = false
	_policial = null
	super()


func _process(delta: float) -> void:
	super(delta)
	# Começou uma batida, ou chamaram ele para outra coisa
	if visible and (not is_instance_valid(_policial) or not _policial.disponivel() or policia.em_batida):
		fechar()


func _mover(_x: int, y: int) -> void:
	_escolher(clampi(escolhido + y, 0, Policia.OFERTAS.size() - 1))


func _usar() -> void:
	if Estado.dinheiro_sujo < Policia.OFERTAS[escolhido].valor:
		recado = "Falta dinheiro sujo!"
		return
	policia.tentar_suborno(_policial, escolhido, randf())
	fechar()


func _painel() -> Rect2:
	var tamanho := Vector2(LARGURA, TOPO + Policia.OFERTAS.size() * LINHA + RODAPE)
	return Rect2(((size - tamanho) / 2.0).round(), tamanho)


func _linha(i: int) -> Rect2:
	return Rect2(_painel().position + Vector2(10, TOPO + i * LINHA), Vector2(LARGURA - 20, LINHA - 6))


func _indice_em(ponto: Vector2) -> int:
	for i in Policia.OFERTAS.size():
		if _linha(i).has_point(ponto):
			return i
	return -1


func _draw() -> void:
	if jogador == null or not is_instance_valid(_policial):
		return
	_escurecer()
	var painel := _painel()
	_moldura(painel, Color("#3a4d7a"), "Molhar a mão do guarda")
	_redondo(Rect2(painel.position + Vector2(5, 35), Vector2(LARGURA - 10, painel.size.y - 40)), Color("#1c2436"), 9)
	var rosto := Rect2(painel.position + Vector2(12, 41), Vector2(40, 40))
	_redondo(rosto, Color("#4f6ea8"), 8)
	draw_texture_rect_region(gente, rosto.grow(-3), _policial.rosto())
	var fala := Rect2(painel.position + Vector2(64, 45), Vector2(LARGURA - 76, 32))
	draw_colored_polygon(PackedVector2Array([fala.position + Vector2(2, 10), fala.position + Vector2(-8, 17), fala.position + Vector2(2, 23)]), Color("#f4f1e6"))
	_redondo(fala, Color("#f4f1e6"), 8)
	var frase := "\"Tudo certo por aqui, cidadão?\"" if Estado.suspeita < Policia.SUSPEITA_DA_VISITA else "\"Andam falando muito de você...\""
	_escrever(frase, fala.position + Vector2(10, 21), fala.size.x - 16, 12, COR_ESCURO, HORIZONTAL_ALIGNMENT_LEFT, false)
	for i in Policia.OFERTAS.size():
		_desenhar_linha(i)
	_escrever(recado if recado else "Se ele recusar, a suspeita sobe %d." % Policia.OFENSA, Vector2(painel.position.x, painel.end.y - 37), LARGURA, 12,
		COR_ESCOLHIDO if recado else COR_ILEGAL, HORIZONTAL_ALIGNMENT_CENTER, false)
	_teclas([["E", "oferecer"], ["Esc", "deixar para lá"]], Vector2(painel.get_center().x, painel.end.y - 26), COR_TEXTO)


func _desenhar_linha(i: int) -> void:
	var oferta: Dictionary = Policia.OFERTAS[i]
	var area := _linha(i)
	var forca := 1.0 if Estado.dinheiro_sujo >= oferta.valor else 0.45
	if i == escolhido:
		_redondo(area.grow(2), Color(COR_ESCOLHIDO, 0.75 + 0.25 * sin(_idade * 6.0)), 9)
	_redondo(area, Color("#2f3c5a"), 7)
	draw_texture_rect_region(dinheiro, Rect2(area.position + Vector2(8, 7), Vector2(24, 24)), Rect2(72, 0, 24, 24), Color(1, 1, 1, forca))
	_escrever(Estado.em_reais(oferta.valor).trim_suffix(",00"), area.position + Vector2(40, 24), 70, 15, Color(Color("#e2b4f0"), forca), HORIZONTAL_ALIGNMENT_LEFT, false)
	var chance := Policia.chance(i, _policial.aparencia())
	var cor := COR_BOM if chance >= 0.65 else COR_ESCOLHIDO if chance >= 0.45 else COR_ILEGAL
	_escrever("chance %d%%" % roundi(chance * 100), area.position + Vector2(112, 16), 100, 11, Color(cor, forca), HORIZONTAL_ALIGNMENT_LEFT, false)
	var barra := Rect2(area.position + Vector2(112, 22), Vector2(94, 6))
	_redondo(barra, Color(0, 0, 0, 0.45), 3)
	_redondo(Rect2(barra.position, Vector2(barra.size.x * chance, 6)), Color(cor, forca), 3)
	_escrever("suspeita -%d" % oferta.alivio, area.position + Vector2(0, 23), area.size.x - 10, 12, Color(COR_BOM, forca), HORIZONTAL_ALIGNMENT_RIGHT, false)
