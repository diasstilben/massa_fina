extends SceneTree
# Testa a equipe (cozinheiro, garconete e jardineiro). Sem janela.

const T := 32
const VISITA := 9
const TRABALHANDO := 11
var falhas := 0
var j: Node2D
var cena: Node2D
var piz: Node2D
var gente: Node2D
var bunker: Node2D
var est: Node
var rel: Node
var tela: Control
var equipe: Node


func _initialize() -> void:
	seed(3)
	_rodar()


func _process(_delta: float) -> bool:
	if Time.get_ticks_msec() > 50000:
		print("FALHA tempo esgotado")
		quit(99)
	return false


func _conferir(nome: String, certo: bool, info: Variant = "") -> void:
	print("%s %s %s" % ["OK   " if certo else "FALHA", nome, info])
	if not certo:
		falhas += 1


func _quadros(n: int) -> void:
	for i in n:
		await physics_frame


func _ate(condicao: Callable, segundos: float) -> bool:
	for i in int(segundos * 60):
		if condicao.call():
			return true
		await physics_frame
	return condicao.call()


func _ir(x: float, y: float) -> void:
	j.position = Vector2(x, y) * T
	await _quadros(4)


func _dica() -> String:
	return j.get_node("Dica").text if j.get_node("Dica").visible else ""


func _responder(trecho: String) -> void:
	for i in tela._opcoes.size():
		if trecho in tela._opcoes[i].texto:
			tela._idade_da_fala = 1000.0
			tela._escolher(i)
			tela._usar()
			await _quadros(3)
			return
	_conferir("tem a resposta " + trecho, false, tela._opcoes.map(func(o: Dictionary) -> String: return o.texto))


func _falar_com(p: Node2D) -> void:
	j.position = p.position + Vector2(0, 26)
	await _quadros(4)
	p.interagir()
	await _quadros(2)


## Deixa a mochila so com isto.
func _levar(itens: Array) -> void:
	est._esvaziar(est.mochila, 6)
	for item: String in itens:
		est.guardar(item)


func _rodar() -> void:
	cena = load("res://cenas/cidade.tscn").instantiate()
	root.add_child(cena)
	j = cena.get_node("Jogador")
	piz = cena.get_node("Pizzaria")
	gente = cena.get_node("Gente")
	bunker = cena.get_node("Bunker")
	tela = cena.get_node("Tela/TelaConversa")
	equipe = cena.get_node("Equipe")
	est = root.get_node("Estado")
	rel = root.get_node("Relogio")
	piz._proximo_comprador = 9999.0
	bunker._praga_em = 9999.0
	for n: String in ["Assaltantes", "DonaCida", "Missoes", "Propina", "Rival", "Metas"]:
		cena.get_node(n).process_mode = Node.PROCESS_MODE_DISABLED
	est.no_esquema = true
	await _quadros(5)
	await _testar_contratar()
	await _testar_cozinha_e_salao()
	await _testar_silencio()
	await _testar_jardineiro()
	await _testar_salarios()
	print("FALHAS: %d" % falhas)
	quit(falhas)


func _testar_contratar() -> void:
	rel.minutos = 12 * 60.0
	est.dinheiro_limpo = 1470_00
	est.dinheiro_sujo = 1000_00
	var obras: GDScript = load("res://scripts/obras.gd")
	var total: int = obras.total()
	for f: String in ["cozinheiro", "garconete", "jardineiro"]:
		_conferir("contrata " + f, obras.melhorar(f) and equipe.tem(f))
	_conferir("a equipe nao conta como obra", obras.total() == total and not est.contadores.has("obra"))
	_conferir("todos contratados com dinheiro limpo", est.dinheiro_limpo == 200_00 and est.dinheiro_sujo == 1000_00, [est.dinheiro_limpo, est.dinheiro_sujo])
	await _quadros(3)
	_conferir("os tres vem trabalhar", equipe._turno.size() == 3 and equipe.trabalhando("jardineiro").position.y > bunker.position.y)
	# Encurta a caminhada deles
	equipe.trabalhando("cozinheiro").position = Vector2(20.5, 12.5) * T
	equipe.trabalhando("cozinheiro").ir_para(equipe.POSTO.cozinheiro)
	equipe.trabalhando("garconete").position = Vector2(20.5, 16.5) * T
	equipe.trabalhando("garconete").ir_para(equipe.POSTO.garconete)
	await _ir(30.5, 21.0)


func _cliente(sabor: String) -> Node2D:
	for p in gente.policiais():
		p.descanso = 999.0
		p._caminho.clear()
		p.position = Vector2(70, 12) * T
	var c: Node2D = piz.chamar_cliente()
	c.position = Vector2(18.5, 17.5) * T
	c.ir_para(piz.BALCAO[c.balcao])
	c.vontade = sabor
	await _ate(func() -> bool: return c.fase == 2, 10)
	c.atender()
	return c


func _testar_cozinha_e_salao() -> void:
	for item: String in ["farinha", "molho", "queijo", "calabresa", "frango", "manjericao"]:
		for i in 4:
			est.guardar(item, est.despensa)
	var forno: Node2D = cena.get_node("Forno")
	var limpo: int = est.dinheiro_limpo
	var c := await _cliente("calabresa")
	_conferir("o cozinheiro assa sozinho", await _ate(func() -> bool: return forno.sabor == "calabresa" and forno.do_cozinheiro, 15), forno.sabor)
	_conferir("e poe no passa-prato", await _ate(func() -> bool: return "calabresa" in piz.prontas, 20), piz.prontas)
	_conferir("a garconete leva ate a mesa", await _ate(func() -> bool: return c.fase == 5, 15) and piz.prontas.is_empty() and est.dinheiro_limpo > limpo, est.dinheiro_limpo - limpo)
	_conferir("a pizza some da mao dela", equipe.trabalhando("garconete").carregando == "" and forno.sabor == "")

	piz.prontas.append("frango")
	await _ir(17.5, 13.4)
	_conferir("o dono pode pegar do passa-prato", "pegar a pizza" in _dica(), _dica())
	cena.get_node("PassaPrato").interagir()
	_conferir("pegou", j.carregando == "frango" and piz.prontas.is_empty())
	await _quadros(3)
	_conferir("e pode deixar para ela", "Jéssica" in _dica(), _dica())
	cena.get_node("PassaPrato").interagir()
	_conferir("deixou", j.carregando == "" and piz.prontas == ["frango"])
	piz.prontas.clear()
	await _ir(30.5, 21.0)

	# No meio do servico, vai embora: o pedido nao se perde
	c = await _cliente("frango")
	await _ate(func() -> bool: return equipe._turno.cozinheiro.passo == "assar", 15)
	var frango: int = est.quantos_tem("frango", est.despensa)
	equipe._ir("cozinheiro")
	_conferir("saiu no meio: o pedido volta para a fila", piz.pedidos == ["frango"], piz.pedidos)
	_conferir("e a crua volta para a geladeira", est.montadas == ["frango"], est.montadas)
	piz.separar_ingredientes()
	_conferir("a mesma pizza nao gasta de novo", est.montadas.is_empty() and est.quantos_tem("frango", est.despensa) == frango, [est.montadas, frango])
	piz.esvaziar()
	await _quadros(3)
	equipe.trabalhando("cozinheiro").position = Vector2(20.5, 12.5) * T
	equipe.trabalhando("cozinheiro").ir_para(equipe.POSTO.cozinheiro)


func _testar_silencio() -> void:
	var fundos: Node2D = cena.get_node("Portas/PortaDosFundos")
	var garconete: Node2D = equipe.trabalhando("garconete")
	if not fundos.aberta:
		fundos.interagir()
	est.suspeita = 0.0
	equipe._viu.garconete = 39.0
	equipe._viu.cozinheiro = 0.0
	_conferir("viu os fundos e quer conversar", await _ate(func() -> bool:
		rel.calma = 0.0
		return garconete.fase == VISITA, 5))
	_conferir("ver os fundos nao vira suspeita", est.suspeita < 4.0, est.suspeita)
	fundos.interagir()
	await _falar_com(garconete)
	_conferir("tres saidas", tela.visible and tela._opcoes.size() == 3, tela._fala)
	await _responder("não viu nada")
	_conferir("pagou pelo silencio", est.calados.has("garconete") and est.dinheiro_sujo == 800_00 and garconete.fase == TRABALHANDO, est.dinheiro_sujo)
	equipe.dar_aumento("cozinheiro")
	_conferir("aumento muda o salario", equipe.salario("cozinheiro") == 140_00, equipe.salario("cozinheiro"))
	await _ate(func() -> bool: return garconete.chegou(), 5)
	await _quadros(5)
	await _falar_com(garconete)
	_conferir("sem servico, da para conversar", tela.visible and tela._opcoes.size() == 2, tela._fala)
	await _responder("dispensar")
	_conferir("e para dispensar", not equipe.tem("garconete") and not equipe._turno.has("garconete") and not est.calados.has("garconete"))


func _testar_jardineiro() -> void:
	var cs: Array = bunker.canteiros()
	for i: int in [0, 6]:
		cs[i].fase = 2
		cs[i].semente = "semente_gringa"
		cs[i].agua = 0.0
	cs[6].pegar_praga()
	_conferir("rega e mata a praga", await _ate(func() -> bool: return cs[0].agua > 50.0 and cs[6].agua > 50.0 and not cs[6].com_praga(), 30), [cs[0].agua, cs[6].agua])
	var antes: float = cs[0].crescimento
	cs[0].passar_a_noite(200.0)
	_conferir("de noite tambem cresce", cs[0].crescimento >= antes + 199.0 and not cs[0].com_sede(), cs[0].crescimento - antes)
	rel.minutos = 20.5 * 60
	await _quadros(3)
	_conferir("fim do turno dele", not equipe._turno.has("jardineiro") and equipe._turno.has("cozinheiro"))


func _testar_salarios() -> void:
	est.dinheiro_limpo = 200_00
	est.dinheiro_sujo = 10_00
	rel.minutos = 1440.0 - 1
	rel.avancar(2)
	await _quadros(3)
	_conferir("paga a meia-noite", est.dinheiro_limpo in range(55_00, 60_01), est.dinheiro_limpo)
	_conferir("sem receber, pede as contas", not equipe.tem("jardineiro") and equipe.tem("cozinheiro"))
	_conferir("de madrugada ninguem trabalha", equipe._turno.is_empty())
	var celular: Control = cena.get_node("Tela/Celular")
	celular.mostrar()
	celular.abrir_em(8)
	celular._abrir_secao(3)
	_conferir("a aba Equipe", celular._ofertas().map(func(o: Dictionary) -> String: return o.nome) == ["Cozinheiro", "Garçonete", "Jardineiro"] and "Salário" in celular._ofertas()[1].nota, celular._ofertas()[1].nota)
	celular.fechar()
