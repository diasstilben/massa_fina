extends Node
## Carregado sempre que o jogo abre. F11 liga e desliga a tela cheia; Esc sai dela.
## Também ajusta a área visível para preencher qualquer tela sem bordas,
## com todos os pixels da arte do mesmo tamanho.

const TAMANHO_BASE := Vector2(640, 360)

var _tamanho_anterior := Vector2i.ZERO


func _process(_delta: float) -> void:
	# Comparar aqui é mais seguro que o sinal size_changed, que chega no meio da troca
	if get_window().size != _tamanho_anterior:
		_tamanho_anterior = get_window().size
		_ajustar_area()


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


func _ajustar_area() -> void:
	var janela := Vector2(get_window().size)
	if janela.x < 1 or janela.y < 1:
		return # janela minimizada
	var escala := maxf(1.0, roundf(minf(janela.x / TAMANHO_BASE.x, janela.y / TAMANHO_BASE.y)))
	get_window().content_scale_size = Vector2i((janela / escala).round())
