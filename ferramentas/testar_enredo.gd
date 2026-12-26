extends SceneTree
# Testa a praga, o adubo, a propina, o rival, a Dona Cida e as missoes do Paulinho. Sem janela.

const T := 32
const VISITA := 9
var falhas := 0
var j: Node2D
var cena: Node2D
var piz: Node2D
var gente: Node2D
var bunker: Node2D
var est: Node
var rel: Node
var tela: Control
var metas: Node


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
	metas = cena.get_node("Metas")
	est = root.get_node("Estado")
	rel = root.get_node("Relogio")
	piz._proximo_comprador = 9999.0
	cena.get_node("Assaltantes")._folga = 9999.0
	est.no_esquema = true
	metas.pular_tutorial()
	metas.process_mode = Node.PROCESS_MODE_DISABLED
	await _quadros(5)
	await _testar_plantas()
	await _testar_propina()
	await _testar_rival()
	await _testar_dona_cida()
	await _testar_missoes()
	_testar_textos()
	print("FALHAS: %d" % falhas)
	quit(falhas)


## As mensagens do Paulinho tambem querem a vez: aqui, a praga nao espera.
func _praga_na_vez() -> bool:
	rel.calma = 0.0
	return bunker.com_praga()


func _testar_plantas() -> void:
	bunker._praga_em = 0.5
	rel.calma = 0.0
	var a: Node2D = bunker.canteiros()[0]
	var b: Node2D = bunker.canteiros()[1]
	for c: Node2D in [a, b]:
		c.fase = 2
		c.agua = 100.0
	await _quadros(60)
	_conferir("nas primeiras colheitas nao tem praga", not bunker.com_praga())
	est.contadores["colher"] = 2
	_conferir("depois ela aparece", await _ate(_praga_na_vez, 4) and "Praga" in metas.perigo().texto, metas.perigo())
	var doente: Node2D = a if a.com_praga() else b
	var sadia: Node2D = b if doente == a else a
	var antes: float = doente.crescimento
	var dela: float = sadia.crescimento
	await _quadros(60)
	_conferir("com praga nao cresce, e a outra sim", doente.crescimento == antes and sadia.crescimento > dela + 0.9)
	doente.praga = 119.8
	_conferir("e passa para a vizinha", await _ate(func() -> bool: return sadia.com_praga(), 2))
	cena.trocar_de_andar(true)
	_levar(["chinelo"])
	j.position = doente.global_position + Vector2(0, 30)
	await _quadros(4)
	_conferir("chinelo e a melhor arma", "chinelada" in _dica(), _dica())
	doente.interagir()
	_conferir("uma chinelada resolve", not doente.com_praga() and est.tem("chinelo"))
	_levar([])
	for i in 2:
		sadia.interagir()
	_conferir("na mao, demora", sadia.com_praga() and "2 de 3" in sadia.dica(), sadia.dica())
	sadia.interagir()
	_conferir("mas sai", not sadia.com_praga())
	doente.pegar_praga()
	doente.praga = 299.9
	doente.espalhou = true
	await _quadros(20)
	_conferir("sem cuidar, a planta morre", doente.fase == 1 and not doente.com_praga())
	_levar(["adubo"])
	j.position = sadia.global_position + Vector2(0, 30)
	await _quadros(4)
	_conferir("adubo na planta que ja cresce", "Adubada" in est.usar(0) and sadia.adubado and not est.tem("adubo"), est.resposta)
	antes = sadia.crescimento
	sadia.agua = 100.0
	await _quadros(60)
	_conferir("adubada cresce mais rapido", sadia.crescimento - antes > 1.25, sadia.crescimento - antes)
	_levar(["adubo"])
	_conferir("nao aduba duas vezes", "perto" in est.usar(0) and est.tem("adubo"), est.resposta)
	bunker._praga_em = 9999.0
	for c: Node2D in [a, b]:
		c._esvaziar()
	cena.trocar_de_andar(false)


func _testar_propina() -> void:
	var propina: Node = cena.get_node("Propina")
	est.contadores["especial"] = 5
	est.dinheiro_sujo = 1000_00
	est.suspeita = 30.0
	rel.minutos = 3 * 1440.0 - 1
	rel.avancar(2)
	_conferir("quinta-feira, o Paulinho avisa", rel.dia_da_semana() == "Quinta" and not propina._devida, rel.dia_da_semana())
	rel.minutos = 4 * 1440.0 - 1
	rel.avancar(2)
	_conferir("sexta e dia de cafezinho", propina._devida)
	rel.minutos = 4 * 1440.0 + 12.5 * 60
	await _ir(19.5, 13.4)
	piz.alternar()
	piz._proximo_cliente = 9999.0
	rel.calma = 0.0
	_conferir("o Cabo Nunes vem com a pizzaria aberta", await _ate(func() -> bool: return propina._cabo != null, 3) and propina._cabo.aparencia() == 9)
	await _ate(func() -> bool: return propina._cabo._caminho.is_empty() and propina._cabo.position.x > 20 * T, 40)
	await _falar_com(propina._cabo)
	_conferir("abre a conversa", tela.visible and tela._opcoes.size() == 3 and "R$ 150" in tela._fala, tela._fala)
	await _responder("Açúcar")
	_conferir("pagou: protegido por uma semana", est.protegido() and est.dinheiro_sujo == 850_00 and est.suspeita < 20.0 and not tela.visible, est.dinheiro_sujo)
	_levar(["pacote"])
	var guarda: Node2D = gente.policiais()[0]
	guarda._caminho.clear()
	guarda.fase = 0
	guarda._pausa = 99.0
	await _ir(30.5, 21.0)
	guarda.position = j.position + Vector2(50, 0)
	await _quadros(240)
	_conferir("ninguem revista quem pagou", not cena.get_node("Policia").perseguindo())
	guarda.position = Vector2(70, 12) * T
	est.protegido_ate = 0.0
	_conferir("a proxima e mais cara", propina.preco() == 200_00, propina.preco())
	est.suspeita = 10.0
	propina.chegar()
	propina._esperando = 149.9
	await _quadros(20)
	_conferir("deixar esperando irrita", est.suspeita > 30.0 and propina._cabo == null and not est.protegido(), est.suspeita)
	piz.esvaziar()


func _testar_rival() -> void:
	var rival: Node = cena.get_node("Rival")
	est.contadores["especial"] = 8
	est.respeito = 0
	est.suspeita = 0.0
	var preco: int = est.preco_do_pacote("pacote_gringa")
	rel.minutos = 5 * 1440.0 - 1
	rel.avancar(2)
	_conferir("depois de 8 vendas, aparece o Marreco", est.rival == 40.0, est.rival)
	_conferir("e o preco cai", est.preco_do_pacote("pacote_gringa") < preco and rival.na_espera() > 1.3, [preco, est.preco_do_pacote("pacote_gringa")])
	rel.minutos = 5 * 1440.0 + 15 * 60
	_conferir("de tarde ele esta na praca", await _ate(func() -> bool: return rival.onde() != Vector2.INF, 2) and cena.lugar_em(rival.onde()) == "Praça", rival.onde() / T)
	rel.minutos = 6 * 1440.0 - 1
	rel.avancar(2)
	_conferir("sem vender, ele cresce", est.rival == 49.0, est.rival)
	est.contadores["especial"] = 18
	rel.minutos = 7 * 1440.0 - 1
	rel.avancar(2)
	_conferir("vendendo, ele encolhe", est.rival == 38.0, est.rival)
	rel.minutos = 7 * 1440.0 + 15 * 60
	est.dinheiro_sujo = 600_00
	await _ate(func() -> bool: return rival.onde() != Vector2.INF, 2)
	await _falar_com(rival._ele)
	_conferir("quatro jeitos de resolver", tela.visible and tela._opcoes.size() == 4, tela._fala)
	await _responder("cada um fica")
	_conferir("tregua custa dinheiro", est.rival == 25.0 and est.dinheiro_sujo == 350_00 and rival.onde() == Vector2.INF, [est.rival, est.dinheiro_sujo])
	rel.minutos = 8 * 1440.0 - 1
	rel.avancar(2)
	_conferir("na tregua ele nao cresce", est.rival == 25.0)
	est.vida = 100.0
	rival.assustar(0.99)
	_conferir("ameaca que falha doi", est.vida < 81.0 and est.rival == 35.0, [est.vida, est.rival])
	_levar(["taco"])
	_conferir("com arma e mais facil", rival.chance_de_assustar() > 0.35, rival.chance_de_assustar())
	rival.assustar(0.0)
	_conferir("ameaca que funciona expulsa", est.rival == 0.0 and est.contadores.rival == 1 and est.respeito >= 9, [est.rival, est.respeito])
	rel.minutos = 12 * 1440.0 - 1
	rel.avancar(2)
	_conferir("ele demora para voltar", est.rival == 0.0)
	rel.minutos = 20 * 1440.0 - 1
	rel.avancar(2)
	_conferir("mas um dia volta", est.rival == 30.0, est.rival)
	est.respeito = 20
	est.suspeita = 0.0
	rival.entregar()
	_conferir("dedo-duro resolve e perde respeito", est.rival == 0.0 and est.respeito == 18 and est.suspeita == 10.0, [est.rival, est.respeito, est.suspeita])


func _testar_dona_cida() -> void:
	var cida: Node = cena.get_node("DonaCida")
	var fundos: Node2D = cena.get_node("Portas/PortaDosFundos")
	est.curiosidade = 30.0
	rel.minutos = 20 * 1440.0 + 11 * 60
	# Na chuva ela nao sai
	est.chuva_ate = 0.0
	_conferir("de dia ela fica no portao", await _ate(func() -> bool: return is_instance_valid(cida._ela) and cida._ela.fase == VISITA, 40), [rel.texto(), est.chuva_ate, est.curiosidade, gente.pessoas().filter(func(p: Node2D) -> bool: return p.aparencia() == 14).map(func(p: Node2D) -> Array: return [p.fase, p.position])])
	_levar(["pudim"])
	await _falar_com(cida._ela)
	_conferir("da para levar um agrado", tela.visible and "pudim" in tela._opcoes[0].texto, tela._fala)
	await _responder("agrado")
	await _responder("Bom apetite")
	_conferir("pudim resolve", est.curiosidade < 1.0 and not est.tem("pudim") and not tela.visible, est.curiosidade)
	if fundos.aberta:
		fundos.interagir()
	fundos.interagir()
	await _quadros(120)
	_conferir("fundos abertos dao curiosidade", est.curiosidade > 1.5, est.curiosidade)
	est.curiosidade = 65.0
	# Dia ja trabalhado: a porta fechada nao pesa na suspeita
	cena.get_node("Pizzaria")._aberta_hoje = 999.0
	est.suspeita = 0.0
	rel.calma = 0.0
	await _ir(30.5, 21.0)
	_conferir("curiosa, ela vem espiar", await _ate(func() -> bool: return cida.espiando(), 2) and "Dona Cida" in metas.perigo().texto, metas.perigo())
	cida._ela.position = Vector2(18.5, 18) * T
	cida._ela._caminho.clear()
	cida._ela._paradas.assign([Vector2i(17, 12)])
	_conferir("e se os fundos estao abertos, ela ve", await _ate(func() -> bool: return est.suspeita > 20.0, 20) and est.curiosidade < 45.0, [est.suspeita, est.curiosidade])
	fundos.interagir()
	est.suspeita = 0.0
	cida.espiar()
	cida._ela.position = Vector2(18.5, 18) * T
	cida._ela._caminho.clear()
	cida._ela._paradas.assign([Vector2i(17, 12)])
	_conferir("fechado, ela desiste", await _ate(func() -> bool: return not cida.espiando(), 20) and est.suspeita < 1.0, est.suspeita)
	cida.espiar()
	cida._ela.position = Vector2(18.5, 18) * T
	await _ir(19.5, 13.4)
	_levar(["vassoura"])
	_conferir("vassoura espanta visita", "funcionou" in est.usar(0) and not cida.espiando() and est.tem("vassoura"), est.resposta)
	est.curiosidade = 100.0
	await _quadros(3)
	_conferir("no limite, ela liga para a policia", est.suspeita > 20.0 and est.curiosidade < 50.0, [est.suspeita, est.curiosidade])
	cida._folga = 9999.0


func _testar_missoes() -> void:
	var missoes: Node = cena.get_node("Missoes")
	est.suspeita = 0.0
	est.respeito = 0
	est.dinheiro_sujo = 0
	est.missao = 0
	est.missao_ativa = false
	missoes._folga_ate = 0.0
	rel.calma = 0.0
	_conferir("a historia comeca com o caderninho", await _ate(func() -> bool: return est.missao_ativa, 2) and "caderninho" in missoes.atual().nome and "Missão" in metas.agora().texto, metas.agora())
	await _quadros(3)
	j.position = missoes.onde() + Vector2(0, 16)
	await _quadros(5)
	_conferir("da para pegar na praca", "caderninho" in _dica() and cena.lugar_em(missoes.onde()) == "Praça", _dica())
	missoes._coisa.interagir()
	await _quadros(3)
	_conferir("missao cumprida paga e segue", est.missao == 1 and not est.missao_ativa and est.dinheiro_sujo == 120_00 and est.respeito == 2, [est.missao, est.dinheiro_sujo])
	rel.calma = 0.0
	await _quadros(30)
	_conferir("a outra espera uma folga", not est.missao_ativa)

	missoes._folga_ate = 0.0
	await _ate(func() -> bool: return est.missao_ativa and is_instance_valid(missoes._quem), 2)
	_levar([])
	await _falar_com(missoes._quem)
	_conferir("sem os pacotes, a Madrinha manda voltar", tela._opcoes.size() == 1 and missoes._quem.aparencia() == 16, tela._fala)
	await _responder("volto")
	_levar(["pacote", "pacote", "pacote"])
	await _falar_com(missoes._quem)
	await _responder("Tá na mão")
	await _responder("Tamo junto")
	_conferir("entregou para a Madrinha", est.missao == 2 and not est.tem("pacote") and est.dinheiro_sujo == 470_00, [est.missao, est.dinheiro_sujo])

	missoes._folga_ate = 0.0
	rel.calma = 0.0
	await _ate(func() -> bool: return est.missao_ativa, 2)
	est.rival = 40.0
	est.contar("conversa", 2)
	_conferir("mostra quanto falta", "2 de 4" in missoes.dica(), missoes.dica())
	est.contar("conversa", 2)
	await _quadros(3)
	_conferir("conversar na rua cumpre a terceira", est.missao == 3 and est.rival == 25.0, est.missao)
	est.rival = 0.0

	missoes._folga_ate = 0.0
	est.contadores["especial"] = 60
	rel.calma = 0.0
	rel.minutos = 21 * 1440.0 + 15 * 60
	await _ate(func() -> bool: return est.missao_ativa, 2)
	await _quadros(3)
	_conferir("de dia a pasta nao aparece", not is_instance_valid(missoes._coisa) and missoes.onde() == Vector2.INF)
	rel.minutos = 21 * 1440.0 + 23 * 60
	await _quadros(3)
	j.position = missoes.onde() + Vector2(0, 14)
	await _quadros(5)
	_conferir("de noite esta na delegacia", "pasta" in _dica() and cena.lugar_em(j.position) == "Delegacia" and not gente.bloqueada(j.position), [_dica(), j.position / T])
	missoes._coisa.interagir()
	_conferir("a gaveta e trancada", est.missao == 3)
	_levar(["pe_de_cabra"])
	est.suspeita = 80.0
	missoes._coisa.interagir()
	_conferir("com o pe de cabra, some com a pasta", est.missao == 4 and est.suspeita <= 40.0, est.suspeita)

	for i in 2:
		missoes._folga_ate = 0.0
		rel.calma = 0.0
		var m: Dictionary = missoes.atual()
		rel.minutos = 22 * 1440.0 + (m.das + 1.0) * 60
		await _ate(func() -> bool: return is_instance_valid(missoes._quem) and missoes._quem.fase == VISITA, 2)
		var itens := []
		itens.resize(m.quantos)
		itens.fill(m.item)
		_levar(itens)
		missoes._quem.position = missoes.onde()
		missoes._quem.parar()
		await _falar_com(missoes._quem)
		await _responder("Tá na mão")
		await _responder("Tamo junto")
	_conferir("a historia vai ate a sociedade", est.missao == 6 and est.contadores.has("socio") and missoes.atual().is_empty(), est.missao)
	_conferir("socio vende mais caro", est.preco_do_pacote("pacote_gringa") >= 240_00, est.preco_do_pacote("pacote_gringa"))
	await _quadros(30)
	_conferir("e depois dela, nada quebra", not est.missao_ativa)


## As falas da historia cabem no balao, e as respostas, na linha.
func _testar_textos() -> void:
	var fonte := ThemeDB.fallback_font
	var tortas := []
	for m: Dictionary in load("res://scripts/missoes.gd").LISTA:
		for qual: String in ["chega", "falta", "recebe"]:
			if m.has(qual) and fonte.get_multiline_string_size(m[qual], HORIZONTAL_ALIGNMENT_LEFT, 568, 15).y > 48:
				tortas.append(m[qual])
		if fonte.get_multiline_string_size(m.dica + " (4 de 4)", HORIZONTAL_ALIGNMENT_LEFT, 300, 11).y > 34:
			tortas.append(m.dica)
	_conferir("textos das missoes cabem", tortas.is_empty(), tortas)
	_conferir("todo mundo tem nome e desenho", load("res://scripts/falas.gd").NOMES.size() * 128 == load("res://arte/gente.png").get_width())
