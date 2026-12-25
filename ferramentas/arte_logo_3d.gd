extends "res://ferramentas/cena3d.gd"
# O letreiro (arte/logo.png), com o dobro do tamanho em que aparece: letras de queijo, uma
# pizza, e o I de FINA e um baseado aceso. A brasa e a fumaca quem anima e tela_inicial.gd.

const TAM := Vector2i(760, 440)
const VEZES := 2


## As letras de queijo, com copias vermelhas em volta e atras fazendo a borda.
func _letra(texto: String, x: float, y: float) -> float:
	var f := FontFile.new()
	f.load_dynamic_font(OS.get_environment("WINDIR") + "/Fonts/ariblk.ttf")
	var frente := letras(texto, 1.12, 0.22, _queijo(), Vector3.ZERO, f)
	var dela: AABB = frente.mesh.get_aabb()
	frente.position = Vector3(x - dela.position.x, y, 0.13)
	var vermelho := liso(Color("#a5201a"), 0.3)
	for i in 16:
		var ang := i * TAU / 16.0
		letras(texto, 1.12, 0.30, vermelho, frente.position + Vector3(cos(ang) * 0.062, sin(ang) * 0.062, -0.21), f)
	return dela.size.x


func _queijo() -> StandardMaterial3D:
	var m := liso(Color("#ffb52e"), 0.28)
	m.clearcoat_enabled = true
	m.clearcoat = 0.6
	m.clearcoat_roughness = 0.2
	return m


func _pingo(x: float, y: float, alto: float, r := 0.05) -> void:
	cano(Vector3(x, y, 0.2), Vector3(x, y - alto, 0.2), r, _queijo(), null, r * 0.75)
	bola(Vector3(x, y - alto, 0.2), Vector3(r * 1.15, r * 1.6, r * 1.15), _queijo())


## So a cor dela: a luz de fora nao muda a brasa.
func _brasa(cor: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = cor
	return m


## De pe, com o filtro embaixo e a brasa em cima. Devolve onde esta a brasa.
func _baseado(pe: Vector3, alto: float) -> Vector3:
	var g := Node3D.new()
	mundo.add_child(g)
	g.position = pe
	g.rotation = Vector3(0, 0, -0.10)
	var seda := liso(Color("#efe6d2"), 0.85)
	var textura := NoiseTexture2D.new()
	var ruido := FastNoiseLite.new()
	ruido.frequency = 0.035
	textura.noise = ruido
	textura.as_normal_map = true
	textura.bump_strength = 1.6
	seda.normal_enabled = true
	seda.normal_texture = textura
	cano(Vector3.ZERO, Vector3(0, alto * 0.20, 0), 0.088, liso(Color("#d8b887"), 0.8), g, 0.096)
	for i in 3:
		cano(Vector3(0, alto * (0.05 + i * 0.05), 0), Vector3(0, alto * (0.055 + i * 0.05), 0), 0.0925 + i * 0.002, liso(Color("#b08a58"), 0.8), g)
	cano(Vector3(0, alto * 0.19, 0), Vector3(0, alto * 0.90, 0), 0.099, seda, g, 0.142)
	# A emenda da seda, em espiral
	var antes := Vector3.INF
	for i in 40:
		var t := i / 39.0
		var ang := -0.5 + t * 2.1
		var r := lerpf(0.099, 0.142, t) + 0.001
		var p := Vector3(sin(ang) * r, alto * lerpf(0.19, 0.90, t), cos(ang) * r)
		if antes != Vector3.INF:
			cano(antes, p, 0.005, liso(Color("#c4b494"), 0.9), g)
		antes = p
	# Papel queimado, a brasa e um pouco de cinza na borda
	cano(Vector3(0, alto * 0.875, 0), Vector3(0, alto * 0.90, 0), 0.1405, liso(Color("#a07a50"), 0.95), g, 0.1425)
	cano(Vector3(0, alto * 0.90, 0), Vector3(0, alto * 0.925, 0), 0.1435, liso(Color("#1c1412"), 0.95), g, 0.137)
	bola(Vector3(0, alto * 0.925, 0), Vector3(0.128, 0.10, 0.128), _brasa(Color(0.95, 0.13, 0.01)), g)
	for i in 260:
		var ang := sorte.randf() * TAU
		var sobe := sorte.randf()
		var r := 0.13 * sqrt(1.0 - sobe * sobe)
		var c := Vector3(cos(ang) * r, alto * 0.925 + 0.105 * sobe, sin(ang) * r)
		var tom := _brasa(Color(1.0, sorte.randf_range(0.12, 0.46), 0.02) * sorte.randf_range(0.7, 1.5))
		if sorte.randf() < 0.30:
			tom = liso(Color("#2a1a16").lerp(Color("#b0a8a0"), sorte.randf() * sorte.randf()), 1.0)
		bola(c, Vector3.ONE * sorte.randf_range(0.009, 0.021), tom, g)
	return g.to_global(Vector3(0, alto * 0.97, 0))


func _pizza(onde: Vector3) -> void:
	var g := Node3D.new()
	mundo.add_child(g)
	g.position = onde
	g.rotation_degrees = Vector3(62, 0, -10)
	var massa := mat(1, Color("#d89a4c"), Color("#8a4e20"), 0.0, 1.2)
	cano(Vector3(0, -0.04, 0), Vector3(0, 0.02, 0), 0.60, massa, g, 0.62)
	var aro := TorusMesh.new()
	aro.inner_radius = 0.50
	aro.outer_radius = 0.66
	malha(aro, Vector3.ZERO, massa, g)
	cano(Vector3(0, 0.02, 0), Vector3(0, 0.035, 0), 0.55, liso(Color("#b8301c"), 0.4), g)
	bola(Vector3(0, 0.03, 0), Vector3(0.51, 0.035, 0.51), _queijo(), g)
	for i in 26:
		var ang := sorte.randf() * TAU
		var r := sqrt(sorte.randf()) * 0.46
		bola(Vector3(cos(ang) * r, 0.05, sin(ang) * r), Vector3(sorte.randf_range(0.04, 0.10), 0.014, sorte.randf_range(0.04, 0.10)), liso(Color("#ffd98a").lerp(Color("#d8862c"), sorte.randf()), 0.3), g)
	for p: Vector2 in [Vector2(0.05, 0.02), Vector2(-0.27, -0.12), Vector2(0.24, -0.25), Vector2(-0.12, 0.30), Vector2(0.32, 0.12), Vector2(-0.06, -0.36), Vector2(-0.36, 0.17), Vector2(0.16, 0.36)]:
		cano(Vector3(p.x, 0.05, p.y), Vector3(p.x, 0.082, p.y), 0.105, liso(Color("#a82a1c"), 0.35), g, 0.10)
		for k in 7:
			var a := sorte.randf() * TAU
			bola(Vector3(p.x, 0.082, p.y) + Vector3(cos(a), 0, sin(a)) * sorte.randf() * 0.075, Vector3(0.012, 0.005, 0.012), liso(Color("#d8786a"), 0.4), g)
	for p: Vector2 in [Vector2(0.18, -0.05), Vector2(-0.2, 0.08), Vector2(0.02, 0.2)]:
		var n := bola(Vector3(p.x, 0.10, p.y), Vector3(0.10, 0.012, 0.05), liso(Color("#2f7a2c"), 0.45), g)
		n.rotation = Vector3(0.15, sorte.randf() * TAU, 0.2)


func _rodar() -> void:
	await process_frame
	sorte.seed = 7
	_nova_vista(TAM * VEZES)
	vista.transparent_bg = true
	var ceu := ProceduralSkyMaterial.new()
	ceu.sky_top_color = Color("#6a6078")
	ceu.sky_horizon_color = Color("#ffd8a8")
	ceu.ground_horizon_color = Color("#8a3a28")
	ceu.ground_bottom_color = Color("#2a1420")
	var a := Environment.new()
	a.sky = Sky.new()
	a.sky.sky_material = ceu
	a.background_mode = Environment.BG_COLOR
	a.background_color = Color(0, 0, 0, 0)
	a.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	a.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	a.ambient_light_energy = 0.55
	a.glow_enabled = false
	a.tonemap_mode = Environment.TONE_MAPPER_ACES
	a.tonemap_white = 4.0
	a.ssao_enabled = true
	a.ssao_radius = 0.2
	var w := WorldEnvironment.new()
	w.environment = a
	mundo.add_child(w)
	var sol := DirectionalLight3D.new()
	sol.light_color = Color(1.0, 0.93, 0.82)
	sol.light_energy = 1.9
	sol.shadow_enabled = true
	sol.rotation_degrees = Vector3(-48, -28, 0)
	mundo.add_child(sol)
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.fov = 18.0
	cam.current = true
	# MASSA em cima; F, o baseado, NA e a pizza embaixo
	var largura := _letra("MASSA", 0.0, 1.22)
	var x := _letra("F", 0.0, 0.0)
	var pe := Vector3(x + 0.20, -0.50, 0.42)
	var brasa := _baseado(pe, 1.42)
	x += 0.50
	x += _letra("NA", x, 0.0)
	_pizza(Vector3(x + 0.80, -0.02, 0.2))
	for p: Array in [[0.12, 0.78, 0.13], [1.42, 0.78, 0.20], [3.62, 0.78, 0.16], [0.12, -0.44, 0.15], [x - 0.14, -0.44, 0.20], [x - 1.05, -0.44, 0.10]]:
		_pingo(p[0], p[1], p[2])
	var meio := Vector3(maxf(largura, x + 1.45) / 2.0, 0.60, 0.0)
	cam.look_at_from_position(meio + Vector3(0, -0.4, 9.2), meio)
	for i in 30:
		await process_frame
	await RenderingServer.frame_post_draw
	var im := vista.get_texture().get_image()
	im.convert(Image.FORMAT_RGBA8)
	im.resize(TAM.x, TAM.y, Image.INTERPOLATE_LANCZOS)
	im.save_png(pasta + "/logo.png")
	print("brasa ", cam.unproject_position(brasa) / VEZES / 2.0, " largura ", largura, " x ", x)
	quit()
