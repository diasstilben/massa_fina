class_name TelaLavar
extends Menu
## Escolher quanto dinheiro sujo pôr na máquina, vendo quanto sai limpo e quanto o
## caixa da pizzaria consegue explicar.

const TAMANHO := Vector2(340, 246)
const COR_SUJO := Color("#d9a2f2")
const COR_AGUA := Color("#6ec3ff")

## arte/hud.png, com o desenho das notas.
@export var dinheiro: Texture2D

var _lavadora: Lavadora
var _quanto := 0


func abrir(lavadora: Lavadora) -> void:
	_lavadora = lavadora
	mostrar()
	_quanto = clampi(_no_caixa(), Lavadora.PASSO, _maximo())


## O mais que dá para pôr de uma vez.
func _maximo() -> int:
	return mini(Estado.dinheiro_sujo, Lavadora.capacidade()) / Lavadora.PASSO * Lavadora.PASSO


## Quanto o caixa explica, em notas de dez.
func _no_caixa() -> int:
	return Estado.espaco_no_caixa / Lavadora.PASSO * Lavadora.PASSO


func _mover(x: int, y: int) -> void:
	var passo := maxi(_maximo() / 20 / Lavadora.PASSO, 1) * Lavadora.PASSO
	_quanto = clampi(_quanto + (x - y * 5) * passo, Lavadora.PASSO, _maximo())
	recado = ""


func _usar() -> void:
	if _lavadora.lavar(_quanto):
		fechar()
	else:
		recado = "Não deu para lavar isso."


## Q: só o que o caixa explica.
func _segunda() -> void:
	if _no_caixa() == 0:
		recado = "O caixa está vazio. Venda pizza primeiro!"
	else:
		_quanto = mini(_no_caixa(), _maximo())
		recado = ""


func _painel() -> Rect2:
	return Rect2(((size - TAMANHO) / 2.0).round(), TAMANHO)


func _seta(lado: int) -> Rect2:
	return Rect2(_painel().position + Vector2(126 if lado < 0 else 298, 58), Vector2(28, 34))


func _botao() -> Rect2:
	return Rect2(_painel().position + Vector2(12, 184), Vector2(TAMANHO.x - 24, 28))


func _gui_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton or not event.pressed:
		return
	match event.button_index:
		MOUSE_BUTTON_LEFT:
			if not _painel().has_point(event.position):
				fechar()
			elif _botao().has_point(event.position):
				_usar()
			for lado in [-1, 1]:
				if _seta(lado).has_point(event.position):
					_mover(lado, 0)
		MOUSE_BUTTON_RIGHT: _segunda()
		MOUSE_BUTTON_WHEEL_UP: _mover(1, 0)
		MOUSE_BUTTON_WHEEL_DOWN: _mover(-1, 0)


func _draw() -> void:
	if jogador == null or _lavadora == null:
		return
	_escurecer()
	var painel := _painel()
	var canto := painel.position
	_moldura(painel, Color("#3b5f86"), "Máquina de lavar")
	_redondo(Rect2(canto + Vector2(5, 35), Vector2(TAMANHO.x - 10, TAMANHO.y - 40)), Color("#1c2a3a"), 9)
	_desenhar_porta(canto + Vector2(66, 102))

	_escrever("Quanto vai lavar?", canto + Vector2(126, 52), 200, 11, COR_FRACO, HORIZONTAL_ALIGNMENT_CENTER, false)
	for lado in [-1, 1]:
		var seta := _seta(lado)
		_redondo(seta, Color("#34506e"), 7)
		var meio := seta.get_center()
		draw_colored_polygon(PackedVector2Array([meio + Vector2(5 * lado, 0), meio + Vector2(-4 * lado, -7), meio + Vector2(-4 * lado, 7)]), COR_TEXTO)
	_escrever(_em_reais(_quanto), canto + Vector2(156, 82), 140, 20, COR_SUJO, HORIZONTAL_ALIGNMENT_CENTER)
	_nota(false, canto + Vector2(128, 97))
	_escrever("sai limpo: %s (-%d%%)" % [_em_reais(Lavadora.limpo_de(_quanto)), roundi(Lavadora.TAXA * 100)], canto + Vector2(154, 112), 176, 12, COR_BOM, HORIZONTAL_ALIGNMENT_LEFT, false)

	# Quanto do valor escolhido cabe na desculpa das pizzas
	var suspeita := Lavadora.suspeita_de(_quanto)
	_escrever("O caixa explica " + _em_reais(Estado.espaco_no_caixa), canto + Vector2(128, 134), 200, 11, COR_TEXTO, HORIZONTAL_ALIGNMENT_LEFT, false)
	var barra := Rect2(canto + Vector2(128, 140), Vector2(196, 8))
	_redondo(barra, Color(0, 0, 0, 0.45), 4)
	var tudo := float(maxi(_quanto, Estado.espaco_no_caixa))
	_redondo(Rect2(barra.position, Vector2(maxf(barra.size.x * _quanto / tudo, 8.0), 8)), COR_ILEGAL if suspeita > 0.0 else COR_AGUA, 4)
	if suspeita > 0.0 and Estado.espaco_no_caixa > 0:
		_redondo(Rect2(barra.position, Vector2(maxf(barra.size.x * Estado.espaco_no_caixa / tudo, 8.0), 8)), COR_AGUA, 4)
	_escrever("Passou do caixa: suspeita +%d" % ceili(suspeita) if suspeita > 0.0 else "Cada pizza vendida abre mais espaço.",
		canto + Vector2(128, 164), 200, 11, COR_ILEGAL if suspeita > 0.0 else COR_FRACO, HORIZONTAL_ALIGNMENT_LEFT, false)

	var botao := _botao()
	var cor := Color("#a83f33") if suspeita > 0.0 else Color("#2f7fb8")
	_redondo(Rect2(botao.position + Vector2(0, 2), botao.size), cor.darkened(0.4), 8)
	_redondo(botao, cor, 8)
	_escrever(recado if recado else "Lavar %s" % _em_reais(_quanto), botao.position + Vector2(0, 19), botao.size.x, 13, COR_TEXTO, HORIZONTAL_ALIGNMENT_CENTER, false)
	_teclas([["A", ""], ["D", "mudar"], ["Q", "só o que cabe"], ["E", "lavar"], ["Esc", "voltar"]], Vector2(painel.get_center().x, painel.end.y - 27), COR_TEXTO)


func _em_reais(centavos: int) -> String:
	return Estado.em_reais(centavos).trim_suffix(",00")


func _nota(suja: bool, onde: Vector2) -> void:
	draw_texture_rect_region(dinheiro, Rect2(onde, Vector2(22, 22)), Rect2(72 if suja else 48, 0, 24, 24))


## A porta redonda, com as notas dando voltas na água.
func _desenhar_porta(meio: Vector2) -> void:
	_redondo(Rect2(meio - Vector2(52, 60), Vector2(104, 122)), Color("#dfe5ea"), 10)
	_redondo(Rect2(meio - Vector2(46, 55), Vector2(92, 14)), Color("#b7c2cc"), 4)
	for i in 3:
		draw_circle(meio + Vector2(20 + i * 10, -48), 3.0, [Color("#6fcf6a"), Color("#ffd35a"), Color("#ff5f4c")][i])
	draw_circle(meio + Vector2(0, 8), 42.0, Color("#8f9ca8"))
	draw_circle(meio + Vector2(0, 8), 35.0, Color("#27465e"))
	for i in 6:
		var angulo := _idade * 1.6 + i * TAU / 6.0
		var onde := meio + Vector2(0, 8) + Vector2.from_angle(angulo) * 20.0
		_nota(true, onde - Vector2(11, 11))
	draw_circle(meio + Vector2(0, 8), 35.0, Color(0.43, 0.76, 1.0, 0.22))
	draw_arc(meio + Vector2(0, 8), 29.0, PI * 1.05, PI * 1.45, 12, Color(1, 1, 1, 0.55), 3.0)
