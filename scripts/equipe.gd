class_name Equipe
extends Enredo
## Quem trabalha para ele. O cozinheiro assa, a garçonete leva a pizza até a mesa e o
## jardineiro cuida das plantas. Cada um recebe todo dia, e quem é da pizzaria não sabe do
## bunker: se vir os fundos abertos, vai querer conversar sobre o próprio silêncio.

const APARENCIA := {"cozinheiro": Gente.COZINHEIRO, "garconete": Gente.GARCONETE, "jardineiro": Gente.JARDINEIRO}
const NOMES := {"cozinheiro": "Seu Biu", "garconete": "Jéssica", "jardineiro": "Tonho"}
## Das quantas até as quantas horas cada um trabalha.
const HORARIO := {"cozinheiro": [9.5, 23.0], "garconete": [9.8, 23.0], "jardineiro": [8.0, 20.0]}
## Onde espera quando não tem o que fazer. O jardineiro usa os do bunker, em quadros de lá.
const POSTO := {"cozinheiro": Vector2i(17, 12), "garconete": Vector2i(22, 16)}
const POSTO_NO_BUNKER := Vector2(1.5, 4.3)
const CORREDOR := 1.3
const GELADEIRA := Vector2i(23, 12)
const PASSA_PRATO := Vector2i(17, 13)
const DO_OUTRO_LADO := Vector2i(17, 15)
## Segundos em cada tarefa: ele faz melhor e mais rápido do que qualquer um.
const TAREFA := 1.6
## Segundos vendo os fundos abertos até querer conversar.
const VIU_DEMAIS := 40.0
const SILENCIO := 200_00
const AUMENTO := 1.5
const DISPENSOU_QUEM_SABE := 22.0

var bunker: Bunker
var fornos: Array[Forno] = []
var fundos: Porta

## De cada um que está trabalhando: quem, passo, espera e o que leva ou atende.
var _turno := {}
var _viu := {}


func _ready() -> void:
	Relogio.novo_dia.connect(_pagar_salarios.unbind(1))


static func tem(funcao: String) -> bool:
	return Obras.nivel(funcao) > 0


static func salario(funcao: String) -> int:
	return roundi(Obras.LISTA[funcao].salario * Estado.aumentos.get(funcao, 1.0) / 10_00) * 10_00


func trabalhando(funcao: String) -> Pessoa:
	return _turno[funcao].quem if _turno.has(funcao) else null


## Quantas pizzas desse sabor eles estão levando agora.
func na_mao(sabor: String) -> int:
	return _turno.values().filter(func(t: Dictionary) -> bool: return t.passo in ["assar", "servir", "levar", "devolver"] and t.sabor == sabor).size()


## Tem funcionário que ainda não sabe de nada, e que veria os fundos?
func quem_pode_ver() -> String:
	for funcao: String in ["cozinheiro", "garconete"]:
		if _turno.has(funcao) and not Estado.calados.has(funcao) and pizzaria.dentro(Vector2i(_turno[funcao].quem.position / 32.0)):
			return NOMES[funcao]
	return ""


func _pagar_salarios() -> void:
	var total := 0
	for funcao: String in APARENCIA:
		if not tem(funcao):
			continue
		var sujo: bool = Obras.LISTA[funcao].has("bunker")
		if Estado.pagar(salario(funcao), sujo, "Salário: " + NOMES[funcao]):
			total += salario(funcao)
		else:
			avisou.emit("%s não recebeu e pediu as contas." % NOMES[funcao], 5.0, "gente:%d" % APARENCIA[funcao], "ruim")
			_dispensar(funcao)
	if total:
		avisou.emit("Salários pagos: %s" % _reais(total), 4.0, "limpo")


func _physics_process(delta: float) -> void:
	if gente == null:
		return
	for funcao: String in APARENCIA:
		var na_hora := tem(funcao) and _entre(HORARIO[funcao][0], HORARIO[funcao][1])
		if na_hora and not _turno.has(funcao):
			_chegar(funcao)
		elif not na_hora and _turno.has(funcao) and not _turno[funcao].quem.conversando:
			_ir(funcao)
		if _turno.has(funcao):
			_trabalhar(funcao, _turno[funcao], delta)


func _chegar(funcao: String) -> void:
	var p := gente.criar_visita(Historia.RUA, APARENCIA[funcao])
	p.fase = Pessoa.Fase.TRABALHANDO
	_turno[funcao] = {"quem": p, "passo": "", "espera": 0.0, "sabor": "", "alvo": null}
	if funcao == "jardineiro":
		p.position = bunker.position + POSTO_NO_BUNKER * 32.0
	else:
		p.ir_para(POSTO[funcao])


## Acabou o turno, ou o emprego. O que estava na mão não some: a crua volta montada para
## a geladeira, e o próximo a fazer esse sabor não gasta de novo.
func _ir(funcao: String) -> void:
	var t: Dictionary = _turno[funcao]
	_turno.erase(funcao)
	if t.passo == "assar":
		Estado.montadas.append(t.sabor)
		pizzaria.acertar_pedidos(t.sabor)
	elif t.passo in ["servir", "levar", "devolver"]:
		pizzaria.prontas.append(t.sabor)
	t.quem.carregando = ""
	if funcao == "jardineiro":
		t.quem.queue_free()
	else:
		t.quem.sair()


func _dispensar(funcao: String) -> void:
	Estado.obras.erase(funcao)
	Estado.aumentos.erase(funcao)
	Estado.calados.erase(funcao)
	_viu.erase(funcao)
	if _turno.has(funcao):
		_ir(funcao)


func _trabalhar(funcao: String, t: Dictionary, delta: float) -> void:
	var p: Pessoa = t.quem
	if p.conversando:
		return
	if funcao != "jardineiro":
		_reparar(funcao, p, delta)
	if p.fase != Pessoa.Fase.TRABALHANDO or not p.chegou():
		return
	# Parado e sem serviço, dá para falar com ele
	var folga: bool = t.passo == "" and pizzaria.pedidos.is_empty()
	p.ao_falar = quer_conversar.emit if folga else Callable()
	p.conversa = _papo.bind(funcao)
	p.dica_da_visita = "E: falar com %s" % NOMES[funcao]
	t.espera -= delta
	if t.espera > 0.0:
		return
	match funcao:
		"cozinheiro": _cozinhar(p, t)
		"garconete": _servir(p, t)
		"jardineiro": _cuidar_das_plantas(p, t)


func _passar_para(t: Dictionary, passo: String, onde: Vector2i) -> void:
	t.passo = passo
	t.espera = TAREFA
	if Vector2i(t.quem.position / 32.0) != onde:
		t.quem.ir_para(onde)


# --- cozinheiro ---

func _frente(forno: Forno) -> Vector2i:
	return Vector2i(forno.position / 32.0)


func _cozinhar(p: Pessoa, t: Dictionary) -> void:
	match t.passo:
		"":
			for f in fornos:
				if f.do_cozinheiro and f.pronta():
					t.alvo = f
					_passar_para(t, "tirar", _frente(f))
					return
			# Com ingredientes na mão do dono, o forno é dele
			if pizzaria.forno_livre() and pizzaria.jogador.ingredientes == "" and pizzaria.qual_da_para_fazer() >= 0:
				_passar_para(t, "pegar", GELADEIRA)
			elif Vector2i(p.position / 32.0) != POSTO.cozinheiro:
				p.ir_para(POSTO.cozinheiro)
		"pegar":
			t.passo = ""
			if pizzaria.qual_da_para_fazer() >= 0:
				t.sabor = pizzaria.separar_ingredientes()
				p.carregando = "crua"
				_passar_para(t, "assar", _frente(pizzaria.forno_livre() if pizzaria.forno_livre() else fornos[0]))
		"assar":
			var f := pizzaria.forno_livre()
			if f == null:
				return
			if _frente(f) != Vector2i(p.position / 32.0):
				p.ir_para(_frente(f))
				return
			f.por(t.sabor)
			f.do_cozinheiro = true
			p.carregando = ""
			t.passo = ""
		"tirar":
			t.passo = ""
			if not t.alvo.pronta():
				return
			if t.alvo.queimada():
				t.alvo.jogar_fora()
				return
			t.sabor = t.alvo.tirar()
			p.carregando = t.sabor
			_passar_para(t, "servir", PASSA_PRATO)
		"servir":
			pizzaria.prontas.append(t.sabor)
			p.carregando = ""
			t.passo = ""


# --- garçonete ---

## Quem está na mesa esperando esse sabor, ou null.
func _quem_espera(sabor: String) -> Pessoa:
	for c in pizzaria.clientes():
		if c.fase == Pessoa.Fase.ESPERANDO and c.pedido == sabor:
			return c
	return null


func _servir(p: Pessoa, t: Dictionary) -> void:
	match t.passo:
		"":
			for sabor in pizzaria.prontas:
				if _quem_espera(sabor):
					_passar_para(t, "pegar", DO_OUTRO_LADO)
					return
			if Vector2i(p.position / 32.0) != POSTO.garconete:
				p.ir_para(POSTO.garconete)
		"pegar":
			t.passo = ""
			for sabor in pizzaria.prontas:
				if _quem_espera(sabor):
					pizzaria.prontas.erase(sabor)
					t.sabor = sabor
					p.carregando = sabor
					_levar(t)
					return
		"levar":
			var c := _quem_espera(t.sabor) if not _aguarda(t.alvo, t.sabor) else t.alvo as Pessoa
			if c == null:
				_passar_para(t, "devolver", DO_OUTRO_LADO)
			elif c != t.alvo:
				_levar(t)
			else:
				p.carregando = ""
				c.receber()
				t.passo = ""
		"devolver":
			pizzaria.prontas.append(t.sabor)
			p.carregando = ""
			t.passo = ""


static func _aguarda(c: Variant, sabor: String) -> bool:
	return is_instance_valid(c) and c.fase == Pessoa.Fase.ESPERANDO and c.pedido == sabor


func _levar(t: Dictionary) -> void:
	t.alvo = _quem_espera(t.sabor)
	_passar_para(t, "levar", Pizzaria.CADEIRAS[t.alvo.cadeira][1])
	t.espera = 0.3


# --- jardineiro ---

## Rega quem está quase seco e mata praga. Plantar e colher é com o dono.
func _cuidar_das_plantas(p: Pessoa, t: Dictionary) -> void:
	if t.passo == "cuidar":
		t.passo = ""
		var c: Canteiro = t.alvo
		if _precisa(c):
			c.cuidar()
		return
	var pedem := bunker.canteiros().filter(_precisa)
	if pedem.is_empty():
		return
	pedem.sort_custom(func(a: Canteiro, b: Canteiro) -> bool:
		return a.global_position.distance_squared_to(p.position) < b.global_position.distance_squared_to(p.position))
	t.alvo = pedem[0]
	t.passo = "cuidar"
	t.espera = TAREFA
	p.seguir(_pelo_corredor(p.position, t.alvo.global_position + Vector2(0, 30)))


static func _precisa(c: Canteiro) -> bool:
	return c.fase == Canteiro.Fase.CRESCENDO and (c.com_praga() or c.agua < Canteiro.agua_dura() * 0.25)


## O bunker não está no mapa de caminhos: ele dá a volta pelo canto dos canteiros.
func _pelo_corredor(de: Vector2, ate: Vector2) -> PackedVector2Array:
	if absf(de.y - ate.y) < 12.0:
		return [ate]
	var x := bunker.position.x + CORREDOR * 32.0
	return [Vector2(x, de.y), Vector2(x, ate.y), ate]


# --- o silêncio ---

func _reparar(funcao: String, p: Pessoa, delta: float) -> void:
	if Estado.calados.has(funcao) or p.fase != Pessoa.Fase.TRABALHANDO or not pizzaria.dentro(Vector2i(p.position / 32.0)):
		return
	if fundos.aberta:
		_viu[funcao] = _viu.get(funcao, 0.0) + delta
	if _viu.get(funcao, 0.0) >= VIU_DEMAIS and p.chegou() and _turno[funcao].passo == "" and Relogio.sossegado() and not policia.em_batida:
		Relogio.aconteceu()
		_mandar(p, [], _chantagem.bind(funcao), "E: falar com %s" % NOMES[funcao])
		avisou.emit("%s parou de trabalhar e quer conversar.\nÉ sobre os fundos..." % NOMES[funcao], 6.0, "gente:%d" % APARENCIA[funcao], "ruim")


func _chantagem(tela: TelaConversa, funcao: String) -> void:
	var respostas := []
	if Estado.dinheiro_sujo >= SILENCIO:
		respostas.append(["Tu não viu nada, hein. (paga %s sujo)" % _reais(SILENCIO), tela.encerrar.bind(comprar_silencio.bind(funcao))])
	respostas.append(["E se rolar um aumento de %d%%, pra sempre?" % roundi((AUMENTO - 1.0) * 100), tela.encerrar.bind(dar_aumento.bind(funcao))])
	respostas.append(["Tá na rua! (a suspeita sobe)", tela.encerrar.bind(_mandar_embora.bind(funcao))])
	tela.dizer("Patrão, eu não sou de me meter na vida dos outros, não...\nMas aquele alçapão ali não dá em porão de farinha nem aqui nem na China.", respostas)


func comprar_silencio(funcao: String) -> void:
	if Estado.pagar(SILENCIO, true):
		_calar(funcao, "\"Que alçapão? Não vi alçapão nenhum.\"")


func dar_aumento(funcao: String) -> void:
	Estado.aumentos[funcao] = AUMENTO
	_calar(funcao, "\"Agora sim. Boca de siri, patrão.\"\nSalário novo: %s por dia." % _reais(salario(funcao)))


func _calar(funcao: String, fala: String) -> void:
	Estado.calados[funcao] = true
	_viu.erase(funcao)
	avisou.emit(fala, 5.0, "gente:%d" % APARENCIA[funcao], "bom")
	if _turno.has(funcao):
		_turno[funcao].quem.fase = Pessoa.Fase.TRABALHANDO


func _mandar_embora(funcao: String) -> void:
	Estado.suspeitar(DISPENSOU_QUEM_SABE)
	avisou.emit("%s saiu, e saiu falando." % NOMES[funcao], 5.0, "gente:%d" % APARENCIA[funcao], "ruim")
	_dispensar(funcao)


## Conversa de quem está sem serviço: também é aqui que se manda embora.
func _papo(tela: TelaConversa, funcao: String) -> void:
	var fala: String = {
		"cozinheiro": "Patrão, já trampei em navio, quartel e casamento.\nForno a lenha é o único que não enche o saco.",
		"garconete": "O cara da mesa do canto pediu meu zap.\nPassei o da delegacia.",
		"jardineiro": "Eu troco ideia com as plantinha, primo.\nElas tão te achando mó tenso.",
	}[funcao]
	tela.dizer(fala, [["Continua assim. (%s por dia)" % _reais(salario(funcao)), tela.encerrar],
		["Vou ter que te dispensar.", tela.encerrar.bind(func() -> void:
			avisou.emit("%s não trabalha mais aqui." % NOMES[funcao], 4.0, "gente:%d" % APARENCIA[funcao])
			_dispensar(funcao))]])
