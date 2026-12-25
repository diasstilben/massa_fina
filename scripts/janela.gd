extends Node
## Carregado sempre que o jogo abre. F11 liga e desliga a tela cheia. Na tela inicial, Esc
## sai dela; no jogo, o Esc é da tela_pausa.gd.


func _ready() -> void:
	# Com o jogo parado também
	process_mode = Node.PROCESS_MODE_ALWAYS


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	var tecla := (event as InputEventKey).physical_keycode
	var cheia := tela_cheia()
	if tecla == KEY_F11:
		usar_tela_cheia(not cheia)
	elif tecla == KEY_ESCAPE and cheia:
		usar_tela_cheia(false)


func tela_cheia() -> bool:
	return DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN


func usar_tela_cheia(ligar: bool) -> void:
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if ligar else DisplayServer.WINDOW_MODE_WINDOWED)
