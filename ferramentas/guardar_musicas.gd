extends SceneTree
# Comprime as musicas e os sons que se repetem, feitos por som.py, e poe em res://audio.
# Uso: godot --headless --path . -s ferramentas/guardar_musicas.gd -- <pasta_temporaria>


func _initialize() -> void:
	var pasta := OS.get_cmdline_user_args()[0]
	var total := 0
	for arquivo in DirAccess.get_files_at(pasta):
		if not arquivo.ends_with(".wav"):
			continue
		# 2 e o QOA: cinco vezes menor, e leve para tocar
		var som := AudioStreamWAV.load_from_file(pasta.path_join(arquivo), {"compress/mode": 2})
		var quadros := roundi(som.get_length() * som.mix_rate)
		som.loop_mode = AudioStreamWAV.LOOP_FORWARD
		som.loop_begin = 0
		som.loop_end = quadros
		var destino := "res://audio/" + arquivo.get_basename() + ".res"
		var erro := ResourceSaver.save(som, destino)
		if erro != OK:
			push_error("Falhou: %s (%d)" % [destino, erro])
			quit(1)
			return
		total += FileAccess.get_file_as_bytes(destino).size()
	print("musicas: %d KB" % (total / 1024))
	quit()
