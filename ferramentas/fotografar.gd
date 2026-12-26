extends SceneTree
# Tira prints do jogo de verdade, com a placa de video. Usado em area de trabalho invisivel.
# Com nomes depois de --, tira so aquelas fotos: ... -- bunker plantar

const PRINTS := "res://prints/"

# nome, posicao do jogador, hora
const FOTOS := [
	["proposta", Vector2(19.5, 16.4), 9.5], ["tutorial", Vector2(16.2, 83.6), 9.8],
	["rua", Vector2(30.5, 21.6), 10.0], ["pizzaria", Vector2(20.5, 13), 10.0], ["troca", Vector2(20.2, 12.7), 10.2], ["delegacia", Vector2(54.5, 15.5), 10.0],
	["casa", Vector2(18.5, 35), 10.0], ["praca", Vector2(50.7, 38), 17.8], ["geladeira", Vector2(22.5, 34.4), 10.0],
	["bau", Vector2(20.5, 40.6), 10.0], ["celular", Vector2(18.5, 35), 12.5], ["loja", Vector2(18.5, 35), 12.5],
	["noite", Vector2(23.5, 21.6), 21.0],
	["atendimento", Vector2(22.6, 16.4), 19.2],
	["papo", Vector2(28.6, 21.2), 16.0], ["bunker", Vector2(14.5, 85.3), 11.0], ["escuro", Vector2(17.4, 83.3), 11.0], ["lavar", Vector2(15, 82.9), 11.0], ["entrega", Vector2(18.2, 18.3), 19.2],
	["plantar", Vector2(17.2, 87.5), 11.0], ["despensa", Vector2(22.5, 12.7), 11.0], ["sementes", Vector2(18.5, 35), 12.5],
	["conversa", Vector2(18.5, 35), 20.0], ["banco", Vector2(18.5, 35), 15.0],
	["metas", Vector2(18.5, 35), 12.5], ["obras", Vector2(18.5, 35), 12.5],
	["suborno", Vector2(28.6, 21.2), 16.5], ["varanda", Vector2(32, 15.5), 19.5],
	["balcao", Vector2(18.5, 13.9), 15.0], ["suspeito", Vector2(18.5, 13.9), 20.0], ["ampliada", Vector2(11.6, 13.6), 15.0], ["cozinha", Vector2(20.9, 9.3), 15.2],
	["bunker_maior", Vector2(24.5, 85.4), 11.0], ["espaco", Vector2(18.5, 35), 12.5],
	["corre", Vector2(18.5, 35), 20.3], ["entrega_na_rua", Vector2(47.2, 38.6), 20.6], ["assalto", Vector2(28.6, 21.2), 21.5], ["revista", Vector2(30.5, 21.6), 20.0],
	["rival", Vector2(50, 33), 17.0], ["dona_cida", Vector2(8, 44), 11.0], ["missao", Vector2(18.5, 35), 17.2], ["praga", Vector2(18.6, 85.3), 11.0],
	["equipe", Vector2(21.6, 13.6), 12.5], ["contratar", Vector2(18.5, 35), 12.5], ["mercadinho", Vector2(68.5, 20.4), 10.0], ["chuva", Vector2(26.5, 21.2), 15.0], ["feira", Vector2(48, 34), 9.0], ["festa", Vector2(49.6, 38.4), 19.5],
	["telefone", Vector2(18.6, 13.6), 19.0], ["tele_entrega", Vector2(8.4, 21.2), 16.0], ["fregues", Vector2(18.6, 13.6), 13.0],
	["casa", Vector2(18.6, 38.2), 9.0], ["casa_nova", Vector2(18.6, 38.2), 9.1], ["pelada", Vector2(32.0, 27.6), 15.0],
	["caminhao", Vector2(25.6, 25.2), 13.0], ["esquina", Vector2(28.5, 22.0), 14.0], ["provas", Vector2(56.5, 10.6), 15.0], ["carga", Vector2(12.4, 25.4), 18.2], ["banheiro", Vector2(14.6, 13.4), 11.0],
	["bau_bunker", Vector2(21.2, 82.7), 11.0], ["corres_vazio", Vector2(18.5, 35), 12.5],
	["mochila", Vector2(19.5, 24.4), 14.0], ["chuva_de_dentro", Vector2(20.6, 17.2), 15.0], ["sem_luz", Vector2(24.2, 20.7), 15.5], ["quebrado", Vector2(20.2, 12.7), 15.6], ["morador_de_rua", Vector2(22.6, 15.6), 16.0], ["batida", Vector2(20.4, 13.0), 20.5],
]

var cena: Node2D
var j: Node2D


func _initialize() -> void:
	_rodar()


func _rodar() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	# Uma pasta so dele, para nao mexer nos jogos de verdade
	var saves: GDScript = load("res://scripts/saves.gd")
	saves.pasta = "user://saves_dos_prints"
	var abertura: Control = load("res://cenas/inicio.tscn").instantiate()
	root.add_child(abertura)
	await create_timer(3.4).timeout
	await _guardar("inicio")
	abertura._abrir(1, 0)
	await create_timer(0.2).timeout
	await _guardar("opcoes")
	abertura.free()
	cena = load("res://cenas/cidade.tscn").instantiate()
	root.add_child(cena)
	cena.get_node("Metas").process_mode = Node.PROCESS_MODE_DISABLED
	j = cena.get_node("Jogador")
	var estado: Node = root.get_node("Estado")
	cena.get_node("Policia")._folga_da_revista = 9999.0
	await create_timer(0.5).timeout
	for item: String in ["coxinha", "coxinha", "guarana", "marmita", "lanterna"]:
		estado.guardar(item)
	estado.no_esquema = true # a conversa do Paulinho só fecha depois do acordo
	if OS.get_cmdline_user_args().is_empty():
		await _fotos_do_save(saves, estado)
	var somado := 0.0
	var so := OS.get_cmdline_user_args()
	for f: Array in FOTOS:
		if so and f[0] not in so:
			continue
		root.get_node("Relogio").minutos = f[2] * 60
		await process_frame
		if f[0] != "rua":
			cena.get_node("Tela/Avisos")._cartoes.clear()
			cena.get_node("Tela/Avisos").queue_redraw()
		j.position = f[1] * 32
		_preparar(f[0], estado)
		if f[0] in ["balcao", "suspeito", "ampliada", "cozinha", "bunker_maior", "espaco", "rival", "dona_cida", "praga"]:
			cena.get_node("Tela/Avisos")._cartoes.clear()
			cena.get_node("Tela/Avisos").queue_redraw()
		j.get_node("Camera2D").reset_smoothing()
		await create_timer(0.2).timeout
		var inicio := Time.get_ticks_usec()
		for i in 30:
			await process_frame
		var fps := 30.0 / ((Time.get_ticks_usec() - inicio) / 1000000.0)
		somado += fps
		await RenderingServer.frame_post_draw
		var im := root.get_texture().get_image()
		var erro := im.save_webp(ProjectSettings.globalize_path(PRINTS + f[0] + ".webp"), true, 0.9)
		print("%s: %s, erro %d, %.0f quadros por segundo" % [f[0], im.get_size(), erro, fps])
	print("placa: ", RenderingServer.get_video_adapter_name(), " media: %.0f" % (somado / FOTOS.size()))
	quit()


func _guardar(nome: String) -> void:
	await RenderingServer.frame_post_draw
	var erro := root.get_texture().get_image().save_webp(ProjectSettings.globalize_path(PRINTS + nome + ".webp"), true, 0.9)
	print("%s: erro %d" % [nome, erro])


## Dois jogos salvos, o menu do Esc e o fim com as duas saidas.
func _fotos_do_save(saves: GDScript, estado: Node) -> void:
	var relogio: Node = root.get_node("Relogio")
	var limpo: int = estado.dinheiro_limpo
	var sujo: int = estado.dinheiro_sujo
	for v: Array in [[2, 2, 640_00, 0, false], [1, 9, 4870_50, 2310_00, true]]:
		relogio.minutos = (v[1] - 1) * 1440.0 + 15 * 60.0 + 20.0
		estado.dinheiro_limpo = v[2]
		estado.dinheiro_sujo = v[3]
		estado.no_esquema = v[4]
		saves.gravar(v[0], cena)
	estado.no_esquema = true
	saves.vaga = 1
	j.position = Vector2(20.5, 13) * 32
	var pausa: Control = cena.get_node("Tela/TelaPausa")
	pausa.mostrar()
	pausa.escolhido = 3
	await create_timer(0.3).timeout
	await _guardar("pausa")
	pausa._fazer(1)
	await create_timer(0.4).timeout
	await _guardar("salvar")
	pausa.fechar()
	await _fotos_da_abertura()
	await _fotos_da_prisao(estado)
	var camada := CanvasLayer.new()
	camada.layer = 50
	root.add_child(camada)
	var abertura: Control = load("res://cenas/inicio.tscn").instantiate()
	camada.add_child(abertura)
	await create_timer(0.4).timeout
	abertura._fazer(1)
	await create_timer(3.0).timeout
	await _guardar("continuar")
	abertura._escolher(1)
	abertura._segunda()
	await create_timer(0.2).timeout
	await _guardar("excluir")
	camada.free()
	saves.vaga = 0
	for f in DirAccess.get_files_at(saves.pasta):
		DirAccess.remove_absolute(saves.pasta + "/" + f)
	DirAccess.remove_absolute(saves.pasta)
	estado.dinheiro_limpo = limpo
	estado.dinheiro_sujo = sujo


## As quatro cenas de quem comeca um jogo novo.
func _fotos_da_abertura() -> void:
	var abre: Control = cena.get_node("Tela/TelaAbertura")
	var limpo: int = root.get_node("Estado").dinheiro_limpo
	root.get_node("Estado").dinheiro_limpo = 100_00
	abre.passar()
	for i in 4:
		await create_timer(3.2).timeout
		await _guardar("abertura_%d" % (i + 1))
		abre._usar()
	root.get_node("Estado").dinheiro_limpo = limpo


## A viagem, a foto da ficha, a cela e o balcao da delegacia.
func _fotos_da_prisao(estado: Node) -> void:
	var antes: float = estado.popularidade
	var viagem: Control = cena.get_node("Tela/TelaPrisao")
	var tela: Control = cena.get_node("Tela/TelaConversa")
	root.get_node("Relogio").minutos += 5.5 * 60.0
	await create_timer(0.3).timeout
	cena._ao_ser_preso("mentira", 4)
	await create_timer(2.6).timeout
	await _sem_avisos()
	await _guardar("preso")
	viagem._usar()
	await create_timer(1.0).timeout
	await _sem_avisos()
	await _guardar("ficha")
	viagem._usar()
	await create_timer(0.3).timeout
	tela._idade_da_fala = 1000.0
	await create_timer(0.2).timeout
	await _sem_avisos()
	await _guardar("fianca")
	tela.encerrar()
	j.get_node("Camera2D").reset_smoothing()
	await create_timer(0.5).timeout
	await _sem_avisos()
	await _guardar("cela")
	cena.get_node("Prisao").soltar("")
	estado.dinheiro_limpo = 160_00
	cena.get_node("Prisao").prender("flagrante")
	cena.get_node("Prisao").falar_com_ela()
	tela._idade_da_fala = 1000.0
	await create_timer(0.3).timeout
	await _sem_avisos()
	await _guardar("multa")
	tela.encerrar()
	cena.get_node("Prisao").soltar("")
	cena.get_node("Tela/Celular").mostrar()
	cena.get_node("Tela/Celular").abrir_em(4)
	await create_timer(0.3).timeout
	await _sem_avisos()
	await _guardar("divida")
	cena.get_node("Tela/Celular").fechar()
	estado.multa = 0
	estado.ficha = 1
	estado.dinheiro_limpo = 860_00
	estado.guardar("pudim")
	cena.get_node("Prisao").falar_com_ela()
	tela._idade_da_fala = 1000.0
	await create_timer(0.3).timeout
	await _sem_avisos()
	await _guardar("delegada")
	tela.encerrar()
	estado.gastar("pudim")
	estado.ficha = 0
	estado.popularidade = antes
	estado.suspeita = 0.0
	estado.contadores.erase("prisao")
	cena.get_node("Portas/CelaA").interagir()
	j.position = Vector2(20.5, 13) * 32


## Tira os cartoes da frente, e as mensagens que chegariam no meio.
func _sem_avisos() -> void:
	cena.get_node("Tela/Celular")._fila.clear()
	cena.get_node("Tela/Avisos")._cartoes.clear()
	cena.get_node("Tela/Avisos").queue_redraw()
	await process_frame
	await process_frame


func _preparar(foto: String, estado: Node) -> void:
	estado.no_esquema = true
	cena.get_node("Tela/TelaConversa")._respondeu = true
	for tela: String in ["TelaGeladeira", "TelaBau", "Celular", "TelaPlantar", "TelaLavar", "TelaSuborno", "TelaConversa", "TelaMercado"]:
		cena.get_node("Tela/" + tela).fechar()
	var metas: Node = cena.get_node("Metas")
	estado.no_esquema = foto != "proposta"
	j.carregando = ""
	estado.gastar("muda")
	if j.ingredientes:
		j.ingredientes = ""
		cena.get_node("Forno").sabor = ""
	j._lado = 0
	var portas: Node = cena.get_node("Portas")
	match foto:
		"proposta":
			metas.pular_ate("ze")
			var historia: Node = cena.get_node("Historia")
			historia._chegar()
			historia._puxou_conversa = true
			var ze: Node2D = historia.ze()
			ze.position = Vector2(20.6, 16.3) * 32
			ze._caminho.clear()
			cena.get_node("Tela/TelaConversa").abrir(ze)
			cena.get_node("Tela/TelaConversa")._idade_da_fala = 1000.0
		"troca":
			j.ingredientes = "mucarela"
			j._lado = 1
			cena.get_node("Forno").por("calabresa")
			cena.get_node("Forno").tempo = 11.0
		"tutorial":
			cena.get_node("Historia").ze().queue_free()
			metas.pular_ate("plantar")
			estado.guardar("muda")
			var onde := j.position
			cena.trocar_de_andar(true)
			j.position = onde
		"rua":
			metas.pular_ate("pizza")
			j.vestir("casa")
			var onde := j.position
			cena.trocar_de_andar(false)
			j.position = onde
		"corre", "entrega_na_rua":
			var encomendas: Node = cena.get_node("Encomendas")
			cena.trocar_de_andar(false)
			j.position = Vector2(18.5, 35) * 32 if foto == "corre" else Vector2(47.2, 38.6) * 32
			if foto == "corre":
				estado.respeito = 13
				estado.contadores["especial"] = 5
				estado.encomenda = {"item": "pacote_flor", "quantos": 2, "ponto": "na praça", "fechada": false, "ate": root.get_node("Relogio").minutos + 90.0, "paga": 350_00}
				estado.guardar("pacote_flor")
				estado.guardar("pacote_flor")
				cena.get_node("Tela/Celular").mostrar()
				cena.get_node("Tela/Celular").abrir_em(3)
			else:
				encomendas.aceitar()
				j.position = encomendas.onde() + Vector2(30, 6)
		"assalto":
			cena.get_node("Encomendas")._encerrar()
			estado.dinheiro_sujo = 340_00
			estado.guardar("taco")
			var ladrao: Node2D = cena.get_node("Gente").criar_visita(Vector2i(30, 21), 13)
			ladrao.abordar()
			cena.get_node("Assaltantes")._ladrao = ladrao
			cena.get_node("Tela/TelaConversa").abrir(ladrao)
			cena.get_node("Tela/TelaConversa")._idade_da_fala = 1000.0
		"revista":
			cena.get_node("Assaltantes").encerrar()
			estado.gastar("taco")
			cena.get_node("Encomendas")._encerrar()
			var guarda: Node2D = cena.get_node("Gente").policiais()[0]
			guarda._caminho.clear()
			guarda.position = Vector2(29.6, 21.4) * 32
			guarda.abordar()
			cena.get_node("Policia")._atras = guarda
			estado.dinheiro_sujo = 340_00
			cena.get_node("Tela/TelaConversa").abrir(guarda)
			cena.get_node("Tela/TelaConversa")._idade_da_fala = 1000.0
		"pizzaria": portas.get_node("PortaDosFundos").interagir()
		"delegacia":
			portas.get_node("PortaDosFundos").interagir()
			portas.get_node("CelaB").interagir()
		"geladeira": cena.get_node("Geladeiras/DaCasa").interagir()
		"bau":
			estado.dinheiro_limpo = 3000_00
			while estado.aumentar_bau():
				pass
			for item: String in ["folha", "folha", "pacote", "semente", "semente", "gatonet", "rg_falso", "relogio_falso", "estilingue", "taco", "peixeira", "tres_oitao", "bola", "radinho", "queijo", "farinha", "calabresa", "feijoada"]:
				estado.guardar(item, estado.bau)
			estado.dinheiro_limpo = 150_00
			cena.get_node("Bau").interagir()
		"plantar":
			var onde := j.position
			cena.trocar_de_andar(true)
			j.position = onde
			cena.get_node("Tela/TelaPlantar").abrir(cena.get_node("Bunker").canteiros()[5])
		"despensa":
			var onde := j.position
			cena.trocar_de_andar(false)
			j.position = onde
			cena.get_node("Bancada").interagir()
		"conversa":
			var celular: Control = cena.get_node("Tela/Celular")
			for m: Array in celular.MENSAGENS.slice(0, 3):
				celular._receber(m[2], m[3], m[0], m[1], m[4])
			for m: Array in celular.MENSAGENS_DO_ZE.slice(0, 3):
				celular._receber("Paulinho 24 Horas", m[2], 1, 15.0 + celular._conversas.get("Paulinho 24 Horas", {"linhas": []}).linhas.size(), m[3])
			celular.mostrar()
			celular._abrir_conversa("Paulinho 24 Horas")
		"banco":
			for p: Array in [[-24_00, "Farinha de trigo"], [38_00, "Pizza de muçarela"], [45_00, "Pizza de calabresa"], [-7_00, "Coxinha"], [52_00, "Pizza de portuguesa"]]:
				estado.ganhar(p[0], false, p[1])
			cena.get_node("Tela/Celular").mostrar()
			cena.get_node("Tela/Celular").abrir_em(4)
		"metas", "obras":
			estado.obras.assign({"forno": 3, "receita": 2, "fama": 1})
			estado.contadores.assign({"pizza": 27})
			metas.pular_ate("obra")
			estado.dinheiro_limpo = 860_00
			cena.get_node("Tela/Celular").mostrar()
			cena.get_node("Tela/Celular").abrir_em({"metas": 7, "obras": 8}[foto])
		"suborno":
			estado.suspeita = 35.0
			var guarda: Node2D = cena.get_node("Gente").policiais()[0]
			guarda.fase = 0
			guarda._caminho.clear()
			guarda.position = Vector2(27.6, 21.0) * 32
			cena.get_node("Tela/TelaSuborno").abrir(guarda)
			cena.get_node("Tela/TelaSuborno")._escolher(1)
		"varanda":
			estado.dinheiro_limpo = 5000_00
			for i in 3:
				load("res://scripts/obras.gd").melhorar("varanda")
			estado.dinheiro_limpo = 860_00
			metas.pular_ate("")
			var gente: Array = cena.get_node("Gente").pessoas().filter(func(p: Node) -> bool: return p.cadeira < 0 and not p.policial)
			for i in mini(5, gente.size()):
				var p: Node2D = gente[i]
				p.cadeira = 4 + i
				p.pedido = ["calabresa", "frango", "mucarela", "portuguesa", "calabresa"][i]
				p._caminho.clear()
				p._sentar()
				p._esperar(4 if i % 2 else 5, 60.0)
		"celular", "loja", "sementes":
			var celular: Control = cena.get_node("Tela/Celular")
			celular.mostrar()
			celular.abrir_em({"loja": 2, "sementes": 3}.get(foto, 0))
			if foto == "sementes":
				celular._abrir_secao(1)
		"noite": portas.get_node("PortaDaPizzaria").interagir()
		"atendimento":
			_encher_a_pizzaria(estado)
			metas.pular_ate("pizza")
		"papo":
			var p: Node2D = cena.get_node("Gente").pessoas().filter(func(q: Node) -> bool: return q.da_para_conversar())[0]
			p._aparencia = 2
			var tela: Control = cena.get_node("Tela/TelaConversa")
			p.position = Vector2(27.6, 21.0) * 32
			p._caminho.clear()
			tela.abrir(p)
			tela._puxar_assunto(load("res://scripts/falas.gd").NA_RUA[0])
			tela._idade_da_fala = 1000.0
		"escuro": cena.get_node("Bunker").quadro_de_luz().ligado = false
		"bunker":
			_encher_o_bunker(estado)
			cena.get_node("Bunker/Lavadora").valor = 100_00
			cena.get_node("Bunker/Lavadora").resta = 22.0
		"lavar":
			cena.get_node("Bunker").quadro_de_luz().ligado = true
			var onde := j.position
			cena.trocar_de_andar(true)
			j.position = onde
			estado.espaco_no_caixa = 85_00
			cena.get_node("Bunker/Lavadora").valor = 0
			cena.get_node("Tela/TelaLavar").abrir(cena.get_node("Bunker/Lavadora"))
			cena.get_node("Tela/TelaLavar")._mover(3, 0)
		"entrega":
			var onde := j.position
			cena.trocar_de_andar(false)
			j.position = onde
			j.carregando = "calabresa"
			while estado.gastar("folha"):
				pass
			cena.get_node("Forno").sabor = ""
			var sentados: Array = cena.get_node("Pizzaria").clientes().filter(func(p: Node) -> bool: return p.cadeira < 3)
			for p: Node2D in sentados:
				p._caminho.clear()
				p.pedido = "calabresa" if p.cadeira == 2 else "frango"
				p._sentar()
				p._esperar(4, 90.0)
				if p.cadeira == 0:
					p.interagir.call_deferred()
		"balcao", "suspeito":
			var piz: Node2D = cena.get_node("Pizzaria")
			piz.esvaziar()
			var p: Node2D
			if foto == "suspeito":
				p = cena.get_node("Gente").criar_suspeito()
				estado.guardar("pacote")
				estado.guardar("pacote")
				p.vontade = "pacote"
				p.quantos = 2
			else:
				p = cena.get_node("Gente").pessoas().filter(func(q: Node) -> bool: return not q.policial and not q.suspeito)[0]
				p._aparencia = 5
			p.virar_cliente(0, 0)
			p.position = (Vector2(piz.BALCAO[0]) + Vector2(0.5, 0.7)) * 32
			p._caminho.clear()
			p.fase = 2
			p.paciencia = 50.0
			var tela: Control = cena.get_node("Tela/TelaConversa")
			tela.abrir(p)
			if foto == "suspeito":
				tela._propor()
			else:
				var c: Array = load("res://scripts/falas.gd").CLIENTES[0]
				tela._dizer(c[0], [[c[1][0], tela._anotar], [c[2][0], tela._anotar]])
			tela._idade_da_fala = 1000.0
		"ampliada":
			cena.get_node("Pizzaria").esvaziar()
			for p in cena.get_node("Gente").pessoas():
				if p.suspeito:
					p.queue_free()
			while estado.gastar("pacote"):
				pass
			estado.dinheiro_limpo = 90000_00
			var obras: GDScript = load("res://scripts/obras.gd")
			for o: String in ["salao", "salao", "salao", "cozinha", "forno2", "geladeira2"]:
				obras.melhorar(o)
			estado.dinheiro_limpo = 860_00
			metas.pular_ate("pizza")
			estado.contadores.pizza = 1
			j.position = Vector2(11.6, 15.6) * 32
			var piz: Node2D = cena.get_node("Pizzaria")
			piz.aberta = true
			piz._proximo_cliente = 9999.0
			var gente: Array = cena.get_node("Gente").pessoas().filter(func(p: Node) -> bool: return not p.policial and not p.suspeito)
			var cadeiras := [0, 3, 10, 13, 14, 17, 19, 21, 12]
			for i in mini(cadeiras.size(), gente.size()):
				var p: Node2D = gente[i]
				p.cadeira = cadeiras[i]
				p.pedido = ["calabresa", "frango", "mucarela", "portuguesa"][i % 4]
				p._caminho.clear()
				p._sentar()
				p._esperar(4 if i % 3 else 5, 80.0)
			for f: Array in [["Forno", "calabresa", 6.0], ["Forno2", "frango", 10.5]]:
				cena.get_node(f[0]).sabor = f[1]
				cena.get_node(f[0]).tempo = f[2]
		"bunker_maior":
			cena.get_node("Bunker").quadro_de_luz().ligado = true
			var onde := j.position
			cena.trocar_de_andar(true)
			j.position = onde
			estado.dinheiro_limpo = 9000_00
			for i in 2:
				load("res://scripts/obras.gd").melhorar("bunker_maior")
			estado.dinheiro_limpo = 860_00
			var cs: Array = cena.get_node("Bunker").canteiros()
			for i in range(7, 15):
				cs[i].fase = [3, 2, 2, 3, 2, 1, 2, 3][i - 7]
				cs[i].semente = ["semente_gringa", "semente", "semente_flor"][i % 3]
				cs[i].crescimento = [360, 130, 200, 300, 60, 0, 170, 240][i - 7]
				cs[i].agua = 60.0
		"espaco":
			cena.trocar_de_andar(false)
			j.position = Vector2(18.5, 35) * 32
			estado.obras.salao = 1
			estado.obras.erase("forno2")
			cena.get_node("Tela/Celular").mostrar()
			cena.get_node("Tela/Celular").abrir_em(8)
			cena.get_node("Tela/Celular")._abrir_secao(2)
			cena.get_node("Tela/Celular")._escolher(1)
		"rival":
			cena.get_node("Policia")._atras = null
			for p in cena.get_node("Gente").policiais():
				p.sair()
			estado.rival = 55.0
			estado.dinheiro_sujo = 340_00
			cena.get_node("Rival")._physics_process(0.0)
			_puxar_conversa(cena.get_node("Rival")._ele)
		"dona_cida":
			estado.guardar("pudim")
			estado.curiosidade = 45.0
			# A de um print antigo ainda pode estar indo embora
			for p: Node in cena.get_node("Gente").pessoas():
				if p.aparencia() == load("res://scripts/gente.gd").CIDA:
					p.free()
			cena.get_node("DonaCida")._physics_process(0.0)
			_puxar_conversa(cena.get_node("DonaCida")._ela)
		"missao":
			estado.missao = 1
			estado.missao_ativa = true
			j.position = Vector2(18.5, 35) * 32
			cena.get_node("Tela/Celular").mostrar()
			cena.get_node("Tela/Celular").abrir_em(3)
		"praga":
			estado.missao_ativa = false
			estado.guardar("chinelo")
			var onde := j.position
			cena.trocar_de_andar(true)
			j.position = onde
			var cs: Array = cena.get_node("Bunker").canteiros()
			for i in 4:
				cs[i].fase = 2
				cs[i].crescimento = 170.0
				cs[i].agua = 60.0
			cs[1].pegar_praga()
			cs[2].pegar_praga()
			metas.process_mode = Node.PROCESS_MODE_INHERIT
		"equipe":
			metas.process_mode = Node.PROCESS_MODE_DISABLED
			var onde := j.position
			cena.trocar_de_andar(false)
			j.position = onde
			var piz: Node2D = cena.get_node("Pizzaria")
			piz.esvaziar()
			estado.obras.merge({"cozinheiro": 1, "garconete": 1, "jardineiro": 1})
			var equipe: Node = cena.get_node("Equipe")
			equipe._physics_process(0.0)
			var biu: Node2D = equipe.trabalhando("cozinheiro")
			biu.position = Vector2(19.5, 12.6) * 32
			biu._caminho.clear()
			biu.carregando = "crua"
			var jessica: Node2D = equipe.trabalhando("garconete")
			jessica.position = Vector2(18.6, 16.3) * 32
			jessica._caminho.clear()
			jessica.carregando = "calabresa"
			equipe.process_mode = Node.PROCESS_MODE_DISABLED
			piz.prontas.assign(["frango", "portuguesa"])
			var p: Node2D = cena.get_node("Gente").pessoas().filter(func(q: Node) -> bool: return q.da_para_conversar())[0]
			p.cadeira = 1
			p.pedido = "calabresa"
			p._caminho.clear()
			p._sentar()
			p._esperar(4, 90.0)
		"contratar":
			cena.get_node("Pizzaria").esvaziar()
			estado.obras.erase("garconete")
			cena.get_node("Tela/Celular").mostrar()
			cena.get_node("Tela/Celular").abrir_em(8)
			cena.get_node("Tela/Celular")._abrir_secao(3)
			cena.get_node("Tela/Celular")._escolher(1)
		"mercadinho":
			estado.dinheiro_sujo = 340_00
			cena.get_node("Tela/TelaMercado").abrir(cena.get_node("Mercadinho"))
			cena.get_node("Tela/TelaMercado")._escolher(2)
			cena.get_node("Tela/TelaMercado")._segunda()
		"chuva":
			estado.chuva_de = root.get_node("Relogio").minutos - 1
			estado.chuva_ate = estado.chuva_de + 60
			cena.get_node("Tela/Chuva")._forca = 1.0
		"feira":
			root.get_node("Relogio").minutos += 6 * 1440
		"festa":
			root.get_node("Relogio").minutos += 12 * 1440
		"telefone":
			metas.process_mode = Node.PROCESS_MODE_DISABLED
			estado.contadores.pizza = 60
			var e: Node = cena.get_node("Entregas")
			for i in 60:
				e.atender(22)
				if "borda" in cena.get_node("Tela/TelaConversa")._fala:
					break
				cena.get_node("Tela/TelaConversa")._opcoes.back().faz.call()
			cena.get_node("Tela/TelaConversa")._idade_da_fala = 1000.0
		"tele_entrega":
			cena.get_node("Assaltantes").process_mode = Node.PROCESS_MODE_DISABLED
			cena.get_node("Pizzaria").esvaziar()
			cena.get_node("Forno").jogar_fora()
			cena.get_node("Forno2").jogar_fora()
			var e: Node = cena.get_node("Entregas")
			e.atender(20)
			cena.get_node("Tela/TelaConversa")._opcoes[0].faz.call()
			j.carregando = estado.entrega.sabor
			j.position = Vector2(8.4, 21.2) * 32
			j.montar(cena.get_node("Bicicleta"))
			j._lado = 2
		"fregues":
			j.descer(j.position)
			j.carregando = ""
			estado.entrega = {}
			estado.contadores.pizza = 60
			estado.fregueses = {5: 8}
			var p: Node2D = cena.get_node("Gente").pessoas().filter(func(q: Node) -> bool: return q.da_para_conversar())[0]
			p._aparencia = 5
			p.cadeira = 1
			p.balcao = 0
			p.position = Vector2(18.5, 15.5) * 32
			p._caminho.clear()
			p._esperar(2, 90.0)
			cena.get_node("Tela/TelaConversa").chance_de_lembrar = 1.0
			cena.get_node("Tela/TelaConversa").abrir(p)
			cena.get_node("Tela/TelaConversa")._idade_da_fala = 1000.0
		"casa", "casa_nova":
			estado.obras["reforma"] = 3 if foto == "casa_nova" else 0
			cena.get_node("Casa").queue_redraw()
			for b: Node2D in cena.get_node("Casa/Baguncas").get_children():
				b.visible = foto == "casa"
			j.vestir("casa")
			j.position = Vector2(17.5, 35.6) * 32
		"pelada":
			estado.usou.emit("bola")
			var i := 0
			for p: Node2D in cena.get_node("Gente").pessoas():
				if (p.policial and p.fase == 0 or p.da_para_conversar()) and i < 7:
					p.position = Vector2(29.0 + i * 1.1 + (1.0 if i > 2 else 0.0), 26.4 + i % 3 * 0.8) * 32
					p._caminho.clear()
					p._pausa = 9.0
					i += 1
			estado.radio_ate = root.get_node("Relogio").minutos + 100
			cena.get_node("Usos")._dia_da_bola = 0
			estado.usou.emit("bola")
		"caminhao", "esquina":
			var relogio: Node = root.get_node("Relogio")
			relogio.minutos = 14 * 1440.0 + (13 if foto == "caminhao" else 14) * 60.0
			estado.dinheiro_limpo = 860_00
			for p in cena.get_node("Gente").pessoas():
				if p.suspeito:
					p.free()
			metas.process_mode = Node.PROCESS_MODE_INHERIT
			if foto == "caminhao":
				estado.encomendar("queijo", 5, "feirao", relogio.minutos)
				estado.encomendar("coxinha", 3, "feirao", relogio.minutos)
				var cam: Node2D = cena.get_node("Caminhao")
				cam.position = cam.LUGAR
				cam.show()
				cam._encostar()
			else:
				estado.compras.clear()
				estado.encomendar("semente_flor", 2, "ze", relogio.minutos)
				cena.get_node("Parceiro")._physics_process(0.0)
				_puxar_conversa(cena.get_node("Parceiro")._ele)
		"provas":
			estado.compras.clear()
			estado.suspeita = 70.0
			var pri: Node = cena.get_node("Prisao")
			pri._cafe_ate = root.get_node("Relogio").minutos + 500.0
			if is_instance_valid(pri._delegada):
				pri._delegada._caminho.clear()
				pri._delegada.position = Vector2(61.5, 13.4) * 32
			estado.guardar("kit_provas")
			cena.get_node("Evidencias").interagir.call_deferred()
		"carga":
			estado.suspeita = 20.0
			var carga: Node2D = cena.get_node("Carga")
			var agora: float = root.get_node("Relogio").minutos
			estado.carga = {"tipo": "caminhao", "ponto": carga.PONTOS.keys()[0], "pedem": 16, "levou": 6, "valor": 0, "de": agora, "ate": agora + 290.0}
			carga._chegar()
			carga.position = carga.PONTOS[estado.carga.ponto] * 32
			carga._encostar()
			for i in 6:
				estado.guardar("pacote")
			cena.get_node("Bicicleta").position = Vector2(15.4, 26.0) * 32
		"banheiro":
			cena.get_node("Carga")._sumir()
			estado.carga = {}
			estado.banheiro_ate = 0.0
		"bau_bunker":
			var onde := j.position
			cena.trocar_de_andar(true)
			j.position = onde
			for item: String in ["taco", "peixeira", "tres_oitao", "spray", "pacote_flor", "kit_provas"]:
				estado.guardar(item, estado.bau_do_bunker)
		"corres_vazio":
			cena.trocar_de_andar(false)
			j.position = Vector2(18.5, 35) * 32
			cena.get_node("Tela/Celular").mostrar()
			cena.get_node("Tela/Celular").abrir_em(0)
		"mochila":
			cena.get_node("Tela/Celular").fechar()
			estado._esvaziar(estado.bolsa, 0)
			estado.guardar("mochila_grande")
			cena.get_node("Tela/Avisos")._cartoes.clear()
			for item: String in ["pacote", "pacote_flor", "chinelo", "vassoura", "regador", "taco"]:
				estado._por_em(item, estado.bolsa)
			cena.get_node("Tela/TelaBau").abrir(estado.bolsa, "Mochila grande")
		"chuva_de_dentro":
			cena.get_node("Tela/TelaBau").fechar()
			estado._esvaziar(estado.bolsa, 0)
			estado.chuva_de = root.get_node("Relogio").minutos - 1
			estado.chuva_ate = estado.chuva_de + 20
			cena.get_node("Tela/Chuva")._forca = 1.0
		"sem_luz":
			estado.chuva_ate = 0.0
			cena.get_node("Tela/Chuva")._forca = 0.0
			metas.process_mode = Node.PROCESS_MODE_INHERIT
			cena.get_node("Pizzaria").aberta = true
			cena.get_node("Disjuntor").cair()
		"quebrado":
			cena.get_node("Disjuntor").interagir()
			cena.get_node("Tela/Avisos")._cartoes.clear()
			cena.get_node("Forno").sabor = ""
			estado.quebrado = "forno"
		"morador_de_rua":
			estado.quebrado = ""
			estado.dinheiro_limpo = 180_00
			var pedintes: Node = cena.get_node("Pedintes")
			pedintes._chegar(load("res://scripts/gente.gd").DA_RUA, pedintes._pedir, "", "")
			pedintes._ele._caminho.clear()
			pedintes._ele.position = Vector2(21.6, 15.4) * 32
			_puxar_conversa(pedintes._ele)
		"batida":
			cena.get_node("Tela/TelaConversa").encerrar()
			estado.rival = 0.0
			metas.process_mode = Node.PROCESS_MODE_DISABLED
			cena.get_node("Pizzaria").esvaziar()
			cena.trocar_de_andar(false)
			j.position = Vector2(20.4, 13.0) * 32
			estado.suspeita = 100.0
			estado.dinheiro_sujo = 340_00
			j.carregando = ""
			cena.get_node("Forno").sabor = ""
			cena.get_node("Forno").queue_redraw()
			var policia: Node = cena.get_node("Policia")
			policia.comecar_batida()
			metas.pular_ate("pizza")
			var onde := [Vector2(19.3, 13.3), Vector2(22, 14.8)]
			for p in cena.get_node("Gente").policiais():
				p.position = onde.pop_back() * 32
				p._pausa = 9999.0


func _puxar_conversa(p: Node2D) -> void:
	j.position = p.position + Vector2(34, 10)
	cena.get_node("Tela/TelaConversa").abrir(p)
	cena.get_node("Tela/TelaConversa")._idade_da_fala = 1000.0


## Plantas de todas as idades, pacotes na estante e gente esperando la em cima.
func _encher_o_bunker(estado: Node) -> void:
	var onde := j.position
	cena.trocar_de_andar(true)
	j.position = onde
	estado.suspeita = 20.0
	estado.dinheiro_sujo = 340_00
	for item: String in ["pacote", "pacote", "pacote_flor"]:
		estado.guardar(item, estado.estante)
	estado.guardar("semente_flor", estado.sementes)
	estado.guardar("semente_gringa", estado.sementes)
	estado.agua = 3
	j.carregando = ""
	estado.guardar("folha")
	estado.guardar("folha")
	var cs: Array = cena.get_node("Bunker").canteiros()
	for i in 7:
		cs[i].fase = [3, 3, 2, 2, 2, 1, 2][i]
		cs[i].semente = ["semente", "semente_flor", "semente_gringa"][i % 3]
		cs[i].crescimento = [240, 270, 190, 60, 10, 0, 170][i]
		cs[i].agua = [40, 60, 0, 70, 50, 0, 30][i]


## Tres sentados (um policial), um no balcao, pizza no forno e outra na mao.
func _encher_a_pizzaria(estado: Node) -> void:
	var piz: Node2D = cena.get_node("Pizzaria")
	piz.alternar()
	piz._proximo_cliente = 9999.0
	estado.suspeita = 35.0
	estado.popularidade = 46.0
	var gente: Array = cena.get_node("Gente").pessoas()
	var policial: Node2D = gente.filter(func(p: Node) -> bool: return p.policial)[0]
	var quem: Array = gente.filter(func(p: Node) -> bool: return not p.policial).slice(0, 3)
	quem.insert(1, policial)
	for i in 4:
		var p: Node2D = quem[i]
		p.virar_cliente(0, i)
		p.position = (Vector2(piz.BALCAO[0]) + Vector2(0.5, 0.7)) * 32
		p._proximo = 9999
		if i < 3:
			p.fase = 2
			p.atender()
			p._proximo = 9999
	piz.pedidos.clear()
	var forno: Node2D = cena.get_node("Forno")
	forno.sabor = quem[1].pedido
	forno.tempo = 6.0
	j.carregando = quem[2].pedido
