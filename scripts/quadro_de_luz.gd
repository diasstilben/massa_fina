class_name QuadroDeLuz
extends Node2D
## A caixa de luz do bunker. Lá embaixo não entra sol: a planta só cresce com as
## lâmpadas acesas. Elas gastam luz, a conta chega todo dia, e às vezes o disjuntor cai.

## Centavos por segundo para cada fileira de 4 canteiros: uns R$ 3 por dia.
const GASTO_POR_FILEIRA := 0.25
## Segundos de lâmpada acesa até o disjuntor cair, sorteados entre estes dois.
const CAI_DEPOIS_DE := Vector2(900.0, 1500.0)

@export var bunker: Bunker

var ligado := true:
	set(valor):
		ligado = valor
		bunker.acertar_luzes()
		queue_redraw()
## Não pagou a conta.
var cortada := false
## O que já gastou desde a última conta, em centavos.
var gasto := 0.0
var cai_em := randf_range(CAI_DEPOIS_DE.x, CAI_DEPOIS_DE.y)


func _ready() -> void:
	Relogio.novo_dia.connect(_cobrar.unbind(1))


func _process(delta: float) -> void:
	if not ligado:
		# Pisca para chamar a atenção
		queue_redraw()
		return
	gastar(delta)
	if bunker.tem_planta_crescendo():
		cai_em -= delta
		if cai_em <= 0.0 and Relogio.sossegado():
			_cair()
			Relogio.aconteceu()


func gastar(segundos: float) -> void:
	if ligado and not Estado.gato:
		gasto += segundos * GASTO_POR_FILEIRA * ceili(bunker.canteiros().size() / 4.0)


func _cair() -> void:
	cai_em = randf_range(CAI_DEPOIS_DE.x, CAI_DEPOIS_DE.y)
	ligado = false
	Som.tocar("cadeado", 2.0, 0.6)
	bunker.avisou.emit("Caiu o disjuntor! As plantas estão no escuro.", 5.0, "lanterna", "ruim")


## A conta, arredondada em 50 centavos.
func conta() -> int:
	return ceili(gasto / 50.0) * 50


## Todo dia, à meia-noite. Sem dinheiro para pagar, cortam a luz.
func _cobrar() -> void:
	# Com o gato feito não chega conta nenhuma; o que já devia fica para quando desfizer
	if conta() == 0 or Estado.gato:
		return
	if _pagar():
		return
	cortada = true
	ligado = false
	bunker.avisou.emit("Faltou dinheiro para a conta: cortaram a luz do bunker!", 6.0, "lanterna", "ruim")


func _pagar() -> bool:
	var valor := conta()
	if not Estado.pagar(valor, false, "Conta de luz"):
		return false
	gasto = 0.0
	bunker.avisou.emit("Conta de luz: %s" % Estado.em_reais(valor), 4.0, "lanterna", "")
	return true


func dica() -> String:
	if cortada:
		return "E: pagar a luz (%s)" % Estado.em_reais(conta())
	return "E: apagar as lâmpadas" if ligado else "E: acender as lâmpadas"


func interagir() -> void:
	if cortada:
		if not _pagar():
			bunker.avisou.emit("Falta dinheiro limpo para a conta.", 3.0, "limpo", "ruim")
			return
		cortada = false
	ligado = not ligado
	Som.tocar("cadeado", -2.0, 1.2 if ligado else 0.8)


func _draw() -> void:
	desenhar(self, ligado)


## A alavanca e a luzinha por cima do desenho.
static func desenhar(no: Node2D, aceso: bool) -> void:
	var cor := Color("#6fe06a") if aceso else Color("#ff5f4c") if Time.get_ticks_msec() / 300 % 2 == 0 else Color("#5a2320")
	no.draw_rect(Rect2(3, -24, 4, 4), cor)
	var y := -24.0 if aceso else -16.0
	no.draw_rect(Rect2(-6, y - 1, 7, 7), Color("#241a1c"))
	no.draw_rect(Rect2(-5, y, 5, 5), Color("#e2473a"))
	no.draw_rect(Rect2(-5, y, 5, 1), Color("#ff9a88"))
