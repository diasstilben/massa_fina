extends SceneTree
# Testa o comprador, o sono, os assaltos e as armas. Sem janela.

const T := 32
var falhas := 0
var j: Node2D
var cena: Node2D
var piz: Node2D
var gente: Node2D
var est: Node
var rel: Node
var tela: Control
var assaltantes: Node


func _initialize() -> void:
	seed(5)
	_rodar()


func _process(_delta: float) -> bool:
	if Time.get_ticks_msec() > 85000:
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


func _responder(trecho: String) -> void:
	for i in tela._opcoes.size():
		if trecho in tela._opcoes[i].texto:
			tela._idade_da_fala = 1000.0
			tela._escolher(i)
			tela._usar()
			await _quadros(3)
			return
	_conferir("tem a resposta " + trecho, false, tela._opcoes.map(func(o: Dictionary) -> String: return o.texto))


func _rodar() -> void:
	cena = load("res://cenas/cidade.tscn").instantiate()
	root.add_child(cena)
	j = cena.get_node("Jogador")
	piz = cena.get_node("Pizzaria")
	gente = cena.get_node("Gente")
	tela = cena.get_node("Tela/TelaConversa")
	assaltantes = cena.get_node("Assaltantes")
	est = root.get_node("Estado")
	rel = root.get_node("Relogio")
	cena.get_node("Metas").process_mode = Node.PROCESS_MODE_DISABLED
	est.no_esquema = true
	await _quadros(5)
	# Da para rodar uma parte so, com -- comprador, volta, sono ou armas: as duas primeiras demoram
	var partes := OS.get_cmdline_user_args()
	if partes.is_empty() or "comprador" in partes:
		await _testar_comprador()
	if partes.is_empty() or "volta" in partes:
		await _testar_a_volta()
	if partes.is_empty() or "sono" in partes:
		await _testar_sono()
	if partes.is_empty() or "armas" in partes:
		await _testar_armas()
	print("FALHAS: %d" % falhas)
	quit(falhas)


func _comprador() -> Node2D:
	for p in piz.clientes():
		if p.suspeito:
			return p
	return null


func _testar_comprador() -> void:
	rel.minutos = 11 * 60.0
	await _ir(19.5, 13.4)
	piz.alternar()
	piz._proximo_cliente = 9999.0
	_conferir("sem pacote, ele nao vem", not await _ate(func() -> bool: return _comprador() != null, 25))
	est.guardar("pacote", est.estante)
	_conferir("com pacote na estante, ele vem logo", await _ate(func() -> bool: return _comprador() != null, 40))
	_conferir("e chega ao balcao", await _ate(func() -> bool: return _comprador().fase == 2, 30))
	_comprador().sair()
	est.gastar("pacote", est.estante)
	est.guardar("pacote", est.bau)
	_conferir("pacote no bau de casa tambem conta", piz.tem_pacote())
	est.gastar("pacote", est.bau)
	piz.esvaziar()
	piz.aberta = false


func _testar_a_volta() -> void:
	rel.minutos = 11 * 60.0
	await _ir(19.5, 13.4)
	piz.alternar()
	piz._proximo_cliente = 9999.0
	est.guardar("pacote", est.estante)
	est.contadores["especial"] = 10
	for i in 3:
		var veio := await _ate(func() -> bool: return _comprador() != null, 125)
		_conferir("e sempre volta %d" % i, veio)
		if veio:
			_comprador().sair()
	est.gastar("pacote", est.estante)
	piz.esvaziar()


func _testar_sono() -> void:
	est.energia = 100.0
	est.passar_tempo(500.0)
	_conferir("acordado, a energia cai", absf(est.energia - 50.0) < 0.1 and not est.com_sono(), est.energia)
	est.barriga = 100.0
	est.guardar("cafezinho")
	var onde := 0
	for i in est.mochila.size():
		if est.mochila[i].get("item") == "cafezinho":
			onde = i
	est.usar(onde)
	_conferir("cafezinho acorda, ate de barriga cheia", est.energia > 69.0 and not est.tem("cafezinho"), est.energia)
	_conferir("mas nao cabe uma feijoada", est.recusa("feijoada"))
	var cama: Node = cena.get_node("Cama")
	rel.minutos = 15 * 60.0
	_conferir("de dia e descansado, nada de cama", not cama.disponivel())
	est.energia = 20.0
	_conferir("com sono, da para cochilar de dia", cama.disponivel() and "cochilo" in cama.dica(), cama.dica())
	cena._dormir()
	_conferir("o cochilo dura quatro horas", absf(rel.hora() - 19.0) < 0.1 and est.energia > 65.0 and est.energia < 75.0, [rel.texto(), est.energia])
	rel.minutos = 1440.0 + 2 * 60
	est.guardar("pacote")
	await _ir(30.5, 21.0)
	assaltantes._folga = 9999.0
	est.vida = 100.0
	est.energia = 0.0
	await _quadros(3)
	_conferir("sem dormir, apaga na rua e acorda em casa", cena.lugar_em(j.position) == "Casa" and absf(rel.hora() - 11.0) < 0.1 and rel.dia() == 2, [rel.texto(), rel.dia()])
	_conferir("machucado e sem os pacotes", absf(est.vida - 75.0) < 0.2 and not est.tem("pacote") and est.energia > 55.0, [est.vida, est.energia])
	cena.trocar_de_andar(true)
	await _quadros(3)
	est.energia = 0.0
	await _quadros(3)
	_conferir("no bunker tambem", cena.lugar_em(j.position) == "Casa", j.position)


func _afastar_a_policia() -> void:
	for p in gente.policiais():
		p.position = Vector2(70, 12) * T
		p._caminho.clear()
		p._pausa = 9999.0


## Um assaltante a esta distancia, ja anunciado.
func _assaltante(longe: float) -> Node2D:
	_afastar_a_policia()
	await _ir(30.5, 21.0)
	est.energia = 100.0
	est._esvaziar(est.mochila, 6)
	est.guardar("pacote")
	assaltantes.encerrar()
	assaltantes.mandar()
	var l: Node2D = assaltantes._ladrao
	l.position = j.position + Vector2(longe, 0)
	await _quadros(2)
	assaltantes._recarga = 0.0
	return l


func _testar_armas() -> void:
	est.contadores["especial"] = 5
	est.dinheiro_sujo = 0
	_afastar_a_policia()
	await _ir(30.5, 21.0)
	est._esvaziar(est.mochila, 6)
	assaltantes._folga = 0.0
	rel.minutos = 2 * 1440.0 + 21 * 60
	_conferir("sem nada para roubar, ninguem vem", not await _ate(func() -> bool: return assaltantes._vindo(), 50))
	est.guardar("pacote")
	rel.minutos = 2 * 1440.0 + 14 * 60
	_conferir("de dia tambem nao", not await _ate(func() -> bool: return assaltantes._vindo(), 50))
	rel.minutos = 2 * 1440.0 + 21 * 60
	_afastar_a_policia()
	_conferir("de noite, com pacote, vem", await _ate(func() -> bool: return assaltantes._vindo(), 70))
	if assaltantes._vindo():
		var d: Vector2 = (assaltantes._ladrao.position - j.position).abs()
		_conferir("de fora da tela", d.x > 456 or d.y > 256, d)
		_conferir("ele alcanca quem fica parado", await _ate(func() -> bool: return tela.visible, 25), assaltantes._correndo)
		_conferir("e assusta", "chance" in tela._opcoes[-1].texto and tela._opcoes.size() == 2, tela._opcoes)
	est.dinheiro_sujo = 500_00
	await _responder("Leva")
	_conferir("entregou: sem pacote e com menos dinheiro", not est.tem("pacote") and est.dinheiro_sujo == 400_00 and not j.ocupado and not assaltantes._vindo(), est.dinheiro_sujo)

	var l := await _assaltante(200.0)
	_conferir("perto, ele anuncia", assaltantes.assaltando() and "assalto" in cena.get_node("Metas").perigo().get("texto", ""), cena.get_node("Metas").perigo())
	est.guardar("taco")
	_conferir("taco nao alcanca de longe", "Longe" in est.usar(1) and assaltantes.assaltando(), est.resposta)
	var sujo: int = est.dinheiro_sujo
	var respeito: int = est.respeito
	l.position = j.position + Vector2(50, 0)
	_conferir("de perto, o taco espanta", assaltantes.atacar("taco", 0.1) and l.fase == 6 and est.dinheiro_sujo > sujo and est.respeito == respeito + 1 and est.tem("pacote"), est.dinheiro_sujo - sujo)

	l = await _assaltante(200.0)
	est.guardar("spray")
	l.position = j.position + Vector2(80, 0)
	_conferir("spray funciona e acaba", est.usar(1) == "Funcionou!" and not est.tem("spray"), est.resposta)

	l = await _assaltante(200.0)
	est.guardar("tres_oitao")
	est.suspeita = 0.0
	_conferir("tiro para o alto resolve, mas todo mundo ouve", est.usar(1) == "Funcionou!" and est.suspeita >= 24.0, [est.resposta, est.suspeita])

	l = await _assaltante(60.0)
	est.guardar("taco")
	est.guardar("estilingue")
	_conferir("na conversa, mostra a melhor", assaltantes.melhor_arma() == "taco")
	await _ate(func() -> bool: return tela.visible, 5)
	_conferir("com arma, sao tres respostas", tela._opcoes.size() == 3)
	tela.fechar()
	_conferir("nao da para sair sem responder", tela.visible and j.ocupado)
	tela._respondeu = true
	tela.fechar()
	est.vida = 100.0
	assaltantes.mostrar_arma("taco", 0.99)
	_conferir("falhou: apanha e perde os pacotes", est.vida == 75.0 and not est.tem("pacote"), est.vida)

	est.respeito = 0
	_conferir("nome do Paulinho vale pouco para quem ninguem conhece", assaltantes.chance_do_blefe() < 0.15)
	est.respeito = 120
	_conferir("e muito para o dono da rua", assaltantes.chance_do_blefe() > 0.85)

	l = await _assaltante(200.0)
	await _ir(19.5, 17.0)
	_conferir("entrou numa porta: escapou", not assaltantes._vindo() and est.tem("pacote"))
	l = await _assaltante(200.0)
	gente.policiais()[0].position = l.position + Vector2(40, 0)
	await _quadros(2)
	_conferir("ele corre de policial", not assaltantes._vindo())
	assaltantes.encerrar()
	est._esvaziar(est.mochila, 6)
	est.guardar("taco")
	_conferir("sem ameaca, a arma fica guardada", "Ninguém" in est.usar(0) and est.tem("taco"), est.resposta)
	for item: String in Itens.a_venda("arma"):
		_conferir("arma tem funcao: " + item, Itens.LISTA[item].has("acerta") and Itens.LISTA[item].has("alcance") and "acerta" in Itens.efeito(item))
