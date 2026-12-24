class_name Canteiro
extends Node2D
## Um canteiro do bunker: montar, plantar, regar e colher. Só cresce com a terra
## molhada, então alguém precisa descer de vez em quando.

enum Fase { SEM_CANTEIRO, VAZIO, CRESCENDO, PRONTO }

const PRECO := 100_00 # em dinheiro sujo
## Segundos de terra molhada até ficar no ponto.
const TEMPO_PARA_CRESCER := 240.0
const AGUA_DURA := 80.0
## Segundos de terra seca que a planta aguenta.
const SECA_MATA := 240.0
const FOLHAS := 3
const FOLHAS_DO_ADUBO := 2

@export var bunker: Bunker
@export var fase := Fase.SEM_CANTEIRO
@export var crescimento := 0.0
## arte/plantas.png
@export var desenhos: Texture2D

var agua := 0.0
var sede := 0.0
var adubado := false


func _process(delta: float) -> void:
	if fase == Fase.CRESCENDO:
		_crescer(delta)
	if bunker.jogador:
		# Passa na frente do jogador quando ele está atrás do canteiro
		z_index = 1 if global_position.y > bunker.jogador.global_position.y else 0
	queue_redraw()


func _crescer(delta: float) -> void:
	if agua > 0.0:
		agua -= delta
		sede = 0.0
		crescimento += delta
		if crescimento >= TEMPO_PARA_CRESCER:
			fase = Fase.PRONTO
			bunker.avisou.emit("Tem planta no ponto lá embaixo!", 4.0)
		return
	sede += delta
	if sede >= SECA_MATA:
		_esvaziar()
		bunker.avisou.emit("Uma planta secou e morreu.", 4.0)


func com_sede() -> bool:
	return fase == Fase.CRESCENDO and agua <= 0.0


func _esvaziar() -> void:
	fase = Fase.VAZIO
	crescimento = 0.0
	agua = 0.0
	sede = 0.0
	adubado = false


func dica() -> String:
	match fase:
		Fase.SEM_CANTEIRO:
			return "E: montar canteiro (%s sujo)" % Estado.em_reais(PRECO)
		Fase.VAZIO:
			if not Estado.tem("semente"):
				return "Falta semente (Zé do Beco)"
			return "E: plantar com adubo" if Estado.tem("adubo") else "E: plantar"
		Fase.CRESCENDO:
			var quanto := int(crescimento / TEMPO_PARA_CRESCER * 100)
			if agua > AGUA_DURA / 2.0:
				return "Crescendo: %d%%" % quanto
			return "E: regar (%d%%)" % quanto if Estado.agua > 0 else "Regador vazio: encha no tanque"
	return "E: colher"


func interagir() -> void:
	match fase:
		Fase.SEM_CANTEIRO:
			if Estado.pagar(PRECO, true):
				fase = Fase.VAZIO
			else:
				bunker.avisou.emit("Falta dinheiro sujo!", 3.0)
		Fase.VAZIO:
			if Estado.gastar("semente"):
				adubado = Estado.gastar("adubo")
				fase = Fase.CRESCENDO
		Fase.CRESCENDO:
			if agua <= AGUA_DURA / 2.0 and Estado.agua > 0:
				Estado.agua -= 1
				agua = AGUA_DURA
		Fase.PRONTO:
			_colher()


func _colher() -> void:
	var folhas := FOLHAS + (FOLHAS_DO_ADUBO if adubado else 0)
	if Estado.quantos_cabem("folha") < folhas:
		bunker.avisou.emit("Abra espaço na mochila para %d folhas." % folhas, 3.0)
		return
	for i in folhas:
		Estado.guardar("folha")
	var semente := Estado.guardar("semente")
	bunker.avisou.emit("+%d folhas%s" % [folhas, " e 1 semente" if semente else ""], 3.0)
	_esvaziar()


func _draw() -> void:
	var onde := Rect2(-16, -32, 32, 48)
	if fase == Fase.SEM_CANTEIRO:
		draw_texture_rect_region(desenhos, onde, _quadro(0))
		return
	draw_texture_rect_region(desenhos, onde, _quadro(2 if agua > 0.0 else 1))
	if fase == Fase.VAZIO:
		return
	var idade := 3 if fase == Fase.PRONTO else int(crescimento / TEMPO_PARA_CRESCER * 3)
	# Com sede, a planta vai perdendo a cor
	var cor := Color.WHITE.lerp(Color("#b08a4a"), sede / SECA_MATA)
	draw_texture_rect_region(desenhos, onde, _quadro(3 + idade), cor)
	if com_sede():
		draw_circle(Vector2(11, -20), 5.5, Color("#14151b"))
		draw_colored_polygon(PackedVector2Array([Vector2(11, -29), Vector2(15.5, -21), Vector2(6.5, -21)]), Color("#14151b"))
		draw_circle(Vector2(11, -20), 4.0, Color("#6ec3ff"))
		draw_colored_polygon(PackedVector2Array([Vector2(11, -27), Vector2(14, -21), Vector2(8, -21)]), Color("#6ec3ff"))


func _quadro(i: int) -> Rect2:
	return Rect2(i * 32, 0, 32, 48)
