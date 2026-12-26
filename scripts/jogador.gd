class_name Jogador
extends CharacterBody2D
## O dono da pizzaria: anda, vira para o lado certo e interage com o que está perto.

@export var velocidade := 180.0
@export var passos_por_segundo := 8.0

## Alcance de cada luz. A lanterna de verdade vai bem mais longe.
const LUZ_DO_CELULAR := 1.6
const LUZ_DA_LANTERNA := 3.6
## Quanto ele anda a menos com sono.
const CAMBALEANDO := 0.75

# Linhas da folha de sprites (arte/jogador.png)
enum Lado { BAIXO, CIMA, ESQUERDA, DIREITA }

## A folha de cada roupa: casa, pizzaria e bunker.
@export var roupas: Dictionary[String, Texture2D] = {}
## Ele pedalando, com a roupa de casa e com a da pizzaria.
@export var pedalando: Dictionary[String, Texture2D] = {}

var roupa := "casa"
## Verdadeiro com um menu aberto: ele fica parado e não usa mais nada.
var ocupado := false
## A bicicleta em que ele está montado, ou null.
var bicicleta: Bicicleta = null
## Sabor da pizza pronta que ele leva na mão, ou vazio.
var carregando := "":
	set(sabor):
		carregando = sabor
		_mostrar_na_mao()
## Sabor da pizza crua que ele pegou na geladeira para assar, ou vazio.
var ingredientes := "":
	set(sabor):
		ingredientes = sabor
		_mostrar_na_mao()

var _lado := Lado.BAIXO
var _tempo_andando := 0.0
## Segundos que ainda fica sem poder andar nem mexer em nada.
var _parado := 0.0

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _na_bicicleta: Sprite2D = $NaBicicleta
@onready var _alcance: Area2D = $Alcance
@onready var _dica: Label = $Dica
@onready var _lanterna: PointLight2D = $Lanterna
@onready var _na_mao: Sprite2D = $NaMao


func _ready() -> void:
	_sprite.texture = roupas[roupa]
	Estado.usou.connect(func(item: String) -> void:
		if item == "lanterna":
			alternar_lanterna(LUZ_DA_LANTERNA))


func _physics_process(delta: float) -> void:
	# get_vector já corrige a velocidade na diagonal
	var direcao := Input.get_vector("andar_esquerda", "andar_direita", "andar_cima", "andar_baixo")
	_parado -= delta
	if ocupado or parado():
		direcao = Vector2.ZERO
	velocity = direcao * _quanto_anda()
	move_and_slide()
	if bicicleta:
		bicicleta.position = position
	_animar(direcao, delta)
	_atualizar_dica()


func _quanto_anda() -> float:
	if bicicleta:
		return Bicicleta.VELOCIDADE
	return velocidade * (CAMBALEANDO if Estado.com_sono() else Banheiro.LEVEZA if Banheiro.aliviado() else 1.0)


## Fica sem andar por este tempo: no banheiro, ou quando a polícia manda parar.
func parar(segundos: float) -> void:
	_parado = maxf(_parado, segundos)


func parado() -> bool:
	return _parado > 0.0


func olhar_para_cima() -> void:
	_lado = Lado.CIMA


func _unhandled_input(event: InputEvent) -> void:
	if not ocupado and not parado() and event.is_action_pressed("interagir"):
		var alvo := _alvo_mais_perto()
		if bicicleta and not (alvo and _da_para_usar_montado(alvo)):
			descer(position)
		elif alvo:
			alvo.interagir()


## Troca de roupa, com um clarão rápido.
func vestir(qual: String) -> void:
	if qual == roupa:
		return
	roupa = qual
	_sprite.texture = roupas[roupa]
	Som.tocar("roupa")
	_sprite.modulate = Color(3, 3, 3)
	create_tween().tween_property(_sprite, "modulate", Color.WHITE, 0.35)


# --- a bicicleta ---

func montar(qual: Bicicleta) -> void:
	bicicleta = qual
	bicicleta.guardar()
	position = bicicleta.position
	_na_bicicleta.texture = pedalando["casa" if roupa == "casa" else "pizzaria"]
	_trocar_desenho()
	Som.tocar("sininho")


## Quem espera uma entrega recebe sem ele precisar descer.
static func _da_para_usar_montado(alvo: Node2D) -> bool:
	return alvo is Carga or alvo is Pessoa and alvo.fase == Pessoa.Fase.VISITA and alvo.ao_falar.is_valid()


func descer(onde: Vector2) -> void:
	if bicicleta:
		bicicleta.largar(onde)
		position = onde
		bicicleta = null
		_trocar_desenho()
		Defeitos.usar("bicicleta")


func _trocar_desenho() -> void:
	_sprite.visible = bicicleta == null
	_na_bicicleta.visible = bicicleta != null


func maos_livres() -> bool:
	return carregando == "" and ingredientes == ""


func _mostrar_na_mao() -> void:
	_na_mao.visible = not maos_livres()
	if carregando:
		_na_mao.frame = Pizzaria.CARDAPIO[carregando].quadro
	elif ingredientes:
		_na_mao.frame = Pizzaria.QUADRO_CRUA


## Acende com esse alcance, ou apaga se já estava acesa assim.
func alternar_lanterna(alcance: float) -> void:
	_lanterna.visible = not _lanterna.visible or not is_equal_approx(_lanterna.texture_scale, alcance)
	_lanterna.texture_scale = alcance
	Som.tocar("clique")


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
	# Os quadros 1 e 3 são os de pé no chão
	if bicicleta == null and passo != _sprite.frame_coords.x and passo % 2 == 1:
		Som.tocar("passo")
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
		# Atender uma pessoa vem antes de mexer nas coisas em volta. Subornar, não, e
		# bater papo com quem passa fica por último
		if alvo is Pessoa and (alvo.da_para_conversar() or alvo.fase == Pessoa.Fase.TRABALHANDO):
			distancia = distancia * 4.0 + 400.0
		elif alvo is Pessoa and not alvo.da_para_subornar():
			distancia *= 0.1
		# A despensa fica do lado da geladeira
		elif alvo is Geladeira and (alvo.tem_pizza_para_montar() or alvo.recebe_crua() and alvo.pizzaria.forno_livre() == null):
			distancia *= 0.5
		if distancia < menor:
			menor = distancia
			escolhido = alvo
	return escolhido


func _atualizar_dica() -> void:
	var alvo := _alvo_mais_perto()
	_dica.visible = alvo != null and not ocupado and not parado() and (bicicleta == null or _da_para_usar_montado(alvo))
	if alvo and _dica.text != alvo.dica():
		_dica.text = alvo.dica()
		# Encolhe a etiqueta para o texto novo e a centraliza em cima da cabeça
		_dica.reset_size()
		_dica.position.x = roundf(-_dica.size.x / 2.0)
