class_name Bairro
extends Node2D
## O tempo e as festas do bairro: sorteia a chuva, avisa dos dias especiais e desenha a
## feira, as bandeirinhas e a fogueira. O que cada um muda fica em calendario.gd.

## Mesmos dados de Avisos.avisar().
signal avisou(texto: String, tempo: float, icone: String, tom: String)
signal mandou_mensagem(de: String, texto: String)

const LADO := 32.0
const CHANCE_DE_CHUVA := 0.4
const PRIMEIRA_CHUVA := 3 # dia
const COMECA := Vector2(9.0, 20.0) # horas
const DURA := Vector2(150.0, 330.0) # minutos do jogo
const AVISA_ANTES := 60.0
const HORA_DO_RECADO := 18
const FOGUEIRA := Vector2(51.5, 38.6)
const VARAIS := [[Vector2(42, 31), Vector2(48, 30.4)], [Vector2(48, 30.4), Vector2(54.6, 31)], [Vector2(42, 40.4), Vector2(48, 39.6)], [Vector2(48, 39.6), Vector2(54.6, 40.4)]]
const VARAIS_DO_JOGO := [[Vector2(13, 20.2), Vector2(19, 20.2)], [Vector2(19, 20.2), Vector2(25, 20.2)], [Vector2(25, 20.2), Vector2(31, 20.2)]]
const CORES_DA_FESTA: Array[Color] = [Color("#e2473a"), Color("#ffd35a"), Color("#4f9bff"), Color("#5cba5a"), Color("#e87fb0")]
const CORES_DO_JOGO: Array[Color] = [Color("#ffd92e"), Color("#1f9a4a")]

var luz: PointLight2D
var _agora := ""
var _chovia := false
var _avisou_da_chuva := false


func _ready() -> void:
	Relogio.novo_dia.connect(_ao_virar_o_dia)
	Relogio.mudou_hora.connect(_ao_mudar_hora)
	# Em um jogo salvo, o que já tinha começado não começa de novo
	_agora = Calendario.agora()
	_chovia = Calendario.chovendo()
	_avisou_da_chuva = Relogio.minutos >= Estado.chuva_de - AVISA_ANTES


## Sorteia se chove hoje, de que horas a que horas.
func _ao_virar_o_dia(dia: int) -> void:
	if dia < PRIMEIRA_CHUVA or randf() >= CHANCE_DE_CHUVA or Calendario.do_dia(dia) in ["festa", "feira"]:
		return
	chover(randf_range(COMECA.x, COMECA.y) * 60.0 - fmod(Relogio.minutos, Relogio.MINUTOS_DO_DIA), randf_range(DURA.x, DURA.y))


## Daqui a tantos minutos, por tantos minutos.
func chover(daqui_a: float, por: float) -> void:
	Estado.chuva_de = Relogio.minutos + daqui_a
	Estado.chuva_ate = Estado.chuva_de + por
	_avisou_da_chuva = false


func _ao_mudar_hora(hora: int) -> void:
	var amanha := Calendario.do_dia(Relogio.dia() + 1)
	if hora == HORA_DO_RECADO and amanha:
		mandou_mensagem.emit("Grupo da Família", Calendario.EVENTOS[amanha].vespera)


func _process(_delta: float) -> void:
	var evento := Calendario.agora()
	if evento != _agora:
		_agora = evento
		if evento and Relogio.minutos > Relogio.INICIO:
			avisou.emit({"feira": "Começou a feira na praça!", "jogo": "Vai começar o jogo do Brasil!\nA rua está vazia, e a polícia, na frente da TV.",
				"festa": "Festa junina na praça!\nTodo mundo comprando: o pacote sai 20% mais caro."}[evento], 6.0, Calendario.EVENTOS[evento].icone, "bom")
	visible = evento != ""
	luz.visible = evento == "festa"
	if visible:
		queue_redraw()
	_cuidar_da_chuva()


func _cuidar_da_chuva() -> void:
	if not _avisou_da_chuva and Relogio.minutos >= Estado.chuva_de - AVISA_ANTES and Relogio.minutos < Estado.chuva_de:
		_avisou_da_chuva = true
		avisou.emit("O joelho do seu Jorge está doendo: vai chover.", 5.0, "gente:4", "")
	var chove := Calendario.chovendo()
	if chove == _chovia:
		return
	_chovia = chove
	if chove:
		avisou.emit("Começou a chover: menos gente e menos polícia na rua.", 5.0, "gente:4", "")
		if not Estado.contadores.has("chuva") and Estado.no_esquema:
			mandou_mensagem.emit("Paulinho 24 Horas", "Choveu, é dia de corre, cria: os cana só enxerga metade, e ladrão não gosta de se molhar.")
		Estado.contar("chuva")


# --- desenho ---

func _draw() -> void:
	match _agora:
		"feira": _desenhar_feira()
		"festa":
			for v: Array in VARAIS:
				_varal(v[0] * LADO, v[1] * LADO, CORES_DA_FESTA)
			_fogueira(FOGUEIRA * LADO)
		"jogo":
			for v: Array in VARAIS_DO_JOGO:
				_varal(v[0] * LADO, v[1] * LADO, CORES_DO_JOGO)


## Um fio com bandeirinhas balançando.
func _varal(a: Vector2, b: Vector2, cores: Array[Color]) -> void:
	var t := Time.get_ticks_msec() / 700.0
	var antes := a
	var quantas := int(a.distance_to(b) / 15.0)
	for i in range(1, quantas + 1):
		var parte := float(i) / quantas
		var p := a.lerp(b, parte) + Vector2(0, sin(parte * PI) * 14.0)
		draw_line(antes, p, Color("#3a2c28"), 1.0)
		if i < quantas:
			var x := sin(t + i) * 1.5
			draw_colored_polygon(PackedVector2Array([p + Vector2(-5, 0), p + Vector2(5, 0), p + Vector2(5 + x, 11), p + Vector2(x, 7), p + Vector2(-5 + x, 11)]), cores[i % cores.size()])
		antes = p


func _fogueira(onde: Vector2) -> void:
	draw_circle(onde + Vector2(0, 5), 21.0, Color(0, 0, 0, 0.25))
	for x: int in [-14, -5, 4]:
		draw_rect(Rect2(onde + Vector2(x, 0), Vector2(12, 6)), Color("#5a3a22"))
		draw_rect(Rect2(onde + Vector2(x + 2, -5), Vector2(8, 6)), Color("#75502f"))
	var t := Time.get_ticks_msec() / 130.0
	for camada: Array in [[13.0, 34.0, Color("#e2542a")], [9.0, 24.0, Color("#f7a12e")], [5.0, 14.0, Color("#ffe88a")]]:
		var alto: float = camada[1] + sin(t + camada[0]) * 4.0
		draw_colored_polygon(PackedVector2Array([onde + Vector2(-camada[0], -3), onde + Vector2(-camada[0] * 0.5, -alto * 0.6), onde + Vector2(sin(t) * 3.0, -alto),
			onde + Vector2(camada[0] * 0.6, -alto * 0.5), onde + Vector2(camada[0], -3)]), camada[2])


## Três barracas de lona listrada, com as caixas na frente.
func _desenhar_feira() -> void:
	for i in 3:
		var p := Vector2(44.2 + i * 2.6, 31.2) * LADO
		var cor: Color = [Color("#e2473a"), Color("#2f8f4a"), Color("#3f6fc4")][i]
		draw_rect(Rect2(p + Vector2(0, 26), Vector2(66, 6)), Color(0, 0, 0, 0.22))
		for x: int in [2, 60]:
			draw_rect(Rect2(p + Vector2(x, -14), Vector2(3, 42)), Color("#4a3324"))
		draw_rect(Rect2(p + Vector2(1, 8), Vector2(63, 20)), Color("#14151b"))
		draw_rect(Rect2(p + Vector2(2, 9), Vector2(61, 18)), Color("#a8743f"))
		draw_rect(Rect2(p + Vector2(2, 18), Vector2(61, 1)), Color("#7a512a"))
		for k in 10:
			var fruta: Color = [[Color("#f2c230"), Color("#f2c230")], [Color("#5cba5a"), Color("#e2473a")], [Color("#f0922c"), Color("#d8c4a0")]][i][k % 2]
			draw_circle(p + Vector2(7 + k * 5.7, 8 - k % 3), 3.4, fruta.darkened(0.25))
			draw_circle(p + Vector2(6.5 + k * 5.7, 7 - k % 3), 2.4, fruta)
		draw_rect(Rect2(p + Vector2(-4, -29), Vector2(74, 20)), Color("#14151b"))
		for k in 9:
			draw_rect(Rect2(p + Vector2(-3 + k * 8, -28), Vector2(8, 14)), cor if k % 2 == 0 else Color("#f4f1e6"))
			draw_circle(p + Vector2(1 + k * 8, -14), 4.0, cor if k % 2 == 0 else Color("#f4f1e6"))
