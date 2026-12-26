extends SceneTree
# Testa a chegada do Paulinho, o tutorial, as encomendas, o respeito, a revista na rua, o
# aluguel e a cama. Sem janela.

const T := 32
var falhas := 0
var j: Node2D
var cena: Node2D
var piz: Node2D
var gente: Node2D
var bunker: Node2D
var est: Node
var rel: Node
var metas: Node
var tela: Control
var historia: Node
var encomendas: Node
var policia: Node


func _initialize() -> void:
	seed(11)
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


func _apertar(tecla: int) -> void:
	for apertada in [true, false]:
		var ev := InputEventKey.new()
		ev.physical_keycode = tecla
		ev.keycode = tecla
		ev.pressed = apertada
		Input.parse_input_event(ev)
		await _quadros(3)


func _ir(x: float, y: float) -> void:
	j.position = Vector2(x, y) * T
	await _quadros(4)


func _ate(condicao: Callable, segundos: float) -> bool:
	for i in int(segundos * 60):
		if condicao.call():
			return true
		await physics_frame
	return false


func _dica() -> String:
	return j.get_node("Dica").text if j.get_node("Dica").visible else ""


## A resposta que tem esse trecho.
func _responder(trecho: String) -> void:
	for i in tela._opcoes.size():
		if trecho in tela._opcoes[i].texto:
			tela._escolher(i)
			tela._idade_da_fala = 1000.0
			await _apertar(KEY_E)
			return
	_conferir("achar a resposta " + trecho, false, tela._opcoes)


func _rodar() -> void:
	cena = load("res://cenas/cidade.tscn").instantiate()
	root.add_child(cena)
	j = cena.get_node("Jogador")
	piz = cena.get_node("Pizzaria")
	gente = cena.get_node("Gente")
	bunker = cena.get_node("Bunker")
	metas = cena.get_node("Metas")
	tela = cena.get_node("Tela/TelaConversa")
	historia = cena.get_node("Historia")
	encomendas = cena.get_node("Encomendas")
	policia = cena.get_node("Policia")
	est = root.get_node("Estado")
	rel = root.get_node("Relogio")
	await _quadros(5)
	_testar_textos()
	await _testar_chegada()
	await _testar_tutorial()
	await _testar_encomendas()
	await _testar_revista()
	_testar_aluguel()
	await _testar_cama()
	print("FALHAS: %d" % falhas)
	quit(falhas)


func _testar_textos() -> void:
	var fonte: Font = ThemeDB.fallback_font
	var falas: GDScript = load("res://scripts/falas.gd")
	var tortas := []
	for frase: String in falas.ZE.values() + [falas.REVISTA]:
		var linhas := frase.split("\n")
		for linha in linhas:
			if linhas.size() > 2 or fonte.get_string_size(linha, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x > 566.0:
				tortas.append(linha)
	_conferir("falas do Paulinho e da revista cabem", tortas.is_empty(), tortas)
	tortas = metas.PASSOS.filter(func(p: Dictionary) -> bool: return p.dica.length() > 100).map(func(p: Dictionary) -> String: return p.dica)
	_conferir("dicas dos passos sao curtas", tortas.is_empty(), tortas)


func _testar_chegada() -> void:
	_conferir("comeca honesto: nada plantado, sem semente", not est.no_esquema and est.sementes.all(func(e: Dictionary) -> bool: return e.is_empty()) and bunker.canteiros().all(func(c: Node) -> bool: return c.fase < 2))
	_conferir("a primeira meta e entrar na pizzaria", metas.atual().conta == "entrar" and metas.alvo() == piz.porta_da_frente.position)
	_conferir("ninguem aparece antes disso", historia.ze() == null)
	var alcapao: Node2D = cena.get_node("Alcapao")
	alcapao.interagir()
	await _quadros(3)
	_conferir("o bunker esta trancado antes do Paulinho", alcapao.trancado() and j.position.y < bunker.position.y and "trancado" in alcapao.dica(), alcapao.dica())
	await _ir(19.5, 17.0)
	_conferir("ao entrar, manda esperar um cliente", await _ate(func() -> bool: return metas.atual().conta == "ze", 4) and historia.ze() == null and "cliente" in metas.atual().texto, metas.atual().texto)
	_conferir("e quem vem pela rua e o Paulinho", await _ate(func() -> bool: return historia.ze() != null, 9) and historia.ze().position.x < 3 * T and historia.ze().aparencia() == 12 and historia.ze().fase == 9)
	var ze: Node2D = historia.ze()
	_conferir("e nao conta como morador", gente.pessoas().filter(func(p: Node) -> bool: return not p.suspeito).size() == 11)
	_conferir("ele chega ao balcao e puxa conversa", await _ate(func() -> bool: return tela.visible, 30) and ze.conversando and j.ocupado, ze.position / T)
	_conferir("a meta agora e falar com ele", metas.atual().conta == "ze", metas.atual().texto)
	_conferir("nenhuma dica fala do bunker antes do acordo", not metas.dica() in metas.DICAS_DO_CRIME)
	await _apertar(KEY_ESCAPE)
	tela.fechar()
	_conferir("nao da para fugir da conversa", tela.visible and j.ocupado and not est.no_esquema)
	_conferir("so tem dois jeitos de responder", tela._opcoes.size() == 2, tela._opcoes)
	await _responder("negócio")
	await _responder("cadeia")
	_conferir("ele responde ao medo e segue", "pegarem" in tela._fala and tela._opcoes.size() == 1, tela._fala)
	await _responder("ganho")
	_conferir("no fim, as duas respostas fecham negocio", tela._opcoes.size() == 2 and tela._opcoes.all(func(o: Dictionary) -> bool: return "Fechado" in o.texto), tela._opcoes)
	await _responder("ensina")
	_conferir("fechou: ele entrega uma muda, e so ela", est.no_esquema and est.quantos_tem("muda") == 1 and est.sementes.all(func(e: Dictionary) -> bool: return e.is_empty()) and "muda" in tela._fala, tela._fala)
	await _responder("Bora")
	_conferir("e ele sai", not tela.visible and await _ate(func() -> bool: return historia.ze() == null, 30))


## Cada passo aponta para o lugar certo, e fazer de verdade cumpre o passo.
func _testar_tutorial() -> void:
	var fundos: Node2D = cena.get_node("Portas/PortaDosFundos")
	_conferir("comeca o tutorial", metas.no_tutorial() and metas.atual().conta == "descer" and metas.dica() == "", metas.atual().texto)
	await _ir(19.5, 17.0)
	_conferir("a seta manda para os fundos", metas.alvo() == fundos.position)
	await _ir(15.2, 12.5)
	_conferir("com a chave, o alcapao abre", not cena.get_node("Alcapao").trancado())
	_conferir("depois para o alcapao", metas.alvo() == cena.get_node("Alcapao").position, metas.alvo() / T)
	cena.trocar_de_andar(true)
	await _quadros(110)
	_conferir("desceu: agora e plantar", metas.atual().conta == "plantar" and metas.alvo() == bunker.canteiros()[0].global_position, metas.atual().texto)
	bunker.canteiros()[0].interagir()
	var plantar: Control = cena.get_node("Tela/TelaPlantar")
	await _quadros(3)
	_conferir("a muda e a primeira da lista", plantar.visible and plantar._sementes[plantar.escolhido] == "muda" and plantar._sementes.size() == 6, plantar._sementes)
	await _apertar(KEY_E)
	var planta: Node2D = bunker.canteiros()[0]
	_conferir("a muda ja vem crescida e segue como Prensado", planta.fase == 2 and planta.semente == "semente" and is_equal_approx(planta.tempo_para_crescer() - planta.crescimento, 150.0) and not est.tem("muda"), planta.crescimento)
	bunker.canteiros()[1].interagir()
	_conferir("sem muda, ela sai da lista", plantar._sementes.size() == 5, plantar._sementes)
	plantar.fechar()
	await _quadros(110)
	_conferir("plantou: encher o regador", metas.atual().conta == "encher" and metas.alvo() == bunker.get_node("Tanque").global_position)
	bunker.get_node("Tanque").interagir()
	await _quadros(110)
	_conferir("encheu: regar", metas.atual().conta == "regar" and metas.alvo() == bunker.canteiros()[0].global_position)
	planta.interagir()
	await _quadros(110)
	_conferir("regou: abrir a pizzaria", metas.atual().conta == "abrir")
	rel.minutos = 1440.0 + 11 * 60
	_conferir("de baixo, a seta manda subir", metas.alvo() == bunker.get_node("Escada").global_position)
	cena.trocar_de_andar(false)
	await _ir(19.5, 14.0)
	_conferir("em cima, manda para a caixa", metas.alvo() == cena.get_node("Caixa").position)
	var erros := 0
	for passo: Dictionary in metas.PASSOS:
		metas.pular_ate(passo.conta)
		metas.alvo()
		erros += 0 if metas.atual().conta == passo.conta else 1
	_conferir("todo passo tem a sua vez", erros == 0, erros)
	metas.pular_ate("abrir")
	await _apertar(KEY_P)
	_conferir("um P so avisa", metas.no_tutorial())
	await _apertar(KEY_P)
	_conferir("dois P pulam o tutorial", not metas.no_tutorial() and metas.atual().conta == "pizza", metas.atual().texto)


func _testar_encomendas() -> void:
	metas.process_mode = Node.PROCESS_MODE_DISABLED
	var porta := Vector2i(19, 21)
	for ponto: String in encomendas.PONTOS:
		var c: Vector2i = gente.livre_perto(encomendas.PONTOS[ponto][0])
		_conferir("da para chegar " + ponto, gente.caminho(porta, c).size() > 0 and c.distance_to(encomendas.PONTOS[ponto][0]) < 3, c)
	_conferir("nenhuma antes da primeira venda", not encomendas.tem())
	est.contar("especial")
	await _quadros(3)
	_conferir("depois da primeira venda, vem a primeira", encomendas.tem() and est.encomenda.item == "pacote" and est.encomenda.quantos == 1 and not encomendas.fechada(), est.encomenda)
	_conferir("e paga mais que o balcao", encomendas.pagamento() > est.preco_do_pacote("pacote"), encomendas.pagamento())
	var celular: Control = cena.get_node("Tela/Celular")
	celular.mostrar()
	celular.abrir_em(3)
	await _quadros(3)
	await _apertar(KEY_E)
	_conferir("fecha pelo celular", encomendas.fechada() and encomendas.onde() != Vector2.INF)
	celular.fechar()
	await _quadros(3)
	_conferir("aparece no mapa", cena.get_node("Tela/Minimapa").encomenda == encomendas.onde())
	var fregues: Node2D = encomendas._fregues
	j.position = fregues.position + Vector2(0, 30)
	var bicicleta: Node2D = cena.get_node("Bicicleta")
	bicicleta.largar(fregues.position + Vector2(2000, 0))
	await _quadros(5)
	_conferir("da para falar com o fregues", _dica() == "E: entregar a encomenda", _dica())
	est.dinheiro_sujo = 0
	await _apertar(KEY_E)
	_conferir("de mao vazia, ele espera", encomendas.fechada() and est.dinheiro_sujo == 0)
	est.guardar("pacote")
	for p in gente.policiais():
		p.position = Vector2(70, 12) * T
		p._caminho.clear()
		p._pausa = 9999.0
	var valor: int = encomendas.pagamento()
	est.suspeita = 0.0
	est.respeito = 0
	await _apertar(KEY_E)
	_conferir("a pe, nao entrega", encomendas.tem() and est.tem("pacote") and est.dinheiro_sujo == 0)
	bicicleta.largar(fregues.position + Vector2(60, 0))
	await _apertar(KEY_E)
	_conferir("entregou: dinheiro sujo, respeito e um pouco de suspeita", est.dinheiro_sujo == valor and est.respeito == 3 and not encomendas.tem() and not est.tem("pacote") and est.suspeita > 2.0 and est.suspeita < 3.0, [est.dinheiro_sujo, est.respeito, est.suspeita])
	encomendas.propor()
	encomendas.recusar()
	_conferir("recusar nao custa nada", not encomendas.tem() and est.respeito == 3)
	encomendas.propor()
	encomendas.aceitar()
	rel.minutos += encomendas.PARA_ENTREGAR + 1
	await _quadros(3)
	_conferir("atrasar custa respeito", not encomendas.tem() and est.respeito == 0, est.respeito)
	est.respeito = 0
	_conferir("sem respeito, so o Prensado", encomendas.tipos() == ["pacote"], encomendas.tipos())
	est.respeitar(30)
	_conferir("com respeito, todas, e a rua paga mais", encomendas.tipos().size() == 3 and est.preco_do_pacote("pacote") > Itens.LISTA.pacote.venda and est.nivel_de_respeito() == 2, est.preco_do_pacote("pacote"))
	est.contadores.oferta = 1


## Um policial parado na rua, e ele com pacote na mochila do lado.
func _perto_do_guarda() -> Node2D:
	var guarda: Node2D = gente.policiais()[0]
	guarda.sair()
	guarda.fase = 0
	guarda.sem_conversa = 0.0
	guarda.conversando = false
	guarda._caminho.clear()
	guarda._pausa = 9999.0
	guarda.position = Vector2(30.5, 21.0) * T
	gente.policiais()[1].position = Vector2(70, 12) * T
	policia._atras = null
	policia._folga_da_revista = 0.0
	policia._reparou = 0.0
	est.suspeita = 0.0
	if not est.tem("pacote"):
		est.guardar("pacote")
	await _ir(33.5, 21.0)
	return guarda


func _testar_revista() -> void:
	var guarda := await _perto_do_guarda()
	est.gastar("pacote")
	await _quadros(200)
	_conferir("sem nada ilegal, ninguem repara", not policia.perseguindo())
	guarda = await _perto_do_guarda()
	var um: float = policia.chance_de_parar()
	for i in 4:
		est.guardar("pacote")
	_conferir("quanto mais leva, maior a chance", policia.chance_de_parar() > um + 0.3 and um >= 0.35, [um, policia.chance_de_parar()])
	for i in 4:
		est.gastar("pacote")
	_conferir("com sorte, so olha feio", not policia.olhar(guarda, 0.99) and not policia.perseguindo() and guarda.distraido > 0.0)
	_conferir("sem sorte, manda parar", policia.olhar(guarda, 0.0) and policia.perseguindo() and guarda.fase == 10)
	var onde: Vector2 = j.position
	Input.action_press("andar_direita")
	await _quadros(20)
	Input.action_release("andar_direita")
	_conferir("nao da para fugir", j.position.distance_to(onde) < 2.0, j.position - onde)
	_conferir("e a barra avisa", "Parado" in metas.perigo().get("texto", ""), metas.perigo())
	_conferir("ele chega e revista", await _ate(func() -> bool: return tela.visible, 7) and tela._opcoes.size() >= 2, tela._fala)
	est.respeito = 10
	await _responder("Pode olhar")
	_conferir("deixou olhar: perde tudo", not est.tem("pacote") and est.respeito == 8 and est.suspeita > 8.0 and not policia.perseguindo() and guarda.fase == 0 and not j.ocupado, [est.respeito, est.suspeita])

	guarda = await _perto_do_guarda()
	policia._mandar_parar(guarda)
	_conferir("conversa colou", policia.enganar(guarda, 0.0) and est.tem("pacote"))
	policia._mandar_parar(guarda)
	_conferir("conversa nao colou: preso", not policia.enganar(guarda, 0.99) and not est.tem("pacote") and not est.preso.is_empty())
	cena.get_node("Tela/TelaPrisao").fechar()
	cena.get_node("Prisao").soltar("")
	guarda = await _perto_do_guarda()
	est.guardar("rg_falso")
	policia._mandar_parar(guarda)
	policia.mostrar_rg(guarda)
	_conferir("o RG falso livra uma vez", est.tem("pacote") and not est.tem("rg_falso") and not policia.perseguindo())
	var chance: float = policia.chance_de_enganar()
	var cisma: float = policia.chance_de_parar()
	est.guardar("caixa_pizza")
	_conferir("a caixa de pizza ajuda a enganar", policia.chance_de_enganar() > chance + 0.3)
	_conferir("e com ela eles cismam bem menos", policia.chance_de_parar() < cisma * 0.5, policia.chance_de_parar())
	est.gastar("caixa_pizza")
	while est.gastar("pacote"):
		pass
	await _ir(19.5, 35)
	await _quadros(5)


func _testar_aluguel() -> void:
	est.alugueis = 0
	est.divida = 0
	est.dinheiro_limpo = 1000_00
	historia._ao_virar_o_dia(7)
	_conferir("na vespera, so avisa", est.dinheiro_limpo == 1000_00)
	historia._ao_virar_o_dia(8)
	_conferir("na segunda cobra", est.dinheiro_limpo == 500_00 and est.alugueis == 1 and est.divida == 0, est.dinheiro_limpo)
	_conferir("o proximo e mais caro", historia.aluguel() == 620_00, historia.aluguel())
	est.dinheiro_limpo = 100_00
	historia._ao_virar_o_dia(15)
	_conferir("sem dinheiro, vira divida com juros", est.dinheiro_limpo == 0 and est.divida == 624_00, est.divida)
	est.dinheiro_limpo = 30_00
	piz._descontar_divida(15_00)
	_conferir("a pizza paga a divida aos poucos", est.divida == 609_00 and est.dinheiro_limpo == 15_00, [est.divida, est.dinheiro_limpo])
	est.divida = 0
	var dia: int = rel.dia()
	_conferir("o proximo dia de pagar e uma segunda e vem depois", historia.dia_do_aluguel() > dia and historia.dia_do_aluguel() % 7 == 1, [dia, historia.dia_do_aluguel()])


func _testar_cama() -> void:
	piz.esvaziar()
	if piz.aberta:
		piz.alternar()
	rel.minutos = floorf(rel.minutos / 1440.0) * 1440.0 + 15 * 60
	await _ir(15.5, 40.4)
	_conferir("de dia nao da para dormir", _dica() == "", _dica())
	rel.minutos += 7 * 60
	await _quadros(4)
	_conferir("de noite a cama oferece", _dica() == "E: dormir até de manhã", _dica())
	var c: Node2D = bunker.canteiros()[0]
	c.fase = 2
	c.crescimento = 10.0
	c.agua = 100.0
	c.sede = 0.0
	bunker.quadro_de_luz().ligado = true
	bunker.quadro_de_luz().cortada = false
	var dia: int = rel.dia()
	await _apertar(KEY_E)
	_conferir("acorda as 9h do outro dia", rel.dia() == dia + 1 and rel.texto() == "09:00", rel.texto())
	_conferir("a planta cresceu com a agua que tinha", absf(c.crescimento - 110.0) < 1.0 and c.fase == 2, c.crescimento)
