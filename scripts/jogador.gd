class_name Jogador
extends CharacterBody2D
## O dono da pizzaria: anda, vira para o lado certo e interage com o que está perto.

@export var velocidade := 180.0
@export var velocidade_na_bicicleta := 320.0
@export var passos_por_segundo := 8.0

## Alcance de cada luz. A lanterna de verdade vai bem mais longe.
const LUZ_DO_CELULAR := 1.6
const LUZ_DA_LANTERNA := 3.6

# Linhas da folha de sprites (arte/jogador.png)
enum Lado { BAIXO, CIMA, ESQUERDA, DIREITA }

## Verdadeiro com um menu aberto: ele fica parado e não usa mais nada.
var ocupado := false
## A bicicleta em que ele está montado, ou null.
var bicicleta: Bicicleta = null
## Sabor da pizza pronta que ele leva na mão, ou vazio.
var carregando := "":
	set(sabor):
		carregando = sabor
		_na_mao.visible = sabor != ""
		if sabor:
			_na_mao.frame = Pizzaria.CARDAPIO[sabor].quadro

var _lado := Lado.BAIXO
var _tempo_andando := 0.0

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _alcance: Area2D = $Alcance
@onready var _dica: Label = $Dica
@onready var _na_bicicleta: Sprite2D = $NaBicicleta
@onready var _lanterna: PointLight2D = $Lanterna
@onready var _na_mao: Sprite2D = $NaMao


func _ready() -> void:
	Estado.usou.connect(func(item: String) -> void:
		if item == "lanterna":
			alternar_lanterna(LUZ_DA_LANTERNA))


func _physics_process(delta: float) -> void:
	# get_vector já corrige a velocidade na diagonal
	var direcao := Input.get_vector("andar_esquerda", "andar_direita", "andar_cima", "andar_baixo")
	if ocupado:
		direcao = Vector2.ZERO
	velocity = direcao * (velocidade_na_bicicleta if bicicleta else velocidade)
	move_and_slide()
	_animar(direcao, delta)
	_atualizar_dica()


func _unhandled_input(event: InputEvent) -> void:
	if not ocupado and event.is_action_pressed("interagir"):
		var alvo := _alvo_mais_perto()
		if bicicleta:
			descer(position)
		elif alvo:
			alvo.interagir()


func montar(qual: Bicicleta) -> void:
	bicicleta = qual
	bicicleta.guardar()
	_trocar_desenho()


func descer(onde: Vector2) -> void:
	bicicleta.largar(onde)
	bicicleta = null
	_trocar_desenho()


func _trocar_desenho() -> void:
	_sprite.visible = bicicleta == null
	_na_bicicleta.visible = bicicleta != null


## Acende com esse alcance, ou apaga se já estava acesa assim.
func alternar_lanterna(alcance: float) -> void:
	_lanterna.visible = not _lanterna.visible or not is_equal_approx(_lanterna.texture_scale, alcance)
	_lanterna.texture_scale = alcance


func lanterna_acesa() -> bool:
	return _lanterna.visible


func _animar(direcao: Vector2, delta: float) -> void:
	if direcao == Vector2.ZERO:
		_tempo_andando = 0.0
	else:
		_tempo_andando += delta
		if absf(direcao.x) > absf(direcao.y):
			_lado = Lado.DIREITA if direcao.x > 0 else Lado.ESQUERDA
		else:
			_lado = Lado.BAIXO if direcao.y > 0 else Lado.CIMA
	var passo := int(_tempo_andando * passos_por_segundo) % _sprite.hframes
	_sprite.frame_coords = Vector2i(passo, _lado)
	_na_bicicleta.frame_coords = Vector2i(passo, _lado)


## Tudo que dá para usar tem uma Area2D cujo pai possui interagir() e dica().
## Se também tiver disponivel(), só conta quando ele responde que sim.
func _alvo_mais_perto() -> Node2D:
	var escolhido: Node2D = null
	var menor := INF
	for area in _alcance.get_overlapping_areas():
		var alvo := area.get_parent() as Node2D
		if alvo == null or not alvo.has_method("interagir"):
			continue
		if alvo.has_method("disponivel") and not alvo.disponivel():
			continue
		var distancia := global_position.distance_squared_to(alvo.global_position)
		# Atender uma pessoa vem antes de mexer nas coisas em volta
		if alvo is Pessoa:
			distancia *= 0.1
		if distancia < menor:
			menor = distancia
			escolhido = alvo
	return escolhido


func _atualizar_dica() -> void:
	var alvo := _alvo_mais_perto()
	_dica.visible = alvo != null and not ocupado and bicicleta == null
	if alvo and _dica.text != alvo.dica():
		_dica.text = alvo.dica()
		# Encolhe a etiqueta para o texto novo e a centraliza em cima da cabeça
		_dica.reset_size()
		_dica.position.x = roundf(-_dica.size.x / 2.0)
