extends Node2D
## A pizzaria. Esconde o quarto dos fundos enquanto a porta está fechada
## e o jogador está do lado de fora.

@onready var _jogador: Jogador = $Jogador
@onready var _porta: Porta = $PortaDosFundos
@onready var _area_fundos: Area2D = $AreaDosFundos
@onready var _cobertura: ColorRect = $Cobertura
@onready var _dica: Label = $Tela/Dica

var _jogador_nos_fundos := false


func _ready() -> void:
	_porta.mudou.connect(func(_aberta: bool) -> void: _atualizar_cobertura())
	_area_fundos.body_entered.connect(_ao_mudar_de_sala.bind(true))
	_area_fundos.body_exited.connect(_ao_mudar_de_sala.bind(false))
	_jogador.dica_mudou.connect(_mostrar_dica)
	_mostrar_dica("")
	_atualizar_cobertura()


func _ao_mudar_de_sala(corpo: Node2D, entrou: bool) -> void:
	if corpo == _jogador:
		_jogador_nos_fundos = entrou
		_atualizar_cobertura()


func _atualizar_cobertura() -> void:
	_cobertura.visible = not _porta.aberta and not _jogador_nos_fundos


func _mostrar_dica(texto: String) -> void:
	_dica.text = texto
	_dica.visible = texto != ""
