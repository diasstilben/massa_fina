class_name TelaPrisao
extends Menu
## A cena da prisão: o camburão correndo até a delegacia e a foto da ficha. E pula.

signal acabou

const VIAGEM := 4.2
const FOTO := 3.0
const CLARAO := 0.35
const ESCALA := 4.0
const CHAO := 392.0
## A janela com grade do camburão, no desenho dele.
const JANELA := Rect2(14, 16, 22, 18)
const FRASES := {
	"mochila": "Mochila cheia demais para um pizzaiolo.",
	"mentira": "O cachorro da polícia não acreditou no orégano.",
	"suborno": "O policial era honesto. Que azar.",
	"paisana": "O freguês era policial. Nem boné ele usa.",
	"provas": "Mexeu na caixa de provas com a delegada olhando.",
	"flagrante": "Acharam a plantação. Levaram as plantas e metade do dinheiro sujo.",
}
const NA_PLACA := {"mochila": "MOCHILA CHEIA", "mentira": "\"ERA ORÉGANO\"", "suborno": "SUBORNO", "paisana": "VENDEU PRA POLÍCIA", "provas": "SUMIU COM AS PROVAS", "flagrante": "PLANTAÇÃO"}

@export var camburao: Texture2D

var _motivo := "mochila"
var _na_foto := false
var _numero := 1


func passar(motivo: String, numero: int) -> void:
	_motivo = motivo
	_numero = numero
	_na_foto = false
	mostrar()
	Som.tocar("flagrante" if motivo == "flagrante" else "sirene")


func _process(delta: float) -> void:
	super(delta)
	if visible and _idade >= (FOTO if _na_foto else VIAGEM):
		_usar()


## Tecla E: vai para a próxima parte.
func _usar() -> void:
	if not _na_foto:
		_na_foto = true
		_idade = 0.0
		Som.tocar("cadeado", 0.0, 1.5)
		return
	fechar()
	Som.tocar("porta_fecha")
	acabou.emit()


## Daqui não se foge com Esc.
func _voltar() -> void:
	pass


func _painel() -> Rect2:
	return Rect2(Vector2.ZERO, size)


func _draw() -> void:
	if jogador == null:
		return
	if _na_foto:
		_desenhar_foto()
	else:
		_desenhar_viagem()
	for y: float in [0.0, size.y - 44.0]:
		draw_rect(Rect2(0, y, size.x, 44), Color("#0b0a10"))
	var embaixo := "Indo para a delegacia" + ".".repeat(1 + int(_idade * 2.5) % 3)
	if _na_foto:
		embaixo = "Fala xis!" if _idade < 1.6 else "Ficou péssima. Próximo!"
	_escrever(embaixo, Vector2(24, size.y - 16), 400, 16, COR_ESCOLHIDO, HORIZONTAL_ALIGNMENT_LEFT, false)
	_teclas([["E", "pular"]], Vector2(size.x - 60, size.y - 31), COR_TEXTO)
	# Clareia ao começar e escurece ao acabar
	var total := FOTO if _na_foto else VIAGEM
	var escuro := maxf(1.0 - _idade / 0.4 if not _na_foto else 0.0, 1.0 - (total - _idade) / 0.3)
	if escuro > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, minf(escuro, 1.0)))
	if _na_foto and _idade < CLARAO:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 1.0 - _idade / CLARAO))


func _desenhar_viagem() -> void:
	var de_noite := Relogio.hora() >= 18.5 or Relogio.hora() < 6.0
	var apaga := 0.55 if de_noite else 0.0
	draw_rect(Rect2(Vector2.ZERO, size), Color("#1c1b3f") if de_noite else Color("#93d2ea"))
	if de_noite:
		draw_circle(Vector2(size.x - 150, 104), 26, Color("#f7eec2"))
		for i in 26:
			draw_rect(Rect2(i * 137 % int(size.x), 52 + i * 53 % 130, 3, 3), Color(1, 1, 1, 0.7))
	# O morro lá longe, as casas e os postes, cada um com a sua pressa
	for i in 9:
		var x := fposmod(i * 150.0 - _idade * 40.0, 1350.0) - 200.0
		draw_circle(Vector2(x, 330), 110 + i * 31 % 50, Color("#4a5f8a").darkened(apaga))
	var cores := ["#d98a5a", "#7fae8a", "#e0bd6a", "#b87a9a", "#7d96c4"]
	for i in 9:
		var x := roundf(fposmod(i * 140.0 - _idade * 210.0, 1260.0) - 180.0)
		var altura := 104.0 + i * 47 % 60
		var cor := Color(cores[i % 5]).darkened(apaga)
		draw_rect(Rect2(x, 316 - altura, 134, altura), cor)
		draw_rect(Rect2(x, 316 - altura, 134, 10), cor.darkened(0.35))
		for k in 2:
			var janela := Rect2(x + 20 + k * 62, 316 - altura + 28, 30, 28)
			draw_rect(janela.grow(3), cor.darkened(0.4))
			draw_rect(janela, Color("#ffd98a") if de_noite and (i + k) % 3 else Color("#5a7f94").darkened(apaga * 0.7))
	draw_rect(Rect2(0, 316, size.x, 24), Color("#b9b6ac").darkened(apaga))
	draw_rect(Rect2(0, 340, size.x, size.y - 340), Color("#4a4c55").darkened(apaga * 0.6))
	for i in 9:
		draw_rect(Rect2(roundf(fposmod(i * 130.0 - _idade * 620.0, 1170.0) - 130.0), 416, 64, 7), Color("#e2c04a"))
	for i in 3:
		var x := roundf(fposmod(i * 460.0 - _idade * 420.0, 1380.0) - 160.0)
		draw_rect(Rect2(x, 170, 7, 158), COR_ESCURO)
		draw_rect(Rect2(x - 12, 164, 32, 12), Color("#ffe9a8") if de_noite else Color("#c9ccd0"))
	_desenhar_camburao()
	# O aviso cai em cima da cena
	var chegou := ease(clampf((_idade - 0.35) / 0.3, 0.0, 1.0), 0.3)
	draw_set_transform(Vector2(size.x / 2.0, 98), -0.03, Vector2.ONE * lerpf(2.4, 1.0, chegou))
	_redondo(Rect2(-250, -36, 500, 58), Color(0.04, 0.03, 0.06, 0.8 * chegou), 10)
	_escrever("VOCÊ FOI PRESO!", Vector2(-250, 11), 500, 42, Color(COR_ILEGAL, chegou), HORIZONTAL_ALIGNMENT_CENTER, chegou >= 1.0)
	draw_set_transform(Vector2.ZERO)
	_escrever(FRASES[_motivo], Vector2(0, 144), size.x, 15, COR_TEXTO, HORIZONTAL_ALIGNMENT_CENTER)


func _desenhar_camburao() -> void:
	var quadro := camburao.get_size() / Vector2(4, 1)
	var pulo := roundf(absf(sin(_idade * 11.0)) * 3.0)
	# Entra pela esquerda e vai ficando no meio
	var x := roundf(lerpf(-420.0, (size.x - quadro.x * ESCALA) / 2.0, ease(clampf(_idade / 1.1, 0.0, 1.0), 0.35)))
	var onde := Rect2(Vector2(x, CHAO - quadro.y * ESCALA + 24.0 - pulo), quadro * ESCALA)
	# Ele vai atrás da grade, olhando a rua
	var janela := Rect2(onde.position + JANELA.position * ESCALA, JANELA.size * ESCALA)
	draw_rect(janela, Color("#1d2230"))
	draw_texture_rect_region(jogador.roupas[jogador.roupa], Rect2(janela.position + Vector2(8, 2 + pulo), Vector2(75, 70)), Rect2(3, 0, 27, 25))
	draw_texture_rect_region(camburao, onde, Rect2(Vector2(quadro.x * (int(_idade * 12.0) % 4), 0), quadro))
	# O giroflex pinta a rua
	var vermelho := int(_idade * 7.0) % 2 == 0
	var luz := Color(1.0, 0.2, 0.15) if vermelho else Color(0.25, 0.45, 1.0)
	var topo := onde.position + Vector2((52.0 if vermelho else 60.0) * ESCALA, 5.0 * ESCALA)
	for r: Array in [[150.0, 0.07], [90.0, 0.12], [42.0, 0.28]]:
		draw_circle(topo, r[0], Color(luz, r[1]))
	draw_rect(Rect2(0, 340, size.x, 128), Color(luz, 0.07))


## A foto de frente, com a régua na parede e a placa na mão.
func _desenhar_foto() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#c9cdc4"))
	for i in 7:
		var y := 70.0 + i * 54.0
		draw_rect(Rect2(0, y, size.x, 3 if i % 2 == 0 else 1), Color("#7d8494"))
		if i % 2 == 0:
			for x: float in [40.0, size.x - 110.0]:
				_escrever("1,%d0" % (9 - i), Vector2(x, y - 5), 70, 17, Color("#59616e"), HORIZONTAL_ALIGNMENT_LEFT, false)
	var meio := size.x / 2.0
	draw_texture_rect_region(jogador.roupas[jogador.roupa], Rect2(meio - 160, 96, 320, 440), Rect2(0, 0, 32, 44))
	var placa := Rect2(meio - 128, 344, 256, 108)
	_redondo(placa.grow(4), COR_ESCURO, 5)
	_redondo(placa, Color("#23262f"), 4)
	_escrever("DELEGACIA DO BAIRRO", placa.position + Vector2(0, 24), placa.size.x, 14, COR_FRACO, HORIZONTAL_ALIGNMENT_CENTER, false)
	_escrever("Nº %04d" % _numero, placa.position + Vector2(0, 60), placa.size.x, 32, COR_TEXTO, HORIZONTAL_ALIGNMENT_CENTER, false)
	_escrever(NA_PLACA[_motivo], placa.position + Vector2(0, 92), placa.size.x, 18, COR_ESCOLHIDO, HORIZONTAL_ALIGNMENT_CENTER, false)
	for x: float in [placa.position.x - 14, placa.end.x - 14]:
		_redondo(Rect2(x, 380, 28, 34), COR_ESCURO, 8)
		_redondo(Rect2(x + 3, 383, 22, 28), Color("#f0bd95"), 6)
