extends SceneTree
# Roda sem janela: joga a cena, confere as portas e se da para chegar em todo lugar.

const SAIDA := "user://"
const T := 32
var falhas := 0
var j: Node2D


func _initialize() -> void:
	_rodar()


func _conferir(nome: String, certo: bool, info: Variant = "") -> void:
	print("%s %s %s" % ["OK   " if certo else "FALHA", nome, info])
	if not certo:
		falhas += 1


func _tecla(codigo: int, apertada: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = codigo
	ev.pressed = apertada
	Input.parse_input_event(ev)


func _quadros(n: int) -> void:
	for i in n:
		await physics_frame


func _segurar(tecla: int, n: int) -> void:
	_tecla(tecla, true)
	await _quadros(n)
	_tecla(tecla, false)
	await _quadros(3)


func _ir(x: float, y: float) -> void:
	j.position = Vector2(x, y) * T
	await _quadros(4)


## Fica de um lado, confere que a porta fechada bloqueia, abre e atravessa.
func _atravessar(porta: Node2D, de: Vector2, tecla: int) -> void:
	var eixo := "x" if tecla in [KEY_A, KEY_D] else "y"
	var sinal := 1 if tecla in [KEY_D, KEY_S] else -1
	await _ir(de.x, de.y)
	await _segurar(tecla, 25)
	var antes: float = (porta.position[eixo] - j.position[eixo]) * sinal
	await _segurar(KEY_E, 2)
	var abriu: bool = porta.aberta
	await _segurar(tecla, 28)
	var depois: float = (j.position[eixo] - porta.position[eixo]) * sinal
	_conferir("%s: bloqueia, abre e da passagem" % porta.name, antes > 0 and abriu and depois > 16, [antes, abriu, depois])


func _rodar() -> void:
	var cena: Node2D = load("res://cenas/cidade.tscn").instantiate()
	root.add_child(cena)
	j = cena.get_node("Jogador")
	var portas: Node = cena.get_node("Portas")
	var cobertura: CanvasItem = cena.get_node("Cobertura")
	var fundos: Node2D = portas.get_node("PortaDosFundos")
	await _quadros(10)
	_conferir("fundos escondidos no inicio", cobertura.visible)
	_gravar(cena)

	await _atravessar(fundos, Vector2(18.5, 12.8), KEY_A)
	_conferir("fundos aparecem com a porta aberta", not cobertura.visible)
	await _ir(15.4, 12.8)
	await _segurar(KEY_E, 2)
	_conferir("porta dos fundos fecha por dentro", not fundos.aberta and not cobertura.visible)
	await _atravessar(portas.get_node("PortaDaPizzaria"), Vector2(19, 18.8), KEY_S)
	_conferir("fundos escondidos de novo", cobertura.visible)
	_conferir("saiu para a calcada", j.position.y > 20 * T, j.position / T)
	await _atravessar(portas.get_node("PortaDaDelegacia"), Vector2(54, 21), KEY_W)
	await _atravessar(portas.get_node("PortaDoDelegado"), Vector2(58, 12.8), KEY_D)
	await _atravessar(portas.get_node("CelaA"), Vector2(47.5, 14), KEY_W)
	await _atravessar(portas.get_node("CelaB"), Vector2(51.5, 14), KEY_W)
	await _atravessar(portas.get_node("PortaDaCasa"), Vector2(10.5, 44), KEY_W)
	await _atravessar(portas.get_node("PortaDoQuarto"), Vector2(14, 35.8), KEY_A)
	await _atravessar(portas.get_node("PortaDoBanheiro"), Vector2(8, 35.8), KEY_A)

	await _ir(74, 21.5)
	await _segurar(KEY_D, 40)
	_conferir("beira do mapa segura o jogador", j.position.x < 76 * T, j.position / T)
	await _ir(35, 24)
	_tecla(KEY_D, true)
	_tecla(KEY_W, true)
	await _quadros(4)
	_conferir("diagonal nao e mais rapida", absf(j.velocity.length() - 180) < 1, j.velocity.length())
	_tecla(KEY_D, false)
	_tecla(KEY_W, false)
	_conferir("nome do lugar", cena.lugar_em(Vector2(54, 15) * T) == "Delegacia" and cena.lugar_em(Vector2(35, 24) * T) == "Rua")
	var est: Node = root.get_node("Estado")
	_conferir("reais", est.em_reais(0) == "R$ 0,00" and est.em_reais(150_00) == "R$ 150,00" and est.em_reais(1234567_89) == "R$ 1.234.567,89" and est.em_reais(-1005) == "-R$ 10,05", est.em_reais(1234567_89))
	_conferir("so paga se tiver", not est.pagar(150_01) and est.pagar(50_00) and est.dinheiro_limpo == 100_00)
	est.ganhar(30_00, true)
	_conferir("dinheiro sujo separado", est.dinheiro_sujo == 30_00 and est.dinheiro_limpo == 100_00)
	est.barriga = 50.0
	est.vida = 60.0
	est.passar_tempo(48)
	_conferir("fome aumenta com o tempo", absf(est.barriga - 40) < 0.01 and est.vida == 60.0, est.barriga)
	est.passar_tempo(1000)
	est.passar_tempo(10)
	_conferir("barriga vazia tira vida", est.barriga == 0.0 and est.vida < 60 and est.com_fome(), est.vida)
	est.passar_tempo(100000)
	_conferir("vida nao passa do minimo", est.vida == 5.0, est.vida)
	for g: Array in [["DaPizzaria", Vector2(17.5, 12.5)], ["DaCasa", Vector2(13.5, 34.5)]]:
		est.barriga = 20.0
		await _ir(g[1].x, g[1].y)
		await _segurar(KEY_W, 10)
		var dica: String = j.get_node("Dica").text
		await _segurar(KEY_E, 2)
		_conferir("comer na geladeira " + g[0], dica == "E: comer" and est.barriga > 59, [dica, est.barriga])
	_conferir("hud na tela", cena.get_node("Tela/Hud").icones != null)
	_alcance(cena.get_node("ParedesEMoveis"))
	print("FALHAS: %d" % falhas)
	quit(falhas)


## Espalha a partir do inicio pelos quadros livres (portas contam como livres).
func _alcance(moveis: TileMapLayer) -> void:
	var area := Rect2i(0, 0, 76, 55)
	var vistos := {Vector2i(19, 12): true}
	var fila := [Vector2i(19, 12)]
	while fila:
		var c: Vector2i = fila.pop_back()
		for v in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var n: Vector2i = c + v
			if not area.has_point(n) or vistos.has(n):
				continue
			var d := moveis.get_cell_tile_data(n)
			if d and d.get_collision_polygons_count(0) > 0:
				continue
			vistos[n] = true
			fila.append(n)
	var alvos := {
		"fundos": Vector2i(15, 11), "cela A": Vector2i(47, 10), "cela B": Vector2i(51, 10), "sala do delegado": Vector2i(61, 13),
		"arquivos da delegacia": Vector2i(56, 10), "quarto": Vector2i(9, 34), "banheiro": Vector2i(5, 35), "cozinha da casa": Vector2i(13, 34),
		"sala da casa": Vector2i(9, 40), "praca": Vector2i(46, 37), "rua de baixo": Vector2i(20, 47), "atras da pizzaria": Vector2i(18, 7),
		"patio da delegacia": Vector2i(40, 18),
	}
	for a: String in alvos:
		_conferir("da para chegar: " + a, vistos.has(alvos[a]))


## Desenha o mapa inteiro na CPU. As luzes entram depois, em Python.
func _gravar(cena: Node2D) -> void:
	var tela := Image.create(76 * T, 55 * T, false, Image.FORMAT_RGBA8)
	var tiles: Image = load("res://arte/tiles.png").get_image()
	tiles.convert(Image.FORMAT_RGBA8)
	var sprites := func(no: Node) -> void:
		var s: Sprite2D = no.get_node("Sprite2D")
		var im := s.texture.get_image()
		im.convert(Image.FORMAT_RGBA8)
		var tam := Vector2i(im.get_width() / s.hframes, im.get_height() / s.vframes)
		tela.blend_rect(im, Rect2i(s.frame_coords * tam, tam), Vector2i(s.global_position) - tam / 2)
	for no in cena.get_children():
		if no is TileMapLayer:
			for cel: Vector2i in no.get_used_cells():
				tela.blend_rect(tiles, Rect2i(no.get_cell_atlas_coords(cel) * T, Vector2i(T, T)), cel * T)
		elif no.name == "Portas":
			for p in no.get_children():
				sprites.call(p)
		elif no.has_node("Sprite2D"):
			sprites.call(no)
	tela.save_png(SAIDA + "cidade.png")
	Minimapa.gerar_imagem(cena.get_node("Chao"), cena.get_node("ParedesEMoveis")).save_png(SAIDA + "minimapa.png")
	var luzes := []
	for l: PointLight2D in cena.find_children("*", "PointLight2D", true, false):
		luzes.append([l.position.x, l.position.y, 64.0 * l.texture_scale, l.color.r * l.energy, l.color.g * l.energy, l.color.b * l.energy])
	var amb: Color = cena.get_node("Ambiente").color
	FileAccess.open(SAIDA + "cidade.json", FileAccess.WRITE).store_string(JSON.stringify({"luzes": luzes, "ambiente": [amb.r, amb.g, amb.b]}))
