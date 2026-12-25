class_name Casa
extends Node2D
## A casa dele: começa uma zona e melhora com a faxina e com as reformas do aplicativo
## Obras. Casa em ordem dá um sono melhor, e casa bonita faz a vizinhança desconfiar menos.

## Mesmos dados de Avisos.avisar().
signal avisou(texto: String, tempo: float, icone: String, tom: String)

const LADO := 32.0
const BAGUNCAS: Array[String] = ["Caixas", "Roupa", "Latas", "Jornal", "Poeira", "Caixas2", "Roupa2"]
## O quanto cada canto sujo tira do descanso.
const SONO_PERDIDO := 3.0
const VIDA_DA_CASA_LIMPA := 10.0
const VIDA_POR_REFORMA := 10.0
const PREMIO := 1.5 # popularidade: a vizinha viu pela janela
## Por nível, o quanto a mais a suspeita esquece.
const ESQUECE := 0.35


func _ready() -> void:
	for b: Bagunca in $Baguncas.get_children():
		b.limpou.connect(_limpar)
	Estado.melhorou.connect(func(obra: String) -> void:
		if obra == "reforma":
			queue_redraw())


static func limpa() -> bool:
	return Estado.bagunca.is_empty()


## Por quanto multiplicar o esquecimento da polícia.
static func esquecimento() -> float:
	return 1.0 + ESQUECE * Obras.nivel("reforma")


## Depois de dormir em casa.
static func acordar() -> void:
	Estado.energia = minf(Estado.energia, Estado.MAXIMO - SONO_PERDIDO * Estado.bagunca.size())
	if limpa():
		Estado.vida = minf(Estado.MAXIMO, Estado.vida + VIDA_DA_CASA_LIMPA + VIDA_POR_REFORMA * Obras.nivel("reforma"))


func _limpar(uma: Bagunca) -> void:
	var todas := $Baguncas.get_children().filter(func(b: Bagunca) -> bool: return b.visible) if Estado.tem("vassoura") else [uma]
	Som.tocar("plantar", 0.0, 1.2)
	var achou: Array[String] = []
	var icone := "vassoura"
	for b: Bagunca in todas:
		if b.esconde in Itens.LISTA and Estado.quantos_cabem(b.esconde) + Estado.quantos_cabem(b.esconde, Estado.bau) == 0:
			avisou.emit("Tem coisa perdida ali, mas a mochila e o baú estão cheios.", 4.0, "vassoura", "ruim")
			continue
		b.hide()
		Estado.bagunca.erase(String(b.name))
		Estado.contar("faxina")
		if b.esconde.is_valid_int():
			Estado.ganhar(b.esconde.to_int(), false, "Achado na faxina")
			achou.append(Estado.em_reais(b.esconde.to_int()))
			icone = "limpo"
		elif b.esconde and (Estado.guardar(b.esconde) or Estado.guardar(b.esconde, Estado.bau)):
			achou.append(Itens.LISTA[b.esconde].nome.to_lower())
			icone = b.esconde
	if achou:
		avisou.emit("Tinha coisa perdida ali: %s!" % " e ".join(achou), 5.0, icone, "bom")
	if limpa():
		Estado.agradar(PREMIO)
		avisou.emit("Casa em ordem! Agora dá para dormir direito.\nEm Obras, dá para reformar.", 6.0, "vassoura", "bom")


# --- desenho: o que muda no piso e na parede em cada nível ---

func _draw() -> void:
	var nivel := Obras.nivel("reforma")
	if nivel == 0:
		_estragos()
		return
	_tapete(Rect2(15.05, 34.08, 2.95, 1.75), Color("#b8382c") if nivel < 3 else Color("#7a2f6a"), Color("#f2d06a"))
	_tapete(Rect2(15.4, 40.3, 2.2, 1.4), Color("#3f6fa4") if nivel < 3 else Color("#2f7a5a"), Color("#e8e2d0"))
	if nivel >= 2:
		_quadro(Vector2(17.1, 32.15), Color("#7fc4e0"), Color("#3f8f3c"))
		if nivel == 2:
			_quadro(Vector2(20.5, 32.15), Color("#f2b35a"), Color("#c9372c"))
		_quadro(Vector2(19.8, 38.1), Color("#c8a4d8"), Color("#4f77b8"))
	if nivel >= 3:
		_aquario(Vector2(20.35, 32.3))


## Rachadura na parede, mancha no chão e o balde da goteira.
func _estragos() -> void:
	for r: Array in [[Vector2(17.3, 32.1), 1.0], [Vector2(20.8, 32.2), -1.0], [Vector2(20.2, 38.1), 1.0]]:
		var p: Vector2 = r[0] * LADO
		draw_polyline(PackedVector2Array([p, p + Vector2(5 * r[1], 6), p + Vector2(1 * r[1], 11), p + Vector2(7 * r[1], 19)]), Color("#3a2c28"), 1.5)
		draw_line(p + Vector2(1 * r[1], 11), p + Vector2(-5 * r[1], 15), Color("#3a2c28"), 1.0)
	for m: Array in [[17.4, 35.3, 11.0], [19.8, 34.5, 8.0], [16.6, 41.2, 9.0]]:
		draw_circle(Vector2(m[0], m[1]) * LADO, m[2], Color(0.18, 0.11, 0.08, 0.28))
		draw_circle(Vector2(m[0], m[1]) * LADO + Vector2(4, 2), m[2] * 0.6, Color(0.18, 0.11, 0.08, 0.22))
	var balde := Vector2(20.5, 35.2) * LADO
	draw_rect(Rect2(balde + Vector2(-8, -9), Vector2(16, 14)), Color("#24181c"))
	draw_rect(Rect2(balde + Vector2(-7, -8), Vector2(14, 12)), Color("#4f86b8"))
	draw_rect(Rect2(balde + Vector2(-7, -8), Vector2(14, 3)), Color("#9fd0ea"))


func _tapete(area: Rect2, cor: Color, borda: Color) -> void:
	var r := Rect2(area.position * LADO, area.size * LADO)
	draw_rect(r.grow(2), Color(0.1, 0.06, 0.06, 0.45))
	draw_rect(r, borda)
	draw_rect(r.grow(-3), cor)
	draw_rect(r.grow(-6), borda, false, 1.0)
	for x in range(int(r.position.x) + 12, int(r.end.x) - 8, 14):
		draw_colored_polygon(PackedVector2Array([Vector2(x, r.get_center().y - 5), Vector2(x + 5, r.get_center().y), Vector2(x, r.get_center().y + 5), Vector2(x - 5, r.get_center().y)]), borda)
	for y in range(int(r.position.y), int(r.end.y), 4):
		draw_rect(Rect2(r.position.x - 4, y, 4, 2), borda)
		draw_rect(Rect2(r.end.x, y, 4, 2), borda)


func _quadro(onde: Vector2, ceu: Color, chao: Color) -> void:
	var r := Rect2(onde * LADO, Vector2(24, 17))
	draw_rect(r.grow(1), Color("#24181c"))
	draw_rect(r, Color("#c79a5e"))
	draw_rect(r.grow(-2), ceu)
	draw_rect(Rect2(r.position + Vector2(2, 10), Vector2(20, 5)), chao)
	draw_circle(r.position + Vector2(17, 6), 2.0, Color("#fff3c0"))


func _aquario(onde: Vector2) -> void:
	var r := Rect2(onde * LADO, Vector2(34, 20))
	draw_rect(r.grow(1), Color("#24181c"))
	draw_rect(r, Color("#4fb0d8"))
	draw_rect(Rect2(r.position, Vector2(34, 3)), Color("#d8f0fa"))
	draw_rect(Rect2(r.position + Vector2(0, 16), Vector2(34, 4)), Color("#e0c890"))
	draw_rect(Rect2(r.position + Vector2(5, 9), Vector2(2, 8)), Color("#2f8a3a"))
	for p: Array in [[13, 8, "#f0922c"], [23, 11, "#f2d06a"]]:
		draw_rect(Rect2(r.position + Vector2(p[0], p[1]), Vector2(6, 3)), Color(p[2]))
		draw_rect(Rect2(r.position + Vector2(p[0] - 2, p[1] - 1), Vector2(2, 5)), Color(p[2]))
