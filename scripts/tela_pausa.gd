class_name TelaPausa
extends MenuDeLinhas
## O menu do Esc: para o jogo, salva em qualquer espaço, muda as opções e volta para a
## tela inicial. Ao sair, o jogo salva sozinho.

const INICIO := "res://cenas/inicio.tscn"
const TAMANHO := Vector2(372, 212)

var cidade: Node
var _saindo_sem_salvar := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func mostrar() -> void:
	super()
	_abrir(Pagina.PRINCIPAL)
	_saindo_sem_salvar = false
	get_tree().paused = true


func fechar() -> void:
	if visible:
		get_tree().paused = false
	super()


## Só quando nenhuma outra tela quis o Esc.
func _unhandled_key_input(event: InputEvent) -> void:
	if not visible and jogador and not jogador.ocupado and event.is_action_pressed("ui_cancel"):
		mostrar()
		get_viewport().set_input_as_handled()


func _input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.is_action_pressed("ui_accept"):
		_usar()
		get_viewport().set_input_as_handled()
	else:
		super(event)


func _principais() -> Array:
	var sair := ["Salvar e ir pra tela inicial", "Salvar e fechar o jogo"] if Saves.vaga else ["Ir pra tela inicial sem salvar", "Fechar o jogo sem salvar"]
	return [["Voltar ao jogo", ""], ["Salvar", ""], ["Opções", ""], [sair[0], ""], [sair[1], ""]]


func _dentro_do_jogo() -> bool:
	return true


func _de_onde_veio() -> int:
	return 2 if _pagina == Pagina.OPCOES else 1


func _voltar() -> void:
	if _pagina == Pagina.PRINCIPAL:
		fechar()
	else:
		super()


func _escolher(i: int) -> void:
	if i == escolhido:
		return
	super(i)
	_saindo_sem_salvar = false


func _fazer(i: int) -> void:
	match i:
		0:
			fechar()
		1:
			var nao := Saves.impede(cidade)
			if nao:
				recado = nao
				Som.tocar("errado")
				return
			Som.tocar("abrir")
			_abrir(Pagina.VAGAS, maxi(Saves.vaga - 1, 0))
		2:
			Som.tocar("abrir")
			_abrir(Pagina.OPCOES)
		_:
			_sair(i == 4)


## No espaço em que ele está jogando, salva direto. Em outro ocupado, pergunta antes.
func _usar_vaga(qual: int) -> void:
	if qual != Saves.vaga and not _confirmou(qual):
		return
	var certo := Saves.gravar(qual, cidade)
	# Aberto direto na cidade, passa a jogar no espaço que escolheu
	if certo and Saves.vaga == 0:
		Saves.vaga = qual
	_abrir(Pagina.VAGAS, qual - 1)
	recado = "Não deu para salvar. O disco está cheio?"
	if certo:
		recado = "Salvo no espaço %d!%s" % [qual, " Só o atendimento de agora se perde." if cidade.get_node("Pizzaria").clientes() else ""]
	Som.tocar("certo" if certo else "errado")


## Sem poder salvar, avisa e pede para escolher de novo.
func _sair(fechar_tudo: bool) -> void:
	var nao := Saves.impede(cidade)
	if Saves.vaga and not _saindo_sem_salvar and (nao or not Saves.gravar(Saves.vaga, cidade)):
		_saindo_sem_salvar = true
		recado = (nao if nao else "Não deu para salvar.") + " E de novo: sai sem salvar."
		Som.tocar("errado")
		return
	if fechar_tudo:
		get_tree().quit()
		return
	fechar()
	get_tree().change_scene_to_file.call_deferred(INICIO)


func _painel() -> Rect2:
	return Rect2(((size - TAMANHO) / 2.0).round(), TAMANHO)


func _caixa() -> Rect2:
	return Rect2(_painel().position + Vector2(0, 34), Vector2(TAMANHO.x, TAMANHO.y - 34))


func _draw() -> void:
	if jogador == null:
		return
	_escurecer()
	var painel := _painel()
	_moldura(painel, Color("#8a3a2c"), "Salvar em qual espaço?" if _pagina == Pagina.VAGAS else "Opções" if _pagina == Pagina.OPCOES else "Pausa")
	_redondo(_caixa().grow_individual(-4, 0, -4, -4), Color(0.14, 0.1, 0.13, 0.96), 9)
	_desenhar_linhas()
	_desenhar_teclas(Vector2(painel.get_center().x, painel.end.y + 18))
