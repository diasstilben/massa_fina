extends "res://ferramentas/cena3d.gd"
# A tela inicial (arte/inicio.webp): monta a rua em 3D, com o bunker embaixo, e tira a foto.
# No fim, diz onde ficou cada coisa que tela_inicial.gd anima por cima.

const TAM := Vector2i(1824, 1024)


func _ceu() -> void:
	var s := Shader.new()
	s.code = """shader_type sky;
float h(vec2 v){v=fract(v*vec2(123.34,456.21));v+=dot(v,v+45.32);return fract(v.x*v.y);}
float r(vec2 v){vec2 i=floor(v),f=fract(v);f=f*f*(3.0-2.0*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
float n(vec2 v){float s=0.0,a=0.5;for(int i=0;i<6;i++){s+=a*r(v);v=v*2.07+9.7;a*=0.5;}return s;}
void sky(){
	vec3 d=EYEDIR; float y=clamp(d.y*2.6+0.10,0.0,1.0);
	vec3 c=mix(vec3(0.42,0.17,0.10),vec3(0.16,0.075,0.13),smoothstep(0.0,0.28,y));
	c=mix(c,vec3(0.018,0.024,0.062),smoothstep(0.18,0.85,y));
	vec2 u=vec2(d.x*3.2,d.y*9.0); float nv=smoothstep(0.42,0.80,n(u+vec2(2.0,1.3)));
	vec3 lua=normalize(vec3(0.43,0.142,-1.0)); float ang=distance(normalize(d),lua);
	vec2 g=floor(d.xy*420.0); float e=h(g); vec2 f=fract(d.xy*420.0)-0.5;
	c+=vec3(0.8,0.87,1.0)*step(0.9955,e)*smoothstep(0.42,0.0,length(f))*(0.3+1.4*h(g+4.0))*smoothstep(0.2,0.6,y)*(1.0-nv);
	vec3 nc=mix(vec3(0.24,0.11,0.10),vec3(0.05,0.05,0.085),smoothstep(0.05,0.6,y))+vec3(0.55,0.6,0.7)*exp(-ang*9.0)*0.5;
	c=mix(c,nc,nv*0.8);
	float disco=smoothstep(0.0225,0.0213,ang); vec2 lu=(d.xy/max(-d.z,0.05)-vec2(0.43,0.142))*36.0;
	float crat=0.35+1.15*smoothstep(0.25,0.7,n(lu*1.9+3.0)); c=mix(c,vec3(1.0,0.93,0.80)*1.15*crat,disco*(1.0-nv*0.35));
	c+=vec3(0.5,0.55,0.7)*exp(-ang*16.0)*0.35;
	COLOR=c*0.55;
}"""
	var m := ShaderMaterial.new()
	m.shader = s
	var c := Sky.new()
	c.sky_material = m
	c.radiance_size = Sky.RADIANCE_SIZE_128
	var a := Environment.new()
	a.background_mode = Environment.BG_SKY
	a.sky = c
	a.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	a.ambient_light_color = Color(0.30, 0.34, 0.55)
	a.ambient_light_energy = 0.5
	a.tonemap_mode = Environment.TONE_MAPPER_ACES
	a.tonemap_exposure = 1.15
	a.tonemap_white = 6.0
	a.glow_enabled = true
	a.glow_intensity = 0.65
	a.glow_bloom = 0.04
	a.glow_hdr_threshold = 1.1
	a.ssao_enabled = true
	a.ssao_radius = 0.7
	a.ssao_intensity = 2.6
	a.ssil_enabled = true
	a.ssr_enabled = true
	a.ssr_max_steps = 160
	a.ssr_fade_out = 1.0
	a.volumetric_fog_enabled = true
	a.volumetric_fog_density = 0.012
	a.volumetric_fog_albedo = Color(0.8, 0.82, 0.95)
	a.volumetric_fog_length = 40.0
	a.volumetric_fog_ambient_inject = 0.2
	var w := WorldEnvironment.new()
	w.environment = a
	mundo.add_child(w)
	var sol := DirectionalLight3D.new()
	sol.light_color = Color(0.55, 0.66, 1.0)
	sol.light_energy = 0.28
	sol.shadow_enabled = true
	sol.rotation_degrees = Vector3(-38, 28, 0)
	mundo.add_child(sol)


func _morro() -> void:
	var tons := ["#7a4a3a", "#8a5a48", "#6a5548", "#7c6a58", "#54606a", "#80503c", "#6e6058", "#8c7a5c", "#5a5058"]
	var mats: Array = tons.map(func(t: String) -> ShaderMaterial: return mat(6, Color(t)))
	for i in 620:
		var z := -26.0 - sorte.randf() * 42.0
		var x := sorte.randf_range(-34.0, 34.0) * (1.0 + (-z - 26.0) / 60.0)
		var alto := _chao_do_morro(x, z)
		var l := Vector3(sorte.randf_range(1.8, 3.8), sorte.randf_range(1.6, 4.4), sorte.randf_range(2.0, 3.5))
		var n := caixa(Vector3(x, alto - 2.0, z), Vector3(x + l.x, alto + l.y, z + l.z), mats[sorte.randi() % mats.size()])
		n.rotation.y = sorte.randf_range(-0.35, 0.35)
		if sorte.randf() < 0.3:
			cano(Vector3(x + 0.8, alto + l.y, z + 1), Vector3(x + 0.8, alto + l.y + 0.8, z + 1), 0.45, liso(Color("#2c4a70"), 0.5))
	var terra := mat(4, Color("#1c241a"), Color("#12160f"))
	for i in 34:
		var x := -52.0 + i * 3.2
		bola(Vector3(x, _chao_do_morro(x, -48.0) - 5.2, -48), Vector3(5.5, 5.5, 14), terra)


func _chao_do_morro(x: float, z: float) -> float:
	return -1.5 + (-z - 24.0) * 0.13 + 3.0 * sin(x * 0.075 + 2.1) * clampf((-z - 24.0) / 30.0, 0.0, 1.0) + 0.9 * sin(x * 0.31)


func _rua() -> void:
	caixa(Vector3(-22, -0.35, -1.0), Vector3(22, 0.0, 2.1), mat(7, Color("#6f6a64"), Color("#514d4a"), 0.55))
	caixa(Vector3(-22, -0.35, 2.1), Vector3(22, 0.01, 2.28), mat(1, Color("#8d8880"), Color("#5a5650"), 0.4))
	caixa(Vector3(-22, -0.45, 2.28), Vector3(22, -0.14, 5.0), mat(2, Color("#35363a"), Color("#222326"), 1.0))
	var faixa := mat(1, Color("#b8902c"), Color("#5a4a22"), 0.3)
	for i in 14:
		caixa(Vector3(-20.0 + i * 3.0, -0.2, 3.72), Vector3(-18.5 + i * 3.0, -0.134, 3.84), faixa)
	caixa(Vector3(-30, -0.4, -40), Vector3(30, -0.05, -0.9), mat(4, Color("#2a2c22"), Color("#1a1c16")))
	# Muro baixo do vizinho, com mato
	caixa(Vector3(-22, 0, -1.6), Vector3(-0.35, 1.25, -1.3), mat(1, Color("#8a7a68"), Color("#4a4038"), 0.0, 1.0))
	caixa(Vector3(8.4, 0, -1.6), Vector3(22, 1.25, -1.3), mat(1, Color("#8a7a68"), Color("#4a4038"), 0.0, 1.0))
	# Poste com fios
	var concreto := mat(1, Color("#77726a"), Color("#4b4742"))
	for x: float in [-9.3, -1.55]:
		cano(Vector3(x, 0, 1.5), Vector3(x, 7.4, 1.5), 0.13, concreto, null, 0.085)
		caixa(Vector3(x - 0.75, 6.3, 1.44), Vector3(x + 0.75, 6.4, 1.56), mat(3, Color("#4a3a2c")))
	var fio := liso(Color("#0b0b0d"), 0.7)
	for k in 5:
		var y := 6.42 - (k / 3) * 0.55
		var z := 1.5 + (k % 3 - 1) * 0.04
		for vao: Array in [[-17.0, -9.3], [-9.3, -1.55], [-1.55, 13.0]]:
			var antes := Vector3(vao[0], y, z)
			for i in range(1, 25):
				var t := i / 24.0
				var agora := Vector3(lerpf(vao[0], vao[1], t), y - (0.45 + k * 0.09) * 4.0 * t * (1.0 - t), z)
				cano(antes, agora, 0.012, fio)
				antes = agora
	# O braco da luz, na frente da calcada
	cano(Vector3(-1.55, 4.35, 1.5), Vector3(-0.75, 4.75, 1.75), 0.035, liso(Color("#3a3c40"), 0.4, 0.8))
	bola(Vector3(-0.62, 4.74, 1.78), Vector3(0.24, 0.08, 0.12), liso(Color("#2c2e32"), 0.4, 0.6))
	bola(Vector3(-0.62, 4.69, 1.78), Vector3(0.18, 0.06, 0.09), liso(Color(1.0, 0.72, 0.38), 0.5, 0.0, 9.0))
	foco(Vector3(-0.62, 4.62, 1.78), Vector3(-0.75, 0, 1.9), Color(1.0, 0.66, 0.32), 16.0, 9.0, 47.0, 2.6)


func _pizzaria() -> void:
	var tijolo := mat(0, Color("#9a4a33"), Color("#6b2f24"), 0.0, 0.7)
	var X0 := 0.0
	var X1 := 8.1
	var A := 3.75
	# A fachada em volta dos vaos: vitrine de 0,75 a 4,5 e porta de 5,1 a 6,15
	for v: Array in [[X0, 0.0, 0.75, A], [0.75, 0.0, 4.5, 0.72], [0.75, 2.55, 6.15, A], [4.5, 0.0, 5.1, 2.55], [6.15, 0.0, X1, A]]:
		caixa(Vector3(v[0], v[1], -0.25), Vector3(v[2], v[3], 0.0), tijolo)
	caixa(Vector3(X0, 0, -5.0), Vector3(X0 + 0.25, A, 0), tijolo)
	caixa(Vector3(X1 - 0.25, 0, -5.0), Vector3(X1, A, 0), tijolo)
	# Platibanda, rufo e chamine
	caixa(Vector3(X0 - 0.12, A, -5.0), Vector3(X1 + 0.12, A + 0.14, 0.12), mat(1, Color("#8b8078"), Color("#4e4640"), 0.0, 0.9))
	caixa(Vector3(X0 - 0.05, A + 0.14, -0.3), Vector3(X1 + 0.05, A + 0.42, 0.04), mat(1, Color("#6e3a30"), Color("#3e201c"), 0.0, 0.9))
	caixa(Vector3(6.75, A, -1.7), Vector3(7.45, A + 1.65, -1.0), mat(0, Color("#8a4634"), Color("#5a2a20"), 0.0, 0.9))
	caixa(Vector3(6.66, A + 1.65, -1.79), Vector3(7.54, A + 1.78, -0.91), mat(1, Color("#8b8078"), Color("#4e4640")))
	# Por dentro
	var parede := mat(1, Color("#d8b483"), Color("#a87c50"), 0.0, 0.3)
	caixa(Vector3(0.25, 0, -4.0), Vector3(X1 - 0.25, 3.3, -3.9), parede)
	caixa(Vector3(0.25, -0.02, -4.0), Vector3(X1 - 0.25, 0.03, -0.25), mat(7, Color("#b89468"), Color("#7a4a34"), 0.25))
	caixa(Vector3(0.25, 3.2, -4.0), Vector3(X1 - 0.25, 3.3, -0.25), parede)
	caixa(Vector3(0.3, 0, -3.3), Vector3(4.9, 1.05, -2.8), mat(3, Color("#7a4a2a"), Color("#4a2a18")))
	caixa(Vector3(0.28, 1.05, -3.4), Vector3(4.95, 1.11, -2.75), liso(Color("#c8c0b0"), 0.25))
	# Forno de barro com fogo
	bola(Vector3(1.5, 1.15, -3.7), Vector3(0.85, 0.85, 0.5), mat(0, Color("#a8553a"), Color("#7a3626")))
	bola(Vector3(1.5, 1.35, -3.25), Vector3(0.36, 0.27, 0.12), liso(Color(1.0, 0.42, 0.10), 0.8, 0.0, 5.0))
	lampada(Vector3(1.5, 1.5, -2.6), Color(1.0, 0.45, 0.15), 1.6, 3.0)
	for k in 2:
		caixa(Vector3(2.7, 1.7 + k * 0.5, -3.9), Vector3(4.7, 1.74 + k * 0.5, -3.65), mat(3, Color("#6a4028")))
		for i in 11:
			var g := Color.from_hsv(sorte.randf_range(0.0, 0.38), 0.7, 0.4)
			cano(Vector3(2.8 + i * 0.175, 1.74 + k * 0.5, -3.78), Vector3(2.8 + i * 0.175, 2.0 + k * 0.5, -3.78), 0.05, liso(g, 0.15), null, 0.028)
	# Pendentes em cima das mesas
	for x: float in [1.35, 2.65, 3.95]:
		cano(Vector3(x, 3.2, -1.2), Vector3(x, 2.42, -1.2), 0.012, liso(Color.BLACK))
		cano(Vector3(x, 2.2, -1.2), Vector3(x, 2.42, -1.2), 0.21, liso(Color("#8a2018"), 0.35, 0.2), null, 0.05)
		bola(Vector3(x, 2.2, -1.2), Vector3(0.09, 0.09, 0.09), liso(Color(1.0, 0.78, 0.48), 0.5, 0.0, 7.0))
		lampada(Vector3(x, 1.95, -1.2), Color(1.0, 0.70, 0.38), 1.5, 4.2, true)
		cano(Vector3(x, 0.72, -1.2), Vector3(x, 0.76, -1.2), 0.42, liso(Color("#c03a2c"), 0.8))
		cano(Vector3(x, 0.0, -1.2), Vector3(x, 0.72, -1.2), 0.04, liso(Color("#222222"), 0.4, 0.7))
		cano(Vector3(x, 0.77, -1.15), Vector3(x, 0.79, -1.15), 0.2, liso(Color("#d89a3c"), 0.6))
	lampada(Vector3(5.6, 2.6, -1.6), Color(1.0, 0.74, 0.44), 2.2, 4.5, true)
	# Caixilhos e vidros
	var madeira := mat(3, Color("#4a2c1c"), Color("#2c1810"))
	for x: float in [0.72, 1.98, 3.23, 4.45]:
		caixa(Vector3(x, 0.72, -0.16), Vector3(x + 0.08, 2.55, -0.04), madeira)
	for y: float in [0.70, 2.0, 2.48]:
		caixa(Vector3(0.72, y, -0.15), Vector3(4.53, y + 0.07, -0.05), madeira)
	caixa(Vector3(0.65, 0.62, -0.2), Vector3(4.6, 0.72, 0.12), mat(1, Color("#a09888"), Color("#6a6258")))
	var vidro := liso(Color(0.75, 0.85, 0.9, 0.10), 0.05)
	vidro.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	caixa(Vector3(0.75, 0.75, -0.11), Vector3(4.5, 2.5, -0.10), vidro)
	var pintado := liso(Color("#f2dcae"), 0.7, 0.0, 0.25)
	letras("PIZZARIA MASSA FINA", 0.26, 0.004, pintado, Vector3(2.62, 2.23, -0.08), fonte("Georgia"))
	# Porta
	var verde := mat(3, Color("#1f4a30"), Color("#12301e"), 0.0, 0.3)
	for v: Array in [[5.1, 0.0, 5.24, 2.55], [6.01, 0.0, 6.15, 2.55], [5.1, 0.0, 6.15, 0.75], [5.1, 2.4, 6.15, 2.55]]:
		caixa(Vector3(v[0], v[1], -0.17), Vector3(v[2], v[3], -0.05), verde)
	caixa(Vector3(5.24, 0.75, -0.12), Vector3(6.01, 2.4, -0.11), vidro)
	cano(Vector3(5.93, 0.95, 0.0), Vector3(5.93, 1.3, 0.0), 0.016, liso(Color("#d8b04a"), 0.25, 1.0))
	caixa(Vector3(5.38, 1.55, -0.1), Vector3(5.87, 1.78, -0.085), liso(Color("#b02a22"), 0.6, 0.0, 0.3))
	letras("ABERTO", 0.12, 0.004, liso(Color("#fff0d0"), 0.6, 0.0, 0.8), Vector3(5.625, 1.665, -0.078), fonte("Arial"))
	# Toldo de lona, com a barra ondulada
	for i in 21:
		var x := 0.45 + i * 0.29
		var lona := mat(1, Color("#b52e26") if i % 2 else Color("#d8cdb8"), Color("#6a1c18") if i % 2 else Color("#8a7e6a"), 0.0, 0.5)
		var pano := QuadMesh.new()
		pano.size = Vector2(0.29, 1.12)
		lona.shader = lona.shader
		var n := malha(pano, Vector3(x, 2.78, 0.44), lona, null, Vector3(-0.92, 0, 0))
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		caixa(Vector3(x - 0.145, 2.28, 0.875), Vector3(x + 0.145, 2.44, 0.89), lona)
		var ponta := malha(CylinderMesh.new(), Vector3(x, 2.28, 0.882), lona, null, Vector3(PI / 2, 0, 0))
		ponta.scale = Vector3(0.29, 0.0075, 0.18)
	for x: float in [0.32, 6.4]:
		cano(Vector3(x, 2.42, 0.86), Vector3(x, 2.55, 0.0), 0.014, liso(Color("#888888"), 0.3, 1.0))
	# Neon
	caixa(Vector3(6.55, 1.62, 0.0), Vector3(7.75, 2.82, 0.07), liso(Color("#15131a"), 0.5))
	for r: float in [0.52]:
		var aro := TorusMesh.new()
		aro.inner_radius = r - 0.022
		aro.outer_radius = r + 0.022
		malha(aro, Vector3(7.15, 2.22, 0.13), liso(Color(1.0, 0.16, 0.10), 0.5, 0.0, 6.0), null, Vector3(PI / 2, 0, 0))
	var amarelo := liso(Color(1.0, 0.66, 0.16), 0.5, 0.0, 6.0)
	var fatia := [Vector3(6.88, 2.42, 0.13), Vector3(7.42, 2.42, 0.13), Vector3(7.15, 1.86, 0.13)]
	for i in 3:
		cano(fatia[i], fatia[(i + 1) % 3], 0.02, amarelo)
	for o: Vector3 in [Vector3(7.04, 2.32, 0.13), Vector3(7.25, 2.3, 0.13), Vector3(7.15, 2.12, 0.13)]:
		var aro := TorusMesh.new()
		aro.inner_radius = 0.035
		aro.outer_radius = 0.065
		malha(aro, o, liso(Color(1.0, 0.16, 0.10), 0.5, 0.0, 6.0), null, Vector3(PI / 2, 0, 0))
	lampada(Vector3(7.15, 2.2, 0.75), Color(1.0, 0.30, 0.16), 1.1, 3.0)
	# A luz da porta, em quem esta na calcada
	lampada(Vector3(5.7, 2.1, 1.9), Color(1.0, 0.76, 0.48), 1.3, 3.4, true)
	lampada(Vector3(2.6, 1.9, 1.7), Color(1.0, 0.72, 0.42), 0.9, 3.6)
	# Coisas da calcada
	cano(Vector3(7.75, 0, 0.45), Vector3(7.75, 0.85, 0.45), 0.24, liso(Color("#2c3a34"), 0.5, 0.5), null, 0.27)
	for x: float in [0.35, 6.42]:
		cano(Vector3(x, 0, 0.35), Vector3(x, 0.42, 0.35), 0.15, mat(1, Color("#a8583a"), Color("#6a3422")), null, 0.21)
		for i in 60:
			var d := Vector3(sorte.randfn(), absf(sorte.randfn()) + 0.2, sorte.randfn()).normalized()
			cano(Vector3(x, 0.42, 0.35), Vector3(x, 0.45, 0.35) + d * sorte.randf_range(0.25, 0.5), 0.012, liso(Color("#2c5a2c").lightened(sorte.randf() * 0.15), 0.7), null, 0.002)


## Gente de verdade: 1,75 m, com ombro, cintura e cabeca no tamanho certo.
func pessoa(onde: Vector3, giro: float, c: Dictionary, sentado := false) -> void:
	var g := Node3D.new()
	g.position = onde
	g.rotation.y = giro
	mundo.add_child(g)
	var pele := liso(Color(c.pele), 0.55)
	var blusa := liso(Color(c.blusa), 0.85)
	var calca := liso(Color(c.calca), 0.9)
	var cabelo := liso(Color(c.cabelo), 0.6)
	var preto := liso(Color("#141214"), 0.4)
	var q := 0.92
	if sentado:
		q = 0.48
	else:
		for l: float in [-1.0, 1.0]:
			cano(Vector3(l * 0.09, 0.92, 0), Vector3(l * 0.115, 0.48, 0.03), 0.085, calca, g, 0.06)
			cano(Vector3(l * 0.115, 0.48, 0.03), Vector3(l * 0.12, 0.08, 0), 0.062, calca, g, 0.045)
			bola(Vector3(l * 0.12, 0.05, 0.05), Vector3(0.05, 0.05, 0.13), preto, g)
	bola(Vector3(0, q + 0.02, 0), Vector3(0.165, 0.13, 0.115), calca, g)
	bola(Vector3(0, q + 0.17, 0.01), Vector3(0.155, 0.2, 0.115), blusa, g)
	bola(Vector3(0, q + 0.37, 0), Vector3(0.185, 0.2, 0.12), blusa, g)
	cano(Vector3(0, q + 0.5, -0.01), Vector3(0, q + 0.62, 0.01), 0.055, pele, g, 0.05)
	bola(Vector3(0, q + 0.71, 0.015), Vector3(0.078, 0.112, 0.095), pele, g)
	bola(Vector3(0, q + 0.755, -0.012), Vector3(0.086, 0.088, 0.098), cabelo, g)
	bola(Vector3(0, q + 0.695, 0.11), Vector3(0.013, 0.022, 0.018), pele, g)
	for l: float in [-1.0, 1.0]:
		var ombro := Vector3(l * 0.2, q + 0.47, 0)
		var cotovelo := Vector3(l * 0.27, q + 0.2, 0.0)
		var mao := Vector3(l * 0.24, q - 0.03, 0.09)
		if c.get("cruza", false):
			cotovelo = Vector3(l * 0.27, q + 0.22, 0.08)
			mao = Vector3(-l * 0.08, q + 0.27, 0.19)
		if l > 0.0 and c.get("fuma", false):
			cotovelo = Vector3(0.26, q + 0.24, 0.12)
			mao = Vector3(0.1, q + 0.6, 0.2)
		bola(ombro, Vector3(0.07, 0.07, 0.07), blusa, g)
		cano(ombro, cotovelo, 0.055, blusa, g, 0.044)
		cano(cotovelo, mao, 0.042, blusa if c.get("manga", true) else pele, g, 0.032)
		bola(mao, Vector3(0.036, 0.045, 0.036), pele, g)
	if c.has("avental"):
		bola(Vector3(0, q + 0.12, 0.05), Vector3(0.15, 0.33, 0.1), liso(Color(c.avental), 0.85), g)
	if c.has("chef"):
		cano(Vector3(0, q + 0.79, 0), Vector3(0, q + 0.9, -0.005), 0.088, liso(Color("#e8e4da"), 0.9), g, 0.092)
		bola(Vector3(0, q + 0.95, -0.01), Vector3(0.125, 0.075, 0.12), liso(Color("#e8e4da"), 0.9), g)
		bola(Vector3(0, q + 0.67, 0.105), Vector3(0.04, 0.011, 0.014), cabelo, g)
	if c.has("quepe"):
		cano(Vector3(0, q + 0.77, 0), Vector3(0, q + 0.83, 0), 0.093, liso(Color("#10141e"), 0.5), g, 0.12)
		cano(Vector3(0, q + 0.83, 0), Vector3(0, q + 0.85, 0), 0.125, liso(Color("#1a2233"), 0.7), g, 0.11)
		bola(Vector3(0, q + 0.775, 0.1), Vector3(0.07, 0.008, 0.05), liso(Color("#08080a"), 0.15), g)
		bola(Vector3(0, q + 0.815, 0.108), Vector3(0.018, 0.022, 0.01), liso(Color("#e0b040"), 0.25, 1.0), g)
		bola(Vector3(-0.09, q + 0.4, 0.115), Vector3(0.02, 0.025, 0.01), liso(Color("#e0b040"), 0.25, 1.0), g)
		cano(Vector3(0, q + 0.03, 0), Vector3(0, q + 0.075, 0), 0.17, preto, g).scale.z = 0.72
		caixa(Vector3(0.14, q - 0.1, -0.04), Vector3(0.2, q + 0.06, 0.06), preto, g)


func _gente() -> void:
	pessoa(Vector3(6.55, 0, 1.25), -0.15, {"pele": "#b87a54", "blusa": "#d8d2c4", "calca": "#2c3040", "cabelo": "#1c1210", "avental": "#9a2a22", "chef": true, "cruza": true})
	pessoa(Vector3(-1.05, 0, 1.55), 1.0, {"pele": "#a86c48", "blusa": "#33486a", "calca": "#1a2436", "cabelo": "#120e0e", "quepe": true, "cruza": true})
	var roupas := ["#3a6a8a", "#a84a3a", "#c8a040", "#5a7a4a", "#7a4a7a", "#c0b8a8"]
	for i in 3:
		for l: float in [-1.0, 1.0]:
			var k: int = i * 2 + int(l > 0)
			pessoa(Vector3(1.35 + i * 1.3 + l * 0.5, 0.0, -1.25), -l * PI / 2 + 0.25 * l, {"pele": ["#c08860", "#6a4430", "#d8a07c"][k % 3], "blusa": roupas[k], "calca": "#2a2c38", "cabelo": ["#1a1210", "#5a3018", "#2a1a14"][(k + 1) % 3], "manga": k % 2 == 0}, true)


func _bunker() -> void:
	# O corte da terra, com o buraco do bunker
	var terra := mat(4, Color("#8a5c40"), Color("#54382a"), 0.0, 0.2)
	var Z := 5.0
	var X := -0.35
	caixa(Vector3(-22, -7, 1.0), Vector3(X - 0.22, -0.45, Z), terra)
	caixa(Vector3(X - 0.22, -7, 1.0), Vector3(22, -4.02, Z), terra)
	caixa(Vector3(X + 1.35, -1.12, 1.0), Vector3(22, -0.45, Z), terra)
	caixa(Vector3(X - 0.22, -1.12, 1.0), Vector3(X + 0.3, -0.45, Z), terra)
	var conc := mat(1, Color("#8a8680"), Color("#55524e"), 0.0, 1.0)
	caixa(Vector3(X - 0.22, -4.02, 1.0), Vector3(X, -1.12, Z + 0.02), conc)
	caixa(Vector3(X - 0.22, -4.02, 1.0), Vector3(22, -3.82, Z + 0.02), mat(1, Color("#7a7670"), Color("#48453f"), 0.45, 0.8))
	caixa(Vector3(X + 1.35, -1.27, 1.0), Vector3(22, -1.12, Z + 0.02), conc)
	caixa(Vector3(X - 0.22, -1.27, 1.0), Vector3(X + 0.3, -1.12, Z + 0.02), conc)
	caixa(Vector3(X, -4.0, 1.0), Vector3(22, -0.3, 1.2), mat(1, Color("#7c7a7c"), Color("#4a474c"), 0.0, 1.0))
	# Escada
	var ferro := liso(Color("#8a8e94"), 0.35, 0.9)
	for x: float in [X + 0.55, X + 1.1]:
		cano(Vector3(x, -3.82, 3.6), Vector3(x, -0.05, 3.6), 0.028, ferro)
	for i in 14:
		cano(Vector3(X + 0.55, -3.6 + i * 0.27, 3.6), Vector3(X + 1.1, -3.6 + i * 0.27, 3.6), 0.02, ferro)
	# Lavadora
	var branco := liso(Color("#d8dadc"), 0.3)
	caixa(Vector3(1.35, -3.82, 2.6), Vector3(2.3, -2.72, 3.5), branco)
	caixa(Vector3(1.35, -2.72, 2.6), Vector3(2.3, -2.5, 3.52), liso(Color("#b8bcc2"), 0.3))
	for i in 3:
		bola(Vector3(1.95 + i * 0.11, -2.61, 3.53), Vector3(0.025, 0.025, 0.015), liso([Color(0.2, 1, 0.3), Color(1, 0.7, 0.1), Color(1, 0.15, 0.1)][i], 0.4, 0.0, 2.5))
	var aro := TorusMesh.new()
	aro.inner_radius = 0.25
	aro.outer_radius = 0.34
	malha(aro, Vector3(1.825, -3.27, 3.51), liso(Color("#9aa0a8"), 0.2, 0.9), null, Vector3(PI / 2, 0, 0))
	bola(Vector3(1.825, -3.27, 3.48), Vector3(0.26, 0.26, 0.09), liso(Color("#12202c"), 0.05, 0.3))
	# Tanque
	var azul := liso(Color("#1f4f8a"), 0.35)
	cano(Vector3(3.05, -3.6, 3.1), Vector3(3.05, -2.35, 3.1), 0.48, azul)
	for y: float in [-3.45, -3.0, -2.55]:
		cano(Vector3(3.05, y, 3.1), Vector3(3.05, y + 0.05, 3.1), 0.505, azul)
	bola(Vector3(3.05, -2.35, 3.1), Vector3(0.48, 0.12, 0.48), azul)
	for x: float in [2.75, 3.35]:
		caixa(Vector3(x - 0.05, -3.82, 3.0), Vector3(x + 0.05, -3.6, 3.2), ferro)
	cano(Vector3(3.05, -3.4, 3.55), Vector3(3.05, -3.4, 3.72), 0.03, liso(Color("#c89a40"), 0.3, 1.0))
	# Canos no teto
	cano(Vector3(1.0, -1.5, 1.5), Vector3(14, -1.5, 1.5), 0.05, liso(Color("#5a5e64"), 0.4, 0.8))
	cano(Vector3(1.0, -1.66, 1.45), Vector3(14, -1.66, 1.45), 0.03, liso(Color("#8a4a2a"), 0.4, 0.9))
	lampada(Vector3(1.6, -1.7, 3.7), Color(1.0, 0.82, 0.6), 1.7, 4.2, true)
	# Da mais fraca para a melhor; o prensado fica de fora
	for i in 4:
		var x := 4.55 + i * 1.32
		var vaso := mat(3, Color("#5a3c26"), Color("#3a2416"), 0.0, 0.3)
		caixa(Vector3(x - 0.55, -3.82, 2.7), Vector3(x + 0.55, -3.38, 3.8), vaso)
		caixa(Vector3(x - 0.5, -3.4, 2.75), Vector3(x + 0.5, -3.35, 3.75), mat(4, Color("#2c1c14"), Color("#180f0b"), 0.3))
		planta(Vector3(x, -3.36, 3.3), i + 1)
		for l: float in [-0.35, 0.35]:
			cano(Vector3(x + l, -1.27, 3.3), Vector3(x + l, -1.72, 3.3), 0.008, liso(Color.BLACK))
		caixa(Vector3(x - 0.45, -1.8, 3.15), Vector3(x + 0.45, -1.72, 3.45), liso(Color("#2a2a30"), 0.4, 0.6))
		caixa(Vector3(x - 0.42, -1.86, 3.18), Vector3(x + 0.42, -1.8, 3.46), liso(Color(0.86, 0.45, 1.0), 0.5, 0.0, 6.0))
		foco(Vector3(x, -1.88, 3.3), Vector3(x, -3.8, 3.3), Color(0.82, 0.55, 1.0), 7.0, 3.2, 44.0, 2.6)
		lampada(Vector3(x, -2.3, 4.6), Color(1.0, 0.92, 0.95), 0.75, 2.6)


func _rodar() -> void:
	await process_frame
	var inicio := Time.get_ticks_msec()
	_nova_vista(TAM)
	cam.fov = 31.0
	cam.look_at_from_position(Vector3(0.0, 2.9, 24.0), Vector3(0.0, 1.2, 0.0))
	cam.current = true
	_ceu()
	_morro()
	_rua()
	_pizzaria()
	_gente()
	_bunker()
	await _foto("inicio.png")
	for par: Array in [["neon", Vector3(7.15, 2.22, 0.1)], ["chamine", Vector3(7.1, 5.55, -1.35)], ["porta", Vector3(5.6, 0, 0)]]:
		print(par[0], " ", cam.unproject_position(par[1]) / 2.0)
	print("pronto em ", (Time.get_ticks_msec() - inicio) / 1000.0, " s")
	quit()
