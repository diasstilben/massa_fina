extends Node2D
## O bairro inteiro: pizzaria, delegacia, casa do personagem, praça e ruas.
## Esconde o quarto dos fundos da pizzaria enquanto a porta está fechada
## e o jogador está do lado de fora.

## Área de cada lugar, em quadros do mapa, e a cor do marcador no minimapa.
const LUGARES := {
	"Pizzaria": [Rect2i(12, 9, 13, 11), Color("#ff5a48")],
	"Delegacia": [Rect2i(45, 7, 19, 13), Color("#4f9bff")],
	"Casa": [Rect2i(13, 31, 13, 12), Color("#6fdc7a")],
	"Praça": [Rect2i(41, 29, 15, 14), Color("#ffd35a")],
}

## O que ele veste ao entrar. Na rua, continua com a última roupa.
const ROUPA_DO_LUGAR := {"Casa": "casa", "Pizzaria": "pizzaria", "Bunker": "bunker"}

@onready var _jogador: Jogador = $Jogador
@onready var _porta_dos_fundos: Porta = $Portas/PortaDosFundos
@onready var _area_fundos: Area2D = $AreaDosFundos
@onready var _cobertura: ColorRect = $Cobertura
@onready var _minimapa: Minimapa = $Tela/Minimapa
@onready var _tela_geladeira: TelaGeladeira = $Tela/TelaGeladeira
@onready var _tela_bau: TelaBau = $Tela/TelaBau
@onready var _celular: Celular = $Tela/Celular
@onready var _metas: Metas = $Metas
@onready var _bunker: Bunker = $Bunker
@onready var _camera: Camera2D = $Jogador/Camera2D
@onready var _limites_da_camera := [_camera.limit_left, _camera.limit_top, _camera.limit_right, _camera.limit_bottom]

var _jogador_nos_fundos := false
var _ultimo_lugar_fora := Vector2.ZERO


func _ready() -> void:
	_porta_dos_fundos.mudou.connect(func(_aberta: bool) -> void: _atualizar_cobertura())
	_area_fundos.body_entered.connect(_ao_mudar_de_sala.bind(true))
	_area_fundos.body_exited.connect(_ao_mudar_de_sala.bind(false))
	_minimapa.preparar($Chao, $ParedesEMoveis, _jogador, LUGARES)
	for menu: Menu in [_tela_geladeira, _tela_bau, _celular, $Tela/TelaPlantar, $Tela/TelaLavar, $Tela/TelaSuborno, $Tela/TelaFlagrante]:
		menu.preparar(_jogador)
	for bau: Bau in [$Bau, $Bancada, $Bunker/Estante, $Bunker/BauDeSementes]:
		bau.abriu.connect(_tela_bau.abrir)
	_bunker.quer_plantar.connect($Tela/TelaPlantar.abrir)
	_bunker.lavadora().abriu.connect($Tela/TelaLavar.abrir)
	_celular.chegou_mensagem.connect($Tela/Avisos.mensagem)
	for veiculo: Veiculo in $Veiculos.get_children():
		veiculo.subiram.connect(_jogador.montar)
	for geladeira: Geladeira in $Geladeiras.get_children():
		geladeira.abriu.connect(_tela_geladeira.abrir)
	$Pizzaria.preparar(_jogador, $Gente, $Portas/PortaDaPizzaria, _porta_dos_fundos)
	_bunker.jogador = _jogador
	_bunker.avisou.connect($Tela/Avisos.avisar)
	$Alcapao.usada.connect(trocar_de_andar)
	$Bunker/Escada.usada.connect(trocar_de_andar)
	$Tela/PainelAndar.bunker = _bunker
	$Tela/PainelAndar.forno = $Forno
	$Tela/PainelAndar.pizzaria = $Pizzaria
	$Policia.preparar($Gente, $Pizzaria, _porta_dos_fundos)
	$Pizzaria.policia = $Policia
	$Tela/TelaSuborno.policia = $Policia
	$Policia.quer_subornar.connect($Tela/TelaSuborno.abrir)
	$Policia.flagrante.connect(_ao_ser_pego)
	$Tela/TelaFlagrante.recomecar.connect(_recomecar)
	$Pizzaria.avisou.connect($Tela/Avisos.avisar)
	$Gente.preparar($Chao, $ParedesEMoveis, $Pizzaria)
	_metas.pizzaria = $Pizzaria
	_metas.forno = $Forno
	_metas.bunker = _bunker
	_metas.fundos = _porta_dos_fundos
	_metas.avisou.connect($Tela/Avisos.avisar)
	$Tela/BarraDicas.metas = _metas
	_celular.metas = _metas
	Estado.melhorou.connect(_ao_melhorar)
	_ao_melhorar("varanda")
	_atualizar_cobertura()


## A obra da varanda muda o mapa na hora.
func _ao_melhorar(obra: String) -> void:
	if obra != "varanda" or Obras.nivel(obra) == 0:
		return
	$Varanda.montar(Obras.nivel(obra), $Chao, $ParedesEMoveis, [$Bordas, $Marcas, $Sombras] as Array[TileMapLayer], $Gente)
	_minimapa.preparar($Chao, $ParedesEMoveis, _jogador, LUGARES)
	if $Varanda.area().has_point(_jogador.position):
		_jogador.position = Vector2(28.5, 20.8) * 32.0


## Cuida da roupa de cada lugar. E veículo não entra: ele desce na porta e o veículo
## fica do lado de fora.
func _physics_process(_delta: float) -> void:
	var lugar := lugar_em(_jogador.position)
	if ROUPA_DO_LUGAR.has(lugar):
		_jogador.vestir(ROUPA_DO_LUGAR[lugar])
	if _jogador.veiculo == null:
		return
	if lugar in ["Rua", "Praça"]:
		_ultimo_lugar_fora = _jogador.position
	else:
		_jogador.descer(_ultimo_lugar_fora)


## Desce para o bunker ou sobe para a sala dos fundos.
func trocar_de_andar(desce: bool) -> void:
	_jogador.position = _bunker.position + Bunker.CHEGADA if desce else $Alcapao.position
	$Ambiente.no_bunker = desce
	# Lá embaixo a câmera não pode ficar presa na beira do bairro
	const LONGE := 10000000
	var limites: Array = [-LONGE, -LONGE, LONGE, LONGE] if desce else _limites_da_camera
	_camera.limit_left = limites[0]
	_camera.limit_top = limites[1]
	_camera.limit_right = limites[2]
	_camera.limit_bottom = limites[3]
	_camera.reset_smoothing()
	var escuro: ColorRect = $Tela/Escuro
	escuro.color.a = 1.0
	create_tween().tween_property(escuro, "color:a", 0.0, 0.35)


func _ao_ser_pego() -> void:
	for menu: Menu in [_tela_geladeira, _tela_bau, _celular, $Tela/TelaPlantar, $Tela/TelaLavar, $Tela/TelaSuborno]:
		menu.fechar()
	$Tela/TelaFlagrante.mostrar_fim($Pizzaria.atendidos)


func _recomecar() -> void:
	Estado.recomecar()
	Relogio.minutos = Relogio.INICIO
	# Só depois que a tecla apertada terminar de ser tratada
	get_tree().reload_current_scene.call_deferred()


## Nome do lugar em uma posição do mapa.
func lugar_em(posicao: Vector2) -> String:
	if Bunker.fica_em(posicao):
		return "Bunker"
	return Minimapa.nome_do_lugar(LUGARES, $Chao.local_to_map(posicao))


func _ao_mudar_de_sala(corpo: Node2D, entrou: bool) -> void:
	if corpo == _jogador:
		_jogador_nos_fundos = entrou
		_atualizar_cobertura()


func _atualizar_cobertura() -> void:
	_cobertura.visible = not _porta_dos_fundos.aberta and not _jogador_nos_fundos
