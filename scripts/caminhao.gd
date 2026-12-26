class_name Caminhao
extends Node2D
## O caminhão do Feirão. O que se compra pelo celular não aparece na hora: ele encosta na
## frente da pizzaria, e o jogador vai lá buscar. Quem tem pressa compra no mercadinho. O que
## está para chegar fica em Estado.compras.

## Mesmos dados de Avisos.avisar().
signal avisou(texto: String, tempo: float, icone: String, tom: String)
signal mandou_mensagem(de: String, texto: String)

const LUGAR := Vector2(25.0, 24.0) * 32.0
const LARGURA := 124.0
## Minutos do jogo entre a compra e a chegada, e o horário em que ele roda.
const DEMORA := 60.0
const DAS := 7.0
const ATE := 22.0
## Se ninguém buscar, ele espera isto e volta no outro dia, a esta hora.
const ESPERA := 180.0
const VOLTA_AS := 8.0
const RUA := [-3.0, 79.0] # de onde vem e para onde vai, em quadros
const VIAGEM := 4.0

var gente: Gente
var _parou := false
var _chegou_em := 0.0

@onready var _uso: Area2D = $AreaDeUso
@onready var _bloco: CollisionShape2D = $Corpo/CollisionShape2D


func _ready() -> void:
	_sumir()


## Quando chega o que for comprado agora.
static func previsao() -> float:
	var quando := Relogio.minutos + DEMORA
	var hora := fposmod(quando, Relogio.MINUTOS_DO_DIA) / 60.0
	if hora >= ATE:
		return quando + (24.0 - hora + DAS) * 60.0
	return quando + (DAS - hora) * 60.0 if hora < DAS else quando


static func esperando() -> Array[Dictionary]:
	return Estado.compras_prontas("feirao")


func encostado() -> bool:
	return _parou


## Para o mapa. INF se não está na rua.
func onde() -> Vector2:
	return position if _parou else Vector2.INF


func _process(_delta: float) -> void:
	if gente == null:
		return
	if not visible:
		if esperando():
			_chegar()
	elif _parou and esperando().is_empty():
		_partir()
	elif _parou and Relogio.minutos >= _chegou_em + ESPERA:
		_ninguem_veio()
	z_index = 1 if gente.jogador_em().y < position.y - 8.0 else 0


func _chegar() -> void:
	position = Vector2(RUA[1] * 32.0, LUGAR.y)
	show()
	var anda := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	anda.tween_property(self, "position", LUGAR, VIAGEM)
	anda.tween_callback(_encostar)
	avisou.emit("O caminhão do Feirão chegou!\nBusque na frente da pizzaria.", 5.0, "caixa_pizza", "bom")


func _encostar() -> void:
	_parou = true
	_chegou_em = Relogio.minutos
	_uso.monitorable = true
	_bloco.disabled = false
	# Quem estava bem ali vai para a frente
	if Rect2(position - Vector2(LARGURA / 2.0 + 10.0, 24), Vector2(LARGURA + 20.0, 36)).has_point(gente.jogador_em()):
		gente.empurrar_jogador(position + Vector2(0, 26))
	Som.tocar_perto("porta_fecha", global_position)


func _partir() -> void:
	_parou = false
	_uso.monitorable = false
	_bloco.set_deferred("disabled", true)
	Som.tocar_perto("porta_fecha", global_position)
	var anda := create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	anda.tween_property(self, "position:x", RUA[0] * 32.0, VIAGEM)
	anda.tween_callback(_sumir)


func _sumir() -> void:
	hide()
	_uso.monitorable = false
	_bloco.set_deferred("disabled", true)


## Nada se perde: ele leva de volta e tenta amanhã.
func _ninguem_veio() -> void:
	for compra in esperando():
		compra.quando = (Relogio.dia() * 24.0 + VOLTA_AS) * 60.0
	mandou_mensagem.emit("Feirão", "Passamos aí e ninguém buscou. O caminhão volta amanhã às 8h.")
	_partir()


func dica() -> String:
	var quantos: int = esperando().reduce(func(soma: int, c: Dictionary) -> int: return soma + c.quantos, 0)
	return "E: pegar as compras (%d)" % quantos


## Ingrediente vai direto para a despensa, e o resto, para a mochila. O que não couber fica no
## caminhão.
func interagir() -> void:
	if not _parou:
		return
	var pegou := Estado.receber_compras("feirao")
	if pegou.is_empty():
		Som.tocar("errado")
		avisou.emit("Não cabe mais nada!\nEsvazie a mochila ou a despensa.", 4.0, "caixa_pizza", "ruim")
		return
	Som.tocar("embalar")
	var sobrou := not esperando().is_empty()
	avisou.emit("Pegou %s%s" % [Estado.lista_de_compras(pegou), "\nO resto não coube." if sobrou else "!"], 4.0, pegou.keys()[0], "bom")
