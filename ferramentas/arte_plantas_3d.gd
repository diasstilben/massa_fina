extends "res://ferramentas/cena3d.gd"
# As plantas do bunker (arte/plantas.png): 23 quadros de 64x96, o dobro do tamanho em que
# aparecem. Lugar sem canteiro, terra seca, terra molhada e as quatro idades de cada planta.

const QUADRO := Vector2i(64, 96)
const VEZES := 6 # tira a foto maior e reduz, para ficar liso
const METRO := 25.0 # quantos pontos do jogo tem um metro


func _palco() -> void:
	_nova_vista(QUADRO * VEZES)
	vista.transparent_bg = true
	var a := Environment.new()
	a.background_mode = Environment.BG_COLOR
	a.background_color = Color(0, 0, 0, 0)
	a.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	a.ambient_light_color = Color(0.85, 0.86, 1.0)
	a.ambient_light_energy = 0.55
	a.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	a.ssao_enabled = true
	a.ssao_radius = 0.25
	a.ssao_intensity = 2.0
	var w := WorldEnvironment.new()
	w.environment = a
	mundo.add_child(w)
	var sol := DirectionalLight3D.new()
	sol.light_color = Color(1.0, 0.96, 0.92)
	sol.light_energy = 1.15
	sol.shadow_enabled = true
	sol.rotation_degrees = Vector3(-62, -32, 0)
	mundo.add_child(sol)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = QUADRO.y / 2.0 / METRO
	# A terra fica no ponto 29 dos 48 de altura, como no desenho antigo
	var olhar := Vector3(0, -sin(deg_to_rad(40.0)), -cos(deg_to_rad(40.0)))
	var cima := Vector3(0, cos(deg_to_rad(40.0)), -sin(deg_to_rad(40.0)))
	cam.look_at_from_position(-olhar * 8.0 + cima * (5.0 / METRO), cima * (5.0 / METRO))
	cam.current = true


func _canteiro(molhada: bool) -> void:
	var tabua := mat(3, Color("#7a5434"), Color("#4c3220"), 0.0, 0.3)
	for z: float in [-0.42, 0.42]:
		caixa(Vector3(-0.58, -0.36, z - 0.035), Vector3(0.58, 0.05, z + 0.035), tabua)
	for x: float in [-0.56, 0.56]:
		caixa(Vector3(x - 0.035, -0.36, -0.42), Vector3(x + 0.035, 0.05, 0.42), tabua)
	for x: float in [-0.56, 0.56]:
		caixa(Vector3(x - 0.05, -0.38, 0.40), Vector3(x + 0.05, 0.08, 0.47), mat(3, Color("#5e3f28"), Color("#3a2618")))
	var terra := mat(4, Color("#33221a") if molhada else Color("#7c5c42"), Color("#1c120d") if molhada else Color("#5a4230"), 0.15 if molhada else 0.0, 0.0)
	caixa(Vector3(-0.54, -0.3, -0.4), Vector3(0.54, 0.0, 0.4), terra)
	for i in 70:
		var r := sorte.randf_range(0.012, 0.035)
		bola(Vector3(sorte.randf_range(-0.5, 0.5), 0.0, sorte.randf_range(-0.36, 0.36)), Vector3(r, r * 0.8, r), terra)


func _lugar() -> void:
	var risco := liso(Color("#8d99ae"), 1.0)
	for z: float in [-0.42, 0.42]:
		for i in 5:
			caixa(Vector3(-0.56 + i * 0.25, -0.36, z - 0.02), Vector3(-0.44 + i * 0.25, -0.35, z + 0.02), risco)
	for x: float in [-0.56, 0.56]:
		for i in 4:
			caixa(Vector3(x - 0.02, -0.36, -0.42 + i * 0.24), Vector3(x + 0.02, -0.35, -0.3 + i * 0.24), risco)
	caixa(Vector3(-0.16, -0.36, -0.03), Vector3(0.16, -0.35, 0.03), risco)
	caixa(Vector3(-0.03, -0.36, -0.2), Vector3(0.03, -0.35, 0.2), risco)


func _rodar() -> void:
	await process_frame
	var folha := Image.create(QUADRO.x * (3 + ERVAS.size() * 4), QUADRO.y, false, Image.FORMAT_RGBA8)
	for n in 3 + ERVAS.size() * 4:
		sorte.seed = 40 + n
		_palco()
		match n:
			0: _lugar()
			1, 2: _canteiro(n == 2)
			_: planta(Vector3.ZERO, (n - 3) / 4, (n - 3) % 4)
		for i in 6:
			await process_frame
		await RenderingServer.frame_post_draw
		var im := vista.get_texture().get_image()
		im.convert(Image.FORMAT_RGBA8)
		im.resize(QUADRO.x, QUADRO.y, Image.INTERPOLATE_LANCZOS)
		folha.blit_rect(im, Rect2i(Vector2i.ZERO, QUADRO), Vector2i(n * QUADRO.x, 0))
	print("plantas: erro ", folha.save_png(pasta + "/plantas.png"))
	quit()
