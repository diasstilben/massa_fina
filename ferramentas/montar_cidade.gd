extends SceneTree
# Monta tileset e cenas do bairro. Depois tudo se edita na Godot.

const PASTA := "res://ferramentas/"
const T := 32
const LARGURA := 76
const ALTURA := 55

# '.' e chao; '#' e parede; E, d e g sao vaos de porta; o resto esta em MOVEIS
const PREDIOS := {
	"pizzaria": {"em": Vector2i(12, 9), "planta": [
		"#############",
		"#############",
		"#A.t#iF...PG#",
		"#...d.......#",
		"#...#.......#",
		"#####BBKB...#",
		"#####.......#",
		"#...........#",
		"#.cMC..cMC..#",
		"#v.........v#",
		"######EE#####",
	], "piso": "salao", "salas": [[0, 0, 5, 6, "fundos"], [5, 0, 8, 6, "cozinha"]]},
	"delegacia": {"em": Vector2i(45, 7), "planta": [
		"###################",
		"###################",
		"#..t#..t#aa.az#h.a#",
		"#x..#x..#.....#.O.#",
		"#...#...#.....#D..#",
		"#=g=#=g=#.....d...#",
		"#.............#...#",
		"#.e...e...e...#..v#",
		"#.O...O...O...#####",
		"#.............#####",
		"#BBBKBBBB.........#",
		"#v...........m...v#",
		"########EE#########",
	], "piso": "dp", "salas": [[0, 0, 8, 6, "fundos"], [14, 0, 5, 9, "madeira"]]},
	# de frente para a pizzaria: a porta da para a rua de cima
	"casa": {"em": Vector2i(13, 31), "planta": [
		"######E######",
		"######E######",
		"#vr.....lGfi#",
		"#...........#",
		"#...........#",
		"#.s......cMC#",
		"####E########",
		"####E########",
		"#.w..k.b.#qt#",
		"#n.......d..#",
		"#v...e.O.#.u#",
		"#############",
	], "piso": "madeira", "salas": [[9, 6, 4, 6, "azulejo"], [8, 0, 5, 6, "cozinha"]]},
}
# letra: nome, largura, altura, camada das linhas de cima ("solido" = tudo bloqueia)
const MOVEIS := {
	"A": ["caixote", 1, 1, ""], "G": ["geladeira", 1, 2, "Detalhes"], "F": ["forno", 3, 2, "Detalhes"],
	"P": ["bancada", 1, 1, ""], "B": ["balcao", 1, 1, ""],
	"K": ["caixa", 1, 1, ""], "c": ["cadeira_e", 1, 1, ""], "M": ["mesa", 1, 1, ""], "C": ["cadeira_d", 1, 1, ""],
	"v": ["vaso", 1, 1, ""], "t": ["privada", 1, 1, ""], "q": ["pia_b", 1, 1, ""], "u": ["chuveiro", 1, 1, ""],
	"n": ["cama", 1, 2, "solido"], "w": ["guarda_roupa", 1, 2, "Detalhes"], "k": ["estante", 1, 2, "Detalhes"],
	"e": ["mesa_pc", 2, 1, ""], "O": ["cad_esc", 1, 1, ""], "f": ["fogao", 1, 1, ""], "i": ["pia_coz", 1, 1, ""],
	"l": ["lixeira", 1, 1, ""], "r": ["tv", 2, 1, ""], "s": ["sofa", 2, 1, ""], "x": ["beliche", 1, 2, "solido"],
	"a": ["arquivo", 1, 2, "Detalhes"], "z": ["bebedouro", 1, 2, "Detalhes"], "h": ["bandeira", 1, 2, "Detalhes"],
	"b": ["bau", 1, 1, ""], "D": ["mesa_chefe", 2, 1, ""], "m": ["banco", 2, 1, ""], "=": ["grade", 1, 1, ""],
}
# fica embaixo da pizzaria e tem a mesma largura
const BUNKER := {"em": Vector2i.ZERO, "planta": [
	"#############",
	"#############",
	"#...........#",
	"#...........#",
	"#...........#",
	"#...........#",
	"#...........#",
	"#...........#",
	"#...........#",
	"#############",
]}
# cena, x e y do centro em quadros
const PORTAS := {
	"PortaDosFundos": ["porta", 16.5, 12.5], "PortaDaPizzaria": ["porta_dupla", 19.0, 19.5],
	"PortaDaDelegacia": ["porta_dupla", 54.0, 19.5], "PortaDoDelegado": ["porta", 59.5, 12.5],
	"CelaA": ["porta_grade", 47.5, 12.5], "CelaB": ["porta_grade", 51.5, 12.5],
	"PortaDaCasa": ["porta_simples", 19.5, 32.5], "PortaDoBanheiro": ["porta", 22.5, 40.5],
	"PortaDoQuarto": ["porta_simples", 17.5, 38.5],
}
# x, y, largura e altura do telhado, cor e fachada: so cenario
const CASAS := [
	[1, 12, 8, 7, "a", ["lisa", "janela", "lisa", "porta", "lisa", "janela", "janela", "lisa"]],
	[67, 11, 8, 8, "b", ["loja", "loja", "loja", "lisa", "porta", "lisa", "janela", "lisa"]],
	[2, 33, 9, 9, "d", ["lisa", "janela", "janela", "lisa", "porta", "lisa", "janela", "janela", "lisa"]],
	[58, 34, 8, 8, "c", ["lisa", "porta", "lisa", "janela", "janela", "lisa", "janela", "lisa"]],
	[67, 33, 8, 9, "a", ["janela", "lisa", "loja", "loja", "loja", "lisa", "porta", "lisa"]],
]
const ARVORES := [
	[1, 2], [6, 1], [11, 3], [16, 1], [21, 3], [26, 1], [28, 8], [41, 1], [46, 2], [52, 1], [58, 2], [64, 1], [70, 2],
	[26, 10], [64, 12], [0, 34], [27, 34], [29, 36], [41, 30], [54, 30], [41, 39], [54, 39], [48, 29],
	[3, 53], [12, 52], [21, 53], [29, 52], [42, 53], [50, 52], [59, 53], [68, 52],
]
# nome, x, y, largura, altura, camada de cima
const OBJETOS := [
	["fonte", 47, 34, 3, 3, "solido"],
	["banco", 43, 35, 2, 1, ""], ["banco", 52, 35, 2, 1, ""], ["banco", 47, 40, 2, 1, ""],
	["poste", 10, 19, 1, 3, "NaFrente"], ["poste", 29, 19, 1, 3, "NaFrente"], ["poste", 43, 19, 1, 3, "NaFrente"],
	["poste", 65, 19, 1, 3, "NaFrente"], ["poste", 12, 42, 1, 3, "NaFrente"], ["poste", 45, 42, 1, 3, "NaFrente"],
	["poste", 66, 42, 1, 3, "NaFrente"], ["orelhao", 27, 19, 1, 2, "NaFrente"], ["orelhao", 56, 42, 1, 2, "NaFrente"],
	["carro_a", 5, 22, 3, 2, "Detalhes"], ["carro_b", 24, 25, 3, 2, "Detalhes"], ["carro_c", 67, 22, 3, 2, "Detalhes"],
	["carro_b", 22, 45, 3, 2, "Detalhes"], ["carro_a", 60, 48, 3, 2, "Detalhes"], ["carro_c", 8, 48, 3, 2, "Detalhes"],
	["viatura", 41, 13, 3, 2, "Detalhes"], ["viatura", 41, 16, 3, 2, "Detalhes"], ["viatura", 48, 22, 3, 2, "Detalhes"],
]
# nome, x, y, largura, camada
const ENFEITES := [
	["prateleira", 22, 10, 1, "Detalhes"], ["quadro", 14, 15, 1, "Detalhes"], ["mural", 60, 16, 1, "Detalhes"],
	["toldo", 17, 19, 4, "NaFrente"], ["placa_mf", 13, 19, 3, "Detalhes"], ["placa_dp", 49, 19, 3, "Detalhes"],
]
# caixa d'agua (2x2), antena e claraboia em cima das casas
const TELHADOS := [
	["caixa_dagua", 5, 13, 2], ["antena", 2, 16, 1], ["claraboia", 71, 16, 1], ["caixa_dagua", 68, 12, 2], ["antena", 73, 13, 1],
	["caixa_dagua", 8, 34, 2], ["claraboia", 4, 38, 1], ["antena", 3, 34, 1], ["claraboia", 60, 39, 1], ["antena", 64, 35, 1],
	["caixa_dagua", 71, 35, 2], ["claraboia", 69, 39, 1],
]
const TAPETES := [[15, 34], [60, 11]]
const AVULSOS := {
	Vector2i(11, 18): "lixeira", Vector2i(25, 17): "caixote", Vector2i(25, 18): "caixote", Vector2i(10, 9): "moita",
	Vector2i(30, 10): "moita", Vector2i(30, 11): "moita", Vector2i(3, 9): "moita", Vector2i(65, 9): "moita",
	Vector2i(2, 32): "moita", Vector2i(0, 41): "moita", Vector2i(28, 32): "moita", Vector2i(30, 41): "moita",
	Vector2i(45, 32): "moita", Vector2i(51, 32): "moita", Vector2i(45, 38): "moita", Vector2i(51, 38): "moita",
	Vector2i(57, 35): "moita", Vector2i(66, 36): "lixeira", Vector2i(12, 41): "lixeira", Vector2i(44, 18): "lixeira",
	Vector2i(7, 54): "moita", Vector2i(17, 53): "moita", Vector2i(46, 54): "moita", Vector2i(64, 54): "moita",
}
const VARIACOES := {"grama": 6, "calcada": 4, "asfalto": 4, "terra": 3, "salao": 4, "cozinha": 3, "fundos": 4, "madeira": 3, "dp": 3, "azulejo": 2}

var atlas: Dictionary
var nome_de := {}
var sorteio := RandomNumberGenerator.new()


func _initialize() -> void:
	sorteio.seed = 21
	atlas = JSON.parse_string(FileAccess.get_file_as_string(PASTA + "atlas.json"))
	for nome: String in atlas:
		nome_de[_pos(nome)] = nome
	for p: String in PREDIOS:
		for linha: String in PREDIOS[p].planta:
			if linha.length() != PREDIOS[p].planta[0].length():
				push_error("Linha torta em %s: %s" % [p, linha])
				quit(1)
				return
	ProjectSettings.set_setting("application/run/main_scene", "res://cenas/inicio.tscn")
	ProjectSettings.set_setting("autoload/Estado", "*res://scripts/estado.gd")
	ProjectSettings.set_setting("autoload/Relogio", "*res://scripts/relogio.gd")
	ProjectSettings.set_setting("autoload/Som", "*res://scripts/som.gd")
	for i in 6:
		_acao("item_%d" % (i + 1), KEY_1 + i)
	_acao("pegar", KEY_Q)
	_acao("celular", KEY_C)
	_acao("dicas", KEY_H)
	_acao("pular", KEY_P)
	_ok(ProjectSettings.save(), "project.godot")
	var ts := _tileset()
	_salvar_cena(_porta("Porta", "porta", Vector2i(2, 1), Vector2(32, 32), Vector2(68, 40)), "res://cenas/porta.tscn")
	_salvar_cena(_porta("PortaDupla", "porta_dupla", Vector2i(1, 2), Vector2(64, 32), Vector2(60, 72)), "res://cenas/porta_dupla.tscn")
	_salvar_cena(_porta("PortaSimples", "porta_simples", Vector2i(1, 2), Vector2(32, 32), Vector2(36, 72)), "res://cenas/porta_simples.tscn")
	_salvar_cena(_porta("PortaGrade", "porta_grade", Vector2i(1, 2), Vector2(32, 32), Vector2(36, 72)), "res://cenas/porta_grade.tscn")
	_salvar_cena(_pessoa(), "res://cenas/pessoa.tscn")
	_salvar_cena(_bunker(ts), "res://cenas/bunker.tscn")
	_ajustar_camera()
	_salvar_cena(_cidade(ts), "res://cenas/cidade.tscn")
	_salvar_cena(_inicio(), "res://cenas/inicio.tscn")
	print("MONTAGEM OK")
	quit()


func _inicio() -> Control:
	var raiz := Control.new()
	raiz.name = "Inicio"
	raiz.set_script(load("res://scripts/tela_inicial.gd"))
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	raiz.icones = load("res://arte/itens.png")
	raiz.fundo = load("res://arte/inicio.png")
	raiz.logo = load("res://arte/logo.png")
	raiz.pizzas = load("res://arte/pizzas.png")
	raiz.carro = load("res://arte/besouro.png")
	raiz.dinheiro = load("res://arte/hud.png")
	return raiz


func _acao(nome: String, tecla: int) -> void:
	if not ProjectSettings.has_setting("input/" + nome):
		var ev := InputEventKey.new()
		ev.physical_keycode = tecla
		ProjectSettings.set_setting("input/" + nome, {"deadzone": 0.5, "events": [ev]})


func _ok(erro: int, o_que: String) -> void:
	if erro != OK:
		push_error("Falhou: %s (%d)" % [o_que, erro])
		quit(1)


func _pos(nome: String) -> Vector2i:
	if not atlas.has(nome):
		push_error("Sem quadro: " + nome)
		quit(1)
		return Vector2i.ZERO
	return Vector2i(int(atlas[nome][0]), int(atlas[nome][1]))


func _tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(T, T)
	ts.add_physics_layer()
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, "cor_mapa")
	ts.set_custom_data_layer_type(0, TYPE_COLOR)
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(1, "peso")
	ts.set_custom_data_layer_type(1, TYPE_FLOAT)
	var fonte := TileSetAtlasSource.new()
	fonte.texture = load("res://arte/tiles.png")
	fonte.texture_region_size = Vector2i(T, T)
	ts.add_source(fonte, 0)
	var m := T / 2.0
	for nome: String in atlas:
		fonte.create_tile(_pos(nome))
		var dados := fonte.get_tile_data(_pos(nome), 0)
		dados.set_custom_data("cor_mapa", Color(atlas[nome][3]))
		dados.set_custom_data("peso", _peso(nome))
		if atlas[nome][2]:
			dados.add_collision_polygon(0)
			dados.set_collision_polygon_points(0, 0, PackedVector2Array([
				Vector2(-m, -m), Vector2(m, -m), Vector2(m, m), Vector2(-m, m)]))
	_ok(ResourceSaver.save(ts, "res://arte/tileset.tres"), "tileset")
	return ResourceLoader.load("res://arte/tileset.tres", "", ResourceLoader.CACHE_MODE_REPLACE)


## Quanto custa para uma pessoa andar em cima: elas preferem a calcada e a faixa.
func _peso(nome: String) -> float:
	for p: Array in [["calcada", 1.0], ["faixa", 1.1], ["salao", 2.0], ["terra", 3.0], ["grama", 5.0], ["asfalto", 8.0], ["rua", 8.0], ["meio_fio", 8.0]]:
		if nome.begins_with(p[0]):
			return p[1]
	return 30.0


func _pessoa() -> Node:
	var p := Node2D.new()
	p.name = "Pessoa"
	p.set_script(load("res://scripts/pessoa.gd"))
	p.pizzas = load("res://arte/pizzas.png")
	p.itens = load("res://arte/itens.png")
	var s := Sprite2D.new()
	s.texture = load("res://arte/gente.png")
	s.hframes = s.texture.get_width() / 32
	s.vframes = 4
	s.position = Vector2(0, -18)
	_filho(p, s, "Sprite2D")
	var uso := Area2D.new()
	_filho(p, uso, "AreaDeUso")
	# Comprida para cima, para alcancar por cima do balcao
	_forma(uso, Vector2(44, 84), Vector2(0, -14))
	var balao := Node2D.new()
	balao.z_index = 5
	balao.material = _sem_luz()
	_filho(p, balao, "Balao")
	return p


## Material que ignora a escuridao da noite.
func _sem_luz() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return m


func _filho(pai: Node, no: Node, nome: String) -> Node:
	no.name = nome
	pai.add_child(no)
	return no


func _forma(pai: Node, tamanho: Vector2, pos := Vector2.ZERO) -> void:
	var ret := RectangleShape2D.new()
	ret.size = tamanho
	var c := CollisionShape2D.new()
	c.shape = ret
	c.position = pos
	_filho(pai, c, "CollisionShape2D")


func _porta(nome: String, imagem: String, quadros: Vector2i, corpo: Vector2, uso_: Vector2) -> Node:
	var p := StaticBody2D.new()
	p.name = nome
	p.set_script(load("res://scripts/porta.gd"))
	var s := Sprite2D.new()
	s.texture = load("res://arte/%s.png" % imagem)
	s.hframes = quadros.x
	s.vframes = quadros.y
	_filho(p, s, "Sprite2D")
	_forma(p, corpo)
	var uso := Area2D.new()
	_filho(p, uso, "AreaDeUso")
	_forma(uso, uso_)
	var vao := Area2D.new()
	vao.collision_mask = 2
	_filho(p, vao, "Vao")
	_forma(vao, corpo)
	return p


func _ajustar_camera() -> void:
	var j: Node = load("res://cenas/jogador.tscn").instantiate()
	var cam: Camera2D = j.get_node("Camera2D")
	cam.limit_right = LARGURA * T
	cam.limit_bottom = ALTURA * T
	for nome: String in ["NaBicicleta", "Lanterna", "NaMao"]:
		if j.has_node(nome):
			j.get_node(nome).free()
	j.roupas.assign({"casa": load("res://arte/jogador_casa.png"), "pizzaria": load("res://arte/jogador.png"), "bunker": load("res://arte/jogador_bunker.png")})
	j.pedalando.assign({"casa": load("res://arte/jogador_bicicleta_casa.png"), "pizzaria": load("res://arte/jogador_bicicleta.png")})
	var bici := Sprite2D.new()
	bici.texture = load("res://arte/jogador_bicicleta.png")
	bici.hframes = 4
	bici.vframes = 4
	bici.position = Vector2(0, -20)
	bici.visible = false
	_filho(j, bici, "NaBicicleta")
	j.move_child(bici, 1)
	var luz := PointLight2D.new()
	luz.texture = _textura_de_luz()
	luz.color = Color("#fff0c4")
	luz.energy = 0.85
	luz.position = Vector2(0, -14)
	luz.visible = false
	_filho(j, luz, "Lanterna")
	var na_mao := Sprite2D.new()
	na_mao.texture = load("res://arte/pizzas.png")
	na_mao.hframes = 9
	na_mao.position = Vector2(0, -8)
	na_mao.scale = Vector2(0.8, 0.8)
	na_mao.visible = false
	_filho(j, na_mao, "NaMao")
	_salvar_cena(j, "res://cenas/jogador.tscn")


func _camada(raiz: Node, ts: TileSet, nome: String, bloqueia := false) -> TileMapLayer:
	var c := TileMapLayer.new()
	c.tile_set = ts
	c.collision_enabled = bloqueia
	return _filho(raiz, c, nome) as TileMapLayer


func _variar(nome: String) -> String:
	if not VARIACOES.has(nome):
		return nome
	return "%s%d" % [nome, 0 if sorteio.randf() < 0.5 else sorteio.randi_range(0, VARIACOES[nome] - 1)]


func _chao_da_rua(x: int, y: int) -> String:
	var rua_v := x >= 33 and x <= 37
	var calc_v := x in [31, 32, 38, 39]
	for topo_rua: int in [22, 45]:
		var r := y - topo_rua
		if r >= 0 and r <= 4:
			if rua_v:
				return "asfalto"
			# A outra faixa liga a casa dele a pizzaria
			if calc_v or topo_rua == 22 and x in [18, 19]:
				return "faixa_h"
			return ["meio_fio", "asfalto", "rua", "asfalto", "meio_fio_b"][r]
		if r in [-2, -1, 5, 6]:
			return "faixa_v" if rua_v else "calcada"
	if rua_v:
		return ["meio_fio_e", "asfalto", "rua_v", "asfalto", "meio_fio_d"][x - 33] if y < 52 else "calcada"
	if calc_v:
		return "calcada"
	# do portao ate a porta da casa
	if y in [29, 30] and x >= 18 and x <= 20:
		return "calcada"
	# patio da delegacia, praca e becos
	if x >= 40 and x <= 44 and y >= 12 and y < 20:
		return "asfalto"
	if y >= 29 and y <= 42 and x >= 41 and x <= 55:
		if absi(x - 48) <= 3 and absi(y - 35) <= 3 or x in [48] or y in [35]:
			return "calcada"
		return "grama"
	if y < 20 and y >= 8 and x in [9, 10, 11, 25]:
		return "terra"
	if y >= 30 and y <= 42 and x in [11, 12, 56, 57, 66]:
		return "terra"
	return "grama"


func _cidade(ts: TileSet) -> Node:
	var raiz := Node2D.new()
	raiz.name = "Cidade"
	raiz.set_script(load("res://scripts/cidade.gd"))
	var chao := _camada(raiz, ts, "Chao")
	var bordas := _camada(raiz, ts, "Bordas")
	var marcas := _camada(raiz, ts, "Marcas")
	var sombras := _camada(raiz, ts, "Sombras")
	var moveis := _camada(raiz, ts, "ParedesEMoveis", true)
	var detalhes := _camada(raiz, ts, "Detalhes")
	var portas := _filho(raiz, Node2D.new(), "Portas")
	for nome: String in PORTAS:
		var porta: Node2D = load("res://cenas/%s.tscn" % PORTAS[nome][0]).instantiate()
		porta.position = Vector2(PORTAS[nome][1], PORTAS[nome][2]) * T
		_filho(portas, porta, nome)
	var pizzaria := Node2D.new()
	pizzaria.set_script(load("res://scripts/pizzaria.gd"))
	_filho(raiz, pizzaria, "Pizzaria")
	for u: Array in [["Caixa", "caixa", Vector2(19.5, 14.5), Vector2(36, 60)], ["Forno", "forno", Vector2(19.5, 12), Vector2(92, 36)], ["Forno2", "forno", Vector2(19.5, 8), Vector2(92, 36)]]:
		var no := Node2D.new()
		no.set_script(load("res://scripts/%s.gd" % u[1]))
		no.position = u[2] * T
		no.pizzaria = pizzaria
		_filho(raiz, no, u[0])
		var alcance := Area2D.new()
		_filho(no, alcance, "AreaDeUso")
		_forma(alcance, u[3])
	var despensa := _coisa(raiz, "Bancada", "bau", "", Vector2(22.5, 12) * T, Vector2(36, 36))
	despensa.lugar = "despensa"
	despensa.titulo = "Despensa"
	despensa.texto_da_dica = "E: abrir a despensa"
	for nome: String in ["Forno", "Forno2"]:
		var forno: Node2D = raiz.get_node(nome)
		forno.pizzas = load("res://arte/pizzas.png")
		forno.material = _sem_luz()
		forno.z_index = 5
		forno.ligado = nome == "Forno"
	var passa := _coisa(raiz, "PassaPrato", "passa_prato", "", Vector2(17.5, 14.4) * T, Vector2(30, 76))
	passa.pizzaria = pizzaria
	passa.pizzas = load("res://arte/pizzas.png")
	passa.z_index = 1
	var entregas := Node.new()
	entregas.set_script(load("res://scripts/entregas.gd"))
	_filho(raiz, entregas, "Entregas")
	var telefone := _coisa(raiz, "Telefone", "telefone", "", Vector2(18.6, 14.4) * T, Vector2(30, 76))
	telefone.entregas = entregas
	telefone.z_index = 1
	var bunker: Node2D = load("res://cenas/bunker.tscn").instantiate()
	bunker.position = bunker.POSICAO
	_filho(raiz, bunker, "Bunker")
	_coisa(raiz, "Alcapao", "escada", "alcapao", Vector2(13.5, 13.5) * T, Vector2(36, 36)).desce = true
	var policia := Node.new()
	policia.set_script(load("res://scripts/policia.gd"))
	_filho(raiz, policia, "Policia")
	var gente := Node2D.new()
	gente.set_script(load("res://scripts/gente.gd"))
	gente.cena_da_pessoa = load("res://cenas/pessoa.tscn")
	gente.y_sort_enabled = true
	_filho(raiz, gente, "Gente")
	var metas := Node.new()
	metas.set_script(load("res://scripts/metas.gd"))
	_filho(raiz, metas, "Metas")
	for n: String in ["Historia", "Encomendas", "Assaltantes", "Propina", "Rival", "DonaCida", "Missoes", "Equipe", "Prisao", "Parceiro", "Pedintes"]:
		var no := Node.new()
		no.set_script(load("res://scripts/%s.gd" % n.to_snake_case()))
		_filho(raiz, no, n)
	var escuridao := Node2D.new()
	escuridao.z_index = 3
	_filho(raiz, escuridao, "Escuridao")
	var disjuntor := _coisa(raiz, "Disjuntor", "disjuntor", "quadro_de_luz", Vector2(24.2, 19.9) * T, Vector2(34, 52))
	disjuntor.escuridao = escuridao
	disjuntor.z_index = 1
	_coisa(raiz, "Cama", "cama", "", Vector2(14.5, 40.3) * T, Vector2(56, 64))
	for m: Array in [["Mercadinho", "mercadinho", Vector2(68.5, 19.8), Vector2(96, 44)], ["Feira", "feira", Vector2(47.8, 32.4), Vector2(250, 44)]]:
		var mercado := _coisa(raiz, m[0], "mercado", "", m[2] * T, m[3])
		mercado.loja = m[1]
		mercado.material = _sem_luz()
		mercado.z_index = 2
	var bairro := Node2D.new()
	bairro.set_script(load("res://scripts/bairro.gd"))
	_filho(raiz, bairro, "Bairro")
	var fogueira := PointLight2D.new()
	fogueira.texture = _textura_de_luz()
	fogueira.color = Color("#ff9a4d")
	fogueira.energy = 1.1
	fogueira.texture_scale = 2.6
	fogueira.position = Vector2(51.5, 38.4) * T
	fogueira.visible = false
	_filho(raiz, fogueira, "LuzDaFogueira")
	var guia := Node2D.new()
	guia.set_script(load("res://scripts/guia.gd"))
	guia.material = _sem_luz()
	guia.z_index = 20
	_filho(raiz, guia, "Guia")
	var varanda := Node2D.new()
	varanda.set_script(load("res://scripts/varanda.gd"))
	varanda.material = _sem_luz()
	varanda.z_index = 3
	_filho(raiz, varanda, "Varanda")
	var a_casa := Node2D.new()
	a_casa.set_script(load("res://scripts/casa.gd"))
	_filho(raiz, a_casa, "Casa")
	var baguncas := _filho(a_casa, Node2D.new(), "Baguncas")
	# nome, tipo, lugar e o que esconde
	for b: Array in [["Caixas", 0, Vector2(18.6, 36.4), "raspadinha"], ["Roupa", 1, Vector2(17.2, 41.5), ""], ["Latas", 2, Vector2(17.6, 34.5), "1200"], ["Jornal", 3, Vector2(14.6, 35.2), ""],
		["Poeira", 4, Vector2(23.4, 35.0), "fita"], ["Caixas2", 0, Vector2(21.5, 34.6), ""], ["Roupa2", 1, Vector2(19.4, 40.4), "800"]]:
		var bagunca := _coisa(baguncas, b[0], "bagunca", "", b[2] * T, Vector2(36, 36))
		bagunca.tipo = b[1]
		bagunca.esconde = b[3]
	var usos := Node.new()
	usos.set_script(load("res://scripts/usos.gd"))
	_filho(raiz, usos, "Usos")
	var banheiros := _filho(raiz, Node2D.new(), "Banheiros")
	for b: Array in [["DaPizzaria", "Pizzaria", Vector2(15.5, 11.5)], ["DeCasa", "Casa", Vector2(24.5, 39.5)], ["DaCelaA", "Delegacia", Vector2(48.5, 9.5)], ["DaCelaB", "Delegacia", Vector2(52.5, 9.5)]]:
		_coisa(banheiros, b[0], "banheiro", "", b[2] * T, Vector2(30, 40)).lugar = b[1]
	var bicicleta := _coisa(raiz, "Bicicleta", "bicicleta", "", Vector2(21.5, 27.9) * T, Vector2(44, 24))
	var parada := Sprite2D.new()
	parada.texture = load("res://arte/bicicleta.png")
	parada.position.y = 4.0 - parada.texture.get_height() / 2.0
	_filho(bicicleta, parada, "Sprite2D")
	bicicleta.get_node("AreaDeUso").position.y = -8
	_coisa(raiz, "Evidencias", "evidencias", "caixa_provas", Vector2(56.5, 9.5) * T, Vector2(36, 56), Vector2(26, 20))
	var carga := _coisa(raiz, "Carga", "carga", "", Vector2(-3, 24) * T, Vector2(120, 56), Vector2(120, 22))
	carga.desenhos.assign({"carro": load("res://arte/carga_carro.png"), "caminhao": load("res://arte/carga_caminhao.png")})
	carga.itens = load("res://arte/itens.png")
	_filho(carga, Sprite2D.new(), "Sprite2D")
	carga.move_child(carga.get_node("Sprite2D"), 0)
	var caminhao := _coisa(raiz, "Caminhao", "caminhao", "", Vector2(-3, 24) * T, Vector2(140, 56), Vector2(124, 22))
	var bau_dele := Sprite2D.new()
	bau_dele.texture = load("res://arte/caminhao_feirao.png")
	bau_dele.position.y = -bau_dele.texture.get_height() / 2.0 + 6.0
	_filho(caminhao, bau_dele, "Sprite2D")
	caminhao.move_child(bau_dele, 0)
	var jogador: Node2D = load("res://cenas/jogador.tscn").instantiate()
	# Acorda do lado da cama
	jogador.position = Vector2(15.5, 40.6) * T
	_filho(raiz, jogador, "Jogador")
	# Copas, folhas altas e toldos passam na frente do jogador
	var frente := _camada(raiz, ts, "NaFrente")
	var camadas := {"Detalhes": detalhes, "NaFrente": frente, "solido": moveis, "": moveis}

	# --- chao de fora ---
	var tipo := {}
	for y in ALTURA:
		for x in LARGURA:
			tipo[Vector2i(x, y)] = _chao_da_rua(x, y)
	var dentro := {}
	for p: String in PREDIOS:
		var pr: Dictionary = PREDIOS[p]
		for ly in pr.planta.size():
			for lx: int in pr.planta[0].length():
				var piso: String = pr.piso
				for s: Array in pr.salas:
					if Rect2i(s[0], s[1], s[2], s[3]).has_point(Vector2i(lx, ly)):
						piso = s[4]
				tipo[pr.em + Vector2i(lx, ly)] = piso
				dentro[pr.em + Vector2i(lx, ly)] = true
	for c: Vector2i in tipo:
		chao.set_cell(c, 0, _pos(_variar(tipo[c])))
		if dentro.has(c):
			continue
		var s := sorteio.randf()
		if tipo[c] in ["calcada", "terra"]:
			var m := 0
			var vizinhos := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
			for i in 4:
				if tipo.get(c + vizinhos[i], "") == "grama":
					m |= 1 << i
			if m:
				bordas.set_cell(c, 0, _pos("franja%d" % m))
			if s < 0.09:
				marcas.set_cell(c, 0, _pos(["m_folhas", "m_papel", "m_rachadura", "m_rachadura", "m_poca"][sorteio.randi() % 5]))
		elif tipo[c] == "asfalto" and s < 0.07:
			marcas.set_cell(c, 0, _pos(["m_oleo", "m_rachadura", "m_poca", "m_bueiro"][sorteio.randi() % 4]))
		elif tipo[c] == "grama" and s < 0.24:
			marcas.set_cell(c, 0, _pos(["m_tufo", "m_tufo", "m_flores", "m_pedras", "m_folhas"][sorteio.randi() % 5]))

	# --- predios com interior ---
	for p: String in PREDIOS:
		_predio(PREDIOS[p], moveis, camadas)
	for t in TAPETES:
		for j in 2:
			for i in 3:
				marcas.set_cell(Vector2i(t[0] + i, t[1] + j), 0, _pos("tapete_%d_%d" % [i, j]))

	# --- casas de cenario, cercas, arvores e objetos ---
	for casa: Array in CASAS:
		for i: int in casa[2]:
			for k: int in casa[3]:
				var m := (1 if k > 0 else 0) | (2 if k < casa[3] - 1 else 0) | (4 if i > 0 else 0) | (8 if i < casa[2] - 1 else 0)
				moveis.set_cell(Vector2i(casa[0] + i, casa[1] + k), 0, _pos("telhado%d" % m))
			moveis.set_cell(Vector2i(casa[0] + i, casa[1] + casa[3]), 0, _pos("casa_%s_%s" % [casa[4], casa[5][i]]))
	for x in LARGURA:
		if x < 31 or x > 39:
			moveis.set_cell(Vector2i(x, 5), 0, _pos("cerca"))
		if x < 31 and x not in [18, 19, 20] or x > 56:
			moveis.set_cell(Vector2i(x, 29), 0, _pos("cerca"))
	for e: Array in TELHADOS:
		for k: int in e[3]:
			for i: int in e[3]:
				detalhes.set_cell(Vector2i(e[1] + i, e[2] + k), 0, _pos(e[0] if e[3] == 1 else "%s_%d_%d" % [e[0], i, k]))
	for a: Array in ARVORES:
		_objeto(["arvore", a[0], a[1], 2, 2, "NaFrente"], moveis, camadas)
	for o: Array in OBJETOS:
		_objeto(o, moveis, camadas)
	for c: Vector2i in AVULSOS:
		moveis.set_cell(c, 0, _pos(AVULSOS[c]))
	for e: Array in ENFEITES:
		for i: int in e[3]:
			camadas[e[4]].set_cell(Vector2i(e[1] + i, e[2]), 0, _pos(e[0] if e[3] == 1 else "%s_%d_0" % [e[0], i]))

	# --- sombras, a partir do que ja foi colocado ---
	_sombrear(moveis, sombras, Rect2i(0, 0, LARGURA, ALTURA))

	_fundos(raiz)
	var geladeiras := _filho(raiz, Node2D.new(), "Geladeiras")
	for g: Array in [
		["DaPizzaria", 23.5, 12.0, "Geladeira da pizzaria", {"pizza": 3, "coxinha": 3, "pudim": 2, "guarana": 4, "cerveja": 4}],
		["DaCozinhaNova", 17.5, 7.5, "Geladeira de bebidas", {"guarana": 8, "cerveja": 6, "agua_de_coco": 4, "acai": 2, "pastel": 3}],
		["DaCasa", 22.5, 33.5, "Geladeira de casa", {"leite_estragado": 1, "pizza": 1, "marmita": 0, "coxinha": 0, "banana": 2, "guarana": 0}],
	]:
		var gel := Node2D.new()
		gel.set_script(load("res://scripts/geladeira.gd"))
		gel.position = Vector2(g[1], g[2]) * T
		gel.titulo = g[3]
		gel.estoque.assign(g[4])
		if g[0] != "DaCasa":
			gel.pizzaria = pizzaria
		gel.ligada = g[0] != "DaCozinhaNova"
		_filho(geladeiras, gel, g[0])
		var uso := Area2D.new()
		_filho(gel, uso, "AreaDeUso")
		_forma(uso, Vector2(28, 20), Vector2(0, 4 if g[0] == "DaPizzaria" else 20))
	var bau := Node2D.new()
	bau.set_script(load("res://scripts/bau.gd"))
	bau.position = Vector2(20.5, 39.5) * T
	_filho(raiz, bau, "Bau")
	var usar_bau := Area2D.new()
	_filho(bau, usar_bau, "AreaDeUso")
	_forma(usar_bau, Vector2(40, 40))
	_limites(raiz)
	_luzes(raiz)

	var cobertura := ColorRect.new()
	cobertura.color = Color("#15100f")
	cobertura.position = Vector2(13, 11) * T
	cobertura.size = Vector2(3, 3) * T
	cobertura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_filho(raiz, cobertura, "Cobertura")

	var tela := CanvasLayer.new()
	_filho(raiz, tela, "Tela")
	var escuro := ColorRect.new()
	escuro.color = Color(0, 0, 0, 0)
	escuro.set_anchors_preset(Control.PRESET_FULL_RECT)
	escuro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var chuva := Control.new()
	chuva.set_script(load("res://scripts/chuva.gd"))
	chuva.set_anchors_preset(Control.PRESET_FULL_RECT)
	chuva.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chuva.visible = false
	_filho(tela, chuva, "Chuva")
	_filho(tela, escuro, "Escuro")
	# Primeiro na lista, para a HUD e o minimapa ficarem por cima
	for m: Array in [["TelaGeladeira", "tela_geladeira"], ["TelaBau", "tela_bau"], ["Celular", "celular"], ["TelaPlantar", "tela_plantar"], ["TelaLavar", "tela_lavar"], ["TelaSuborno", "tela_suborno"], ["TelaConversa", "tela_conversa"], ["TelaMercado", "tela_mercado"]]:
		var menu := Control.new()
		menu.set_script(load("res://scripts/%s.gd" % m[1]))
		menu.icones = load("res://arte/itens.png")
		menu.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		menu.set_anchors_preset(Control.PRESET_FULL_RECT)
		menu.visible = false
		if m[0] in ["TelaLavar", "TelaSuborno"]:
			menu.dinheiro = load("res://arte/hud.png")
		if m[0] in ["TelaSuborno", "TelaConversa"]:
			menu.gente = load("res://arte/gente.png")
		if m[0] == "TelaConversa":
			menu.pizzas = load("res://arte/pizzas.png")
		if m[0] == "Celular":
			menu.apps = load("res://arte/apps.png")
			menu.contatos = load("res://arte/contatos.png")
			menu.papel = load("res://arte/papel_de_parede.png")
			menu.cartao = load("res://arte/cartao.png")
			menu.desenhos_das_obras = load("res://arte/obras.png")
		_filho(tela, menu, m[0])
	var minimapa := Control.new()
	minimapa.set_script(load("res://scripts/minimapa.gd"))
	minimapa.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	minimapa.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	minimapa.offset_left = -188
	minimapa.offset_right = -14
	minimapa.offset_top = 14
	minimapa.offset_bottom = 170
	minimapa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_filho(tela, minimapa, "Minimapa")
	var suspeita := Control.new()
	suspeita.set_script(load("res://scripts/barra_suspeita.gd"))
	suspeita.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	suspeita.offset_left = -186
	suspeita.offset_right = -14
	suspeita.offset_top = 174
	suspeita.offset_bottom = 194
	suspeita.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_filho(tela, suspeita, "Suspeita")
	var popularidade := Control.new()
	popularidade.set_script(load("res://scripts/barra_popularidade.gd"))
	popularidade.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	popularidade.offset_left = -186
	popularidade.offset_right = -14
	popularidade.offset_top = 197
	popularidade.offset_bottom = 217
	popularidade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_filho(tela, popularidade, "Popularidade")
	var andar := Control.new()
	andar.set_script(load("res://scripts/painel_andar.gd"))
	andar.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	andar.offset_left = -188
	andar.offset_right = -14
	andar.offset_top = 223
	andar.offset_bottom = 353
	andar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	andar.itens = load("res://arte/itens.png")
	andar.pizzas = load("res://arte/pizzas.png")
	andar.plantas = load("res://arte/plantas.png")
	andar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var palpebras := Control.new()
	palpebras.set_script(load("res://scripts/palpebras.gd"))
	palpebras.set_anchors_preset(Control.PRESET_FULL_RECT)
	palpebras.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_filho(tela, palpebras, "Palpebras")
	_filho(tela, andar, "PainelAndar")
	var avisos := Control.new()
	avisos.set_script(load("res://scripts/avisos.gd"))
	avisos.itens = load("res://arte/itens.png")
	avisos.pizzas = load("res://arte/pizzas.png")
	avisos.dinheiro = load("res://arte/hud.png")
	avisos.gente = load("res://arte/gente.png")
	avisos.contatos = load("res://arte/contatos.png")
	avisos.blocos = load("res://arte/tiles.png")
	avisos.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	avisos.position = Vector2(14, 14)
	avisos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_filho(tela, avisos, "Avisos")
	var dicas := Control.new()
	dicas.set_script(load("res://scripts/barra_dicas.gd"))
	dicas.itens = load("res://arte/itens.png")
	dicas.obras = load("res://arte/obras.png")
	dicas.contatos = load("res://arte/contatos.png")
	dicas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	dicas.set_anchors_preset(Control.PRESET_CENTER_TOP)
	dicas.offset_left = -198
	dicas.offset_right = 198
	dicas.offset_top = 14
	dicas.offset_bottom = 74
	dicas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_filho(tela, dicas, "BarraDicas")
	var hud := Control.new()
	hud.set_script(load("res://scripts/hud.gd"))
	hud.icones = load("res://arte/hud.png")
	hud.itens = load("res://arte/itens.png")
	hud.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	hud.offset_left = 12
	hud.offset_right = 12 + hud.TAMANHO.x
	hud.offset_top = -12 - hud.TAMANHO.y
	hud.offset_bottom = -12
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_filho(tela, hud, "Hud")
	# Por cima de tudo
	var pausa := Control.new()
	pausa.set_script(load("res://scripts/tela_pausa.gd"))
	pausa.icones = load("res://arte/itens.png")
	pausa.pizzas = load("res://arte/pizzas.png")
	pausa.dinheiro = load("res://arte/hud.png")
	pausa.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pausa.set_anchors_preset(Control.PRESET_FULL_RECT)
	pausa.visible = false
	_filho(tela, pausa, "TelaPausa")
	var preso := Control.new()
	preso.set_script(load("res://scripts/tela_prisao.gd"))
	preso.icones = load("res://arte/itens.png")
	preso.camburao = load("res://arte/camburao.png")
	preso.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	preso.set_anchors_preset(Control.PRESET_FULL_RECT)
	preso.visible = false
	_filho(tela, preso, "TelaPrisao")
	var abertura := Control.new()
	abertura.set_script(load("res://scripts/tela_abertura.gd"))
	abertura.icones = load("res://arte/itens.png")
	abertura.desenhos = load("res://arte/abertura.png")
	abertura.gente = load("res://arte/gente.png")
	abertura.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	abertura.set_anchors_preset(Control.PRESET_FULL_RECT)
	abertura.visible = false
	_filho(tela, abertura, "TelaAbertura")
	raiz.etapas = _etapas_da_pizzaria(ts)
	return raiz


# --- as obras que mudam o mapa ---

## Mesas e vasos que cada nivel do salao acrescenta.
const SALAO_NOVO := [
	{"mesas": [[8, 17], [8, 14]], "vasos": [[7, 13], [7, 18]]},
	{"mesas": [[8, 17], [8, 14], [3, 17], [3, 14]], "vasos": [[2, 13], [2, 18]]},
	{"mesas": [[8, 17], [8, 14], [3, 17], [3, 14], [3, 11], [8, 11]], "vasos": [[2, 10], [2, 18], [11, 10]]},
]


## Cada obra vira uma etapa pronta, que scripts/ampliacao.gd so copia para o mapa.
func _etapas_da_pizzaria(ts: TileSet) -> Dictionary:
	var salao: Array[Dictionary] = []
	for nivel in [1, 2, 3]:
		salao.append(_etapa(ts, _pizzaria_maior(nivel, false, false), Rect2i(1, 8, 13, 13)))
	return {
		"salao": salao,
		"cozinha": _etapa(ts, _pizzaria_maior(0, true, false), Rect2i(16, 5, 9, 6)),
		"forno2": _etapa(ts, _pizzaria_maior(0, true, true), Rect2i(18, 6, 3, 3)),
		"geladeira2": _etapa(ts, _pizzaria_maior(0, true, true), Rect2i(17, 6, 1, 3)),
	}


## A planta da pizzaria com as obras: uma letra por quadro do mapa, como em PREDIOS.
func _pizzaria_maior(salao: int, cozinha: bool, aparelhos: bool) -> Dictionary:
	var pr: Dictionary = PREDIOS.pizzaria
	var mapa := {}
	for y in pr.planta.size():
		for x: int in pr.planta[0].length():
			mapa[pr.em + Vector2i(x, y)] = pr.planta[y][x]
	if salao:
		var fora: Rect2i = load("res://scripts/pizzaria.gd").SALOES[salao - 1]
		for y in range(fora.position.y, fora.end.y):
			for x in range(fora.position.x, fora.end.x):
				# A parede da coluna 12 so cai na altura do salao; em cima dela ficam os fundos
				var parede := x == fora.position.x or y < fora.position.y + 2 or y == 19 or x == 12 and y < 16
				mapa[Vector2i(x, y)] = "#" if parede else "."
		for m: Array in SALAO_NOVO[salao - 1].mesas:
			for i in 3:
				mapa[Vector2i(m[0] + i, m[1])] = "cMC"[i]
		for v: Array in SALAO_NOVO[salao - 1].vasos:
			mapa[Vector2i(v[0], v[1])] = "v"
	if cozinha:
		for y in range(5, 9):
			for x in range(16, 25):
				mapa[Vector2i(x, y)] = "#" if y < 7 or x in [16, 24] else "."
		for y in [9, 10]:
			mapa[Vector2i(21, y)] = "."
		mapa[Vector2i(23, 7)] = "v"
	if aparelhos:
		mapa[Vector2i(17, 7)] = "G"
		mapa[Vector2i(18, 7)] = "F"
	return mapa


func _piso_da_pizzaria(c: Vector2i) -> String:
	var pr: Dictionary = PREDIOS.pizzaria
	if c.y < 9 and c.x >= 16:
		return "cozinha"
	if c.x >= 12 and c.y >= 9 and not (c.x == 12 and c.y > 14):
		for s: Array in pr.salas:
			if Rect2i(s[0], s[1], s[2], s[3]).has_point(c - pr.em):
				return s[4]
	return pr.piso


## Desenha esse pedaco do bairro em camadas de rascunho e guarda o resultado.
func _etapa(ts: TileSet, mapa: Dictionary, recorte: Rect2i) -> Dictionary:
	var rascunho := {}
	for nome: String in ["Chao", "Bordas", "Marcas", "Sombras", "ParedesEMoveis", "Detalhes"]:
		rascunho[nome] = TileMapLayer.new()
		rascunho[nome].tile_set = ts
	var planta: Array[String] = []
	for y in range(5, 20):
		var linha := ""
		for x in range(1, 25):
			linha += mapa.get(Vector2i(x, y), " ")
		planta.append(linha)
	var moveis: TileMapLayer = rascunho.ParedesEMoveis
	_predio({"em": Vector2i(1, 5), "planta": planta}, moveis, {"Detalhes": rascunho.Detalhes, "solido": moveis, "": moveis})
	for c: Vector2i in AVULSOS:
		if not mapa.has(c):
			moveis.set_cell(c, 0, _pos(AVULSOS[c]))
	for e: Array in ENFEITES:
		if e[4] == "Detalhes":
			for i: int in e[3]:
				rascunho.Detalhes.set_cell(Vector2i(e[1] + i, e[2]), 0, _pos(e[0] if e[3] == 1 else "%s_%d_0" % [e[0], i]))
	_sombrear(moveis, rascunho.Sombras, recorte)
	for y in range(recorte.position.y, recorte.end.y):
		for x in range(recorte.position.x, recorte.end.x):
			var c := Vector2i(x, y)
			var tipo := _piso_da_pizzaria(c) if mapa.has(c) else _chao_da_rua(x, y)
			rascunho.Chao.set_cell(c, 0, _pos(_variar(tipo)))
			if mapa.has(c) or tipo not in ["calcada", "terra"]:
				continue
			var m := 0
			var vizinhos := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
			for i in 4:
				var v: Vector2i = c + vizinhos[i]
				if not mapa.has(v) and _chao_da_rua(v.x, v.y) == "grama":
					m |= 1 << i
			if m:
				rascunho.Bordas.set_cell(c, 0, _pos("franja%d" % m))
	return _guardar_etapa(rascunho, recorte)


func _guardar_etapa(rascunho: Dictionary, recorte: Rect2i) -> Dictionary:
	var camadas := {}
	for nome: String in rascunho:
		var celulas := {}
		for c: Vector2i in rascunho[nome].get_used_cells():
			if recorte.has_point(c):
				celulas[c] = rascunho[nome].get_cell_atlas_coords(c)
		camadas[nome] = celulas
		rascunho[nome].free()
	return {"recorte": recorte, "camadas": camadas}


## O bunker com mais seis colunas em cada nivel.
func _etapas_do_bunker(ts: TileSet) -> Array[Dictionary]:
	var etapas: Array[Dictionary] = []
	for nivel in [1, 2]:
		var largura: int = 13 + nivel * 6
		var planta: Array[String] = []
		for linha: String in BUNKER.planta:
			planta.append("#" + ("#" if linha[1] == "#" else ".").repeat(largura - 2) + "#")
		var rascunho := {}
		for nome: String in ["Chao", "Sombras", "ParedesEMoveis"]:
			rascunho[nome] = TileMapLayer.new()
			rascunho[nome].tile_set = ts
		_predio({"em": Vector2i.ZERO, "planta": planta}, rascunho.ParedesEMoveis, {"": rascunho.ParedesEMoveis})
		for y in planta.size():
			for x in range(12, largura):
				rascunho.Chao.set_cell(Vector2i(x, y), 0, _pos(_variar("fundos")))
		for x in range(12, largura - 1):
			rascunho.Sombras.set_cell(Vector2i(x, 2), 0, _pos("sombra_c"))
		etapas.append(_guardar_etapa(rascunho, Rect2i(12, 0, largura - 12, 10)))
	return etapas


func _sombrear(moveis: TileMapLayer, sombras: TileMapLayer, area: Rect2i) -> void:
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var aqui := _nome_em(moveis, x, y)
			if _parede(aqui):
				continue
			var cima := _nome_em(moveis, x, y - 1)
			var c := cima != "" and not _sem_sombra(cima)
			var l := _parede(_nome_em(moveis, x - 1, y))
			if c or l:
				sombras.set_cell(Vector2i(x, y), 0, _pos("sombra_" + ("c" if c else "") + ("l" if l else "")))


func _nome_em(camada: TileMapLayer, x: int, y: int) -> String:
	if camada.get_cell_source_id(Vector2i(x, y)) == -1:
		return ""
	return nome_de[camada.get_cell_atlas_coords(Vector2i(x, y))]


func _parede(nome: String) -> bool:
	return nome.begins_with("topo") or nome.begins_with("frente") or nome.begins_with("casa_") or nome.begins_with("telhado")


func _sem_sombra(nome: String) -> bool:
	for p in ["arvore", "moita", "cerca", "carro", "viatura", "fonte", "grade", "poste", "orelhao"]:
		if nome.begins_with(p):
			return true
	return false


func _predio(pr: Dictionary, moveis: TileMapLayer, camadas: Dictionary) -> void:
	var planta: Array = pr.planta
	var em := func(x: int, y: int) -> String:
		if y < 0 or y >= planta.size() or x < 0 or x >= planta[0].length():
			return " "
		return planta[y][x]
	var topo := func(x: int, y: int) -> bool:
		return em.call(x, y) == "#" and em.call(x, y + 1) == "#"
	for y in planta.size():
		for x: int in planta[0].length():
			var c: String = em.call(x, y)
			var onde: Vector2i = pr.em + Vector2i(x, y)
			if c == "#":
				if topo.call(x, y):
					var m := 0
					m |= 1 if topo.call(x, y - 1) else 0
					m |= 2 if topo.call(x, y + 1) else 0
					m |= 4 if topo.call(x - 1, y) else 0
					m |= 8 if topo.call(x + 1, y) else 0
					moveis.set_cell(onde, 0, _pos("topo%d" % m))
				else:
					var esq := 0 if em.call(x - 1, y) in ["#", "E"] else 1
					var dir_ := 0 if em.call(x + 1, y) in ["#", "E"] else 1
					moveis.set_cell(onde, 0, _pos("frente%d%d" % [esq, dir_]))
			elif MOVEIS.has(c):
				var o: Array = MOVEIS[c]
				_objeto([o[0], onde.x, onde.y - o[2] + 1, o[1], o[2], o[3]], moveis, camadas)


## o = nome, x, y (canto de cima), largura, altura, camada das linhas de cima
func _objeto(o: Array, moveis: TileMapLayer, camadas: Dictionary) -> void:
	for j: int in o[4]:
		for i: int in o[3]:
			var destino: TileMapLayer = moveis if j == o[4] - 1 else camadas[o[5]]
			var quadro: String = o[0] if o[3] * o[4] == 1 else "%s_%d_%d" % [o[0], i, j]
			destino.set_cell(Vector2i(o[1] + i, o[2] + j), 0, _pos(quadro))


## Um desenho com que da para interagir. Com corpo, tambem bloqueia a passagem.
func _coisa(pai: Node, nome: String, script: String, imagem: String, pos: Vector2, uso: Vector2, corpo := Vector2.ZERO) -> Node2D:
	var no := Node2D.new()
	no.set_script(load("res://scripts/%s.gd" % script))
	no.position = pos
	_filho(pai, no, nome)
	if imagem:
		var s := Sprite2D.new()
		s.texture = load("res://arte/%s.png" % imagem)
		# Os desenhos altos sobem pela parede: a base fica no quadro do objeto
		s.position.y = 16 - s.texture.get_height() / 2.0
		_filho(no, s, "Sprite2D")
	var area := Area2D.new()
	_filho(no, area, "AreaDeUso")
	_forma(area, uso, Vector2(0, 8) if corpo else Vector2.ZERO)
	if corpo:
		var bloco := StaticBody2D.new()
		_filho(no, bloco, "Corpo")
		_forma(bloco, corpo, Vector2(0, 2))
	return no


func _bunker(ts: TileSet) -> Node:
	var raiz := Node2D.new()
	raiz.name = "Bunker"
	raiz.set_script(load("res://scripts/bunker.gd"))
	var terra := ColorRect.new()
	terra.color = Color("#1a1216")
	terra.position = Vector2(-30, -12) * T
	terra.size = Vector2(73, 40) * T
	terra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_filho(raiz, terra, "Terra")
	var chao := _camada(raiz, ts, "Chao")
	var sombras := _camada(raiz, ts, "Sombras")
	var moveis := _camada(raiz, ts, "ParedesEMoveis", true)
	# Mais cinza que o tijolo la de cima
	moveis.modulate = Color("#a3a9b8")
	for y in BUNKER.planta.size():
		for x: int in BUNKER.planta[0].length():
			chao.set_cell(Vector2i(x, y), 0, _pos(_variar("fundos")))
	_predio(BUNKER, moveis, {"": moveis})
	for x in range(1, 12):
		sombras.set_cell(Vector2i(x, 2), 0, _pos("sombra_cl" if x == 1 else "sombra_c"))
	for y in range(3, 9):
		sombras.set_cell(Vector2i(1, y), 0, _pos("sombra_l"))
	_coisa(raiz, "Escada", "escada", "escada", Vector2(1.5, 2.4) * T, Vector2(36, 50))
	_coisa(raiz, "Tanque", "tanque", "tanque", Vector2(4.5, 2.5) * T, Vector2(40, 48), Vector2(30, 24))
	_coisa(raiz, "Tanque2", "tanque", "tanque", Vector2(14.5, 2.5) * T, Vector2(40, 48), Vector2(30, 24)).visible = false
	raiz.etapas.assign(_etapas_do_bunker(ts))
	var lavadora := _coisa(raiz, "Lavadora", "lavadora", "lavadora", Vector2(3, 2.5) * T, Vector2(36, 48), Vector2(30, 24))
	lavadora.bunker = raiz
	# As notas girando passam na frente do desenho
	lavadora.get_node("Sprite2D").show_behind_parent = true
	var luz_geral := _coisa(raiz, "QuadroDeLuz", "quadro_de_luz", "quadro_de_luz", Vector2(5.75, 2.5) * T, Vector2(26, 64))
	luz_geral.bunker = raiz
	luz_geral.get_node("Sprite2D").show_behind_parent = true
	_coisa(raiz, "Mesa", "mesa_embalar", "mesa_embalar", Vector2(7.5, 2.5) * T, Vector2(70, 48), Vector2(62, 24)).bunker = raiz
	for b: Array in [["BauDoBunker", "bau_bunker", 9.2, "bau_do_bunker", "Seu baú no bunker", "E: abrir o seu baú"], ["Estante", "estante_bunker", 10.35, "estante", "Estante do bunker", "E: abrir a estante"], ["BauDeSementes", "bau_sementes", 11.4, "sementes", "Baú de sementes", "E: abrir o baú de sementes"]]:
		var bau := _coisa(raiz, b[0], "bau", b[1], Vector2(b[2], 2.5) * T, Vector2(36, 48), Vector2(30, 24))
		bau.lugar = b[3]
		bau.titulo = b[4]
		bau.texto_da_dica = b[5]
	var canteiros := _filho(raiz, Node2D.new(), "Canteiros")
	for i in 16:
		# Os oito do comeco, e depois quatro em cada nivel da obra
		var onde := Vector2(2.5 + i % 4 * 2.67, 5.3 + i / 4 * 2.2) if i < 8 else Vector2(13.2 + (i - 8) / 4 * 5.4 + i % 2 * 2.7, 5.3 + i % 4 / 2 * 2.2)
		var c := _coisa(canteiros, "Canteiro%d" % (i + 1), "canteiro", "", onde * T, Vector2(44, 62), Vector2(28, 22))
		c.nivel = maxi(i / 4 - 1, 0)
		c.visible = c.nivel == 0
		c.bunker = raiz
		c.desenhos = load("res://arte/plantas.png")
		if i < 2:
			c.fase = 1
	for l: Array in [["Escada", 1.5, 2.6, "#ffe2a0", 0.7, 1.3], ["Mesa", 8, 2.8, "#ffd9a0", 0.55, 2.0], ["PlantasA", 3.8, 6.3, "#f0b8e8", 0.55, 2.4], ["PlantasB", 9.2, 6.3, "#f0b8e8", 0.55, 2.4], ["PlantasC", 14.8, 6.0, "#f0b8e8", 0.55, 2.6], ["PlantasD", 20.2, 6.0, "#f0b8e8", 0.55, 2.6]]:
		var luz := PointLight2D.new()
		luz.texture = _textura_de_luz()
		luz.position = Vector2(l[1], l[2]) * T
		luz.color = Color(l[3])
		luz.energy = l[4]
		luz.texture_scale = l[5]
		luz.visible = l[0] not in ["PlantasC", "PlantasD"]
		_filho(raiz, luz, "Luz" + l[0])
	return raiz


func _fundos(raiz: Node) -> void:
	var fundos := Area2D.new()
	fundos.position = Vector2(14.5, 12.5) * T
	fundos.collision_mask = 2
	_filho(raiz, fundos, "AreaDosFundos")
	_forma(fundos, Vector2(3, 3) * T)


## Paredes invisiveis na beira do mapa.
func _limites(raiz: Node) -> void:
	var corpo := StaticBody2D.new()
	_filho(raiz, corpo, "LimitesDoMapa")
	var w := LARGURA * T
	var h := ALTURA * T
	for l: Array in [["Cima", w / 2.0, -16, w, 32], ["Baixo", w / 2.0, h + 16, w, 32], ["Esquerda", -16, h / 2.0, 32, h], ["Direita", w + 16, h / 2.0, 32, h]]:
		var ret := RectangleShape2D.new()
		ret.size = Vector2(l[3], l[4])
		var c := CollisionShape2D.new()
		c.shape = ret
		c.position = Vector2(l[1], l[2])
		_filho(corpo, c, l[0])


func _textura_de_luz() -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, Color.WHITE)
	g.set_color(1, Color.BLACK)
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.width = 128
	tex.height = 128
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	return tex


func _luzes(raiz: Node) -> void:
	var ambiente := CanvasModulate.new()
	ambiente.color = Color("#d6d0cc")
	ambiente.set_script(load("res://scripts/luz_do_dia.gd"))
	_filho(raiz, ambiente, "Ambiente")
	var luzes := _filho(raiz, Node2D.new(), "Luzes")
	var tex := _textura_de_luz()
	var lista := [
		["Forno", 19.5, 12, "#ff9a4d", 0.45, 1.7], ["Salao", 18.5, 17, "#ffd9a0", 0.35, 2.6],
		["Deposito", 14.2, 12.8, "#ffd9a0", 0.35, 1.3], ["Delegacia", 52, 14, "#cfe0ff", 0.28, 3.2],
		["Delegado", 61.5, 11.5, "#ffd9a0", 0.3, 1.6], ["Quarto", 17.5, 40.5, "#ffd9a0", 0.3, 1.8],
		["Sala", 17, 35, "#ffc98a", 0.35, 2.0], ["CozinhaDaCasa", 23, 35, "#ffe6c0", 0.3, 1.6],
		# Estas acendem com as obras
		["Salao1", 9.5, 15.5, "#ffd9a0", 0.35, 2.4], ["Salao2", 4, 15.5, "#ffd9a0", 0.35, 2.4], ["Salao3", 6.5, 11.5, "#ffd9a0", 0.35, 2.4],
		["CozinhaNova", 19.5, 8, "#ff9a4d", 0.45, 1.7],
	]
	for o: Array in OBJETOS:
		if o[0] == "poste":
			lista.append(["Poste%d" % lista.size(), o[1] + 0.5, o[2] + 0.5, "#ffe2a0", 0.3, 1.5])
	for l: Array in lista:
		var luz := PointLight2D.new()
		luz.texture = tex
		luz.position = Vector2(l[1], l[2]) * T
		luz.color = Color(l[3])
		luz.energy = l[4]
		luz.texture_scale = l[5]
		luz.visible = not (l[0].begins_with("Salao") and l[0] != "Salao" or l[0] == "CozinhaNova")
		_filho(luzes, luz, l[0])
	ambiente.luzes = luzes


func _donos(no: Node, raiz: Node) -> void:
	for f in no.get_children():
		f.owner = raiz
		if f.scene_file_path == "":
			_donos(f, raiz)


func _salvar_cena(raiz: Node, caminho: String) -> void:
	raiz.scene_file_path = ""
	_donos(raiz, raiz)
	var cena := PackedScene.new()
	_ok(cena.pack(raiz), "empacotar " + caminho)
	_ok(ResourceSaver.save(cena, caminho), caminho)
	cena.take_over_path(caminho)
	raiz.free()
