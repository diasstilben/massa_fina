extends Node
## Carregado sempre que o jogo abre. F11 liga e desliga a tela cheia; Esc sai dela.


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	var tecla := (event as InputEventKey).physical_keycode
	var cheia := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	if tecla == KEY_F11:
		_usar_tela_cheia(not cheia)
	elif tecla == KEY_ESCAPE and cheia:
		_usar_tela_cheia(false)


func _usar_tela_cheia(ligar: bool) -> void:
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if ligar else DisplayServer.WINDOW_MODE_WINDOWED)
