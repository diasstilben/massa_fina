class_name Carga
extends Node2D
## O corre grande do Paulinho, para quem já tem respeito: um carro ou, mais para a frente, um
## caminhão encosta na rua e leva muitos pacotes de uma vez. Ele avisa um dia antes, para dar
## tempo de juntar. Quem enche é o jogador, de bicicleta, em quantas viagens precisar. O de
## agora fica em Estado.carga.

## Mesmos dados de Avisos.avisar().
signal avisou(texto: String, tempo: float, icone: String, tom: String)
signal mandou_mensagem(de: String, texto: String)

## De quantos a quantos pacotes cada um leva, o nível de respeito e o meio do desenho.
const TIPOS := {
	"carro": {"nome": "carro", "leva": [8, 10], "nivel": 2, "largura": 88.0},
	"caminhao": {"nome": "caminhão", "leva": [14, 20], "nivel": 3, "largura": 124.0},
}
## Onde encosta: o meio das rodas, em quadros do mapa.
const PONTOS := {
	"na rua de cima, lá no começo": Vector2(12.0, 24.0),
	"na rua de baixo, perto da Dona Cida": Vector2(14.0, 47.0),
	"na rua de baixo, depois da praça": Vector2(52.0, 47.0),
}
const ENCOMENDAS_ANTES := 5
const CHANCE_POR_HORA := 0.12
## Encosta no dia seguinte, a esta hora, e espera estes minutos do jogo.
const HORA := 18.0
const ESPERA := 300.0
const FOLGA := 3 * 1440.0
## Quanto paga a mais do que o balcão, e a parte do total que dá de prêmio se encher.
const A_MAIS := 1.2
const PREMIO := 0.2
const RESPEITO := 8
const FUROU := -5
const SUSPEITA_SE_VIU := 15.0
const RUA := [-3.0, 79.0] # de onde vem e para onde vai, em quadros
const VIAGEM := 4.0

@export var desenhos: Dictionary[String, Texture2D] = {}
## arte/itens.png
@export var itens: Texture2D

var gente: Gente
var bicicleta: Bicicleta
var _folga_ate := 0.0
var _parou := false

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _uso: Area2D = $AreaDeUso
@onready var _bloco: CollisionShape2D = $Corpo/CollisionShape2D


func _ready() -> void:
	_sumir()
	Relogio.mudou_hora.connect(func(hora: int) -> void:
		if pode_propor() and hora >= 9 and randf() < CHANCE_POR_HORA:
			propor())


static func tem() -> bool:
	return not Estado.carga.is_empty()


static func nome() -> String:
	return TIPOS[Estado.carga.tipo].nome


static func faltam() -> int:
	return Estado.carga.pedem - Estado.carga.levou


## O relógio de quando ele chega ou vai embora: "18:00".
static func _as(quando: float) -> String:
	var minutos := int(quando) % Relogio.MINUTOS_DO_DIA
	return "%02d:%02d" % [minutos / 60, minutos % 60]


static func vai_embora() -> String:
	return _as(Estado.carga.ate)


## Para o celular: o que está marcado ou o que falta para o Paulinho chamar.
static func resumo() -> String:
	if tem():
		var dia := "Hoje" if Estado.carga.de < Relogio.dia() * 1440.0 else "Amanhã"
		return "%s às %s tem %s %s. Já foram %d de %d pacotes." % [dia, _as(Estado.carga.de), nome(), Estado.carga.ponto, Estado.carga.levou, Estado.carga.pedem]
	if Estado.nivel_de_respeito() < TIPOS.carro.nivel:
		return "Um carro leva até %d pacotes de uma vez. O Paulinho só chama quem já é %s." % [TIPOS.carro.leva[1], Estado.NIVEIS[TIPOS.carro.nivel][1]]
	var faltam_entregas: int = ENCOMENDAS_ANTES - Estado.contadores.get("encomenda", 0)
	if faltam_entregas > 0:
		return "Entregue mais %d dos corres pequenos e o Paulinho te chama." % faltam_entregas
	return "Nenhum marcado. O Paulinho avisa no Zipzop um dia antes."


## Já está na rua, esperando?
func encostado() -> bool:
	return tem() and _parou


## Para o mapa. INF se não tem nenhum na rua.
func onde() -> Vector2:
	return position if encostado() else Vector2.INF


func pode_propor() -> bool:
	return gente != null and Estado.no_esquema and not tem() and not Prisao.preso() and Relogio.minutos >= _folga_ate \
		and Estado.contadores.get("encomenda", 0) >= ENCOMENDAS_ANTES and Estado.nivel_de_respeito() >= TIPOS.carro.nivel


func propor() -> void:
	var tipo := "caminhao" if Estado.nivel_de_respeito() >= TIPOS.caminhao.nivel else "carro"
	var amanha: float = (Relogio.dia() * 24.0 + HORA) * 60.0
	Estado.carga = {"tipo": tipo, "ponto": PONTOS.keys().pick_random(), "pedem": randi_range(TIPOS[tipo].leva[0], TIPOS[tipo].leva[1]), "levou": 0, "valor": 0,
		"de": amanha, "ate": amanha + ESPERA}
	mandou_mensagem.emit("Paulinho 24 Horas", "Coé, corre dos grande! Amanhã às %s um %s encosta %s. Ele quer %d pacote, de qualquer um. Junta tudo e vai enchendo de bike." % [
		_as(amanha), nome(), Estado.carga.ponto, Estado.carga.pedem])


func _process(_delta: float) -> void:
	if not tem() or gente == null:
		return
	if Relogio.minutos >= Estado.carga.ate:
		_acabou_o_tempo()
	elif Relogio.minutos >= Estado.carga.de and not visible:
		_chegar()
	# Passando atrás dele, o jogador some atrás da lataria
	z_index = 1 if gente.jogador_em().y < position.y - 8.0 else 0


# --- chegar e ir embora ---

func _chegar() -> void:
	var tipo: String = Estado.carga.tipo
	_sprite.texture = desenhos[tipo]
	_sprite.position.y = -desenhos[tipo].get_height() / 2.0 + 6.0
	_bloco.shape.size.x = TIPOS[tipo].largura
	$AreaDeUso/CollisionShape2D.shape.size.x = TIPOS[tipo].largura + 16.0
	var lugar: Vector2 = PONTOS[Estado.carga.ponto] * 32.0
	position = Vector2(RUA[1] * 32.0, lugar.y)
	show()
	var anda := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	anda.tween_property(self, "position", lugar, VIAGEM)
	anda.tween_callback(_encostar)
	avisou.emit("O %s do Paulinho está encostando\n%s." % [nome(), Estado.carga.ponto], 6.0, "pacote", "sujo")


func _encostar() -> void:
	# O corre pode ter acabado enquanto ele vinha
	if not tem():
		_sumir()
		return
	_parou = true
	_uso.monitorable = true
	_bloco.disabled = false
	# Quem estava bem ali vai para a frente
	if Rect2(position - Vector2(TIPOS[Estado.carga.tipo].largura / 2.0 + 10.0, 24), Vector2(TIPOS[Estado.carga.tipo].largura + 20.0, 36)).has_point(gente.jogador_em()):
		gente.empurrar_jogador(position + Vector2(0, 26))
	Som.tocar_perto("porta_fecha", global_position)
	queue_redraw()


func _partir() -> void:
	_parou = false
	_uso.monitorable = false
	_bloco.set_deferred("disabled", true)
	Estado.carga = {}
	_folga_ate = Relogio.minutos + FOLGA
	queue_redraw()
	Som.tocar_perto("porta_fecha", global_position)
	var anda := create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	anda.tween_property(self, "position:x", RUA[0] * 32.0, VIAGEM)
	anda.tween_callback(_sumir)


func _sumir() -> void:
	hide()
	_uso.monitorable = false
	_bloco.set_deferred("disabled", true)


func _acabou_o_tempo() -> void:
	if Estado.carga.levou == 0:
		Estado.respeitar(FUROU)
		mandou_mensagem.emit("Paulinho 24 Horas", "Pô, o %s voltou vazio, mermão! Fiquei com a maior cara de tacho aqui." % nome())
	else:
		mandou_mensagem.emit("Paulinho 24 Horas", "O %s foi embora com %d de %d. Tá pago o que foi, mas dava pra encher, hein?" % [nome(), Estado.carga.levou, Estado.carga.pedem])
	_partir()


# --- encher ---

static func _pacotes_na_mochila() -> Array:
	return Itens.LISTA.keys().filter(func(i: String) -> bool: return Itens.LISTA[i].has("venda") and Estado.tem(i))


static func na_mochila() -> int:
	return _pacotes_na_mochila().reduce(func(soma: int, i: String) -> int: return soma + Estado.quantos_tem(i), 0)


func dica() -> String:
	if not tem():
		return ""
	if not bicicleta.perto(position):
		return "Venha de bicicleta para carregar"
	var agora := mini(na_mochila(), faltam())
	return "E: carregar %d %s" % [agora, "pacote" if agora == 1 else "pacotes"] if agora else "Faltam %d pacotes. Busque mais!" % faltam()


func interagir() -> void:
	if not encostado() or not bicicleta.perto(position):
		return
	var pos := 0
	var valor := 0
	for item: String in _pacotes_na_mochila():
		while faltam() > 0 and Estado.gastar(item):
			Estado.carga.levou += 1
			pos += 1
			valor += roundi(Estado.preco_do_pacote(item) * A_MAIS / 1_00) * 1_00
	if pos == 0:
		Som.tocar("errado")
		return
	Estado.carga.valor += valor
	Estado.vendeu_escondido(pos)
	Som.tocar("embalar")
	if gente.policiais().any(func(p: Pessoa) -> bool: return p.position.distance_to(position) < Encomendas.VISTA_DO_POLICIAL):
		Estado.suspeitar(SUSPEITA_SE_VIU)
		avisou.emit("Um policial viu você carregando o %s!" % nome(), 4.0, "policia", "ruim")
	if faltam() > 0:
		Estado.ganhar(valor, true)
		avisou.emit("+%s em dinheiro sujo\nFaltam %d pacotes." % [Estado.em_reais(valor), faltam()], 4.0, "pacote", "sujo")
		queue_redraw()
		return
	valor += roundi(Estado.carga.valor * PREMIO / 5_00) * 5_00
	Estado.ganhar(valor, true)
	Estado.contar("carga")
	Estado.respeitar(RESPEITO)
	avisou.emit("%s cheio!\n+%s em dinheiro sujo" % [nome().capitalize(), Estado.em_reais(valor)], 6.0, "sujo", "sujo")
	mandou_mensagem.emit("Paulinho 24 Horas", "Caraca, encheu o %s! Tu é brabo demais. Já já pinta outro." % nome())
	_partir()


## O placar em cima: o pacote e quanto já foi.
func _draw() -> void:
	if not encostado():
		return
	var texto := "%d/%d" % [Estado.carga.levou, Estado.carga.pedem]
	var placa := Rect2(-34, -_sprite.texture.get_height() - 18, 68, 22)
	draw_rect(placa.grow(1.5), Color("#14151b"))
	draw_rect(placa, Color("#3a2350"))
	draw_texture_rect_region(itens, Rect2(placa.position + Vector2(3, 1), Vector2(20, 20)), Itens.regiao("pacote"))
	draw_string(ThemeDB.fallback_font, placa.position + Vector2(24, 16), texto, HORIZONTAL_ALIGNMENT_CENTER, 42, 13, Color("#efd0fa"))
