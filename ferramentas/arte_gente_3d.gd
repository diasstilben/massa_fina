extends SceneTree
# As pessoas do bairro e o personagem, esculpidos em pessoa.gdshader. Tira uma folha com os
# 16 quadros e um retrato de cada um. Depois, arte_gente.py junta tudo nas imagens do jogo.
# Uso: godot --rendering-method forward_plus --path . -s ferramentas/arte_gente_3d.gd -- <pasta> [so estes, 0 1 2]

const P1 := "#d2a187"
const P2 := "#bf8a6c"
const P3 := "#8f6047"
const P4 := "#5c3d2e"
const PADRAO := {"sapato": "#241c1c", "chapeu": "#ffffff", "extra": "#ffffff", "tipo_cabelo": 0, "tipo_chapeu": 0, "acessorio": 0, "barba": 0, "oculos": 0,
	"mulher": 0.0, "gordo": 0.0, "idade": 0.0, "batom": 0.0, "manga": false, "shorts": false}
## Na ordem de Falas.NOMES e das constantes de gente.gd. Depois vem o personagem:
## na pizzaria, em casa e no bunker. A mae e o Seu Oswaldo so existem no celular.
const GENTE: Array[Dictionary] = [
	{"pele": P3, "cabelo": "#1a1210", "blusa": "#3f8fc4", "calca": "#46506a", "tipo_cabelo": 7},
	{"pele": P1, "cabelo": "#a3562a", "blusa": "#e6a13a", "calca": "#7a4a68", "tipo_cabelo": 1, "mulher": 1.0, "batom": 0.5},
	{"pele": P4, "cabelo": "#14100e", "blusa": "#f0e9d8", "calca": "#3b5b48", "tipo_cabelo": 7, "barba": 2, "gordo": 0.6},
	{"pele": P2, "cabelo": "#4a2f22", "blusa": "#d8574a", "calca": "#59616e", "tipo_chapeu": 1, "chapeu": "#a43c32", "barba": 3},
	{"pele": P1, "cabelo": "#c4beb4", "blusa": "#7f9f6a", "calca": "#6b5a48", "tipo_cabelo": 3, "idade": 1.0, "gordo": 0.5, "barba": 1, "manga": true},
	{"pele": P3, "cabelo": "#1d1412", "blusa": "#c65a9a", "calca": "#3f6f7a", "tipo_cabelo": 1, "mulher": 1.0, "batom": 0.6},
	{"pele": P2, "cabelo": "#d9b356", "blusa": "#5b4a8a", "calca": "#2f3440", "tipo_cabelo": 2, "mulher": 1.0, "batom": 0.4},
	{"pele": P4, "cabelo": "#14100e", "blusa": "#f2cf3c", "calca": "#3a5a9a", "tipo_cabelo": 7, "tipo_chapeu": 1, "chapeu": "#c4a322"},
	{"pele": P1, "cabelo": "#3a2620", "blusa": "#5fb0a0", "calca": "#8a6a48", "barba": 3},
	{"pele": P2, "cabelo": "#2a1d1a", "blusa": "#4f688a", "calca": "#2c3950", "tipo_chapeu": 3, "chapeu": "#2c3950", "acessorio": 8, "barba": 1},
	{"pele": P4, "cabelo": "#14100e", "blusa": "#4f688a", "calca": "#2c3950", "tipo_chapeu": 3, "chapeu": "#2c3950", "acessorio": 8},
	{"pele": P1, "cabelo": "#3a2620", "blusa": "#565b68", "calca": "#2f3440", "tipo_chapeu": 4, "oculos": 2, "manga": true, "barba": 3},
	{"pele": P1, "cabelo": "#1b1026", "blusa": "#5b3a86", "calca": "#2f3440", "tipo_chapeu": 4, "oculos": 2, "manga": true, "barba": 3},
	{"pele": P1, "cabelo": "#2a2326", "blusa": "#2f6b4f", "calca": "#3a3f52", "tipo_chapeu": 5, "chapeu": "#2b2f3a", "extra": "#a82c24", "manga": true},
	{"pele": P2, "cabelo": "#d4cede", "blusa": "#3f8fa8", "calca": "#8a5a94", "tipo_chapeu": 9, "oculos": 1, "mulher": 1.0, "idade": 1.0, "gordo": 0.8, "batom": 0.4},
	{"pele": P2, "cabelo": "#1d1614", "blusa": "#e8772e", "calca": "#2f3440", "tipo_chapeu": 2, "chapeu": "#f4f1e6", "acessorio": 2, "barba": 3},
	{"pele": P3, "cabelo": "#2a1420", "blusa": "#b3203a", "calca": "#4a1524", "tipo_cabelo": 6, "oculos": 2, "acessorio": 3, "mulher": 1.0, "batom": 1.0, "manga": true},
	{"pele": P2, "cabelo": "#6a625c", "blusa": "#f4f1e6", "calca": "#3a3f52", "tipo_chapeu": 6, "chapeu": "#f6f4ee", "barba": 1, "idade": 1.0, "gordo": 0.9, "manga": true},
	{"pele": P3, "cabelo": "#1d1210", "blusa": "#c9372c", "calca": "#22242e", "tipo_cabelo": 2, "tipo_chapeu": 10, "extra": "#f0ece0", "acessorio": 1, "mulher": 1.0, "batom": 0.5},
	{"pele": P2, "cabelo": "#3a2418", "blusa": "#7a9a4a", "calca": "#3a5a8a", "tipo_chapeu": 7, "chapeu": "#e2bd74", "extra": "#8a3a2a", "acessorio": 7, "barba": 2},
	{"pele": P1, "cabelo": "#e87fb0", "blusa": "#22242e", "calca": "#8fd0d8", "tipo_cabelo": 1, "mulher": 1.0, "batom": 0.7},
	{"pele": P4, "cabelo": "#14100e", "blusa": "#e8e4da", "calca": "#22242e", "extra": "#b8302a", "tipo_cabelo": 7, "acessorio": 4, "manga": true},
	{"pele": P3, "cabelo": "#241a18", "blusa": "#8fd0c8", "calca": "#e4e8e8", "sapato": "#e8e8e8", "tipo_cabelo": 2, "mulher": 1.0, "batom": 0.4},
	{"pele": "#f0bfa4", "cabelo": "#d9803a", "blusa": "#4fae5a", "calca": "#d8c49a", "tipo_chapeu": 8, "chapeu": "#f0ebdc", "extra": "#22242e", "acessorio": 5, "shorts": true, "barba": 2},
	{"pele": P3, "cabelo": "#3a2016", "blusa": "#2c3950", "calca": "#22242e", "tipo_cabelo": 5, "extra": "#c9372c", "oculos": 1, "acessorio": 6, "mulher": 1.0, "batom": 0.7, "manga": true},
	{"pele": P2, "cabelo": "#33221c", "blusa": "#f0ece2", "calca": "#333b50", "tipo_chapeu": 6, "chapeu": "#f6f4ee", "extra": "#b03028", "acessorio": 1, "barba": 1, "manga": true},
	{"pele": P2, "cabelo": "#33221c", "blusa": "#2f8a52", "calca": "#2c6a48", "sapato": "#3a86c4", "extra": "#f2cf3c", "acessorio": 9, "barba": 1, "shorts": true},
	{"pele": P2, "cabelo": "#33221c", "blusa": "#f0b81e", "calca": "#f0b81e", "sapato": "#2c303c", "extra": "#2a62a8", "tipo_cabelo": 4, "tipo_chapeu": 11, "manga": true},
	{"pele": P2, "cabelo": "#4a2c20", "blusa": "#c86a8a", "calca": "#3a3f52", "tipo_cabelo": 2, "mulher": 1.0, "idade": 0.8, "batom": 0.6, "gordo": 0.4},
	{"pele": P1, "cabelo": "#d8d2c8", "blusa": "#6a8aa8", "calca": "#3a3f52", "tipo_cabelo": 3, "oculos": 1, "idade": 1.0, "gordo": 0.7, "barba": 1},
]

const PERSONAGEM := 25
const SO_NO_CELULAR := 28

var vista: SubViewport
var tela: ColorRect
var tinta: ShaderMaterial


func _initialize() -> void:
	_rodar()


func _rodar() -> void:
	var args := OS.get_cmdline_user_args()
	vista = SubViewport.new()
	vista.transparent_bg = true
	vista.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(vista)
	tela = ColorRect.new()
	tinta = ShaderMaterial.new()
	tinta.shader = load("res://ferramentas/pessoa.gdshader")
	tela.material = tinta
	vista.add_child(tela)
	for i in GENTE.size():
		if args.size() > 1 and str(i) not in args.slice(1):
			continue
		var antes := Time.get_ticks_msec()
		var quem: Dictionary = PADRAO.merged(GENTE[i], true)
		for chave: String in quem:
			tinta.set_shader_parameter(chave, _cor(quem[chave]) if quem[chave] is String else quem[chave])
		tinta.set_shader_parameter("semente", i * 7.3)
		tinta.set_shader_parameter("retrato", false)
		tinta.set_shader_parameter("cabeca", 1.32)
		if i < SO_NO_CELULAR:
			await _tirar(Vector2i(4 * 32, 4 * 44) * 6, "%s/folha_%02d.png" % [args[0], i])
		tinta.set_shader_parameter("retrato", true)
		tinta.set_shader_parameter("cabeca", 1.12)
		tinta.set_shader_parameter("costas", false)
		await _tirar(Vector2i(640, 720), "%s/rosto_%02d.png" % [args[0], i])
		if i >= PERSONAGEM and i < SO_NO_CELULAR:
			tinta.set_shader_parameter("costas", true)
			await _tirar(Vector2i(640, 720), "%s/costas_%02d.png" % [args[0], i])
		print("%d: %d ms" % [i, Time.get_ticks_msec() - antes])
	quit()


func _cor(texto: String) -> Vector3:
	var c := Color(texto)
	return Vector3(c.r, c.g, c.b)


func _tirar(tamanho: Vector2i, arquivo: String) -> void:
	vista.size = tamanho
	tela.size = tamanho
	vista.render_target_update_mode = SubViewport.UPDATE_ONCE
	await process_frame
	await RenderingServer.frame_post_draw
	vista.get_texture().get_image().save_png(arquivo)
