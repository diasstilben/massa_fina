extends SceneTree
# Testa a popularidade, as conversas e a luz do bunker. Sem janela.

const T := 32
var falhas := 0
var j: Node2D
var cena: Node2D
var piz: Node2D
var gente: Node2D
var tela: Control
var est: Node
var falas: GDScript


func _initialize() -> void:
	seed(5)
	_rodar()


## Se algo travar, encerra em vez de esperar para sempre.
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


func _apertar_e() -> void:
	for apertada in [true, false]:
		var ev := InputEventKey.new()
		ev.physical_keycode = KEY_E
		ev.keycode = KEY_E
		ev.pressed = apertada
		Input.parse_input_event(ev)
		await _quadros(3)


func _dica() -> String:
	return j.get_node("Dica").text if j.get_node("Dica").visible else ""


func _avisou(trecho: String) -> bool:
	return cena.get_node("Tela/Avisos")._cartoes.any(func(a: Dictionary) -> bool: return trecho in a.texto)


func _civil() -> Node2D:
	return gente.pessoas().filter(func(q: Node) -> bool: return not q.policial and not q.suspeito and q.fase == 0)[0]


## Alguem sentado, esperando uma de calabresa que ja esta na mao.
func _servir(humor: int, rapidez: float) -> float:
	var p := _civil()
	p.virar_cliente(0, 0)
	p._caminho.clear()
	p.pedido = "calabresa"
	p.humor = humor
	p._esperar(4, 100.0)
	p.paciencia = 100.0 * rapidez
	j.carregando = "calabresa"
	var antes: float = est.popularidade
	p.interagir()
	_conferir("ele comenta quando recebe", p._frase != "" and p.fase == 5, p._frase)
	p.sair()
	return est.popularidade - antes


func _rodar() -> void:
	falas = load("res://scripts/falas.gd")
	cena = load("res://cenas/cidade.tscn").instantiate()
	root.add_child(cena)
	cena.get_node("Metas").process_mode = Node.PROCESS_MODE_DISABLED
	root.get_node("Estado").no_esquema = true
	j = cena.get_node("Jogador")
	piz = cena.get_node("Pizzaria")
	gente = cena.get_node("Gente")
	tela = cena.get_node("Tela/TelaConversa")
	est = root.get_node("Estado")
	root.get_node("Relogio").minutos = 12 * 60.0
	await _quadros(5)
	_testar_falas()
	await _testar_popularidade()
	await _testar_conversas()
	await _testar_luz()
	print("FALHAS: %d" % falhas)
	quit(falhas)


## Toda conversa esta completa e cabe na tela.
func _testar_falas() -> void:
	var fonte: Font = ThemeDB.fallback_font
	var tortas := []
	var todas: Array = falas.CLIENTES + falas.DESCONHECIDA + falas.FAMOSA + falas.POLICIAIS + falas.NA_RUA
	for nome: String in falas.DE_CADA_UM:
		_conferir("existe quem se chama " + nome, nome in falas.NOMES)
		todas += falas.DE_CADA_UM[nome]
	for momento: String in falas.DO_MOMENTO:
		todas += falas.DO_MOMENTO[momento]
	for c: Array in todas:
		if c.size() != 3 or c[1].size() != 2 or c[2].size() != 2:
			tortas.append(c)
			continue
		for frase: String in [c[0], c[1][0], c[1][1], c[2][0], c[2][1]]:
			if fonte.get_string_size(frase, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x > 566.0:
				tortas.append(frase)
	for s: Array in falas.SEGUNDAS:
		var lados: Array = s[1].map(func(r: Array) -> int: return r[2])
		if s[1].size() != 3 or not 1 in lados or not -1 in lados or fonte.get_string_size(s[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x > 566.0:
			tortas.append(s)
	for frase: String in falas.SUSPEITOS + falas.PEDIDOS + falas.NAO_PAGOU:
		if fonte.get_string_size(frase, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x > 566.0:
			tortas.append(frase)
	_conferir("mais de 70 conversas, todas completas e numa linha", todas.size() + falas.SEGUNDAS.size() > 70 and tortas.is_empty(), [todas.size(), tortas])
	var ditas := {}
	for i in falas.CLIENTES.size():
		ditas[falas.sortear("teste", falas.CLIENTES)[0]] = true
	_conferir("nao repete antes de dizer todas", ditas.size() == falas.CLIENTES.size())
	var do_tiao := false
	for i in 40:
		do_tiao = falas.conversa("Tião", false, 50.0) in falas.DE_CADA_UM["Tião"] or do_tiao
	_conferir("cada um tem os seus assuntos", do_tiao)


func _testar_popularidade() -> void:
	_conferir("comeca pouco conhecida, um cliente por vez", est.popularidade < 15.0 and piz.movimento() == 1, est.popularidade)
	piz.alternar()
	root.get_node("Relogio").calma = 0.0
	piz._proximo_cliente = 0.0
	await _quadros(3)
	_conferir("vem o primeiro", piz.clientes().size() == 1)
	root.get_node("Relogio").calma = 0.0
	piz._proximo_cliente = 0.0
	await _quadros(3)
	_conferir("e o segundo so depois dele", piz.clientes().size() == 1)
	est.popularidade = 50.0
	piz._proximo_cliente = 0.0
	root.get_node("Relogio").aconteceu()
	await _quadros(3)
	_conferir("logo depois de uma novidade, ninguem vem", piz.clientes().size() == 1)
	for i in 3:
		root.get_node("Relogio").calma = 0.0
		piz._proximo_cliente = 0.0
		await _quadros(3)
	_conferir("mais famosa, vem varios", piz.clientes().size() == 3 and piz.movimento() == 3, piz.clientes().size())
	var calma := 0.0
	var cheia := 0.0
	for i in 60:
		est.popularidade = 5.0
		calma += piz.espera_do_cliente()
		est.popularidade = 95.0
		cheia += piz.espera_do_cliente()
	_conferir("e com menos espera", calma > cheia * 2.0, [calma / 60, cheia / 60])
	piz.esvaziar()

	est.popularidade = 10.0
	var otimo := await _servir(1, 0.9)
	var comum := await _servir(0, 0.3)
	var torto := await _servir(-1, 0.9)
	_conferir("servir bem aumenta, e tratar mal diminui", otimo > comum and comum > 0.0 and torto < 0.0, [otimo, comum, torto])
	est.popularidade = 24.4
	await _servir(1, 0.9)
	_conferir("avisa que vem mais gente", _avisou("mais conhecida"))
	est.popularidade = 40.0
	est.suspeita = 10.0
	var p := _civil()
	p.virar_cliente(0, 0)
	p._caminho.clear()
	p._esperar(2, 0.01)
	await _quadros(4)
	_conferir("quem desiste derruba a fama e levanta suspeita", is_equal_approx(est.popularidade, 35.0) and est.suspeita > 14.5 and p.fase == 0, [est.popularidade, est.suspeita])
	_conferir("e sai reclamando", p._frase in falas.DESISTIU, p._frase)
	est.popularidade = 99.5
	est.agradar(50.0)
	_conferir("para em 100", est.popularidade == 100.0)
	est.agradar(-500.0)
	_conferir("e em 0", est.popularidade == 0.0 and piz.movimento() == 1)
	est.popularidade = 30.0
	est.suspeita = 0.0


func _testar_conversas() -> void:
	# --- no balcao, com uma pergunta a mais ---
	var p := _civil()
	p.virar_cliente(0, 0)
	p._caminho.clear()
	await _quadros(3)
	tela.chance_de_continuar = 1.0
	tela.abrir(p)
	tela._responder("Ah, é?", -1)
	_conferir("a conversa continua, com tres respostas", tela._opcoes.size() == 3 and p.humor == -1 and p.vontade == "", tela._fala)
	tela._responder("Agora sim.", 1)
	_conferir("da para consertar uma resposta torta", p.humor == 0 and p.vontade != "" and tela._opcoes.size() == 1, tela._fala)
	tela.fechar()
	p.sair()
	piz.pedidos.clear()

	# --- na rua ---
	j.position = Vector2(30.5, 21.5) * T
	for q in gente.pessoas():
		q.position = Vector2(60, 27.5) * T
		q._caminho.clear()
		q._pausa = 9999.0
	p = _civil()
	p.position = j.position + Vector2(20, 0)
	await _quadros(5)
	_conferir("da para conversar na rua", _dica() == "E: conversar", _dica())
	await _apertar_e()
	_conferir("abre o papo", tela.visible and tela._na_rua and j.ocupado and tela._opcoes.size() in [2, 3])
	await _quadros(20)
	_conferir("e ele fica parado ouvindo", tela.visible and p.conversando and not p.livre())
	var antes: float = est.popularidade
	tela._responder("Vou aparecer!", 1)
	_conferir("ser simpatico deixa mais conhecida", est.popularidade > antes and tela._opcoes.size() == 1)
	tela._opcoes[0].faz.call()
	await _quadros(5)
	_conferir("nao da para repetir na hora", not tela.visible and not p.conversando and not p.da_para_conversar() and _dica() == "", _dica())
	p._proxima_frase = 0.0
	await _quadros(3)
	_conferir("quem passa perto solta uma frase", p._frase in falas.PASSANDO and p._resta_da_frase > 0.0, p._frase)


func _testar_luz() -> void:
	cena.trocar_de_andar(true)
	var bunker: Node2D = cena.get_node("Bunker")
	var quadro: Node2D = bunker.quadro_de_luz()
	var c: Node2D = bunker.canteiros()[0]
	c.fase = 2
	c.agua = 70.0
	await _quadros(30)
	var antes: float = c.crescimento
	await _quadros(30)
	_conferir("com luz, cresce", c.crescimento > antes + 0.4 and quadro.ligado and bunker.get_node("LuzPlantasA").enabled)
	root.get_node("Relogio").calma = 0.0
	quadro.cai_em = 0.01
	await _quadros(4)
	antes = c.crescimento
	var agua: float = c.agua
	await _quadros(30)
	_conferir("caiu o disjuntor: no escuro nao cresce, e a agua acaba", not quadro.ligado and _avisou("disjuntor") and c.crescimento == antes and c.agua < agua and bunker.no_escuro())
	_conferir("as lampadas apagam", not bunker.get_node("LuzPlantasA").enabled and bunker.get_node("LuzEscada").enabled and cena.get_node("Ambiente").color.is_equal_approx(bunker.COR_NO_ESCURO), cena.get_node("Ambiente").color)
	_conferir("a barra de dicas avisa", "escuro" in cena.get_node("Metas").perigo().get("texto", ""), cena.get_node("Metas").perigo())
	j.position = quadro.global_position + Vector2(0, 30)
	await _quadros(5)
	_conferir("a caixa de luz oferece acender", _dica() == "E: acender as lâmpadas", _dica())
	await _apertar_e()
	_conferir("religou", quadro.ligado and bunker.get_node("LuzPlantasA").enabled and quadro.cai_em > 400.0)
	quadro.gasto = 1230.0
	est.dinheiro_limpo = 100_00
	quadro._cobrar()
	_conferir("a conta vem todo dia", est.dinheiro_limpo == 100_00 - 12_50 and quadro.gasto == 0.0 and est.extrato[0].motivo == "Conta de luz", est.dinheiro_limpo)
	quadro.gasto = 1000.0
	est.dinheiro_limpo = 5_00
	quadro._cobrar()
	await _quadros(3)
	_conferir("sem dinheiro, cortam", quadro.cortada and not quadro.ligado and _dica().begins_with("E: pagar a luz"), _dica())
	await _apertar_e()
	_conferir("e so volta pagando", quadro.cortada and est.dinheiro_limpo == 5_00)
	est.dinheiro_limpo = 50_00
	await _apertar_e()
	_conferir("pagou, acendeu", not quadro.cortada and quadro.ligado and est.dinheiro_limpo == 40_00, est.dinheiro_limpo)
	quadro.gasto = 0.0
	await _quadros(60)
	_conferir("lampada acesa gasta luz", quadro.gasto > 0.4 and quadro.gasto < 0.6, quadro.gasto)
