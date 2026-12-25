class_name Canteiro
extends Node2D
## Um canteiro do bunker: montar, plantar, regar e colher. Só cresce com a terra
## molhada e a lâmpada acesa, então alguém precisa descer de vez em quando.

enum Fase { SEM_CANTEIRO, VAZIO, CRESCENDO, PRONTO }

const PRECO := 150_00 # em dinheiro sujo
const AGUA_DURA := 120.0
## Segundos de terra seca que a planta aguenta.
const SECA_MATA := 360.0
const FOLHAS := 3
const FOLHAS_DO_ADUBO := 2
## Quanto a planta adubada cresce mais rápido.
const PRESSA_DO_ADUBO := 1.3
## Segundos com praga até passar para a vizinha e até morrer. Com ela, não cresce.
const PRAGA_ESPALHA := 120.0
const PRAGA_MATA := 300.0
## Quantas vezes é preciso catar na mão, sem chinelo.
const CATADAS := 3

@export var bunker: Bunker
@export var fase := Fase.SEM_CANTEIRO
## Em que nível da obra do bunker ele aparece.
@export var nivel := 0
## Que semente está plantada. O tempo e a folha de cada uma estão em Itens.LISTA.
@export var semente := "semente"
@export var crescimento := 0.0
## arte/plantas.png
@export var desenhos: Texture2D

var agua := 0.0
var sede := 0.0
var adubado := false
## Há quantos segundos está com praga, ou -1.
var praga := -1.0
var espalhou := false
var _catadas := 0
## De a colheita devolver uma semente igual.
var chance_de_semente := 0.35


func _ready() -> void:
	# O desenho tem o dobro do tamanho em que aparece
	texture_filter = TEXTURE_FILTER_LINEAR


func _process(delta: float) -> void:
	if fase == Fase.CRESCENDO:
		_crescer(delta)
	if bunker.jogador:
		# Passa na frente do jogador quando ele está atrás do canteiro
		z_index = 1 if global_position.y > bunker.jogador.global_position.y else 0
	queue_redraw()


## Segundos de terra molhada até ficar no ponto.
func tempo_para_crescer() -> float:
	return tempo_de(semente)


## A luz de cultivo encurta o tempo.
static func tempo_de(qual: String) -> float:
	return Itens.LISTA[qual].crescer * Obras.fator("estufa")


## A irrigação segura a água por mais tempo.
static func agua_dura() -> float:
	return AGUA_DURA * Obras.fator("irrigacao")


func quanto_cresceu() -> float:
	return crescimento / tempo_para_crescer()


func com_praga() -> bool:
	return praga >= 0.0


func pegar_praga() -> void:
	praga = 0.0
	espalhou = false
	_catadas = 0


## Chinelada resolve na hora. Na mão, demora.
func _tirar_praga() -> void:
	_catadas += 1
	var com_chinelo := Estado.tem("chinelo")
	Som.tocar("pancada" if com_chinelo else "plantar")
	if com_chinelo or _catadas >= CATADAS:
		praga = -1.0
		Estado.contar("praga")
		bunker.avisou.emit("Chinelada certeira! Praga resolvida." if com_chinelo else "Tirou a praga, uma por uma.", 3.0, "chinelo" if com_chinelo else _folha(), "bom")


func _ritmo() -> float:
	return 0.0 if com_praga() or not com_luz() else PRESSA_DO_ADUBO if adubado else 1.0


func _crescer(delta: float) -> void:
	if com_praga():
		praga += delta
		if praga >= PRAGA_MATA:
			_esvaziar()
			bunker.avisou.emit("A praga comeu uma planta inteira.", 4.0, _folha(), "ruim")
			return
	if agua > 0.0:
		agua -= delta
		sede = 0.0
		crescimento += delta * _ritmo()
		if crescimento >= tempo_para_crescer():
			fase = Fase.PRONTO
			bunker.avisou.emit("Tem planta no ponto lá embaixo!", 4.0, _folha(), "bom")
		elif agua <= 0.0:
			bunker.avisou.emit("Uma planta ficou com sede.", 4.0, "regador")
		return
	sede += delta
	if sede >= SECA_MATA:
		_esvaziar()
		bunker.avisou.emit("Uma planta secou e morreu.", 4.0, _folha(), "ruim")


## Ele dormiu: a planta cresce enquanto a água de ontem durar, e amanhece com sede.
func passar_a_noite(segundos: float) -> void:
	if fase != Fase.CRESCENDO:
		return
	# O jardineiro deixa tudo regado antes de ir embora
	var molhada := segundos if Equipe.tem("jardineiro") else minf(agua, segundos)
	agua = agua_dura() / 2.0 if Equipe.tem("jardineiro") else agua - molhada
	crescimento += molhada * _ritmo()
	if crescimento >= tempo_para_crescer():
		fase = Fase.PRONTO


func disponivel() -> bool:
	return visible


func com_luz() -> bool:
	return bunker.quadro_de_luz().ligado


func com_sede() -> bool:
	return fase == Fase.CRESCENDO and agua <= 0.0


func _folha() -> String:
	return Itens.LISTA[semente].folha


func _esvaziar() -> void:
	fase = Fase.VAZIO
	crescimento = 0.0
	agua = 0.0
	sede = 0.0
	adubado = false
	praga = -1.0


## Adubo da mochila, na planta que já está crescendo.
func adubar() -> bool:
	if fase != Fase.CRESCENDO or adubado:
		return false
	adubado = true
	return true


func dica() -> String:
	match fase:
		Fase.SEM_CANTEIRO:
			return "E: montar canteiro (%s sujo)" % Estado.em_reais(PRECO)
		Fase.VAZIO:
			return "E: plantar"
		Fase.CRESCENDO:
			if com_praga():
				return "E: dar uma chinelada na praga" if Estado.tem("chinelo") else "E: catar a praga na mão (%d de %d)" % [_catadas, CATADAS]
			var quanto := int(quanto_cresceu() * 100)
			if agua > agua_dura() / 2.0:
				return "Crescendo: %d%%" % quanto if com_luz() else "Sem luz, não cresce (%d%%)" % quanto
			return "E: regar (%d%%)" % quanto if Estado.agua > 0 else "Regador vazio: encha no tanque"
	return "E: colher"


func interagir() -> void:
	match fase:
		Fase.SEM_CANTEIRO:
			if Estado.pagar(PRECO, true):
				fase = Fase.VAZIO
				Som.tocar("obra")
			else:
				bunker.avisou.emit("Falta dinheiro sujo!", 3.0, "sujo", "ruim")
		Fase.VAZIO:
			bunker.quer_plantar.emit(self)
		Fase.CRESCENDO:
			if com_praga():
				_tirar_praga()
			elif agua <= agua_dura() / 2.0 and Estado.agua > 0:
				Estado.agua -= 1
				agua = agua_dura()
				Estado.contar("regar")
				Som.tocar("regar")
		Fase.PRONTO:
			_colher()


## O jardineiro passou por aqui: sem praga e com a terra molhada.
func cuidar() -> void:
	praga = -1.0
	agua = agua_dura()
	Som.tocar_perto("regar", global_position)


## Usa uma semente do baú do bunker ou da mochila. A muda já começa no meio do caminho.
## Devolve se tinha.
func plantar(qual: String) -> bool:
	if fase != Fase.VAZIO or not (Estado.gastar(qual, Estado.sementes) or Estado.gastar(qual)):
		return false
	semente = Itens.LISTA[qual].get("vira", qual)
	crescimento = tempo_para_crescer() - tempo_de(qual)
	Estado.contar("plantar")
	Som.tocar("plantar")
	adubado = Estado.gastar("adubo")
	fase = Fase.CRESCENDO
	return true


func _colher() -> void:
	var folhas := FOLHAS + (FOLHAS_DO_ADUBO if adubado else 0)
	if Estado.quantos_cabem(_folha()) < folhas:
		bunker.avisou.emit("Abra espaço na mochila para %d folhas." % folhas, 3.0, _folha(), "ruim")
		return
	for i in folhas:
		Estado.guardar(_folha())
	Estado.contar("colher")
	Som.tocar("colher")
	var achou := randf() < chance_de_semente and Estado.guardar(semente, Estado.sementes)
	bunker.avisou.emit("+%d folhas%s" % [folhas, " e 1 semente no baú" if achou else ""], 3.0, _folha(), "bom")
	_esvaziar()


## Quadros de arte/plantas.png que formam o canteiro agora, de trás para a frente.
func quadros() -> Array[int]:
	if fase == Fase.SEM_CANTEIRO:
		return [0]
	var lista: Array[int] = [2 if agua > 0.0 else 1]
	if fase != Fase.VAZIO:
		var idade := 3 if fase == Fase.PRONTO else int(quanto_cresceu() * 3)
		lista.append(3 + Itens.LISTA[semente].planta * 4 + idade)
	return lista


func _draw() -> void:
	if fase != Fase.SEM_CANTEIRO:
		_desenhar_lampada()
	for quadro in quadros():
		# Com sede, a planta vai perdendo a cor
		var cor := Color.WHITE.lerp(Color("#b08a4a"), sede / SECA_MATA) if quadro > 2 else Color.WHITE
		draw_texture_rect_region(desenhos, Rect2(-16, -32, 32, 48), Rect2(quadro * 64, 0, 64, 96), cor)
	if com_sede():
		desenhar_gota(self, Vector2(11, -20), 4.0)
	if com_praga():
		for i in 3:
			var t := Time.get_ticks_msec() / 420.0 + i * 2.1
			desenhar_lagarta(self, Vector2(-9 + i * 9 + sin(t) * 3.0, -14 + i * 7 % 13), 1.0)


## Uma lâmpada roxa em cima de cada canteiro, com o facho dela.
func _desenhar_lampada() -> void:
	for x: float in [-9.0, 8.0]:
		draw_rect(Rect2(x, -46, 1, 6), Color("#14151b"))
	draw_rect(Rect2(-13, -41, 26, 5), Color("#14151b"))
	draw_rect(Rect2(-12, -40, 24, 3), Color("#f3c4ff") if com_luz() else Color("#565064"))
	if com_luz():
		draw_colored_polygon(PackedVector2Array([Vector2(-12, -36), Vector2(12, -36), Vector2(17, 12), Vector2(-17, 12)]), Color(0.82, 0.45, 1.0, 0.2))


## Uma lagarta gordinha, de olho na planta.
static func desenhar_lagarta(onde: CanvasItem, centro: Vector2, tamanho: float) -> void:
	for camada: Array in [[3.6, Color("#14151b")], [2.5, Color("#e8d23a")]]:
		for i in 3:
			onde.draw_circle(centro + Vector2(i * 3.4 - 3.4, -absf(1 - i) * -1.2) * tamanho, camada[0] * tamanho, camada[1])
	onde.draw_circle(centro + Vector2(4.4, 0.4) * tamanho, 0.9 * tamanho, Color("#14151b"))


static func desenhar_gota(onde: CanvasItem, centro: Vector2, raio: float, cheia := true) -> void:
	for camada: Array in [[raio + 1.5, Color("#14151b")], [raio, Color("#6ec3ff") if cheia else Color("#39465a")]]:
		var r: float = camada[0]
		onde.draw_circle(centro, r, camada[1])
		onde.draw_colored_polygon(PackedVector2Array([centro + Vector2(0, -r * 1.9), centro + Vector2(r * 0.85, -r * 0.4), centro + Vector2(-r * 0.85, -r * 0.4)]), camada[1])
