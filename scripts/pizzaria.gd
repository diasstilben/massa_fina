class_name Pizzaria
extends Node2D
## O atendimento: abre e fecha, chama clientes, guarda os pedidos e cobra.
## Também cuida do que levanta suspeita lá dentro.

signal avisou(texto: String, tempo: float)

const CARDAPIO := {
	"mucarela": {"quadro": 0, "nome": "muçarela", "preco": 35_00},
	"calabresa": {"quadro": 1, "nome": "calabresa", "preco": 38_00},
	"portuguesa": {"quadro": 2, "nome": "portuguesa", "preco": 42_00},
	"frango": {"quadro": 3, "nome": "frango com catupiry", "preco": 45_00},
}
const QUADRO_QUEIMADA := 4

## Onde o cliente para na frente do balcão, em quadros do mapa.
const BALCAO: Array[Vector2i] = [Vector2i(18, 15), Vector2i(17, 15), Vector2i(20, 15)]
## A cadeira, por onde se chega nela e para que lado fica a mesa.
const CADEIRAS := [
	[Vector2i(14, 17), Vector2i(14, 16), Jogador.Lado.DIREITA], [Vector2i(16, 17), Vector2i(16, 16), Jogador.Lado.ESQUERDA],
	[Vector2i(19, 17), Vector2i(19, 16), Jogador.Lado.DIREITA], [Vector2i(21, 17), Vector2i(21, 16), Jogador.Lado.ESQUERDA],
]
const SALAO := Rect2i(13, 15, 11, 4)
const ALCANCE_DO_POLICIAL := 100.0

# Suspeita, por segundo
const POLICIAL_VE_OS_FUNDOS := 8.0
const CLIENTE_VE_OS_FUNDOS := 1.0
const POLICIAL_PERTO_DE_ILEGAL := 3.0
const ESQUECIMENTO := 0.1
# Suspeita, de uma vez
const CLIENTE_IRRITADO := 2.0
const POLICIAL_SATISFEITO := -5.0

var aberta := false
## Sabores anotados que ainda não foram para o forno, em ordem.
var pedidos: Array[String] = []
var jogador: Jogador
var porta_da_frente: Porta
var atendidos := 0

var _gente: Gente
var _porta_dos_fundos: Porta
var _proximo_cliente := 0.0
var _gorjetas := {}
var _abri_sozinha := false
var _silencio := 0.0


func preparar(dono: Jogador, gente: Gente, frente: Porta, fundos: Porta) -> void:
	jogador = dono
	_gente = gente
	porta_da_frente = frente
	_porta_dos_fundos = fundos


func alternar() -> void:
	aberta = not aberta
	_proximo_cliente = 2.0
	avisou.emit("Pizzaria aberta!" if aberta else "Pizzaria fechada. Falta servir quem já entrou." if clientes() else "Pizzaria fechada.", 3.0)
	queue_redraw()


func clientes() -> Array[Pessoa]:
	return _gente.pessoas().filter(func(p: Pessoa) -> bool: return p.cadeira >= 0)


func _physics_process(delta: float) -> void:
	if _gente == null:
		return
	_proximo_cliente -= delta
	if aberta and _proximo_cliente <= 0.0:
		# De noite o movimento é maior
		var noite := Relogio.hora() >= 18.0
		_proximo_cliente = randf_range(8.0, 14.0) if noite else randf_range(14.0, 24.0)
		chamar_cliente()
	_cuidar_da_porta()
	_vigiar(delta)


## Reserva um lugar no balcão e uma cadeira. Devolve quem vem, ou null.
func chamar_cliente() -> Pessoa:
	var atuais := clientes()
	var no_balcao := range(BALCAO.size()).filter(func(i: int) -> bool: return not atuais.any(func(p: Pessoa) -> bool: return p.balcao == i))
	var cadeiras := range(CADEIRAS.size()).filter(func(i: int) -> bool: return not atuais.any(func(p: Pessoa) -> bool: return p.cadeira == i))
	var quem := _gente.quem_quer_pizza()
	if quem == null or no_balcao.is_empty() or cadeiras.is_empty():
		return null
	quem.virar_cliente(no_balcao[0], cadeiras.pick_random())
	return quem


func anotar(cliente: Pessoa) -> void:
	cliente.pedido = CARDAPIO.keys().pick_random()
	pedidos.append(cliente.pedido)
	avisou.emit("Uma de %s!" % CARDAPIO[cliente.pedido].nome, 3.0)


func anotar_gorjeta(cliente: Pessoa, rapidez: float) -> void:
	_gorjetas[cliente] = 0.1 if rapidez > 0.5 else 0.0


## O cliente terminou de comer: paga e vai embora.
func receber(cliente: Pessoa) -> void:
	var preco: int = CARDAPIO[cliente.pedido].preco
	var gorjeta := roundi(preco * _gorjetas.get(cliente, 0.0))
	_gorjetas.erase(cliente)
	Estado.ganhar(preco + gorjeta)
	atendidos += 1
	if cliente.policial:
		Estado.suspeitar(POLICIAL_SATISFEITO)
	avisou.emit("+%s%s" % [Estado.em_reais(preco + gorjeta), " com gorjeta" if gorjeta else ""], 3.0)
	cliente.sair()


## Cansou de esperar.
func perder_cliente(cliente: Pessoa) -> void:
	pedidos.erase(cliente.pedido)
	Estado.suspeitar(CLIENTE_IRRITADO)
	avisou.emit("Um cliente cansou de esperar!", 3.0)
	cliente.sair()


## Alguém na mesa ainda espera esse sabor?
func alguem_espera(sabor: String) -> bool:
	return clientes().any(func(p: Pessoa) -> bool: return p.pedido == sabor and p.fase in [Pessoa.Fase.INDO_SENTAR, Pessoa.Fase.ESPERANDO])


## Cliente abre a porta para passar e fecha depois. Se foi o jogador que abriu, fica.
func _cuidar_da_porta() -> void:
	var perto := _gente.pessoas().any(func(p: Pessoa) -> bool:
		return (p.cadeira >= 0 or p.descanso > 0.0) and p.position.distance_squared_to(porta_da_frente.position) < 2000.0)
	if perto and not porta_da_frente.aberta:
		porta_da_frente.interagir()
		_abri_sozinha = true
	elif not perto and _abri_sozinha:
		if porta_da_frente.aberta:
			porta_da_frente.interagir()
		_abri_sozinha = porta_da_frente.aberta


func _vigiar(delta: float) -> void:
	var sobe := 0.0
	var motivo := ""
	var com_ilegal := Estado.carrega_ilegal()
	for p in _gente.pessoas():
		if _porta_dos_fundos.aberta and SALAO.has_point(Vector2i(p.position / 32.0)):
			sobe += POLICIAL_VE_OS_FUNDOS if p.policial else CLIENTE_VE_OS_FUNDOS
			motivo = "O policial está vendo os fundos!" if p.policial else motivo if motivo else "Tem cliente olhando para os fundos!"
		if p.policial and com_ilegal and p.position.distance_to(jogador.position) < ALCANCE_DO_POLICIAL:
			sobe += POLICIAL_PERTO_DE_ILEGAL
			motivo = motivo if motivo else "Policial perto, e você com coisa ilegal!"
	Estado.suspeitar((sobe if sobe > 0.0 else -ESQUECIMENTO) * delta)
	_silencio -= delta
	if motivo and _silencio <= 0.0:
		_silencio = 5.0
		avisou.emit(motivo, 3.0)


## A plaquinha na fachada.
func _draw() -> void:
	var placa := Rect2(21 * 32 + 6, 19 * 32 + 8, 52, 15)
	draw_rect(placa.grow(1.5), Color("#14151b"))
	draw_rect(placa, Color("#2f8f4a") if aberta else Color("#a8322a"))
	draw_string(ThemeDB.fallback_font, placa.position + Vector2(0, 11), "ABERTO" if aberta else "FECHADO", HORIZONTAL_ALIGNMENT_CENTER, placa.size.x, 10, Color("#f4f1e6"))
