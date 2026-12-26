extends SceneTree
# Testa a prisao, a fianca, a ligacao, a fuga e o balcao da delegacia. Sem janela.

const T := 32
var falhas := 0
var j: Node2D
var cena: Node2D
var piz: Node2D
var gente: Node2D
var pol: Node
var pri: Node
var est: Node
var rel: Node
var tela: Control
var viagem: Control
var cela: Node2D


func _initialize() -> void:
	seed(4)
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


func _apertar(tecla: Key) -> void:
	for descendo in [true, false]:
		var ev := InputEventKey.new()
		ev.physical_keycode = tecla
		ev.keycode = tecla
		ev.pressed = descendo
		root.push_input(ev)
	await _quadros(3)


func _responder(trecho: String) -> void:
	for i in tela._opcoes.size():
		if trecho in tela._opcoes[i].texto:
			tela._idade_da_fala = 1000.0
			tela._escolher(i)
			tela._usar()
			await _quadros(3)
			return
	_conferir("tem a resposta " + trecho, false, tela._opcoes.map(func(o: Dictionary) -> String: return o.texto))


func _tem_resposta(trecho: String) -> bool:
	return tela._opcoes.any(func(o: Dictionary) -> bool: return trecho in o.texto)


func _esvaziar_a_mochila() -> void:
	for e in est.mochila:
		e.clear()


func _prender(motivo: String, itens := 0) -> void:
	cena._ao_ser_preso(motivo, itens)
	viagem._usar()
	viagem._usar()
	await _quadros(3)


func _rodar() -> void:
	cena = load("res://cenas/cidade.tscn").instantiate()
	root.add_child(cena)
	current_scene = cena
	j = cena.get_node("Jogador")
	piz = cena.get_node("Pizzaria")
	gente = cena.get_node("Gente")
	pol = cena.get_node("Policia")
	pri = cena.get_node("Prisao")
	tela = cena.get_node("Tela/TelaConversa")
	viagem = cena.get_node("Tela/TelaPrisao")
	cela = cena.get_node("Portas/CelaA")
	est = root.get_node("Estado")
	rel = root.get_node("Relogio")
	cena.get_node("Metas").process_mode = Node.PROCESS_MODE_DISABLED
	est.no_esquema = true
	await _quadros(5)
	await _testar_a_prisao()
	await _testar_as_saidas()
	await _testar_o_flagrante()
	await _testar_o_balcao()
	print("FALHAS: %d" % falhas)
	quit(falhas)


func _testar_a_prisao() -> void:
	est.guardar("pacote")
	_conferir("um pacote nao da cadeia", not pol.da_cadeia())
	for i in 3:
		est.guardar("pacote")
	_conferir("quatro dao", pol.da_cadeia())
	est.dinheiro_limpo = 1000_00
	piz.aberta = true
	var guarda: Node2D = gente.policiais()[0]
	j.position = Vector2(30.5, 21.5) * T
	guarda.position = j.position + Vector2(20, 0)
	pol._mandar_parar(guarda)
	pol.quer_revistar.emit(guarda)
	await _quadros(3)
	_conferir("a revista avisa que vai preso", _tem_resposta("vai preso"), tela._opcoes.map(func(o: Dictionary) -> String: return o.texto))
	await _responder("Pode olhar")
	_conferir("comeca a cena da viatura", viagem.visible and j.ocupado and not viagem._na_foto)
	_conferir("levaram os pacotes e a pizzaria fechou", not est.tem("pacote") and not piz.aberta)
	await _apertar(KEY_ESCAPE)
	_conferir("Esc nao pula a prisao", viagem.visible)
	_conferir("depois vem a foto", await _ate(func() -> bool: return viagem._na_foto, 6))
	_conferir("e a delegada fala com ele", await _ate(func() -> bool: return tela.visible and not viagem.visible, 5) and "fiança" in tela._fala, tela._fala)
	_conferir("ele esta na cela, na delegacia", cena.lugar_em(j.position) == "Delegacia" and j.position.distance_to(pri.NA_CELA) < 4.0)
	_conferir("fianca pela quantidade", est.preso.fianca == 120_00 + 4 * 15_00 and est.ficha == 1, est.preso)
	await _responder("esperar aqui")
	_conferir("a grade fica fechada", not cela.aberta and j._dica.text == "E: falar com a delegada", j._dica.text)
	cela.interagir()
	await _quadros(3)
	_conferir("a grade chama a delegada", tela.visible and not cela.aberta)
	await _responder("esperar aqui")
	await _apertar(KEY_C)
	_conferir("sem celular na cela", not cena.get_node("Tela/Celular").visible and not j.ocupado)
	est.energia = 0.0
	await _quadros(5)
	_conferir("com sono, nao aparece em casa", cena.lugar_em(j.position) == "Delegacia")
	est.energia = 80.0
	_conferir("a barra diz como sair", "Preso: faltam" in cena.get_node("Metas").perigo().texto, cena.get_node("Metas").perigo())


func _testar_as_saidas() -> void:
	cela.interagir()
	await _quadros(2)
	await _responder("Pago a fiança")
	_conferir("fianca paga: solto e com a porta aberta", est.preso.is_empty() and cela.aberta and est.dinheiro_limpo == 1000_00 - 180_00, est.dinheiro_limpo)
	Input.action_press("andar_baixo")
	var saiu := await _ate(func() -> bool: return j.position.y > 13.0 * T, 4)
	Input.action_release("andar_baixo")
	_conferir("e consegue sair andando", saiu, j.position / T)
	_conferir("a delegada volta para o balcao", await _ate(func() -> bool: return pri._delegada.position.distance_to(Vector2(49.5, 16.5) * T) < 20.0, 20), pri._delegada.position / T)

	est.dinheiro_limpo = 0
	est.dinheiro_sujo = 0
	await _prender("mentira", 1)
	_conferir("sem dinheiro, nao oferece a fianca", not _tem_resposta("Pago a fiança"))
	_conferir("reincidente paga mais", est.preso.fianca == 120_00 + 15_00 + 60_00, est.preso)
	_conferir("sao tres minutos de verdade", pri.falta() in ["3:00", "2:59", "2:58"], pri.falta())
	_conferir("sem plantacao, sem multa", est.multa == 0)
	await _responder("ligação")
	await _responder("Paulinho 24 Horas")
	_conferir("sem dinheiro sujo, o Paulinho da a dica", "Sem dinheiro sujo" in tela._fala, tela._fala)
	await _responder("Valeu")
	_conferir("uma ligacao so", not _tem_resposta("ligação"))
	await _responder("esperar aqui")
	_conferir("esperar nao pula o tempo", not est.preso.is_empty() and not tela.visible and not cela.aberta, pri.falta())
	_conferir("na cela, nada de novo acontece", not rel.sossegado())
	est.suspeita = 100.0
	await _quadros(10)
	_conferir("nem batida", not pol.em_batida)
	est.suspeita = 10.0
	est.energia = 0.0
	est.preso.ate = rel.minutos + 1.0
	_conferir("cumpriu: solto, e descansou um pouco", await _ate(func() -> bool: return est.preso.is_empty(), 3) and cela.aberta and est.energia >= 39.0, est.energia)

	await _prender("suborno", 1)
	await _responder("ligação")
	await _responder("minha mãe")
	await _responder("Vem, mãe")
	_conferir("a mae paga uma vez", est.preso.is_empty() and est.contadores.get("mae_pagou") == 1)
	await _prender("suborno", 1)
	await _responder("ligação")
	await _responder("minha mãe")
	_conferir("na segunda, nao", "De novo" in tela._fala and not est.preso.is_empty(), tela._fala)
	await _responder("Tá bom")
	await _responder("esperar aqui")

	_esvaziar_a_mochila()
	est.guardar("chave_de_fenda")
	var antes: int = est.preso.fianca
	_conferir("a fuga falha: fianca maior", not pri.forcar_a_grade(0.99) and est.preso.fianca > antes and not cela.aberta, est.preso)
	_conferir("so tenta uma vez", not pri.forcar_a_grade(0.0) and not est.preso.is_empty())
	est.preso.tentou = false
	est.suspeita = 0.0
	_conferir("a fuga da certo, e a suspeita sobe", pri.forcar_a_grade(0.0) and est.preso.is_empty() and cela.aberta and est.suspeita > 25.0, est.suspeita)

	est.dinheiro_sujo = 5000_00
	await _prender("mochila", 5)
	var preco: int = pri.preco_do_ze()
	await _responder("ligação")
	await _responder("Paulinho 24 Horas")
	await _responder("Manda ele vir")
	_conferir("o advogado do Paulinho cobra do sujo", est.preso.is_empty() and est.dinheiro_sujo == 5000_00 - preco, est.dinheiro_sujo)
	await _prender("mochila", 5)
	await _responder("esperar aqui")
	est.preso.ate = rel.minutos + 1.0
	_conferir("esperando, a porta abre sozinha", await _ate(func() -> bool: return est.preso.is_empty(), 3) and cela.aberta)

	# --- salvar preso ---
	var saves: GDScript = load("res://scripts/saves.gd")
	saves.pasta = "user://saves_do_teste_da_prisao"
	await _prender("mochila", 2)
	await _responder("esperar aqui")
	_conferir("salva dentro da cela", saves.gravar(1, cena) and saves.abrir(1))
	cena.get_node("Portas/CelaA").quem_manda = Callable()
	saves.devolver(cena)
	pri.retomar()
	_conferir("e volta para a cela, trancado", not est.preso.is_empty() and not cela.aberta and cela.quem_manda.is_valid() and j.position.distance_to(pri.NA_CELA) < 40.0)
	saves.vaga = 0
	for f in DirAccess.get_files_at(saves.pasta):
		DirAccess.remove_absolute(saves.pasta + "/" + f)
	DirAccess.remove_absolute(saves.pasta)
	pri.soltar("")


func _testar_o_flagrante() -> void:
	est.ficha = 0
	est.dinheiro_limpo = 100_00
	est.dinheiro_sujo = 300_00
	est.guardar("semente")
	var canteiro: Node2D = cena.get_node("Bunker").canteiros()[0]
	canteiro.plantar("semente")
	est.guardar("pacote", est.estante)
	pol.em_batida = true
	cena._ao_ser_pego()
	_conferir("acharam a plantacao: cadeia", viagem.visible and est.preso.motivo == "flagrante")
	_conferir("levam as plantas, a estante e metade do sujo", canteiro.fase == 1 and not est.tem("pacote", est.estante) and est.dinheiro_sujo == 150_00, est.dinheiro_sujo)
	_conferir("a batida acaba e a pizzaria fica lacrada", not pol.em_batida and piz.interditada() and est.suspeita < 25.0)
	_conferir("a fianca e mais cara", est.preso.fianca == 400_00, est.preso.fianca)
	_conferir("a multa leva metade do limpo, e o resto vira divida", est.dinheiro_limpo == 50_00 and est.multa == 250_00, [est.dinheiro_limpo, est.multa])
	viagem._usar()
	viagem._usar()
	await _quadros(3)
	_conferir("a delegada explica a multa", "R$ 300" in tela._fala and "R$ 50" in tela._fala and "R$ 250" in tela._fala, tela._fala)
	await _responder("E agora")
	await _responder("esperar aqui")
	pri.soltar("")

	# De novo: o jogo nao acaba, so fica mais caro
	est.dinheiro_limpo = 0
	pol.em_batida = true
	cena._ao_ser_pego()
	_conferir("na segunda, cadeia de novo, com multa maior", est.preso.motivo == "flagrante" and est.multa == 250_00 + 400_00 and est.preso.fianca == 500_00 and not pol.em_batida, est.multa)
	viagem._usar()
	viagem._usar()
	await _quadros(3)
	_conferir("sem nada no bolso, deve tudo", "deve tudo" in tela._fala, tela._fala)
	await _responder("E agora")
	await _responder("esperar aqui")
	pri.soltar("")

	# Cada pizza paga um pouco, depois do aluguel
	est.divida = 5_00
	est.dinheiro_limpo = 100_00
	var ficou: String = piz.registrar_venda("mucarela", 30_00)
	_conferir("a pizza paga o aluguel e depois a multa", est.divida == 0 and est.multa == 640_00 and est.dinheiro_limpo == 85_00 and "dívida" in ficou and "delegacia ficou com R$ 10,00" in ficou, ficou)
	for quanto: int in [640_00, 0]:
		est.multa = quanto
		est.suspeita = 50.0
		piz._vigiar(10.0)
		_conferir("devendo, a suspeita desce na metade da velocidade" if quanto else "sem dever, desce normal", absf(50.0 - est.suspeita - 0.6 * load("res://scripts/casa.gd").esquecimento() * (0.5 if quanto else 1.0)) < 0.01, est.suspeita)
	est.multa = 640_00


func _testar_o_balcao() -> void:
	_esvaziar_a_mochila()
	est.suspeita = 40.0
	est.dinheiro_limpo = 1000_00
	j.position = Vector2(49.5, 18.4) * T
	await _quadros(5)
	_conferir("a delegada atende no balcao", await _ate(func() -> bool: return j._dica.visible and "delegada" in j._dica.text, 15), j._dica.text)
	await _apertar(KEY_E)
	est.dinheiro_limpo = 40_00
	await _responder("Nada, não")
	await _apertar(KEY_E)
	await _responder("pagar o que eu devo")
	_conferir("paga o que tem, e ela diz quanto falta", est.multa == 600_00 and est.dinheiro_limpo == 0 and "R$ 600,00" in tela._fala, tela._fala)
	await _responder("Obrigado")
	est.dinheiro_limpo = 1600_00
	est.ficha = 1
	await _responder("Nada, não")
	await _apertar(KEY_E)
	await _responder("pagar o que eu devo")
	_conferir("quitou a multa", est.multa == 0 and est.dinheiro_limpo == 1000_00, tela._fala)
	await _responder("Obrigado")
	await _responder("minha ficha")
	_conferir("a ficha diz quantas passagens", "1 passagem" in tela._fala and not "me deve" in tela._fala, tela._fala)
	await _responder("Obrigado")
	await _responder("limpar uma passagem")
	_conferir("limpa a ficha", est.ficha == 0 and est.dinheiro_limpo == 750_00, est.dinheiro_limpo)
	await _responder("Obrigado")
	await _responder("Nada, não")
	est.guardar("coxinha")
	await _apertar(KEY_E)
	await _responder("lanche")
	_conferir("o lanche alivia a suspeita", est.suspeita < 34.0 and not est.tem("coxinha"), est.suspeita)
	await _responder("Bom plantão")
	pri._passar_trote(tela, 0.0)
	_conferir("o trote manda a policia para longe", gente.policiais().all(func(p: Node2D) -> bool: return p.fase != 0), gente.policiais().map(func(p: Node2D) -> int: return p.fase))
	await _responder("amo a lei")
	est.guardar("pacote")
	var antes: float = est.suspeita
	await _quadros(3)
	_conferir("a dica avisa da mochila", "coisa ilegal" in j._dica.text, j._dica.text)
	await _apertar(KEY_E)
	_conferir("com pacote na mochila, a delegada desconfia", est.suspeita > antes + 6.0 and "cheiro" in tela._fala, tela._fala)
	await _apertar(KEY_ESCAPE)
	_conferir("Esc sai da conversa", not tela.visible and not j.ocupado)
