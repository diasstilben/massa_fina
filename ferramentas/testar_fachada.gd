extends SceneTree
# Testa a fachada: entregas por telefone, sabores novos e fregueses. Sem janela.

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
var ent: Node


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
	ent = cena.get_node("Entregas")
	est = root.get_node("Estado")
	rel = root.get_node("Relogio")
	piz._proximo_comprador = 9999.0
	for n: String in ["Assaltantes", "DonaCida", "Missoes", "Propina", "Rival", "Metas", "Encomendas", "Historia", "Policia"]:
		cena.get_node(n).process_mode = Node.PROCESS_MODE_DISABLED
	est.no_esquema = true
	load("res://scripts/metas.gd").pular_tutorial()
	rel.minutos = 12 * 60.0
	await _quadros(5)
	await _testar_sabores()
	await _testar_telefone()
	await _testar_borda()
	await _testar_delegacia()
	await _testar_fregueses()
	print("FALHAS: %d" % falhas)
	quit(falhas)


func _testar_sabores() -> void:
	_conferir("comeca com dois sabores", piz.cardapio() == ["mucarela", "calabresa"], piz.cardapio())
	_conferir("ingrediente do futuro nao aparece", not piz.ja_usa("goiabada") and piz.ja_usa("presunto"))
	for i in 5:
		piz.registrar_venda("mucarela", 24_00)
	_conferir("com 5 pizzas, vem a portuguesa", "portuguesa" in piz.cardapio() and not "frango" in piz.cardapio())
	est.contadores.pizza = 89
	est.curiosidade = 20.0
	piz.registrar_venda("verde", 38_00)
	_conferir("com 90, sabe todos", piz.cardapio().size() == 7 and piz.ja_usa("rucula"))
	_conferir("a verde disfarca o cheiro", is_equal_approx(est.curiosidade, 16.0), est.curiosidade)
	for s: String in piz.CARDAPIO:
		for i: String in piz.CARDAPIO[s].leva:
			_conferir("existe " + i, load("res://scripts/itens.gd").LISTA.has(i)) if not load("res://scripts/itens.gd").LISTA.has(i) else null
	_conferir("todos cabem na folha", load("res://arte/pizzas.png").get_width() == 9 * 32)


func _testar_telefone() -> void:
	piz.aberta = true
	piz._proximo_cliente = 9999.0
	rel.calma = 0.0
	ent._pausa = 0.05
	_conferir("o telefone toca", await _ate(ent.tocando, 3))
	await _ir(18.6, 13.6)
	_conferir("e da para atender", _dica() == "E: atender o telefone", _dica())
	ent._pausa = 0.0
	seed(8)
	ent.atender(20)
	await _quadros(3)
	_conferir("abre a ligacao", tela.visible and tela.no_telefone and "na casa da Kelly" in tela._fala, tela._fala)
	var recusou: Node2D = ent._quem
	await _responder("Hoje não")
	_conferir("recusar nao custa nada", not tela.visible and est.entrega.is_empty() and piz.pedidos.is_empty() and recusou.fase == 0)
	ent.atender(20)
	await _quadros(3)
	var sabor: String = _ligacao_sem_borda()
	await _quadros(3)
	_conferir("aceitou: vai para a fila da cozinha", est.entrega.sabor == piz.pedidos[0] and ent.onde() != Vector2.INF, sabor)
	j.carregando = est.entrega.sabor
	await _quadros(3)
	_conferir("a pizza na mao disfarca", load("res://scripts/policia.gd").disfarcado() and piz.alguem_espera(est.entrega.sabor))
	var antes: int = est.dinheiro_limpo
	var preco: int = piz.preco_de(est.entrega.sabor)
	var quem: Node2D = ent._quem
	piz.pedidos.clear()
	j.position = quem.position + Vector2(0, 26)
	await _quadros(4)
	_conferir("a dica na porta", _dica() == "E: entregar a pizza", _dica())
	cena.get_node("Bicicleta").largar(quem.position + Vector2(2000, 0))
	quem.interagir()
	await _quadros(3)
	_conferir("a pe, ninguem recebe", j.carregando != "" and not est.entrega.is_empty())
	cena.get_node("Bicicleta").largar(quem.position + Vector2(60, 0))
	quem.interagir()
	await _quadros(3)
	_conferir("paga a pizza, a taxa e a gorjeta", est.dinheiro_limpo > antes + preco + 6_00 and j.carregando == "" and est.contadores.entrega == 1, est.dinheiro_limpo - antes)
	_conferir("e volta a passear", quem.fase == 0 and est.entrega.is_empty() and est.fregueses[20] == 2, quem.fase)
	ent.atender(21)
	await _quadros(3)
	_ligacao_sem_borda()
	await _quadros(3)
	var fama: float = est.popularidade
	rel.minutos += 300.0
	await _quadros(3)
	_conferir("passou da hora: perde fama", est.entrega.is_empty() and piz.pedidos.is_empty() and est.popularidade < fama and est.fregueses[21] == -2)


func _ligacao_sem_borda() -> String:
	for i in tela._opcoes.size():
		if "Só a pizza" in tela._opcoes[i].texto or "Anotado" in tela._opcoes[i].texto:
			tela._idade_da_fala = 1000.0
			tela._escolher(i)
			tela._usar()
			return tela._fala
	return ""


func _testar_borda() -> void:
	est.guardar("pacote")
	for i in 40:
		ent.atender(22)
		await _quadros(1)
		if tela._opcoes.size() == 3:
			break
		tela._opcoes.back().faz.call()
		await _quadros(1)
	_conferir("tem quem peca a borda caprichada", tela._opcoes.size() == 3 and "borda" in tela._fala, tela._fala)
	await _responder("Entendi")
	var sujo: int = est.dinheiro_sujo
	j.carregando = est.entrega.sabor
	cena.get_node("Bicicleta").largar(ent._quem.position)
	ent.entregar(ent._quem)
	_conferir("a borda paga em dinheiro sujo", est.dinheiro_sujo >= sujo + 60_00 and not est.tem("pacote"), est.dinheiro_sujo - sujo)


func _testar_delegacia() -> void:
	est.guardar("pacote")
	est.suspeita = 50.0
	ent.atender(10)
	await _quadros(3)
	_conferir("a delegacia nunca pede borda", tela._opcoes.size() == 2 and "delegacia" in tela._fala, tela._fala)
	await _responder("Sim, senhor")
	est.gastar("pacote")
	j.carregando = est.entrega.sabor
	var quem: Node2D = ent._quem
	cena.get_node("Bicicleta").largar(quem.position)
	ent.entregar(quem)
	await _quadros(2)
	_conferir("policia de barriga cheia desconfia menos", est.suspeita < 45.0 and quem.fase == 6, [est.suspeita, quem.fase])


func _testar_fregueses() -> void:
	var fr: GDScript = load("res://scripts/fregues.gd")
	est.fregueses = {}
	_conferir("ninguem conhecido no comeco", fr.nivel(2) == 0 and fr.pontos(2) == 0)
	fr.lembrar(2, 3)
	_conferir("vira fregues com 4 pontos", fr.lembrar(2, 1) == 1 and fr.nivel(2) == 1)
	fr.lembrar(2, 8)
	_conferir("e amigo com 12", fr.nivel(2) == 2)
	_conferir("policial nao entra na conta", fr.lembrar(9, 5) == 0 and not est.fregueses.has(9))
	tela.chance_de_lembrar = 1.0
	# O amigo no balcao
	var c: Node2D = await _no_balcao(2)
	est.curiosidade = 0.0
	c.interagir()
	await _quadros(2)
	if "ouvi uma coisa" in tela._fala:
		await _responder("Valeu")
	_conferir("fregues pede o de sempre", c.vontade == fr.de_sempre(2) and c.humor == 1 and tela._opcoes.size() == 1, [c.vontade, tela._fala])
	tela.fechar()
	c.sair()
	# O bravo
	est.fregueses[1] = -3
	est.dinheiro_limpo = 100_00
	c = await _no_balcao(1)
	c.interagir()
	await _quadros(2)
	_conferir("o bravo cobra", tela._opcoes.size() == 3, tela._fala)
	await _responder("na faixa")
	_conferir("a bebida faz as pazes", est.fregueses[1] == 0 and est.dinheiro_limpo == 94_00 and c.humor == 1)
	tela.fechar()
	c.paciencia = 0.0
	await _quadros(3)
	_conferir("nao foi servido: lembra disso", est.fregueses[1] == -3, est.fregueses[1])


func _no_balcao(aparencia: int) -> Node2D:
	for p in piz.clientes():
		p.sair()
	var c: Node2D = piz.chamar_cliente()
	c._aparencia = aparencia
	c.policial = false
	c.position = Vector2(18.5, 15.5) * T
	c._caminho.clear()
	c._esperar(2, 60.0)
	await _ir(18.5, 13.5)
	return c
