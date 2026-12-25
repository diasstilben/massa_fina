extends SceneTree
# O que os desenhos em 3D tem em comum: caixas, canos, luzes, materiais e a foto. O jogo nao
# usa nada disso: so as imagens que saem daqui. Quem usa: arte_inicio_3d.gd e arte_plantas_3d.gd.
# Uso: python invisivel.py <godot> <projeto> <script> <log> --rendering-method forward_plus -- <pasta de saida>

var pasta := ""
var mundo: Node3D
var cam: Camera3D
var vista: SubViewport
var sorte := RandomNumberGenerator.new()


func _initialize() -> void:
	pasta = OS.get_cmdline_user_args()[0]
	sorte.seed = 21
	_rodar()


func _rodar() -> void:
	pass


func mat(tipo: int, cor: Color, cor2 := Color.BLACK, molhado := 0.0, sujeira := 0.5) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://ferramentas/material.gdshader")
	for par: Array in [["tipo", tipo], ["cor", cor], ["cor2", cor2 if cor2 != Color.BLACK else cor.darkened(0.4)], ["molhado", molhado], ["sujeira", sujeira]]:
		m.set_shader_parameter(par[0], par[1])
	return m


func liso(cor: Color, aspero := 0.6, metal := 0.0, brilho := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	m.roughness = aspero
	m.metallic = metal
	if brilho > 0.0:
		m.emission_enabled = true
		m.emission = cor
		m.emission_energy_multiplier = brilho
	return m


func malha(m: Mesh, onde: Vector3, material: Material, pai: Node3D = null, giro := Vector3.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = material
	n.position = onde
	n.rotation = giro
	(pai if pai else mundo).add_child(n)
	return n


## Caixa pelos cantos: mais facil de medir do que pelo meio.
func caixa(a: Vector3, b: Vector3, material: Material, pai: Node3D = null) -> MeshInstance3D:
	var m := BoxMesh.new()
	m.size = (b - a).abs()
	return malha(m, (a + b) / 2.0, material, pai)


func cano(a: Vector3, b: Vector3, r: float, material: Material, pai: Node3D = null, r2 := -1.0) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.bottom_radius = r
	m.top_radius = r if r2 < 0.0 else r2
	m.height = a.distance_to(b)
	var n := malha(m, (a + b) / 2.0, material, pai)
	n.quaternion = Quaternion(Vector3.UP, (b - a).normalized())
	return n


func bola(onde: Vector3, raio: Vector3, material: Material, pai: Node3D = null) -> MeshInstance3D:
	var m := SphereMesh.new()
	m.radius = 1.0
	m.height = 2.0
	var n := malha(m, onde, material, pai)
	n.scale = raio
	return n


func lampada(onde: Vector3, cor: Color, forca: float, alcance: float, sombra := false) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = cor
	l.light_energy = forca
	l.omni_range = alcance
	l.shadow_enabled = sombra
	l.position = onde
	mundo.add_child(l)
	return l


func foco(onde: Vector3, alvo: Vector3, cor: Color, forca: float, alcance: float, angulo: float, nevoa := 1.0) -> SpotLight3D:
	var l := SpotLight3D.new()
	l.light_color = cor
	l.light_energy = forca
	l.spot_range = alcance
	l.spot_angle = angulo
	l.shadow_enabled = true
	l.light_volumetric_fog_energy = nevoa
	mundo.add_child(l)
	l.look_at_from_position(onde, alvo, Vector3.BACK)
	return l


func fonte(nome: String, peso := 700) -> SystemFont:
	var f := SystemFont.new()
	f.font_names = [nome]
	f.font_weight = peso
	return f


func letras(texto: String, tamanho: float, fundo: float, material: Material, onde: Vector3, f: Font, pai: Node3D = null) -> MeshInstance3D:
	var m := TextMesh.new()
	m.text = texto
	m.font = f
	m.font_size = 64
	m.pixel_size = tamanho / 64.0
	m.depth = fundo
	m.curve_step = 0.5
	return malha(m, onde, material, pai)


## Folha de sete pontas, com cada foliolo fino, serrilhado e um pouco dobrado.
func _folha() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 7:
		var ang := deg_to_rad((k - 3) * 33.0)
		var comp: float = [0.42, 0.68, 0.9, 1.0, 0.9, 0.68, 0.42][k]
		var dir := Vector3(sin(ang), 0, cos(ang))
		var lado := Vector3(cos(ang), 0, -sin(ang))
		var passos := 9
		for i in passos:
			var pts := []
			for j in 2:
				var t := float(i + j) / passos
				var larg := 0.095 * comp * pow(sin(PI * pow(t, 0.75)), 0.8) if t > 0.0 and t < 1.0 else 0.0
				var serra := larg * (1.0 if j == 0 else 0.72)
				var meio := dir * t * comp + Vector3.DOWN * t * t * comp * 0.28
				pts.append([meio, meio + lado * serra + Vector3.UP * serra * 0.35, meio - lado * serra + Vector3.UP * serra * 0.35])
			for tri: Array in [[pts[0][0], pts[0][1], pts[1][0]], [pts[0][1], pts[1][1], pts[1][0]], [pts[0][0], pts[1][0], pts[0][2]], [pts[0][2], pts[1][0], pts[1][2]]]:
				for v: Vector3 in tri:
					st.add_vertex(v)
	st.generate_normals()
	return st.commit()


## Um tufo de flor: gominhos em volta de um cone, com pelinhos e folhinhas saindo.
func flor(onde: Vector3, alto: float, largo: float, cor: Color, pelo: Color, folha: Mesh, verde: Color) -> void:
	var tons: Array = [0.0, 0.12, 0.25, -0.15].map(func(k: float) -> StandardMaterial3D: return liso(cor.lightened(k) if k >= 0.0 else cor.darkened(-k), 0.75))
	var ruivo := liso(pelo, 0.6)
	var quantos := int(26 + alto * 210)
	for i in quantos:
		var t := (i + 0.5) / quantos
		var ang := i * 2.4
		var r := largo * pow(sin(PI * (0.2 + 0.78 * t)), 0.8)
		var c := onde + Vector3(cos(ang) * r, alto * t, sin(ang) * r)
		bola(c, Vector3(0.62, 0.95, 0.62) * largo * sorte.randf_range(0.38, 0.55), tons[sorte.randi() % 4])
		if i % 3 == 0:
			var fora := Vector3(cos(ang), 0.7, sin(ang)).normalized()
			cano(c, c + fora * largo * 0.85, 0.0035, ruivo, null, 0.002)
	for i in 5:
		var ang := i * 1.256 + sorte.randf()
		var m := liso(verde, 0.6)
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		var n := malha(folha, onde + Vector3(cos(ang), 0.2, sin(ang)) * largo * 0.6, m)
		n.scale = Vector3.ONE * largo * 1.5
		n.rotation = Vector3(-0.5, PI / 2 - ang, 0)


## tipo: um de ERVAS. idade vai de 0, broto, a 3, no ponto.
const ERVAS: Array[Dictionary] = [
	{"alto": 1.02, "roda": 0.30, "folhas": 34, "verde": "#77803c", "flor": "#8c8a50", "pelo": "#7a5228", "flores": 5, "gordo": 0.042}, # prensado: magro e amarelado
	{"alto": 1.16, "roda": 0.35, "folhas": 48, "verde": "#5a8a38", "flor": "#93b45a", "pelo": "#c08038", "flores": 7, "gordo": 0.052}, # soltinho
	{"alto": 1.28, "roda": 0.40, "folhas": 62, "verde": "#347a38", "flor": "#7cc06a", "pelo": "#e88c34", "flores": 9, "gordo": 0.062}, # flor
	{"alto": 1.44, "roda": 0.40, "folhas": 66, "verde": "#4c9a56", "flor": "#c0dc98", "pelo": "#ff8a24", "flores": 11, "gordo": 0.070}, # gringa: alta e clara
	{"alto": 1.30, "roda": 0.48, "folhas": 74, "verde": "#5e3490", "flor": "#a864e0", "pelo": "#f2a050", "flores": 13, "gordo": 0.082}, # gorila roxo: baixo, largo e roxo
]


func planta(onde: Vector3, tipo: int, idade := 3) -> void:
	var e := ERVAS[tipo]
	var quanto: float = [0.24, 0.52, 0.82, 1.0][idade]
	var alto: float = e.alto * quanto
	var verde := Color(e.verde)
	var folha := _folha()
	var talo := liso(verde.lerp(Color("#6a7a40"), 0.4), 0.7)
	cano(onde, onde + Vector3.UP * alto, 0.022 * sqrt(quanto), talo, null, 0.008)
	var quantos := int(e.folhas * [0.16, 0.45, 0.85, 1.0][idade])
	for i in quantos:
		var t := (i + 1.0) / quantos
		var ang := i * 2.4 + sorte.randf() * 0.4
		var galho: float = (1.0 - t * 0.75) * e.roda * quanto * sorte.randf_range(0.55, 1.0)
		var pe := onde + Vector3.UP * alto * (0.14 + t * 0.84)
		var ponta := pe + Vector3(cos(ang), 0.42, sin(ang)) * galho
		if i % 2 == 0:
			cano(pe, ponta, 0.006, talo, null, 0.003)
		var m := liso(verde.lerp(verde.lightened(0.35), sorte.randf()).darkened(sorte.randf() * 0.3), 0.55)
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.backlight_enabled = true
		m.backlight = verde * 0.6
		var n := malha(folha, ponta, m)
		n.scale = Vector3.ONE * (0.12 + 0.17 * (1.0 - t)) * (0.55 + 0.45 * quanto) * sorte.randf_range(0.85, 1.2)
		n.rotation = Vector3(sorte.randf_range(-0.2, 0.5), PI / 2 - ang, 0)
	if idade < 2:
		return
	var cor := Color(e.flor) if idade == 3 else Color(e.flor).lerp(verde, 0.6)
	var porte: float = 1.0 if idade == 3 else 0.45
	flor(onde + Vector3.UP * alto * 0.84, 0.30 * porte, e.gordo * 1.25 * porte, cor, Color(e.pelo), folha, verde)
	if idade < 3:
		return
	for i: int in e.flores:
		var t: float = 0.30 + 0.5 * i / e.flores
		var ang := i * 2.4 + 0.6
		var r: float = (1.0 - t * 0.7) * e.roda * 0.95
		var c := onde + Vector3(cos(ang) * r, alto * t + 0.10, sin(ang) * r)
		cano(onde + Vector3.UP * alto * t * 0.9, c, 0.007, talo, null, 0.005)
		flor(c, 0.15, e.gordo * 0.85, cor, Color(e.pelo), folha, verde)


func _foto(nome: String) -> Image:
	for i in 40:
		await process_frame
	await RenderingServer.frame_post_draw
	var im := vista.get_texture().get_image()
	im.save_png(pasta + "/" + nome)
	return im


func _nova_vista(tam: Vector2i) -> void:
	if vista:
		vista.queue_free()
	vista = SubViewport.new()
	vista.size = tam
	vista.own_world_3d = true
	vista.msaa_3d = Viewport.MSAA_4X
	vista.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vista.positional_shadow_atlas_size = 4096
	root.add_child(vista)
	mundo = Node3D.new()
	vista.add_child(mundo)
	cam = Camera3D.new()
	mundo.add_child(cam)
