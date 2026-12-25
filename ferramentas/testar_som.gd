extends SceneTree
# Testa a tela inicial e os sons. Sem janela, e sem sair nada na caixa de som.

const T := 32
var falhas := 0
var som: Node
var tela: Control


func _initialize() -> void:
	seed(21)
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


## Quantas vezes esse som tocou.
func _vezes(nome: String) -> int:
	return som.tocados.get(nome, 0)


## Faz e confere se o som tocou.
func _toca(o_que: String, nome: String, fazer: Callable) -> void:
	await _quadros(4)
	var antes := _vezes(nome)
	await fazer.call()
	await _quadros(2)
	_conferir("%s toca %s" % [o_que, nome], _vezes(nome) > antes)


func _rodar() -> void:
	await process_frame
	som = root.get_node("Som")
	# Para nao mexer nas opcoes de quem joga
	som.arquivo = "user://opcoes_de_teste.cfg"
	som.volume_da_musica = 7
	som.volume_dos_efeitos = 8
	som.mudo = false
	_testar_arquivos()
	await _testar_inicio()
	await _testar_jogo()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(som.arquivo))
	print("FALHAS: %d" % falhas)
	quit(falhas)


## Todo som citado no codigo existe, e todo arquivo e usado.
func _testar_arquivos() -> void:
	var citados := {}
	var chamada := RegEx.create_from_string("Som\\.(tocar|tocar_perto|laco|musica)\\(([^\\n]*)")
	var texto := RegEx.create_from_string("\"([a-z_]+)\"")
	for arquivo in DirAccess.get_files_at("res://scripts"):
		if arquivo.ends_with(".gd"):
			for achado in chamada.search_all(FileAccess.get_file_as_string("res://scripts/" + arquivo)):
				for nome in texto.search_all(achado.get_string(2).replace("== \"bicicleta\"", "")):
					citados[("musica_" if achado.get_string(1) == "musica" else "") + nome.get_string(1)] = true
	for nome: String in load("res://scripts/avisos.gd").SONS.values():
		citados[nome] = true
	var faltam := citados.keys().filter(func(n: String) -> bool: return som.som(n) == null)
	_conferir("todo som usado existe", faltam.is_empty() and citados.size() > 45, [citados.size(), faltam])
	var sobram := []
	for arquivo in DirAccess.get_files_at("res://audio"):
		if arquivo.get_extension() in ["wav", "res"] and not citados.has(arquivo.get_basename()):
			sobram.append(arquivo)
	_conferir("nenhum arquivo de som sobrando", sobram.is_empty(), sobram)
	var sem_volta := citados.keys().filter(func(n: String) -> bool:
		return (n.begins_with("musica_") or n.begins_with("laco_")) and (som.som(n).loop_mode != AudioStreamWAV.LOOP_FORWARD or som.som(n).loop_end < 1000))
	_conferir("musicas e lacos se repetem", sem_volta.is_empty(), sem_volta)


func _testar_inicio() -> void:
	# Uma pasta so dele, para nao mexer nos jogos de verdade
	var saves: GDScript = load("res://scripts/saves.gd")
	saves.pasta = "user://saves_do_teste_de_som"
	if DirAccess.dir_exists_absolute(saves.pasta):
		for f in DirAccess.get_files_at(saves.pasta):
			DirAccess.remove_absolute(saves.pasta + "/" + f)
	_conferir("o jogo abre na tela inicial", ProjectSettings.get_setting("application/run/main_scene") == "res://cenas/inicio.tscn")
	tela = load("res://cenas/inicio.tscn").instantiate()
	root.add_child(tela)
	current_scene = tela
	await _quadros(3)
	_conferir("toca o tema", som.qual_musica() == "tema")
	var nomes: Array = tela.linhas().map(func(l: Array) -> String: return l[0])
	_conferir("quatro opcoes", nomes == ["Novo jogo", "Continuar", "Opções", "Sair"], nomes)
	await _toca("mudar de linha", "tique", _apertar.bind(KEY_S))
	await _toca("continuar", "errado", _apertar.bind(KEY_E))
	_conferir("sem jogo salvo, continuar nao faz nada", current_scene == tela and "Nenhum jogo salvo" in tela.recado, tela.recado)
	await _apertar(KEY_S)
	await _apertar(KEY_ENTER)
	_conferir("Enter abre as opcoes", tela.linhas()[0][0] == "Música")
	await _apertar(KEY_A)
	_conferir("A abaixa a musica", som.volume_da_musica == 6)
	var canal := AudioServer.get_bus_index("Musica")
	var volume := AudioServer.get_bus_volume_db(canal)
	for i in 6:
		await _apertar(KEY_A)
	_conferir("no zero, a musica cala", som.volume_da_musica == 0 and AudioServer.is_bus_mute(canal) and AudioServer.get_bus_volume_db(canal) < volume)
	som.volume_da_musica = 3
	som.guardar_opcoes()
	som.volume_da_musica = 9
	som.ler_opcoes()
	_conferir("as opcoes ficam guardadas", som.volume_da_musica == 3)
	await _apertar(KEY_M)
	_conferir("M cala tudo", som.mudo and AudioServer.is_bus_mute(canal) and AudioServer.is_bus_mute(AudioServer.get_bus_index("Efeitos")))
	await _apertar(KEY_M)
	_conferir("M volta com o som", not som.mudo and not AudioServer.is_bus_mute(canal))
	await _apertar(KEY_ESCAPE)
	_conferir("Esc volta ao menu", tela.linhas()[0][0] == "Novo jogo" and tela.escolhido == 2)
	var clique := InputEventMouseMotion.new()
	clique.position = tela._origem() + tela._linha(0).get_center() * tela._escala()
	tela._gui_input(clique)
	_conferir("o mouse escolhe", tela.escolhido == 0)
	var est: Node = root.get_node("Estado")
	est.dinheiro_limpo = 5
	root.get_node("Relogio").minutos = 900.0
	await _apertar(KEY_E)
	_conferir("novo jogo pergunta em qual espaco", tela.linhas().size() == 4)
	await _toca("novo jogo", "novo_jogo", _apertar.bind(KEY_E))
	for i in 240:
		if current_scene != tela and current_scene != null:
			break
		await physics_frame
	await _quadros(5)
	_conferir("novo jogo entra na cidade, do zero", current_scene != null and current_scene.name == "Cidade" and est.dinheiro_limpo == 100_00 and root.get_node("Relogio").hora() < 9.2, current_scene)


func _testar_jogo() -> void:
	var cena: Node2D = current_scene
	var j: Node2D = cena.get_node("Jogador")
	var est: Node = root.get_node("Estado")
	var rel: Node = root.get_node("Relogio")
	var piz: Node2D = cena.get_node("Pizzaria")
	cena.get_node("Metas").process_mode = Node.PROCESS_MODE_DISABLED
	root.get_node("Estado").no_esquema = true
	_conferir("de dia, bossa", som.qual_musica() == "dia", som.qual_musica())
	rel.minutos = 20 * 60.0
	await _quadros(3)
	_conferir("de noite, musica da noite", som.qual_musica() == "noite")
	j.position = Vector2(30.5, 21.5) * T
	await _quadros(40)
	_conferir("grilos na rua, e nada de passaro", som.forca_do_laco("laco_grilos") > 0.5 and som.forca_do_laco("laco_passaros") == 0.0, som.forca_do_laco("laco_grilos"))
	var direita := InputEventKey.new()
	direita.physical_keycode = KEY_D
	direita.pressed = true
	await _toca("andar", "passo", func() -> void:
		Input.parse_input_event(direita)
		await _quadros(30))
	direita = direita.duplicate()
	direita.pressed = false
	Input.parse_input_event(direita)
	await _quadros(40)

	# --- pizzaria ---
	j.position = Vector2(20.2, 12.8) * T
	await _quadros(30)
	await _toca("porta", "porta_abre", func() -> void: cena.get_node("Portas/PortaDosFundos").interagir())
	await _toca("porta", "porta_fecha", func() -> void: cena.get_node("Portas/PortaDosFundos").interagir())
	var longe := _vezes("porta_abre")
	cena.get_node("Portas/PortaDaDelegacia").interagir()
	_conferir("porta longe nao se ouve", _vezes("porta_abre") == longe)
	await _toca("a caixa", "caixa", func() -> void: cena.get_node("Caixa").interagir())
	piz._proximo_cliente = 9999.0
	piz.pedidos.append("calabresa")
	await _toca("geladeira", "geladeira", func() -> void: cena.get_node("Geladeiras/DaPizzaria").interagir())
	var forno: Node2D = cena.get_node("Forno")
	await _toca("por no forno", "forno_poe", func() -> void: forno.interagir())
	await _quadros(40)
	_conferir("o fogo estala", som.forca_do_laco("laco_fogo") > 0.4, som.forca_do_laco("laco_fogo"))
	await _toca("pizza pronta", "forno_pronto", func() -> void:
		forno.tempo = forno.tempo_para_assar() - 0.02
		await _quadros(4))
	await _toca("pizza queimada", "queimou", func() -> void:
		forno.tempo = 60.0
		await _quadros(3))
	forno.sabor = ""
	await _quadros(60)
	_conferir("sem pizza, o fogo para", som.forca_do_laco("laco_fogo") == 0.0)
	await _toca("receber", "dinheiro", func() -> void: est.ganhar(10_00))
	await _toca("pagar", "pagar", func() -> void: est.pagar(10_00))
	est.barriga = 10.0
	await _toca("comer", "comer", func() -> void: est.comer_item("coxinha"))
	await _toca("beber", "beber", func() -> void: est.comer_item("guarana"))
	await _toca("mensagem no celular", "mensagem", func() -> void: cena.get_node("Tela/Avisos").mensagem("Zé do Beco", "Oi"))
	var celular: Control = cena.get_node("Tela/Celular")
	await _toca("celular", "abrir", _apertar.bind(KEY_C))
	await _toca("guardar o celular", "fechar", _apertar.bind(KEY_C))
	var calado := _vezes("fechar")
	celular.fechar()
	_conferir("fechar o que ja esta fechado nao faz barulho", _vezes("fechar") == calado)
	var p: Node2D = cena.get_node("Gente").pessoas().filter(func(q: Node) -> bool: return not q.policial)[0]
	await _toca("cliente no balcao", "campainha", func() -> void:
		p.virar_cliente(0, 0)
		p._caminho.clear()
		await _quadros(4))
	await _toca("conversa", "voz", func() -> void:
		cena.get_node("Tela/TelaConversa").abrir(p)
		await _quadros(20))
	cena.get_node("Tela/TelaConversa").fechar()

	# --- bunker ---
	await _toca("escada", "escada", func() -> void: cena.trocar_de_andar(true))
	await _quadros(5)
	_conferir("musica do bunker", som.qual_musica() == "bunker")
	var bunker: Node2D = cena.get_node("Bunker")
	await _toca("tanque", "encher", func() -> void: bunker.get_node("Tanque").interagir())
	var c: Node2D = bunker.canteiros()[2]
	est.dinheiro_sujo = 500_00
	await _toca("montar canteiro", "obra", func() -> void: c.interagir())
	est.guardar("semente")
	await _toca("plantar", "plantar", func() -> void: c.plantar("semente"))
	await _toca("regar", "regar", func() -> void: c.interagir())
	c.fase = 3
	await _toca("colher", "colher", func() -> void: c.interagir())
	est.guardar("folha")
	est.guardar("folha")
	await _toca("embalar", "embalar", func() -> void: bunker.get_node("Mesa").interagir())
	bunker.lavadora().lavar(10_00)
	await _quadros(40)
	_conferir("a lavadora faz barulho", som.forca_do_laco("laco_lavadora") > 0.1, som.forca_do_laco("laco_lavadora"))
	cena.trocar_de_andar(false)

	# --- rua ---
	var bici: Node2D = cena.get_node("Veiculos").get_children().filter(func(v: Node) -> bool: return v.tipo == "bicicleta")[0]
	var moto: Node2D = cena.get_node("Veiculos").get_children().filter(func(v: Node) -> bool: return v.tipo == "moto")[0]
	await _toca("bicicleta", "sininho", func() -> void: j.montar(bici))
	j.descer(j.position)
	j.position = Vector2(30.5, 21.5) * T
	await _toca("moto", "partida", func() -> void:
		moto.position = j.position
		j.montar(moto))
	await _quadros(30)
	_conferir("motor ligado", som.forca_do_laco("laco_moto") > 0.2, som.forca_do_laco("laco_moto"))
	j.descer(j.position)
	await _quadros(60)
	_conferir("desceu, o motor desliga", som.forca_do_laco("laco_moto") == 0.0)
	await _toca("batida", "sirene", func() -> void: cena.get_node("Policia").comecar_batida())
	await _quadros(3)
	_conferir("musica tensa na batida", som.qual_musica() == "tensa")
	est.flagrado = true
	await _toca("flagrante", "flagrante", func() -> void: cena._ao_ser_pego())
	await _quadros(3)
	_conferir("no flagrante a musica para", som.qual_musica() == "")
	cena.get_node("Tela/TelaFlagrante")._escolher(1)
	cena.get_node("Tela/TelaFlagrante")._usar()
	cena.get_node("Tela/TelaFlagrante")._usar()
	await _quadros(10)
	_conferir("recomecar volta para a cidade com musica", current_scene != null and current_scene.name == "Cidade" and som.qual_musica() == "dia", som.qual_musica())
