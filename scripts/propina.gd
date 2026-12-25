class_name Propina
extends Enredo
## O cafezinho da semana: toda sexta, o Cabo Nunes passa na pizzaria para cobrar. Quem
## paga fica uma semana sem revista e sem visita. Quem não paga, se arrepende.

const SEXTA := 5 # o dia 1 é segunda
const VENDAS := 4 # só depois que o negócio começa a aparecer
const PRECO := 150_00
const SOBE := 50_00
const MAXIMO := 600_00
const DAS := 12.0
const NO_BALCAO: Array[Vector2i] = [Vector2i(21, 15)]
const ESPERA := 150.0 # segundos parado no balcão
const CHANCE_DE_DESCONTO := 0.5
const NAO_PAGOU := 25.0
const SEM_DINHEIRO := 12.0
const IRRITOU := 8.0

## Já é dia de cobrar, e ninguém resolveu ainda.
var _devida := false
var _cabo: Pessoa
var _esperando := 0.0


func _ready() -> void:
	Relogio.novo_dia.connect(_ao_virar_o_dia)


static func preco() -> int:
	return mini(PRECO + SOBE * Estado.contadores.get("propina", 0), MAXIMO)


func _ao_virar_o_dia(dia: int) -> void:
	if not Estado.no_esquema or Estado.contadores.get("especial", 0) < VENDAS:
		return
	if dia % 7 == SEXTA - 1:
		mandou_mensagem.emit(ZE, "Se liga: amanhã é sexta e o Cabo Nunes brota aí pro cafezinho da semana. Separa %s do sujo. Pagou, ninguém te dá dura." % _reais(preco()))
	elif dia % 7 == SEXTA:
		_devida = true


func _physics_process(delta: float) -> void:
	if pizzaria == null:
		return
	if _aqui(_cabo):
		if _cabo.conversando:
			return
		_esperando += delta
		if _esperando >= ESPERA:
			_recusar("Ninguém atendeu o Cabo Nunes. Ele não gostou.")
	elif _devida and pizzaria.aberta and Relogio.hora() >= DAS and Relogio.sossegado() and not policia.em_batida:
		chegar()


func chegar() -> void:
	_esperando = 0.0
	Relogio.aconteceu()
	_cabo = _receber(Gente.CABO, Historia.RUA, NO_BALCAO, _cobrar, "E: falar com o Cabo Nunes", func(p: Pessoa) -> void:
		p.olhar_para_cima()
		Som.tocar("campainha")
		avisou.emit("O Cabo Nunes está no balcão, atrás do cafezinho da semana.", 5.0, "policia", "ruim"))


func _cobrar(tela: TelaConversa) -> void:
	var valor := preco()
	var respostas := []
	if Estado.dinheiro_sujo >= valor:
		respostas.append(["Tá na mão, chefe. Açúcar ou adoçante? (paga %s)" % _reais(valor), tela.encerrar.bind(pagar.bind(valor))])
		respostas.append(["Semana foi fraca, chefe. Rola %s? (chance %d%%)" % [_reais(valor / 2), roundi(CHANCE_DE_DESCONTO * 100)], _pechinchar.bind(tela)])
	else:
		respostas.append(["Tô zerado, chefe. Pode ser semana que vem?", tela.encerrar.bind(_sem_dinheiro)])
	respostas.append(["Aqui ninguém paga cafezinho, não.", tela.encerrar.bind(_recusar.bind("\"Então tá. Depois não reclama.\""))])
	tela.dizer("Opa, meu querido. Essa rua tá um perigo, né?\nPor %s na semana, eu garanto que não te acontece nada." % _reais(valor), respostas)


func _pechinchar(tela: TelaConversa, sorte := randf()) -> void:
	if sorte < CHANCE_DE_DESCONTO:
		tela.dizer("Hum. Tá, vai, mas é só hoje, hein.\nE na próxima me vê uma borda recheada.", [["Fechado.", tela.encerrar.bind(pagar.bind(preco() / 2))]])
		return
	Estado.suspeitar(IRRITOU)
	tela.dizer("Tá achando que isso aqui é feira? É %s.\nE agora eu fiquei de mau humor." % _reais(preco()), [
		["Tá bom, tá bom. (paga %s)" % _reais(preco()), tela.encerrar.bind(pagar.bind(preco()))],
		["Então não rola.", tela.encerrar.bind(_recusar.bind("\"Você é quem sabe...\""))]])


func pagar(valor: int) -> void:
	if not Estado.pagar(valor, true):
		_sem_dinheiro()
		return
	Estado.contar("propina")
	Estado.protegido_ate = Relogio.minutos + 7 * Relogio.MINUTOS_DO_DIA
	Estado.suspeitar(-15.0)
	avisou.emit("Uma semana sem revista e sem visita da polícia.", 5.0, "policia", "bom")
	_ir()


func _sem_dinheiro() -> void:
	Estado.suspeitar(SEM_DINHEIRO)
	avisou.emit("\"Semana que vem, então. Com juros.\"\nA suspeita subiu.", 5.0, "policia", "ruim")
	Estado.contar("propina")
	_ir()


func _recusar(motivo: String) -> void:
	Estado.suspeitar(NAO_PAGOU)
	avisou.emit(motivo + "\nA suspeita subiu bastante.", 5.0, "policia", "ruim")
	_ir()


func _ir() -> void:
	_devida = false
	if is_instance_valid(_cabo):
		_cabo.sair()
	_cabo = null
