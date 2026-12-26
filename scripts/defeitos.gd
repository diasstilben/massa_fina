class_name Defeitos
## O que gasta com o uso e um dia quebra: o forno, a bicicleta e a máquina de lavar. Só uma
## coisa quebra de cada vez, e com pelo menos um dia entre uma e outra. Antes, ela avisa: a
## chave de fenda, usada perto, faz a revisão. O disjuntor da pizzaria fica em disjuntor.gd.

## aguenta: usos até poder quebrar. preco: o conserto com quem entende. pecas: o que ele
## gasta quando faz sozinho, com a chave de fenda.
const COISAS := {
	"forno": {"aguenta": 35, "preco": 150_00, "pecas": 40_00, "nome": "o forno", "aviso": "O forno anda rangendo.", "pifou": "O forno pifou!"},
	"bicicleta": {"aguenta": 22, "preco": 70_00, "pecas": 20_00, "nome": "a bicicleta", "aviso": "A corrente da bicicleta está frouxa.", "pifou": "Furou o pneu e soltou a corrente da bicicleta!"},
	"lavadora": {"aguenta": 10, "preco": 220_00, "pecas": 60_00, "nome": "a máquina de lavar", "aviso": "A máquina de lavar está pulando.", "pifou": "A máquina de lavar pifou!"},
}
const AVISA := 0.75
## Depois de aguentar o que devia, a chance de quebrar a cada uso.
const CHANCE := 0.2
## Quanto do desgaste sobra depois de uma gambiarra.
const GAMBIARRA := 0.7


static func quebrado(coisa: String) -> bool:
	return Estado.quebrado == coisa


## Mais um uso. Devolve se quebrou agora.
static func usar(coisa: String, sorte := randf()) -> bool:
	var c: Dictionary = COISAS[coisa]
	var antes: int = Estado.desgaste.get(coisa, 0)
	Estado.desgaste[coisa] = antes + 1
	if antes + 1 >= c.aguenta and Estado.quebrado == "" and Relogio.dia() > Estado.quebrou_em and sorte < CHANCE:
		Estado.quebrado = coisa
		Estado.quebrou_em = Relogio.dia()
		Som.tocar("cadeado", 2.0, 0.5)
		_avisar("%s\nConserto: %s. Com a chave de fenda, %s." % [c.pifou, _reais(c.preco), _reais(c.pecas)], "ruim")
		return true
	if antes + 1 == roundi(c.aguenta * AVISA):
		_avisar("%s\nUse a chave de fenda perto dela, antes que quebre." % c.aviso if coisa != "forno" else c.aviso + "\nUse a chave de fenda perto dele, antes que quebre.", "")
	return false


static func preco(coisa: String) -> int:
	return COISAS[coisa].pecas if Estado.tem("chave_de_fenda") else COISAS[coisa].preco


static func dica(coisa: String) -> String:
	if Estado.dinheiro_limpo < preco(coisa):
		return "E: fazer uma gambiarra (sem dinheiro)"
	return "E: consertar (%s)" % _reais(preco(coisa))


## Sem dinheiro, uma gambiarra resolve, mas logo quebra de novo: ninguém fica sem trabalhar.
static func consertar(coisa: String) -> void:
	var pagou := Estado.pagar(preco(coisa), false, "Conserto: " + COISAS[coisa].nome)
	Estado.quebrado = ""
	Estado.desgaste[coisa] = 0 if pagou else roundi(COISAS[coisa].aguenta * GAMBIARRA)
	Som.tocar("certo" if pagou else "embalar")
	_avisar("Consertou %s!" % COISAS[coisa].nome if pagou else "Arame e fé: funcionou.\nMas não vai durar.", "bom" if pagou else "")


## A chave de fenda perto da coisa: conserta ou faz a revisão. Devolve o que ele diz.
static func revisar(coisa: String) -> String:
	if quebrado(coisa):
		consertar(coisa)
		return "Pronto, novinho."
	var custa: int = COISAS[coisa].pecas / 2
	if Estado.desgaste.get(coisa, 0) < COISAS[coisa].aguenta / 3:
		return "Está tudo em ordem aqui."
	if not Estado.pagar(custa, false, "Revisão: " + COISAS[coisa].nome):
		return "Falta dinheiro para as peças."
	Estado.desgaste[coisa] = 0
	Som.tocar("certo")
	return "Revisão feita (%s)." % _reais(custa)


## O sinal em cima do que quebrou.
static func desenhar(no: Node2D, onde: Vector2) -> void:
	var pulo := absf(sin(Time.get_ticks_msec() / 260.0)) * 3.0
	no.draw_circle(onde - Vector2(0, pulo), 9.5, Color("#14151b"))
	no.draw_circle(onde - Vector2(0, pulo), 8.0, Color("#e2473a"))
	no.draw_string(ThemeDB.fallback_font, onde + Vector2(-10, 6 - pulo), "!", HORIZONTAL_ALIGNMENT_CENTER, 20, 16, Color.WHITE)


static func _avisar(texto: String, tom: String) -> void:
	Estado.avisou.emit(texto, "chave_de_fenda", tom)


static func _reais(centavos: int) -> String:
	return Estado.em_reais(centavos).trim_suffix(",00")
