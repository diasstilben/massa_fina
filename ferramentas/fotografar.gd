extends SceneTree
# Tira prints do jogo de verdade, com a placa de video. Usado em area de trabalho invisivel.

const PRINTS := "res://prints/"


func _initialize() -> void:
	_rodar()


func _rodar() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var cena: Node2D = load("res://cenas/cidade.tscn").instantiate()
	root.add_child(cena)
	var j: Node2D = cena.get_node("Jogador")
	var portas: Node = cena.get_node("Portas")
	await create_timer(0.5).timeout
	for item: String in ["coxinha", "coxinha", "guarana", "marmita"]:
		root.get_node("Estado").guardar(item)
	var fotos := [
		["pizzaria", Vector2(20.5, 13), "PortaDosFundos"], ["rua", Vector2(30.5, 21.6), ""],
		["delegacia", Vector2(54.5, 15.5), "CelaB"], ["casa", Vector2(9.5, 40), ""], ["praca", Vector2(50.7, 38), ""],
		["geladeira", Vector2(13.5, 34.4), ""],
	]
	fotos.append(["noite", Vector2(23.5, 21.6), "PortaDaPizzaria"])
	var rel: Node = root.get_node("Relogio")
	var somado := 0.0
	for f: Array in fotos:
		rel.minutos = (21.0 if f[0] == "noite" else 17.8 if f[0] == "praca" else 10.0) * 60
		if f[0] == "noite":
			cena.get_node("Tela/TelaGeladeira").fechar()
		j.position = f[1] * 32
		j.get_node("Camera2D").reset_smoothing()
		if f[2]:
			portas.get_node(f[2]).interagir()
		if f[0] == "geladeira":
			cena.get_node("Geladeiras/DaCasa").interagir()
		await create_timer(0.3).timeout
		var inicio := Time.get_ticks_usec()
		for i in 120:
			await process_frame
		var fps := 120.0 / ((Time.get_ticks_usec() - inicio) / 1000000.0)
		somado += fps
		await RenderingServer.frame_post_draw
		var im := root.get_texture().get_image()
		var erro := im.save_webp(ProjectSettings.globalize_path(PRINTS + f[0] + ".webp"), true, 0.9)
		print("%s: %s, erro %d, %.0f quadros por segundo" % [f[0], im.get_size(), erro, fps])
	print("placa: ", RenderingServer.get_video_adapter_name(), " media: %.0f" % (somado / fotos.size()))
	quit()
