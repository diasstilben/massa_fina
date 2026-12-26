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
## Só o marcador, sem área: quem está na porta continua na rua.
const NO_MAPA := {"Mercadinho": [Vector2(68.5, 18.5), Color("#5fd08f")]}

## O que ele veste ao entrar. Na rua, continua com a última roupa.
const ROUPA_DO_LUGAR := {"Casa": "casa", "Pizzaria": "pizzaria", "Bunker": "bunker"}

## Onde ele acorda quando apaga de sono, a que horas, e quanto isso machuca.
const AO_LADO_DA_CAMA := Vector2(15.5, 40.4) * 32.0
const ACORDA_TARDE := 11 * 60.0
const DANO_DE_APAGAR := 25.0
const ENERGIA_DE_QUEM_APAGOU := 60.0
const COCHILO := 240.0 # minutos do jogo
## Para onde vai a bicicleta que ficou no caminho de uma obra.
const LONGE_DA_OBRA := Vector2(14.0, 20.9) * 32.0

const COZINHA_NOVA := Rect2i(16, 5, 9, 4)
const AVISO_DA_OBRA := {
	"reforma": "A casa está outra! A vizinhança nem lembra da goteira.",
	"varanda": "Mesa nova na varanda!", "salao": "A parede caiu: o salão cresceu!", "cozinha": "A cozinha ganhou uma sala nova!",
	"forno2": "O segundo forno chegou!", "geladeira2": "A segunda geladeira chegou!", "bunker_maior": "O bunker cresceu!",
}

## O que cada obra muda no mapa. Vem pronto de ferramentas/montar_cidade.gd.
@export var etapas: Dictionary = {}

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

## Igual a LUGARES, com o que as obras aumentaram.
var _lugares := LUGARES.duplicate(true)
var _jogador_nos_fundos := false
## Onde ele estava antes de entrar em um prédio: é onde a bicicleta fica.
var _ultimo_lugar_fora := Vector2.ZERO


func _ready() -> void:
	_porta_dos_fundos.mudou.connect(func(_aberta: bool) -> void: _atualizar_cobertura())
	_area_fundos.body_entered.connect(_ao_mudar_de_sala.bind(true))
	_area_fundos.body_exited.connect(_ao_mudar_de_sala.bind(false))
	_minimapa.pontos = NO_MAPA
	_minimapa.preparar($Chao, $ParedesEMoveis, _jogador, _lugares)
	$Tela/Chuva.cobertos = _tetos()
	$Disjuntor.comodos = _tetos("Pizzaria")
	for menu: Menu in [_tela_geladeira, _tela_bau, _celular, $Tela/TelaPlantar, $Tela/TelaLavar, $Tela/TelaSuborno, $Tela/TelaConversa, $Tela/TelaMercado, $Tela/TelaPausa, $Tela/TelaPrisao, $Tela/TelaAbertura]:
		menu.preparar(_jogador)
	for bau: Bau in [$Bau, $Bancada, $Bunker/Estante, $Bunker/BauDeSementes, $Bunker/BauDoBunker]:
		bau.abriu.connect(_tela_bau.abrir)
	_bunker.quer_plantar.connect($Tela/TelaPlantar.abrir)
	_bunker.lavadora().abriu.connect($Tela/TelaLavar.abrir)
	_celular.chegou_mensagem.connect($Tela/Avisos.mensagem)
	$Cama.deitou.connect(_dormir)
	$Bicicleta.subiu.connect(_jogador.montar)
	for banheiro: Banheiro in $Banheiros.get_children():
		banheiro.jogador = _jogador
		banheiro.avisou.connect($Tela/Avisos.avisar)
	_contar_a_historia()
	for geladeira: Geladeira in $Geladeiras.get_children():
		geladeira.abriu.connect(_tela_geladeira.abrir)
	$Pizzaria.preparar(_jogador, $Gente, $Portas/PortaDaPizzaria, _porta_dos_fundos)
	_bunker.jogador = _jogador
	_bunker.avisou.connect($Tela/Avisos.avisar)
	$Alcapao.usada.connect(trocar_de_andar)
	$Bunker/Escada.usada.connect(trocar_de_andar)
	$Tela/PainelAndar.bunker = _bunker
	$Tela/PainelAndar.fornos.assign([$Forno, $Forno2])
	$Tela/PainelAndar.pizzaria = $Pizzaria
	$Policia.preparar($Gente, $Pizzaria, _porta_dos_fundos)
	$Pizzaria.policia = $Policia
	$Tela/TelaSuborno.policia = $Policia
	$Tela/TelaConversa.pizzaria = $Pizzaria
	$Tela/TelaConversa.na_frente = $Tela/Hud
	$Pizzaria.quer_conversar.connect(_conversar)
	$Policia.quer_subornar.connect($Tela/TelaSuborno.abrir)
	$Policia.flagrante.connect(_ao_ser_pego)
	$Policia.prendeu.connect(_ao_ser_preso)
	$Tela/TelaPrisao.acabou.connect($Prisao.falar_com_ela)
	$Prisao.jogador = _jogador
	$Prisao.porta = $Portas/CelaA
	$Prisao.sala = $Portas/PortaDoDelegado
	$Evidencias.jogador = _jogador
	$Evidencias.prisao = $Prisao
	$Evidencias.policia = $Policia
	$Evidencias.avisou.connect($Tela/Avisos.avisar)
	$Tela/TelaPausa.cidade = self
	$Pizzaria.fornos.assign([$Forno, $Forno2])
	$Pizzaria.equipe = $Equipe
	$Pizzaria.avisou.connect($Tela/Avisos.avisar)
	$Gente.preparar($Chao, $ParedesEMoveis, $Pizzaria)
	_metas.pizzaria = $Pizzaria
	_metas.fornos.assign([$Forno, $Forno2])
	_metas.bunker = _bunker
	_metas.fundos = _porta_dos_fundos
	_metas.avisou.connect($Tela/Avisos.avisar)
	$Tela/BarraDicas.metas = _metas
	_celular.metas = _metas
	Estado.melhorou.connect(_ao_melhorar)
	Som.mudou_mudo.connect(func(mudo: bool) -> void:
		$Tela/Avisos.avisar("Som desligado. M liga de novo." if mudo else "Som ligado", 2.5, "radinho"))
	for obra: String in AVISO_DA_OBRA:
		_erguer(obra)
	_continuar()
	_atualizar_cobertura()


# --- save ---

## Se é um jogo salvo, põe cada coisa onde estava. Se é novo, já guarda o começo e conta
## como ele chegou aqui.
func _continuar() -> void:
	if Saves.devolver(self):
		_porta_dos_fundos._aplicar()
		_mudar_de_andar(Bunker.fica_em(_jogador.position))
		$Encomendas.chamar_o_fregues()
		$Entregas.retomar()
		$Prisao.retomar()
		$Pizzaria.queue_redraw()
		_escurecer(0.8)
	elif Saves.vaga:
		Saves.gravar(Saves.vaga, self)
		$Tela/TelaAbertura.acabou.connect(_escurecer.bind(1.2))
		$Tela/TelaAbertura.passar()


## No espaço em que ele está jogando. Devolve se salvou.
func _salvar_sozinho() -> bool:
	return Saves.vaga > 0 and Saves.impede(self) == "" and Saves.gravar(Saves.vaga, self)


## Fechou a janela no X.
func _notification(o_que: int) -> void:
	if o_que == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		_salvar_sozinho()


## O Paulinho, o aluguel, as encomendas e a seta do tutorial.
func _contar_a_historia() -> void:
	var aqui := func() -> String: return lugar_em(_jogador.position)
	$Historia.pizzaria = $Pizzaria
	$Historia.gente = $Gente
	$Historia.lugar = aqui
	$Historia.avisou.connect($Tela/Avisos.avisar)
	$Historia.quer_conversar.connect(_conversar)
	$Encomendas.gente = $Gente
	$Encomendas.policia = $Policia
	$Encomendas.avisou.connect($Tela/Avisos.avisar)
	$Encomendas.quer_conversar.connect(_conversar)
	for quem: Node in [$Historia, $Encomendas]:
		quem.mandou_mensagem.connect(_celular.mandar)
	_celular.encomendas = $Encomendas
	$Tela/TelaConversa.historia = $Historia
	$Policia.na_rua = func() -> bool: return aqui.call() in ["Rua", "Praça"]
	$Policia.quer_revistar.connect(_conversar)
	$Assaltantes.gente = $Gente
	$Assaltantes.policia = $Policia
	$Assaltantes.jogador = _jogador
	$Assaltantes.na_rua = $Policia.na_rua
	$Assaltantes.avisou.connect($Tela/Avisos.avisar)
	$Assaltantes.quer_assaltar.connect(_conversar)
	$Tela/TelaConversa.assaltantes = $Assaltantes
	_metas.assaltantes = $Assaltantes
	for quem: Enredo in [$Propina, $Rival, $DonaCida, $Missoes, $Equipe, $Prisao, $Parceiro, $Pedintes]:
		quem.gente = $Gente
		quem.pizzaria = $Pizzaria
		quem.policia = $Policia
		quem.avisou.connect($Tela/Avisos.avisar)
		quem.quer_conversar.connect(_conversar)
		quem.mandou_mensagem.connect(_celular.mandar)
	$DonaCida.fundos = _porta_dos_fundos
	$DonaCida.bunker = _bunker
	$DonaCida.rival = $Rival
	$Equipe.bunker = _bunker
	$Equipe.fundos = _porta_dos_fundos
	$Equipe.fornos.assign([$Forno, $Forno2])
	$Missoes.raiz = self
	$Casa.avisou.connect($Tela/Avisos.avisar)
	$Usos.jogador = _jogador
	$Usos.bunker = _bunker
	$Usos.gente = $Gente
	$Usos.pizzaria = $Pizzaria
	$Usos.bicicleta = $Bicicleta
	$Disjuntor.pizzaria = $Pizzaria
	$Pizzaria.disjuntor = $Disjuntor
	$Disjuntor.avisou.connect($Tela/Avisos.avisar)
	Estado.avisou.connect(func(texto: String, icone: String, tom: String) -> void: $Tela/Avisos.avisar(texto, 6.0, icone, tom))
	$Usos.mercadinho = $Mercadinho
	$Usos.na_rua = $Policia.na_rua
	$Usos.avisou.connect($Tela/Avisos.avisar)
	$Entregas.pizzaria = $Pizzaria
	for quem: Node in [$Entregas, $Encomendas, $Carga]:
		quem.bicicleta = $Bicicleta
	$Carga.gente = $Gente
	$Caminhao.gente = $Gente
	$Caminhao.avisou.connect($Tela/Avisos.avisar)
	$Caminhao.mandou_mensagem.connect(_celular.mandar)
	_metas.caminhao = $Caminhao
	$Carga.avisou.connect($Tela/Avisos.avisar)
	$Carga.mandou_mensagem.connect(_celular.mandar)
	_metas.carga = $Carga
	$Entregas.gente = $Gente
	$Entregas.avisou.connect($Tela/Avisos.avisar)
	$Entregas.quer_conversar.connect(_conversar)
	$Entregas.mandou_mensagem.connect(_celular.mandar)
	_metas.entregas = $Entregas
	$Bairro.luz = $LuzDaFogueira
	$Bairro.avisou.connect($Tela/Avisos.avisar)
	$Bairro.mandou_mensagem.connect(_celular.mandar)
	for mercado: Mercado in [$Mercadinho, $Feira]:
		mercado.abriu.connect($Tela/TelaMercado.abrir)
	_metas.missoes = $Missoes
	_metas.dona_cida = $DonaCida
	_metas.historia = $Historia
	_metas.encomendas = $Encomendas
	_metas.lugares.assign({"caixa": $Caixa, "geladeira": $Geladeiras/DaPizzaria, "alcapao": $Alcapao})
	$Guia.metas = _metas
	$Guia.barra = $Tela/BarraDicas
	Estado.ganhou_respeito.connect(func(nivel: int) -> void:
		var libera := Itens.a_venda("semente").filter(func(s: String) -> bool: return Itens.LISTA[s].get("respeito", 0) == nivel)
		$Tela/Avisos.avisar("Respeito na rua: %s!%s" % [Estado.NIVEIS[nivel][1], "\nO Paulinho liberou: %s." % Itens.LISTA[libera[0]].nome if libera else ""], 6.0, libera[0] if libera else "pacote", "sujo"))


## Conversa que começa sozinha: o que estiver aberto sai da frente.
func _conversar(quem: Pessoa) -> void:
	for menu: Menu in [_tela_geladeira, _tela_bau, _celular, $Tela/TelaPlantar, $Tela/TelaLavar, $Tela/TelaSuborno, $Tela/TelaMercado]:
		if menu.visible:
			menu.fechar()
	_jogador.descer(_jogador.position)
	$Tela/TelaConversa.abrir(quem)


## Pula para a manhã. A plantação e a conta de luz andam junto.
func _dormir() -> void:
	if $Policia.em_batida or $Pizzaria.clientes():
		$Tela/Avisos.avisar("Dormir com a polícia na porta? Nem pensar!" if $Policia.em_batida else "Ainda tem cliente na pizzaria. Atenda antes de dormir.", 4.0, "policia" if $Policia.em_batida else "cliente", "ruim")
		return
	if $Pizzaria.aberta:
		$Pizzaria.alternar()
	var a_noite := Cama.de_noite()
	_passar_dormindo(Relogio.ate_as(Relogio.INICIO) if a_noite else COCHILO)
	Casa.acordar()
	var salvou := "\nJogo salvo." if _salvar_sozinho() else ""
	$Tela/Avisos.avisar(("Bom dia! É %s, dia %d." % [Relogio.dia_da_semana().to_lower(), Relogio.dia()] if a_noite else "Cochilo bom! São %s." % Relogio.texto()) + salvou, 4.0, "cafezinho", "bom")
	if a_noite and not Casa.limpa():
		$Tela/Avisos.avisar("Dormir no meio da bagunça cansa. Que tal uma faxina?", 5.0, "vassoura")


func _passar_dormindo(minutos: float) -> void:
	$Encomendas.dormindo = true
	_bunker.passar_a_noite(minutos / Relogio.MINUTOS_POR_SEGUNDO)
	Relogio.avancar(minutos)
	Estado.descansar(minutos)
	$Encomendas.dormindo = false
	_escurecer(1.2)
	Som.tocar("roupa")


## Ficou sem dormir: cai onde estiver e acorda em casa, tarde. Na rua, ainda levam os pacotes.
func _apagar() -> void:
	var na_rua := lugar_em(_jogador.position) in ["Rua", "Praça"]
	_fechar_tudo()
	_jogador.descer(_jogador.position)
	if Bunker.fica_em(_jogador.position):
		trocar_de_andar(false)
	$Assaltantes.encerrar()
	_jogador.carregando = ""
	_jogador.ingredientes = ""
	$Pizzaria.esvaziar()
	_jogador.position = AO_LADO_DA_CAMA
	_camera.reset_smoothing()
	var levaram := Estado.perder_pacotes() if na_rua else 0
	_passar_dormindo(maxf(Relogio.ate_as(ACORDA_TARDE), COCHILO))
	Estado.energia = ENERGIA_DE_QUEM_APAGOU
	Estado.machucar(DANO_DE_APAGAR)
	_salvar_sozinho()
	$Tela/Avisos.avisar("Você apagou de sono%s\nAcordou em casa, às %s." % [" na rua, e levaram os pacotes!" if levaram else ".", Relogio.texto()], 7.0, "cafezinho", "ruim")


## As obras que aumentam a loja mudam o mapa na hora.
func _ao_melhorar(obra: String) -> void:
	Som.tocar("obra")
	_erguer(obra)
	if AVISO_DA_OBRA.has(obra):
		$Tela/Avisos.avisar(AVISO_DA_OBRA[obra], 5.0, "chave_de_fenda", "bom")


func _erguer(obra: String) -> void:
	var nivel := Obras.nivel(obra)
	if nivel == 0:
		return
	match obra:
		"varanda":
			$Varanda.montar(nivel, $Chao, $ParedesEMoveis, [$Bordas, $Marcas, $Sombras] as Array[TileMapLayer], $Gente)
			if $Varanda.area().has_point(_jogador.position):
				_jogador.position = Vector2(28.5, 20.8) * 32.0
			if $Varanda.area().has_point($Bicicleta.position):
				$Bicicleta.position = LONGE_DA_OBRA
		"salao":
			_mudar_o_mapa(etapas.salao[nivel - 1])
			$Pizzaria.salao_novo = Pizzaria.SALOES[nivel - 1]
			for i in nivel:
				get_node("Luzes/Salao%d" % (i + 1)).show()
		"cozinha":
			_mudar_o_mapa(etapas.cozinha)
			$Luzes/CozinhaNova.show()
		"forno2":
			_mudar_o_mapa(etapas.forno2)
			$Forno2.ligado = true
		"geladeira2":
			_mudar_o_mapa(etapas.geladeira2)
			$Geladeiras/DaCozinhaNova.ligada = true
		"bunker_maior":
			_bunker.ampliar(nivel)
			return
		_:
			return
	_lugares = LUGARES.duplicate(true)
	if Obras.nivel("salao"):
		_lugares["Pizzaria"].append(Pizzaria.SALOES[Obras.nivel("salao") - 1])
	if Obras.nivel("cozinha"):
		_lugares["Pizzaria"].append(COZINHA_NOVA)
	_minimapa.preparar($Chao, $ParedesEMoveis, _jogador, _lugares)
	$Tela/Chuva.cobertos = _tetos()
	$Disjuntor.comodos = _tetos("Pizzaria")


## Quem estava onde agora é parede vai para a calçada.
func _mudar_o_mapa(etapa: Dictionary) -> void:
	Ampliacao.aplicar(etapa, self)
	$Gente.atualizar($Chao, $ParedesEMoveis, etapa.recorte)
	if not Bunker.fica_em(_jogador.position) and $Gente.bloqueada(_jogador.position):
		_jogador.position = Vector2(18.5, 20.8) * 32.0
	if etapa.recorte.has_point(Vector2i($Bicicleta.position / 32.0)):
		$Bicicleta.position = LONGE_DA_OBRA


## Cuida da roupa de cada lugar, da música e do que o minimapa marca.
func _physics_process(_delta: float) -> void:
	if Estado.energia <= 0.0 and not Prisao.preso() and not $Policia.em_batida and not $Tela/TelaConversa.visible:
		_apagar()
	var lugar := lugar_em(_jogador.position)
	_ambientar(lugar)
	$Tela/Chuva.da_para_ver = lugar != "Bunker"
	_minimapa.encomenda = $Encomendas.onde()
	_minimapa.marcas = [[$Missoes.onde(), Color("#ffd35a")], [$Rival.onde(), Color("#ff7a3c")], [$Entregas.onde(), Color("#5fd0ff")], [$Carga.onde(), Color("#d28cf0")], [$Caminhao.onde(), Color("#ff9d3c")], [$Parceiro.onde(), Color("#d28cf0")]] + $Usos.escuta()
	$Ambiente.pizzaria_no_escuro = not $Disjuntor.ligado
	$Ambiente.bunker_no_escuro = not _bunker.quadro_de_luz().ligado
	if ROUPA_DO_LUGAR.has(lugar):
		_jogador.vestir(ROUPA_DO_LUGAR[lugar])
	if lugar in ["Rua", "Praça"]:
		_ultimo_lugar_fora = _jogador.position
	else:
		_jogador.descer(_ultimo_lugar_fora)


## A música do momento e, fora do bunker, os bichos: mais altos para quem está na rua.
func _ambientar(lugar: String) -> void:
	var de_noite := luz_do_dia_apagada()
	if $Policia.em_batida:
		Som.musica("tensa")
	elif lugar == "Bunker":
		Som.musica("bunker")
	elif de_noite:
		Som.musica("noite")
	else:
		Som.musica("dia")
	if lugar != "Bunker":
		var forca := 1.0 if lugar in ["Rua", "Praça"] else 0.25
		if Calendario.chovendo():
			Som.laco("laco_chuva", maxf(forca, 0.4))
		elif de_noite:
			Som.laco("laco_grilos", forca)
		else:
			Som.laco("laco_passaros", forca)


static func luz_do_dia_apagada() -> bool:
	return Relogio.hora() >= 18.5 or Relogio.hora() < 6.0


## Desce para o bunker ou sobe para a sala dos fundos.
func trocar_de_andar(desce: bool) -> void:
	_jogador.position = _bunker.position + Bunker.CHEGADA if desce else $Alcapao.position
	Som.tocar("escada")
	if desce:
		Estado.contar("descer")
	_mudar_de_andar(desce)
	_escurecer(0.35)


func _mudar_de_andar(desce: bool) -> void:
	$Ambiente.no_bunker = desce
	# Lá embaixo a câmera não pode ficar presa na beira do bairro
	const LONGE := 10000000
	var limites: Array = [-LONGE, -LONGE, LONGE, LONGE] if desce else _limites_da_camera
	_camera.limit_left = limites[0]
	_camera.limit_top = limites[1]
	_camera.limit_right = limites[2]
	_camera.limit_bottom = limites[3]
	_camera.reset_smoothing()


func _escurecer(segundos: float) -> void:
	var escuro: ColorRect = $Tela/Escuro
	escuro.color.a = 1.0
	create_tween().tween_property(escuro, "color:a", 0.0, segundos)


func _fechar_tudo() -> void:
	for menu: Menu in [_tela_geladeira, _tela_bau, _celular, $Tela/TelaPlantar, $Tela/TelaLavar, $Tela/TelaSuborno, $Tela/TelaMercado, $Tela/TelaConversa]:
		menu.fechar()


## Acharam a plantação: ele perde muita coisa e vai preso, mas o jogo continua.
func _ao_ser_pego() -> void:
	_fechar_tudo()
	$Policia.levar_a_plantacao(_bunker)


## Direto para a cela, com a cena da viagem por cima.
func _ao_ser_preso(motivo: String, itens: int) -> void:
	_fechar_tudo()
	_jogador.descer(_jogador.position)
	$Assaltantes.encerrar()
	_jogador.carregando = ""
	_jogador.ingredientes = ""
	$Pizzaria.esvaziar()
	$Prisao.prender(motivo, itens)
	_mudar_de_andar(false)
	$Tela/TelaPrisao.passar(motivo, Estado.contadores.prisao)


## Nome do lugar em uma posição do mapa.
func lugar_em(posicao: Vector2) -> String:
	if Bunker.fica_em(posicao):
		return "Bunker"
	return Minimapa.nome_do_lugar(_lugares, $Chao.local_to_map(posicao))


## Onde tem teto, em pontos do mapa: ali dentro não chove.
func _tetos(de := "") -> Array[Rect2]:
	var lista: Array[Rect2] = []
	for lugar: String in _lugares:
		if lugar == "Praça" or de and lugar != de:
			continue
		for r: Variant in _lugares[lugar]:
			if r is Rect2i:
				lista.append(Rect2(r.position * 32, r.size * 32))
	return lista


func _ao_mudar_de_sala(corpo: Node2D, entrou: bool) -> void:
	if corpo == _jogador:
		_jogador_nos_fundos = entrou
		_atualizar_cobertura()


func _atualizar_cobertura() -> void:
	_cobertura.visible = not _porta_dos_fundos.aberta and not _jogador_nos_fundos
