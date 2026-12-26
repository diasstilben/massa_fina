class_name Pessoa
extends Node2D
## Alguém do bairro: passeia pelas calçadas e às vezes vira cliente da pizzaria.
## Policial é igual, só que fica de olho em coisa errada (ver pizzaria.gd).

enum Fase { PASSEANDO, INDO_PEDIR, QUER_PEDIR, INDO_SENTAR, ESPERANDO, COMENDO, INDO_EMBORA, INVESTIGANDO, BATIDA, VISITA, ABORDANDO, TRABALHANDO }

const PACIENCIA_NO_BALCAO := 90.0
const PACIENCIA_NA_MESA := 150.0
const TEMPO_COMENDO := 14.0
## Por quanto tempo o valor pago fica subindo na tela.
const TEMPO_DO_PAGO := 2.2
## Quanto tempo leva para sentir fome de pizza de novo.
const DESCANSO := 120.0
const PASSOS_POR_SEGUNDO := 7.0
## Até topar outra conversa na rua.
const DESCANSO_DA_CONVERSA := 180.0
## Quem vem atrás do jogador anda nesta velocidade: menos que ele, mais que um passeio.
const PERSEGUICAO := 148.0
## Quem passa a esta distância do personagem às vezes solta uma frase.
const PERTO := 170.0

## Folha com as pizzas prontas, para o balão do pedido.
@export var pizzas: Texture2D
## arte/itens.png, para o pedido especial.
@export var itens: Texture2D

var policial := false
## Vem pelo que sai do bunker, e não pela pizza.
var suspeito := false
var fase := Fase.PASSEANDO
var pedido := ""
var paciencia := 1.0
var paciencia_total := 1.0
var descanso := 0.0
## O que quer pedir, decidido na conversa, e quantos pacotes no caso do suspeito.
var vontade := ""
var quantos := 1
## Preço acertado com o suspeito, em centavos, ou 0 para o de tabela.
var preco_combinado := 0
## 1 se foi bem tratado na conversa, -1 se foi maltratado.
var humor := 0
var conversou := false
## Parado, falando com o jogador, e quanto falta para o policial topar outra conversa.
var conversando := false
var sem_conversa := 0.0
## O policial já olhou para ele e deixou passar: por estes segundos, não olha de novo.
var distraido := 0.0
## De quem veio falar com ele ou espera uma encomenda: o que fazer e o que a dica diz.
var ao_falar := Callable()
var dica_da_visita := ""
## O que ele tem a dizer cara a cara: recebe a TelaConversa.
var conversa := Callable()
## O que um funcionário leva na mão: um sabor, "crua" ou nada.
var carregando := ""
## Posições reservadas na pizzaria, ou -1.
var balcao := -1
var cadeira := -1

var _gente: Gente
var _pizzaria: Pizzaria
var _aparencia := 0
var _velocidade := 75.0
var _faixa := Vector2.ZERO
var _caminho := PackedVector2Array()
var _proximo := 0
var _pausa := 0.0
## Lugares aonde a polícia mandou ir, quanto parar em cada um e quem avisar no fim.
var _paradas: Array[Vector2i] = []
var _pausa_em_cada := 0.0
var _ao_terminar := Callable()
var _pressa := 1.0
var _novo_rumo := 0.0
var _tempo := 0.0
var _lado := Jogador.Lado.BAIXO
## Quanto ele acabou de pagar, que sobe em cima da cabeça.
var _pago := ""
var _cor_do_pago := Color.WHITE
var _desde_o_pago := INF
## 1 ou -1 enquanto a estrela da popularidade sobe na cabeça.
var _estrela := 0
var _frase := ""
var _resta_da_frase := 0.0
var _proxima_frase := randf_range(6.0, 40.0)

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _balao: Node2D = $Balao


func preparar(gente: Gente, pizzaria: Pizzaria, aparencia: int, e_policial: bool) -> void:
	_gente = gente
	_pizzaria = pizzaria
	_aparencia = aparencia
	policial = e_policial
	_velocidade = randf_range(62.0, 88.0)
	# Cada um anda um pouco fora do centro, para não virar fila
	_faixa = Vector2(randf_range(-6, 6), randf_range(2, 12))


func _ready() -> void:
	_balao.draw.connect(_desenhar_balao)


func _physics_process(delta: float) -> void:
	descanso -= delta
	sem_conversa -= delta
	distraido -= delta
	_desde_o_pago += delta
	_resta_da_frase -= delta
	if conversando:
		_olhar_para(_pizzaria.jogador.position)
		_desenhar_corpo(false, delta)
		return
	var andando := _andar(delta)
	match fase:
		Fase.PASSEANDO:
			_falar_sozinho(delta)
			if not andando:
				_pausa -= delta
				if _pausa <= 0.0:
					_pausa = randf_range(0.5, 5.0)
					ir_para(_gente.ronda() if policial else _gente.calcada_qualquer())
		Fase.INDO_PEDIR:
			if not andando:
				_lado = Jogador.Lado.CIMA
				_esperar(Fase.QUER_PEDIR, PACIENCIA_NO_BALCAO)
				_pizzaria.tocar_campainha()
		Fase.INDO_SENTAR:
			if not andando:
				_sentar()
				# Quem foi bem tratado espera mais
				_esperar(Fase.ESPERANDO, PACIENCIA_NA_MESA * (1.0 + 0.25 * humor) * (Usos.COM_TV if Estado.contadores.has("gatonet") else 1.0))
		Fase.QUER_PEDIR, Fase.ESPERANDO:
			paciencia -= delta * (Disjuntor.PRESSA_NO_ESCURO if _pizzaria.sem_luz() else 1.0)
			if paciencia <= 0.0:
				_pizzaria.perder_cliente(self)
		Fase.COMENDO:
			paciencia -= delta
			if paciencia <= 0.0:
				sair()
		Fase.INDO_EMBORA:
			if not andando:
				queue_free()
		Fase.INVESTIGANDO, Fase.BATIDA, Fase.VISITA:
			if not andando:
				_cumprir(delta)
		Fase.ABORDANDO:
			_perseguir(delta)
			andando = true
	_desenhar_corpo(andando, delta)


func olhar_para_cima() -> void:
	_lado = Jogador.Lado.CIMA


func _olhar_para(onde: Vector2) -> void:
	var falta := onde - position
	if absf(falta.x) > absf(falta.y):
		_lado = Jogador.Lado.DIREITA if falta.x > 0 else Jogador.Lado.ESQUERDA
	else:
		_lado = Jogador.Lado.BAIXO if falta.y > 0 else Jogador.Lado.CIMA


## Um balão com uma frase curta.
func falar(frase: String, tempo := 2.6) -> void:
	_frase = frase
	_resta_da_frase = tempo


func _falar_sozinho(delta: float) -> void:
	_proxima_frase -= delta
	if _proxima_frase <= 0.0:
		_proxima_frase = randf_range(30.0, 70.0)
		if not policial and not suspeito and position.distance_to(_pizzaria.jogador.position) < PERTO:
			falar(Falas.de_passagem("chuva" if Calendario.chovendo() else Calendario.agora()))


## A popularidade subiu ou desceu por causa desta pessoa.
func estrela(lado: int) -> void:
	_estrela = lado
	if _desde_o_pago >= TEMPO_DO_PAGO:
		_pago = ""
	_desde_o_pago = 0.0


func aparencia() -> int:
	return _aparencia


## Onde fica o rosto desta pessoa em arte/gente.png.
func rosto() -> Rect2:
	return Rect2(_aparencia * 128 + 2, 2, 28, 28)


# --- andar ---

func ir_para(celula: Vector2i) -> void:
	_caminho = _gente.caminho(position, celula)
	_proximo = 0


func chegou() -> bool:
	return _proximo >= _caminho.size()


## Um caminho já pronto, para onde o mapa do bairro não alcança.
func seguir(pontos: PackedVector2Array) -> void:
	_caminho = pontos
	_faixa = Vector2.ZERO
	_proximo = 0


func _andar(delta: float) -> bool:
	if _proximo >= _caminho.size():
		return false
	var alvo := _caminho[_proximo] + _faixa
	var falta := alvo - position
	if absf(falta.x) > absf(falta.y):
		_lado = Jogador.Lado.DIREITA if falta.x > 0 else Jogador.Lado.ESQUERDA
	elif falta != Vector2.ZERO:
		_lado = Jogador.Lado.BAIXO if falta.y > 0 else Jogador.Lado.CIMA
	position = position.move_toward(alvo, _velocidade * _pressa * delta)
	if position == alvo:
		_proximo += 1
	return true


func ir_embora(saida: Vector2i) -> void:
	fase = Fase.INDO_EMBORA
	ir_para(saida)


# --- ordens da polícia ---

## Passa por cada parada e, no fim, chama ao_terminar(esta pessoa).
func mandar(nova: Fase, paradas: Array[Vector2i], pausa: float, ao_terminar: Callable, pressa := 1.0) -> void:
	if cadeira >= 0:
		sair()
	fase = nova
	_paradas = paradas.duplicate()
	_pausa_em_cada = pausa
	_ao_terminar = ao_terminar
	_pressa = pressa
	_pausa = 0.0
	_caminho.clear()


## Vai atrás do jogador. De perto, em linha reta; de longe, pelo caminho do mapa.
func abordar() -> void:
	fase = Fase.ABORDANDO
	_pressa = PERSEGUICAO / _velocidade
	_novo_rumo = 0.0
	_caminho.clear()


func _perseguir(delta: float) -> void:
	var dele := _pizzaria.jogador.position
	if position.distance_to(dele) < 70.0:
		_caminho.clear()
		_olhar_para(dele)
		position = position.move_toward(dele, PERSEGUICAO * delta)
		return
	_novo_rumo -= delta
	if _novo_rumo <= 0.0:
		_novo_rumo = 0.4
		ir_para(Vector2i((dele / Gente.LADO).floor()))
		# O primeiro ponto é onde ele já está
		_proximo = mini(1, _caminho.size())


## Fica onde está, sem mais ordens.
func parar() -> void:
	_paradas.clear()
	_caminho.clear()
	_ao_terminar = Callable()


func _cumprir(delta: float) -> void:
	_pausa -= delta
	if _pausa > 0.0:
		return
	if _paradas:
		ir_para(_paradas.pop_front())
		_pausa = _pausa_em_cada
	elif _ao_terminar.is_valid():
		_ao_terminar.call(self)


# --- cliente ---

func livre() -> bool:
	return fase == Fase.PASSEANDO and descanso <= 0.0 and not conversando


func virar_cliente(no_balcao: int, na_cadeira: int) -> void:
	balcao = no_balcao
	cadeira = na_cadeira
	fase = Fase.INDO_PEDIR
	ir_para(Pizzaria.BALCAO[balcao])


func _esperar(nova: Fase, tempo: float) -> void:
	fase = nova
	paciencia = tempo
	paciencia_total = tempo


func _sentar() -> void:
	position = (Vector2(Pizzaria.CADEIRAS[cadeira][0]) + Vector2(0.5, 0.75)) * 32.0
	_lado = Pizzaria.CADEIRAS[cadeira][2]


## Sai correndo.
func fugir() -> void:
	sair()
	_pressa = 2.2


## Volta para a rua, satisfeito ou não.
func sair() -> void:
	if fase in [Fase.ESPERANDO, Fase.COMENDO]:
		position = (Vector2(Pizzaria.CADEIRAS[cadeira][1]) + Vector2(0.5, 0.5)) * 32.0
	balcao = -1
	cadeira = -1
	pedido = ""
	vontade = ""
	quantos = 1
	preco_combinado = 0
	humor = 0
	conversou = false
	ao_falar = Callable()
	conversa = Callable()
	_pressa = 1.0
	if suspeito:
		ir_embora(_gente.por_onde_some())
		return
	fase = Fase.PASSEANDO
	descanso = DESCANSO
	_pausa = 1.0
	ir_para(_gente.calcada_qualquer())


# --- o que o jogador pode fazer com a pessoa ---

## Policial que dá para tentar subornar agora.
func da_para_subornar() -> bool:
	return policial and sem_conversa <= 0.0 and fase in [Fase.PASSEANDO, Fase.INVESTIGANDO]


## Quem está só passeando topa um dedo de prosa.
func da_para_conversar() -> bool:
	return fase == Fase.PASSEANDO and not policial and not suspeito and sem_conversa <= 0.0


func disponivel() -> bool:
	return da_para_subornar() or da_para_conversar() or fase in [Fase.VISITA, Fase.TRABALHANDO] and ao_falar.is_valid() or fase in [Fase.QUER_PEDIR, Fase.BATIDA] or fase == Fase.ESPERANDO and _da_para_entregar()


func _da_para_entregar() -> bool:
	return Estado.quantos_tem(pedido) >= quantos if Pizzaria.e_especial(pedido) else _pizzaria.jogador.carregando == pedido


func dica() -> String:
	if da_para_subornar():
		return "E: subornar o policial"
	if da_para_conversar():
		return "E: conversar"
	if fase in [Fase.VISITA, Fase.TRABALHANDO]:
		return dica_da_visita
	if fase == Fase.BATIDA:
		return _pizzaria.policia.dica_do_suborno()
	if fase == Fase.QUER_PEDIR:
		return "E: ver o que quer" if suspeito else "E: atender"
	return ("E: entregar o pacote" if quantos == 1 else "E: entregar %d pacotes" % quantos) if Pizzaria.e_especial(pedido) else "E: entregar"


func interagir() -> void:
	if da_para_subornar():
		_pizzaria.policia.quer_subornar.emit(self)
	elif fase in [Fase.VISITA, Fase.TRABALHANDO]:
		ao_falar.call(self)
	elif fase == Fase.BATIDA:
		_pizzaria.policia.subornar()
	elif fase == Fase.QUER_PEDIR or da_para_conversar():
		_pizzaria.quer_conversar.emit(self)
	elif disponivel():
		if Pizzaria.e_especial(pedido):
			_pizzaria.entregar_especial(self)
		else:
			_pizzaria.jogador.carregando = ""
		receber()


## O pedido chegou na mesa, pela mão do dono ou da garçonete: paga e come.
func receber() -> void:
	falar((Falas.RECEBEU_MAL if humor < 0 else Falas.RECEBEU_BEM if humor > 0 and paciencia > paciencia_total / 2.0 else Falas.RECEBEU).pick_random())
	if not Pizzaria.e_especial(pedido):
		estrela(-1 if humor < 0 else 1)
	_pagar()
	_esperar(Fase.COMENDO, TEMPO_COMENDO)


## Depois da conversa: anota o pedido e a pessoa vai para a mesa.
func atender() -> void:
	_pizzaria.anotar(self)
	balcao = -1
	fase = Fase.INDO_SENTAR
	ir_para(Pizzaria.CADEIRAS[cadeira][1])


## O suspeito paga e leva os pacotes ali mesmo.
func receber_no_balcao() -> void:
	pedido = vontade
	_pizzaria.entregar_especial(self)
	_estrela = 0
	_pagar()
	sair()


func _pagar() -> void:
	var estrela_de_antes := _estrela
	mostrar_pagamento(_pizzaria.cobrar(self, paciencia / paciencia_total), Pizzaria.e_especial(pedido))
	_estrela = estrela_de_antes


## O valor sobe em cima da cabeça.
func mostrar_pagamento(valor: int, sujo := false) -> void:
	_estrela = 0
	_pago = "+" + Estado.em_reais(valor)
	_cor_do_pago = Color("#d9a2f2") if sujo else Color("#8fe08a")
	_desde_o_pago = 0.0


# --- desenho ---

func _desenhar_corpo(andando: bool, delta: float) -> void:
	_tempo = _tempo + delta if andando else 0.0
	var passo := int(_tempo * PASSOS_POR_SEGUNDO) % 4
	_sprite.frame_coords = Vector2i(_aparencia * 4 + passo, _lado)
	# Fica na frente do jogador quando está mais para baixo na tela
	var dele := _pizzaria.jogador.position
	z_index = 1 if position.y > dele.y and position.distance_squared_to(dele) < 2500.0 else 0
	_balao.queue_redraw()


func _desenhar_frase() -> void:
	var largura := ThemeDB.fallback_font.get_string_size(_frase, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 14.0
	var caixa := Rect2(roundf(-largura / 2.0), -68, largura, 22)
	_balao.draw_colored_polygon(PackedVector2Array([Vector2(-5, -47), Vector2(5, -47), Vector2(0, -40)]), Color("#14151b"))
	_balao.draw_rect(caixa.grow(1.5), Color("#14151b"))
	_balao.draw_rect(caixa, Color("#f4f1e6"))
	_balao.draw_string(ThemeDB.fallback_font, caixa.position + Vector2(7, 16), _frase, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#241a1c"))


func _desenhar_balao() -> void:
	if carregando:
		var qual: int = Pizzaria.QUADRO_CRUA if carregando == "crua" else Pizzaria.CARDAPIO[carregando].quadro
		_balao.draw_texture_rect_region(pizzas, Rect2(-13, -21, 26, 26), Rect2(qual * 32, 0, 32, 32))
	if _desde_o_pago < TEMPO_DO_PAGO:
		var onde := Vector2(-60, -82 - _desde_o_pago * 14.0)
		var forca := clampf((TEMPO_DO_PAGO - _desde_o_pago) * 2.0, 0.0, 1.0)
		_balao.draw_string_outline(ThemeDB.fallback_font, onde, _pago, HORIZONTAL_ALIGNMENT_CENTER, 120, 16, 5, Color(Color("#14151b"), forca))
		_balao.draw_string(ThemeDB.fallback_font, onde, _pago, HORIZONTAL_ALIGNMENT_CENTER, 120, 16, Color(_cor_do_pago, forca))
		if _estrela:
			var ao_lado := ThemeDB.fallback_font.get_string_size(_pago, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x / 2.0 + 13.0 if _pago else 0.0
			var centro := onde + Vector2(60.0 + ao_lado, -6.0)
			BarraPopularidade.desenhar_estrela(_balao, centro, 8.0, 1.0, Color(BarraPopularidade.COR_CHEIA if _estrela > 0 else BarraPopularidade.COR_CAIU, forca))
	else:
		_estrela = 0
	if _resta_da_frase > 0.0 and not conversando:
		_desenhar_frase()
		return
	if fase in [Fase.INVESTIGANDO, Fase.BATIDA, Fase.ABORDANDO, Fase.VISITA]:
		var sinal := "?" if fase == Fase.INVESTIGANDO else "!"
		_balao.draw_string_outline(ThemeDB.fallback_font, Vector2(-15, -44), sinal, HORIZONTAL_ALIGNMENT_CENTER, 30, 24, 6, Color("#14151b"))
		_balao.draw_string(ThemeDB.fallback_font, Vector2(-15, -44), sinal, HORIZONTAL_ALIGNMENT_CENTER, 30, 24, Color("#ff6a55") if fase in [Fase.BATIDA, Fase.ABORDANDO] else Color("#dba8ea") if fase == Fase.VISITA else Color("#ffd35a"))
		return
	if fase not in [Fase.QUER_PEDIR, Fase.ESPERANDO, Fase.COMENDO]:
		return
	var caixa := Rect2(-15, -72, 30, 28)
	_balao.draw_colored_polygon(PackedVector2Array([Vector2(-5, -45), Vector2(5, -45), Vector2(0, -39)]), Color("#14151b"))
	_balao.draw_rect(caixa.grow(1.5), Color("#14151b"))
	_balao.draw_rect(caixa, Color("#f4f1e6"))
	if fase == Fase.QUER_PEDIR:
		_balao.draw_string(ThemeDB.fallback_font, Vector2(-15, -52), "$" if suspeito else "!", HORIZONTAL_ALIGNMENT_CENTER, 30, 20, Color("#7a3fa0") if suspeito else Color("#c9372c"))
	elif Pizzaria.e_especial(pedido):
		_balao.draw_texture_rect_region(itens, Rect2(-11, -72, 22, 22), Itens.regiao(pedido))
	else:
		var quadro: int = Pizzaria.CARDAPIO[pedido].quadro
		_balao.draw_texture_rect_region(pizzas, Rect2(-12, -73, 24, 24), Rect2(quadro * 32, 0, 32, 32))
	var resta := clampf(paciencia / paciencia_total, 0.0, 1.0)
	var cor := Color("#5cba5a") if fase == Fase.COMENDO or resta > 0.5 else Color("#f0b93c") if resta > 0.25 else Color("#e2473a")
	_balao.draw_rect(Rect2(-13, -48, 26, 3), Color("#b9b3a6"))
	_balao.draw_rect(Rect2(-13, -48, 26 * resta, 3), cor)
	if fase == Fase.ESPERANDO and _da_para_entregar():
		# Seta verde: é para este que ele leva o que tem na mão
		var y := -80.0 - absf(sin(Time.get_ticks_msec() / 220.0)) * 6.0
		for s: Array in [[2.5, Color("#14151b")], [0.0, Color("#6fe06a")]]:
			var g: float = s[0]
			_balao.draw_rect(Rect2(-4 - g, y - 15 - g, 8 + g * 2, 10 + g), s[1])
			_balao.draw_colored_polygon(PackedVector2Array([Vector2(-10 - g * 1.6, y - 6 - g * 0.6), Vector2(10 + g * 1.6, y - 6 - g * 0.6), Vector2(0, y + 4 + g * 1.5)]), s[1])
