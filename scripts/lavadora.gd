class_name Lavadora
extends Node2D
## A máquina de lavar do bunker: entra dinheiro sujo, sai dinheiro limpo. Cada pizza
## vendida abre espaço no caixa para explicar esse dinheiro. Passar do espaço levanta
## suspeita.

signal abriu(lavadora: Lavadora)

const TEMPO := 40.0
## Quanto cabe de cada vez, em centavos, sem nenhuma obra.
const CAPACIDADE := 100_00
const PASSO := 10_00
## A parte que se perde na lavagem.
const TAXA := 0.2
## Para cada real que o caixa não explica.
const SUSPEITA_POR_REAL := 0.2
const PORTA := Vector2(0, -3)

@export var bunker: Bunker

## O que está lá dentro, em centavos, e quantos segundos faltam.
var valor := 0
var resta := 0.0


static func capacidade() -> int:
	return roundi(CAPACIDADE * Obras.fator("lavadora") / PASSO) * PASSO


## O que sobra depois da taxa.
static func limpo_de(quanto: int) -> int:
	return quanto - roundi(quanto * TAXA)


static func suspeita_de(quanto: int) -> float:
	return maxi(quanto - Estado.espaco_no_caixa, 0) / 100.0 * SUSPEITA_POR_REAL


func lavando() -> bool:
	return valor > 0 and resta > 0.0


func pronta() -> bool:
	return valor > 0 and resta <= 0.0


func _process(delta: float) -> void:
	if lavando():
		resta -= delta
		Som.laco("laco_lavadora", Som.perto(global_position))
		if pronta():
			bunker.avisou.emit("O dinheiro está limpo! Tire da máquina de lavar.", 5.0, "limpo", "bom")
	queue_redraw()


func dica() -> String:
	if Defeitos.quebrado("lavadora"):
		return Defeitos.dica("lavadora")
	if pronta():
		return "E: pegar %s limpos" % Estado.em_reais(limpo_de(valor))
	if lavando():
		return "Lavando... %d segundos" % ceili(resta)
	return "E: lavar dinheiro"


func interagir() -> void:
	if Defeitos.quebrado("lavadora"):
		Defeitos.consertar("lavadora")
	elif pronta():
		var limpo := limpo_de(valor)
		valor = 0
		Estado.ganhar(limpo, false, "Vendas no balcão")
		Estado.contar("lavar")
		Defeitos.usar("lavadora")
		bunker.avisou.emit("+%s, limpinho e cheiroso" % Estado.em_reais(limpo), 3.0, "limpo", "bom")
	elif valor == 0:
		if Estado.dinheiro_sujo < PASSO:
			bunker.avisou.emit("Você não tem dinheiro sujo para lavar.", 3.0, "sujo", "ruim")
		else:
			abriu.emit(self)


## Põe para lavar. Devolve se deu.
func lavar(quanto: int) -> bool:
	if valor > 0 or quanto <= 0 or quanto > capacidade() or not Estado.pagar(quanto, true):
		return false
	var suspeita := suspeita_de(quanto)
	Estado.espaco_no_caixa = maxi(Estado.espaco_no_caixa - quanto, 0)
	valor = quanto
	resta = TEMPO
	if suspeita > 0.0:
		Estado.suspeitar(suspeita)
		bunker.avisou.emit("O caixa não explica tanto dinheiro!", 4.0, "policia", "ruim")
	return true


## As notas girando atrás do vidro e a barra de quanto falta.
func _draw() -> void:
	if Defeitos.quebrado("lavadora"):
		Defeitos.desenhar(self, Vector2(0, -44))
	if valor == 0:
		return
	var giro := Time.get_ticks_msec() / 260.0 if lavando() else 0.0
	draw_circle(PORTA, 7.0, Color("#3f86b8"))
	for i in 3:
		var angulo := giro + i * TAU / 3.0
		draw_set_transform(PORTA + Vector2.from_angle(angulo) * 3.6, angulo)
		draw_rect(Rect2(-3, -1.5, 6, 3), Color("#7fd08a") if pronta() else Color("#b57be0"))
	draw_set_transform(Vector2.ZERO)
	draw_circle(PORTA + Vector2(-3, -3), 1.2, Color(1, 1, 1, 0.8))
	if pronta():
		var pulo := absf(sin(Time.get_ticks_msec() / 260.0)) * 3.0
		draw_string_outline(ThemeDB.fallback_font, Vector2(-15, -36 - pulo), "!", HORIZONTAL_ALIGNMENT_CENTER, 30, 22, 6, Color("#14151b"))
		draw_string(ThemeDB.fallback_font, Vector2(-15, -36 - pulo), "!", HORIZONTAL_ALIGNMENT_CENTER, 30, 22, Color("#ffd35a"))
	else:
		draw_rect(Rect2(-14, -41, 28, 6), Color("#14151b"))
		draw_rect(Rect2(-13, -40, 26 * (1.0 - resta / TEMPO), 4), Color("#6ec3ff"))
