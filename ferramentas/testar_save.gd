extends SceneTree
# Testa os jogos salvos, o menu do Esc e as mensagens que nao batiam com o jogo. Sem janela.
# Usa uma pasta so dele: nunca mexe nos jogos de verdade.

const T := 32
const PASTA := "user://saves_de_teste"
var falhas := 0
var j: Node2D
var cena: Node2D
var piz: Node2D
var est: Node
var rel: Node
var saves: GDScript


func _initialize() -> void:
	seed(5)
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


func _apertar(tecla: Key) -> void:
	for descendo in [true, false]:
		var ev := InputEventKey.new()
		ev.physical_keycode = tecla
		ev.keycode = tecla
		ev.pressed = descendo
		root.push_input(ev)
	for i in 3:
		await process_frame


func _abrir_cidade() -> void:
	if current_scene:
		current_scene.free()
	cena = load("res://cenas/cidade.tscn").instantiate()
	root.add_child(cena)
	current_scene = cena
	_achar()
	await _quadros(3)


func _achar() -> void:
	cena = current_scene
	j = cena.get_node("Jogador")
	piz = cena.get_node("Pizzaria")


func _avisos() -> String:
	return " | ".join(cena.get_node("Tela/Avisos")._cartoes.map(func(c: Dictionary) -> String: return c.texto))


func _limpar_pasta() -> void:
	if DirAccess.dir_exists_absolute(PASTA):
		for f in DirAccess.get_files_at(PASTA):
			DirAccess.remove_absolute(PASTA + "/" + f)


func _rodar() -> void:
	await process_frame
	est = root.get_node("Estado")
	rel = root.get_node("Relogio")
	saves = load("res://scripts/saves.gd")
	saves.pasta = PASTA
	_limpar_pasta()
	await _testar_ida_e_volta()
	await _testar_arquivos()
	await _testar_menu()
	await _testar_excluir()
	await _testar_mensagens()
	_limpar_pasta()
	DirAccess.remove_absolute(PASTA)
	print("FALHAS: %d" % falhas)
	quit(falhas)


## So no jogo novo: quatro cenas, com o jogo parado.
func _testar_abertura() -> void:
	var abre: Control = cena.get_node("Tela/TelaAbertura")
	var hora: float = rel.minutos
	await _quadros(30)
	_conferir("jogo novo comeca com a abertura, e o relogio espera", abre.visible and paused and j.ocupado and rel.minutos == hora)
	var fonte: Font = ThemeDB.fallback_font
	var grandes := []
	var cenas := 0
	while abre.visible and cenas < 9:
		cenas += 1
		for linha: String in abre.texto().split("\n"):
			if fonte.get_string_size(linha, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x > 860.0:
				grandes.append(linha)
		if cenas == 3:
			_conferir("as contas sao as de verdade", "R$ 450 " in abre.texto() and "R$ 100." in abre.texto(), abre.texto())
		await _apertar(KEY_E)
		_conferir("o primeiro E termina de escrever a cena %d" % cenas, abre.visible and abre._escreveu_tudo())
		await _apertar(KEY_E)
	_conferir("sao quatro cenas, e os textos cabem", cenas == 4 and grandes.is_empty(), [cenas, grandes])
	_conferir("acabou: o jogo anda", not paused and not j.ocupado)
	await _quadros(5)
	_conferir("e o relogio tambem", rel.minutos > hora)
	abre.passar()
	await _apertar(KEY_ESCAPE)
	_conferir("Esc pula a abertura toda, sem abrir a pausa", not abre.visible and not paused and not cena.get_node("Tela/TelaPausa").visible)


func _testar_ida_e_volta() -> void:
	_conferir("sem jogo salvo, nada para continuar", not saves.abrir(1) and saves.resumos() == [{}, {}, {}])
	saves.novo(1)
	await _abrir_cidade()
	_conferir("jogo novo ja guarda o comeco", not saves.ler(1).is_empty() and saves.ler(2).is_empty())
	await _testar_abertura()
	est.entrar_no_esquema()
	est.dinheiro_limpo = 1234_56
	est.dinheiro_sujo = 789_00
	est.barriga = 41.0
	est.guardar("chave_de_fenda")
	est.guardar("folha")
	est.fregueses[4] = 7
	est.contadores.pizza = 12
	rel.minutos = rel.INICIO + 3 * 1440.0 + 200.0
	var bunker: Node2D = cena.get_node("Bunker")
	var c: Node2D = bunker.canteiros()[0]
	est.guardar("semente")
	c.plantar("semente")
	c.crescimento = 0.4
	bunker.lavadora().valor = 55_00
	bunker.lavadora().resta = 30.0
	bunker.quadro_de_luz().gasto = 21.5
	cena.trocar_de_andar(true)
	await _quadros(3)
	var antes: Dictionary = est.para_salvar().duplicate(true)
	var onde: Vector2 = j.position
	var minutos: float = rel.minutos
	_conferir("salva", saves.gravar(1, cena))
	est.dinheiro_limpo = 1
	est.mochila[0].clear()
	est.fregueses.clear()
	_conferir("abre", saves.abrir(1))
	var iguais := true
	for nome: String in antes:
		if var_to_str(est.get(nome)) != var_to_str(antes[nome]):
			iguais = false
			print("  diferente: ", nome, " ", est.get(nome), " x ", antes[nome])
	_conferir("tudo do Estado volta igual", iguais and antes.size() > 20, antes.size())
	_conferir("a hora volta", rel.minutos == minutos)
	await _abrir_cidade()
	bunker = cena.get_node("Bunker")
	_conferir("volta para o mesmo lugar, no bunker", j.position.distance_to(onde) < 4.0 and cena.get_node("Ambiente").no_bunker, j.position)
	_conferir("a planta continua crescendo", bunker.canteiros()[0].semente == "semente" and bunker.canteiros()[0].crescimento >= 0.4, bunker.canteiros()[0].crescimento)
	_conferir("a lavadora continua lavando", bunker.lavadora().valor == 55_00 and bunker.lavadora().resta > 25.0, bunker.lavadora().resta)
	_conferir("a conta de luz continua", bunker.quadro_de_luz().gasto >= 21.5)
	est.dinheiro_limpo += 1
	est.mochila[0].clear()
	_conferir("as listas voltam sem ligacao com o arquivo", saves.ler(1).estado.dinheiro_limpo == 1234_56 and not saves.ler(1).estado.mochila[0].is_empty())
	cena.trocar_de_andar(false)

	# --- no meio de uma entrega e de uma encomenda ---
	var entregas: Node = cena.get_node("Entregas")
	entregas._chamar_a_porta(4)
	entregas._aceitar(4, "mucarela", "")
	var encomendas: Node = cena.get_node("Encomendas")
	encomendas.propor()
	encomendas.aceitar()
	await _quadros(2)
	_conferir("com entrega e encomenda", est.entrega and encomendas.fechada() and piz.pedidos == ["mucarela"], [est.entrega, est.encomenda])
	saves.gravar(2, cena)
	saves.abrir(2)
	await _abrir_cidade()
	entregas = cena.get_node("Entregas")
	encomendas = cena.get_node("Encomendas")
	_conferir("a entrega volta: a pizza na lista e o fregues na porta", piz.pedidos == ["mucarela"] and is_instance_valid(entregas._quem) and entregas._quem.dica_da_visita == "E: entregar a pizza", piz.pedidos)
	_conferir("a encomenda volta com quem recebe", encomendas.fechada() and encomendas.onde() != Vector2.ZERO, encomendas.onde())
	piz.esvaziar()
	_conferir("esvaziar a pizzaria nao apaga a entrega", piz.pedidos == ["mucarela"], piz.pedidos)
	j.ingredientes = "mucarela"
	piz.pedidos.clear()
	piz.acertar_pedidos("mucarela")
	_conferir("o que ja esta na mao nao volta para a lista", piz.pedidos.is_empty())
	j.ingredientes = ""
	piz.acertar_pedidos("mucarela")
	_conferir("perdeu, volta para a lista", piz.pedidos == ["mucarela"])
	entregas._encerrar()
	_conferir("encerrou, sai da lista", piz.pedidos.is_empty())


func _testar_arquivos() -> void:
	est.dinheiro_limpo = 77_00
	saves.gravar(3, cena)
	est.dinheiro_limpo = 88_00
	saves.gravar(3, cena)
	_conferir("os espacos nao se misturam", saves.ler(3).resumo.limpo == 88_00 and saves.ler(1).resumo.limpo == 1234_56)
	var f := FileAccess.open(saves.arquivo(3), FileAccess.READ_WRITE)
	f.seek(200)
	f.store_string("estragado")
	f.close()
	_conferir("arquivo estragado: vale o save anterior", saves.ler(3).resumo.limpo == 77_00)
	f = FileAccess.open(saves.arquivo(3), FileAccess.WRITE)
	f.close()
	_conferir("arquivo vazio tambem", saves.ler(3).resumo.limpo == 77_00)
	DirAccess.remove_absolute(saves.arquivo(3) + ".antes")
	_conferir("sem nenhum inteiro, o espaco fica vazio", saves.ler(3).is_empty() and not saves.abrir(3))
	saves._cena = {}


func _testar_menu() -> void:
	saves.novo(1)
	await _abrir_cidade()
	cena.get_node("Tela/TelaAbertura").fechar()
	var tela: Control = cena.get_node("Tela/TelaPausa")
	await _apertar(KEY_ESCAPE)
	_conferir("Esc para o jogo", tela.visible and paused)
	var minutos: float = rel.minutos
	await _quadros(30)
	_conferir("o relogio para junto", rel.minutos == minutos)
	await _apertar(KEY_S)
	await _apertar(KEY_E)
	_conferir("Salvar abre no espaco de agora", tela.linhas().size() == 4 and tela.escolhido == 0 and tela.recado == "", tela.linhas())
	est.dinheiro_limpo = 321_00
	await _apertar(KEY_E)
	_conferir("salvou de verdade", saves.ler(1).resumo.limpo == 321_00 and "Salvo no espaço 1" in tela.recado, tela.recado)
	await _apertar(KEY_S)
	var do_dois: int = saves.ler(2).resumo.limpo
	await _apertar(KEY_E)
	_conferir("em cima de outro jogo, pergunta antes", saves.ler(2).resumo.limpo == do_dois and "de novo" in tela.recado, tela.recado)
	await _apertar(KEY_E)
	_conferir("na segunda, salva por cima", saves.ler(2).resumo.limpo == 321_00 and saves.vaga == 1)
	await _apertar(KEY_ESCAPE)
	_conferir("Esc volta uma pagina", tela.visible and tela.linhas()[0][0] == "Voltar ao jogo")
	await _apertar(KEY_ESCAPE)
	_conferir("e depois volta ao jogo", not tela.visible and not paused and not j.ocupado)
	cena.get_node("Policia").em_batida = true
	await _apertar(KEY_ESCAPE)
	tela._fazer(1)
	_conferir("na batida nao salva, e diz por que", "batida" in tela.recado and tela.linhas()[0][0] == "Voltar ao jogo", tela.recado)
	tela.fechar()
	cena.get_node("Policia").em_batida = false
	est.dinheiro_limpo = 500_00
	rel.minutos = rel.INICIO + 14 * 60.0
	est.energia = 20.0
	cena._dormir()
	_conferir("dormir salva e avisa", saves.ler(1).resumo.limpo == est.dinheiro_limpo and "Jogo salvo" in _avisos(), _avisos())
	est.dinheiro_limpo = 600_00
	cena.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	_conferir("fechar a janela salva", saves.ler(1).resumo.limpo == 600_00)
	await _apertar(KEY_ESCAPE)
	tela._fazer(3)
	for i in 30:
		if current_scene and current_scene.name == "Inicio":
			break
		await process_frame
	await _quadros(3)
	var inicio: Control = current_scene
	_conferir("volta para a tela inicial, sem ficar parado", inicio.name == "Inicio" and not paused)
	_conferir("o cursor ja esta em Continuar", inicio.escolhido == 1 and not inicio._apagada(1))
	await _apertar(KEY_E)
	_conferir("continua do mais novo", inicio.escolhido == 0 and inicio.linhas()[2][0] == "Espaço vazio", inicio.linhas())
	inicio._escolher(2)
	inicio._usar()
	_conferir("espaco vazio nao continua", inicio._saindo < 0.0 and "vazio" in inicio.recado)
	await _apertar(KEY_ESCAPE)
	inicio._escolher(0)
	inicio._usar()
	_conferir("novo jogo comeca no espaco vazio", inicio.escolhido == 2)
	inicio._escolher(0)
	inicio._usar()
	_conferir("em cima de um jogo, pergunta", inicio._saindo < 0.0 and "apagar" in inicio.recado, inicio.recado)
	await _apertar(KEY_ESCAPE)
	inicio._fazer(1)
	inicio._usar()
	for i in 240:
		if current_scene and current_scene.name == "Cidade":
			break
		await physics_frame
	await _quadros(3)
	_achar()
	_conferir("continuar abre a cidade com o dinheiro", not cena.get_node("Tela/TelaAbertura").visible and not paused and current_scene.name == "Cidade" and est.dinheiro_limpo == 600_00 and saves.vaga == 1, est.dinheiro_limpo)


func _clicar(tela: Control, linha: int, botao: MouseButton) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = botao
	ev.pressed = true
	ev.position = tela._linha(linha).get_center()
	if tela.has_method("_origem"):
		ev.position = ev.position * tela._escala() + tela._origem()
	tela._gui_input(ev)


## O recado e as teclas cabem na largura da caixa?
func _cabe(tela: Control) -> bool:
	var total := -10.0
	for t: Array in tela._teclas_da_pagina():
		total += maxf(15.0, tela._largura(t[0], 10) + 9.0) + 5.0 + tela._largura(t[1], 11) + (10.0 if t[1] else 0.0)
	return total <= tela._caixa().size.x - 8.0 and tela._largura(tela.recado, 13) + 24.0 <= tela._caixa().size.x + 24.0


func _testar_excluir() -> void:
	# --- no menu do Esc, jogando no espaco 1 ---
	saves.gravar(1, cena)
	for i in 2:
		saves.gravar(2, cena)
		saves.gravar(3, cena)
	_conferir("o espaco tem o save e o anterior", FileAccess.file_exists(saves.arquivo(2)) and FileAccess.file_exists(saves.arquivo(2) + ".antes"))
	var tela: Control = cena.get_node("Tela/TelaPausa")
	await _apertar(KEY_ESCAPE)
	await _apertar(KEY_Q)
	_conferir("Q fora da lista de jogos nao faz nada", tela.recado == "" and tela._excluindo == -1)
	tela._fazer(1)
	for i in 2:
		await _apertar(KEY_Q)
	_conferir("o jogo de agora nao da para excluir", not saves.ler(1).is_empty() and "jogando nesse" in tela.recado and _cabe(tela), tela.recado)
	await _apertar(KEY_S)
	await _apertar(KEY_Q)
	_conferir("Q pergunta antes", not saves.ler(2).is_empty() and "Q de novo" in tela.recado and _cabe(tela), tela.recado)
	await _apertar(KEY_S)
	await _apertar(KEY_W)
	await _apertar(KEY_Q)
	_conferir("mudar de linha desiste", not saves.ler(2).is_empty())
	est.dinheiro_limpo = 4321_00
	await _apertar(KEY_E)
	_conferir("Q e depois E nao salva por cima sem perguntar", saves.ler(2).resumo.limpo != 4321_00, tela.recado)
	await _apertar(KEY_Q)
	_conferir("E e depois Q nao exclui sem perguntar", not saves.ler(2).is_empty(), tela.recado)
	await _apertar(KEY_Q)
	_conferir("na segunda, exclui, e o save anterior nao volta", saves.ler(2).is_empty() and not saves.abrir(2) and tela.linhas()[1][0] == "Espaço vazio" and "excluído" in tela.recado, tela.recado)
	_conferir("nao sobra arquivo, e os outros espacos ficam", Array(DirAccess.get_files_at(PASTA)).all(func(f: String) -> bool: return not f.begins_with("jogo_2")) and not saves.ler(1).is_empty() and not saves.ler(3).is_empty(), DirAccess.get_files_at(PASTA))
	await _apertar(KEY_Q)
	_conferir("espaco vazio nao tem o que excluir", "vazio" in tela.recado)
	_clicar(tela, 2, MOUSE_BUTTON_LEFT)
	_conferir("clicar em outro jogo pergunta", saves.ler(3).resumo.limpo != 4321_00)
	_clicar(tela, 2, MOUSE_BUTTON_LEFT)
	_conferir("clicar de novo confirma", saves.ler(3).resumo.limpo == 4321_00, tela.recado)
	tela._voltar()
	tela.fechar()

	# --- na tela inicial ---
	current_scene.free()
	var inicio: Control = load("res://cenas/inicio.tscn").instantiate()
	root.add_child(inicio)
	current_scene = inicio
	await _quadros(3)
	inicio._fazer(1)
	inicio._escolher(0)
	_conferir("as teclas cabem com o Q", ["Q", "excluir"] in inicio._teclas_da_pagina() and _cabe(inicio))
	_clicar(inicio, 0, MOUSE_BUTTON_RIGHT)
	_conferir("botao direito pergunta", not saves.ler(1).is_empty() and "Q de novo" in inicio.recado and _cabe(inicio), inicio.recado)
	_clicar(inicio, 0, MOUSE_BUTTON_RIGHT)
	_conferir("e exclui, mesmo o ultimo que jogou", saves.ler(1).is_empty() and inicio._pagina == 2 and inicio._saindo < 0.0)
	inicio._escolher(2)
	for i in 2:
		await _apertar(KEY_Q)
	_conferir("sem nenhum jogo, volta para o menu, com Continuar apagado", saves.resumos() == [{}, {}, {}] and inicio._pagina == 0 and inicio.escolhido == 0 and inicio._apagada(1), inicio.recado)
	await _abrir_cidade()


## O que a tela diz precisa ser o que acontece.
func _testar_mensagens() -> void:
	saves.vaga = 0
	est.recomecar()
	rel.minutos = rel.INICIO
	await _abrir_cidade()
	est.no_esquema = true
	var ligados: int = rel.novo_dia.get_connections().size()
	await _abrir_cidade()
	_conferir("recomecar nao deixa nada ligado em dobro", rel.novo_dia.get_connections().size() == ligados, ligados)
	est.no_esquema = true

	var avisos: Control = cena.get_node("Tela/Avisos")
	avisos._cartoes.clear()
	for i in 5:
		avisos.avisar("calmo %d" % i, 5.0)
	avisos.avisar("PERIGO", 5.0, "", "ruim")
	_conferir("perigo passa na frente da fila", avisos._cartoes[2].texto == "PERIGO", _avisos())
	for i in 20:
		avisos._process(0.5)
	_conferir("aviso velho nao aparece atrasado", avisos._cartoes.size() <= 2, _avisos())
	avisos._cartoes.clear()

	est.divida = 10_00
	est.dinheiro_limpo = 100_00
	var ficou: String = piz.registrar_venda("mucarela", 30_00)
	piz.avisar_venda(30_00, false, ficou)
	_conferir("diz quanto foi para o aluguel atrasado", est.divida == 0 and "Oswaldo ficou com R$ 10,00" in _avisos(), _avisos())
	avisos._cartoes.clear()

	var policia: Node = cena.get_node("Policia")
	est.dinheiro_sujo = 0
	_conferir("sem cadeado nem dinheiro, o conselho nao promete nada", "Sem cadeado" in policia.conselho(), policia.conselho())
	est.dinheiro_sujo = 500_00
	_conferir("com dinheiro, manda pagar", "suborno" in policia.conselho() and "cadeado" not in policia.conselho(), policia.conselho())
	est.guardar("cadeado")
	_conferir("com cadeado, manda trancar", "cadeado" in policia.conselho(), policia.conselho())
	est.guardar("folha")
	est.guardar("folha")
	_conferir("conta o que a policia leva", est.perder_ilegais() >= 2 and est.perder_ilegais() == 0)

	est.gato = true
	var quadro: Node2D = cena.get_node("Bunker").quadro_de_luz()
	quadro.gasto = 500.0
	var tinha: int = est.dinheiro_limpo
	quadro._cobrar()
	_conferir("com o gato nao chega conta", est.dinheiro_limpo == tinha and not quadro.cortada)
	est.gato = false
	quadro.gasto = 0.0

	for item: String in load("res://scripts/itens.gd").LISTA:
		est.mochila[5].clear()
		est.mochila[5].merge({"item": item, "quantos": 1})
		est.resposta = ""
		var texto: String = est.usar(5)
		if "Ainda não dá" in texto or texto == "":
			_conferir("todo item responde alguma coisa: " + item, false, texto)
	est.mochila[5].clear()

	est.barriga = 40.0
	est.mochila[0].clear()
	est.mochila[0].merge({"item": "coxinha", "quantos": 1})
	cena.get_node("Tela/Hud").hide()
	await _apertar(KEY_1)
	_conferir("com a mochila escondida, a tecla 1 nao come nada", not est.mochila[0].is_empty())
	cena.get_node("Tela/Hud").show()

	var usos: Node = cena.get_node("Usos")
	est.mochila[1].clear()
	est.mochila[1].merge({"item": "nota_falsa", "quantos": 2})
	j.position = cena.get_node("Mercadinho").position + Vector2(0, 20)
	rel.minutos = rel.INICIO + 3 * 60.0
	tinha = est.dinheiro_limpo
	usos.passar_a_nota(0.1)
	_conferir("a nota falsa cola no mercadinho", est.dinheiro_limpo == tinha + 50_00, est.dinheiro_limpo - tinha)
	usos.passar_a_nota(0.1)
	_conferir("so uma por dia", est.dinheiro_limpo == tinha + 50_00 and "Amanhã" in est.resposta, est.resposta)

	# --- a conversa ---
	var tela: Control = cena.get_node("Tela/TelaConversa")
	var gente: Node2D = cena.get_node("Gente")
	var a: Node2D = gente.pessoas()[0]
	var b: Node2D = gente.pessoas()[1]
	tela.abrir(a)
	tela.abrir(b)
	_conferir("abrir outra conversa solta a primeira pessoa", not a.conversando and b.conversando)
	var desistiu := [0]
	tela.ao_desistir = func() -> void: desistiu[0] += 1
	tela.fechar()
	_conferir("sair com Esc conta como resposta, uma vez", desistiu[0] == 1 and not b.conversando)
	j.ocupado = false

	# --- a meta que acabou de cumprir ---
	est.recomecar()
	var metas: Node = cena.get_node("Metas")
	var primeira: Dictionary = metas.atual()
	metas._festa = 1.0
	metas._feita = primeira
	est.passos.append(primeira.conta)
	_conferir("a barra mostra a que acabou, e nao a seguinte", metas.da_vez() == primeira)
	var passos: int = est.passos.size()
	metas._avancar()
	_conferir("a seguinte nao vem feita de graca", est.passos.size() == passos, est.passos)
