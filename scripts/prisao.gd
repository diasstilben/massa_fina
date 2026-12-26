class_name Prisao
extends Enredo
## A cadeia e a delegada. Quem é preso fica três minutos de verdade na cela, ou sai antes:
## pagando a fiança, com uma ligação ou forçando a grade. Por causa da plantação, ainda leva
## multa, e o que não der para pagar vira dívida. Solto, dá para falar com ela no balcão:
## pagar a dívida, ver e limpar a ficha, agradar o plantão ou passar um trote.

const NA_CELA := Vector2(47.5, 11.4) * 32.0
const NA_GRADE := Vector2i(47, 13)
const NO_BALCAO := Vector2i(49, 16)
## A sala dela, com a porta. De tempos em tempos, ela vai lá tomar um café.
const NA_SALA := Vector2i(61, 13)
const PAREDE_DA_SALA := 59 * 32.0
const DELEGACIA := Rect2(45 * 32, 7 * 32, 19 * 32, 13 * 32)
## Em minutos do jogo: entre um café e outro, e quanto ele dura.
const ENTRE_CAFES := Vector2(80.0, 170.0)
const DURA_O_CAFE := Vector2(45.0, 65.0)
const NOITE := [22.0, 5.0]
## Em centavos: o começo, cada item apreendido e cada passagem na ficha.
const FIANCA := 120_00
const POR_ITEM := 15_00
const POR_PASSAGEM := 60_00
const FIANCA_DO_FLAGRANTE := 400_00
## A multa da plantação, em centavos, e quanto ela sobe por passagem na ficha. Na hora, levam
## no máximo metade do dinheiro limpo.
const MULTA := 300_00
const MULTA_SOBE := 100_00
## Segundos de verdade na cela, e quantos a mais para quem tenta fugir e não consegue.
const PENA := 180.0
const PENA_DA_FUGA := 60.0
## O banco da cela é duro, mas dá para cochilar: ele sai com pelo menos esta energia.
const COCHILO := 40.0
const VERGONHA := -4.0 # popularidade
## O advogado do Paulinho cobra em dinheiro sujo, e cobra mais.
const COMISSAO_DO_ZE := 1.3
const FOFOCA_DA_MAE := -4.0
## A chance de abrir a grade com uma chave de fenda, e o que acontece depois.
const FUGA_DE_DIA := 0.35
const FUGA_DE_NOITE := 0.65
const SUSPEITA_DA_FUGA := 30.0
const FIANCA_DA_FUGA := 1.5
const LIMPAR := 250_00
const LIMPAR_SOBE := 100_00
const LANCHE := -8.0
const CHEIRO := 8.0
const TROTE_COLA := 0.6
const TROTE_FALHOU := 12.0
## Aonde o trote manda os policiais, e quantos segundos eles ficam procurando.
const LONGE: Array[Vector2i] = [Vector2i(4, 50)]
const PROCURANDO := 60.0
## O que ela diz ao abrir a ficha, por motivo.
const MOTIVOS := {
	"mochila": "Tudo isso na mochila, e você me vem com papo de pizzaiolo.",
	"mentira": "\"Orégano\". Eu cozinho, viu? Aquilo não era orégano.",
	"suborno": "Quis comprar um policial, é? E ainda ofereceu mixaria.",
	"paisana": "Vendeu pro meu investigador! E ele ainda pediu desconto.",
	"provas": "Na MINHA caixa de provas? Na minha delegacia? De luvinha?!",
	"flagrante": "Uma estufa inteira, rapaz! Nem o meu tomate cresce daquele jeito.",
}

var jogador: Jogador
var porta: Porta
var sala: Porta
var _delegada: Pessoa
var _cafe_em := -1.0
## Até quando ela fica na sala, ou -1 se está no balcão.
var _cafe_ate := -1.0
var _andando := false
var _dia_do_lanche := 0
var _dia_do_trote := 0


func _ready() -> void:
	Estado.usou.connect(func(item: String) -> void:
		if item == "chave_de_fenda" and preso():
			forcar_a_grade(randf()))


static func preso() -> bool:
	return not Estado.preso.is_empty()


static func fianca(motivo: String, itens: int) -> int:
	return FIANCA_DO_FLAGRANTE + 100_00 * Estado.ficha if motivo in ["flagrante", "provas"] else FIANCA + POR_ITEM * itens + POR_PASSAGEM * Estado.ficha


static func multa() -> int:
	return MULTA + MULTA_SOBE * Estado.ficha


## Quanto falta para a porta abrir, em tempo de verdade: "2:41".
static func falta() -> String:
	var segundos := ceili(maxf(Estado.preso.ate - Relogio.minutos, 0.0) / Relogio.MINUTOS_POR_SEGUNDO)
	return "%d:%02d" % [segundos / 60, segundos % 60]


static func _de_noite() -> bool:
	return _entre(NOITE[0], NOITE[1])


func _physics_process(_delta: float) -> void:
	if gente == null:
		return
	if not is_instance_valid(_delegada):
		_delegada = gente.criar_visita(NA_GRADE if preso() else NO_BALCAO, Gente.DELEGADA)
		_delegada.fase = Pessoa.Fase.TRABALHANDO
		_delegada.ao_falar = quer_conversar.emit
		_acertar_a_conversa()
	_tomar_cafe()
	if not preso():
		_delegada.dica_da_visita = "E: falar com a delegada" + (" (com coisa ilegal na mochila!)" if Estado.carrega_ilegal() else "")
	elif Relogio.minutos >= Estado.preso.ate and not _delegada.conversando:
		soltar("Pena cumprida! A porta tá aberta.")


# --- o café da delegada ---

func na_sala() -> bool:
	return _cafe_ate >= 0.0 and is_instance_valid(_delegada) and _delegada.position.x > PAREDE_DA_SALA


## Tem alguém da lei vendo o que ele faz dentro da delegacia?
func alguem_vendo() -> bool:
	return is_instance_valid(_delegada) and _delegada.position.x <= PAREDE_DA_SALA or gente.policiais().any(func(p: Pessoa) -> bool: return DELEGACIA.has_point(p.position))


func _tomar_cafe() -> void:
	if _cafe_em < 0.0:
		_cafe_em = Relogio.minutos + randf_range(ENTRE_CAFES.x, ENTRE_CAFES.y)
	if preso() or _delegada.conversando:
		return
	# Na noite da pasta, a sala tem que estar vazia
	if _cafe_ate < 0.0 and Relogio.minutos >= _cafe_em and not (Estado.missao_ativa and Missoes.atual().icone == "pasta"):
		sair_para_o_cafe()
	elif _cafe_ate >= 0.0 and Relogio.minutos >= _cafe_ate:
		_cafe_ate = -1.0
		_cafe_em = -1.0
		_mandar_ela(NO_BALCAO)
	# A porta da sala fica encostada depois que ela passa
	if _andando and _delegada.chegou():
		_andando = false
		if sala.aberta:
			sala.interagir()


func sair_para_o_cafe() -> void:
	_cafe_ate = Relogio.minutos + randf_range(DURA_O_CAFE.x, DURA_O_CAFE.y)
	_mandar_ela(NA_SALA)
	if DELEGACIA.has_point(jogador.position):
		_delegada.falar("Vou tomar um café na minha sala.\nNinguém mexe em nada!", 4.0)


func _mandar_ela(onde: Vector2i) -> void:
	_andando = true
	if not sala.aberta:
		sala.interagir()
	_delegada.ir_para(onde)


## O celular fica na recepção.
func _unhandled_input(event: InputEvent) -> void:
	if preso() and not jogador.ocupado and event.is_action_pressed("celular"):
		avisou.emit("O seu celular ficou na recepção.\nPeça uma ligação para a delegada.", 4.0, "policia", "ruim")


# --- preso ---

## Fecha ele na cela. itens: quantas coisas ilegais acharam.
func prender(motivo: String, itens := 0) -> void:
	var valor := multa() if motivo == "flagrante" else 0
	var pagou := mini(valor, Estado.dinheiro_limpo / 2)
	if pagou > 0:
		Estado.pagar(pagou, false, "Multa da delegacia")
	Estado.multa += valor - pagou
	Estado.preso = {"motivo": motivo, "fianca": fianca(motivo, itens), "ate": Relogio.minutos + PENA * Relogio.MINUTOS_POR_SEGUNDO, "ligou": false, "tentou": false, "ouviu": false,
		"multa": valor, "pagou": pagou}
	Estado.ficha += 1
	Estado.contar("prisao")
	Estado.agradar(VERGONHA)
	jogador.position = NA_CELA
	retomar()


## Também ao abrir um jogo salvo dentro da cela.
func retomar() -> void:
	if not preso():
		return
	# Um save de quando a pena era de um dia inteiro
	Estado.preso.ate = minf(Estado.preso.ate, Relogio.minutos + (PENA + PENA_DA_FUGA) * Relogio.MINUTOS_POR_SEGUNDO)
	_cafe_ate = -1.0
	_cafe_em = -1.0
	if porta.aberta:
		porta.aberta = false
		porta._aplicar()
	porta.quem_manda = falar_com_ela
	porta.dica_de_quem_manda = "E: falar com a delegada"
	if is_instance_valid(_delegada):
		_delegada.position = (Vector2(NA_GRADE) + Vector2(0.5, 0.5)) * 32.0
		_delegada.ir_para(NA_GRADE)
	_acertar_a_conversa()


func falar_com_ela() -> void:
	if is_instance_valid(_delegada):
		quer_conversar.emit(_delegada)


func _acertar_a_conversa() -> void:
	if is_instance_valid(_delegada):
		_delegada.conversa = _na_cela if preso() else _no_balcao
		_delegada.dica_da_visita = "E: falar com a delegada"


func soltar(aviso: String) -> void:
	Estado.preso = {}
	Estado.energia = maxf(Estado.energia, COCHILO)
	porta.quem_manda = Callable()
	if not porta.aberta:
		porta.interagir()
	if is_instance_valid(_delegada):
		_delegada.ir_para(NO_BALCAO)
	_acertar_a_conversa()
	avisou.emit(aviso, 5.0, "gente:%d" % Gente.DELEGADA, "bom")


func _na_cela(tela: TelaConversa) -> void:
	var p := Estado.preso
	if not p.ouviu and p.get("multa", 0) > 0:
		p.ouviu = true
		var deve: int = p.multa - p.pagou
		tela.dizer(MOTIVOS[p.motivo] + "\nA multa é %s. " % _reais(p.multa) + ("Já peguei do seu dinheiro limpo." if deve == 0 else ("Peguei %s, e você me deve %s." % [_reais(p.pagou), _reais(deve)] if p.pagou else "Você me deve tudo, viu?")), [
			["E agora, delegada?", _na_cela.bind(tela)]])
		return
	var respostas := []
	if Estado.dinheiro_limpo >= p.fianca:
		respostas.append(["Pago a fiança. (%s do dinheiro limpo)" % _reais(p.fianca), tela.encerrar.bind(pagar_fianca)])
	if not p.ligou:
		respostas.append(["Tenho direito a uma ligação, pô.", _ligar.bind(tela)])
	respostas.append(["Vou esperar aqui. (a porta abre sozinha)", tela.encerrar])
	var comeco: String = "E aí, já pensou na vida?" if p.ouviu else MOTIVOS[p.motivo]
	p.ouviu = true
	tela.dizer(comeco + "\nA fiança é %s, em dinheiro limpo. Ou espera aí: faltam %s." % [_reais(p.fianca), falta()], respostas)


func pagar_fianca() -> bool:
	if not Estado.pagar(Estado.preso.fianca, false, "Fiança"):
		return false
	soltar("\"Tá solto. E vê se fica só na pizza.\"")
	return true


# --- a ligação ---

func preco_do_ze() -> int:
	return roundi(Estado.preso.fianca * COMISSAO_DO_ZE / 10_00) * 10_00


func _ligar(tela: TelaConversa) -> void:
	tela.dizer("Uma só, hein. Pensa bem.", [
		["Ligar pro Paulinho 24 Horas.", _ligar_para_o_ze.bind(tela)],
		["Ligar pra minha mãe.", _ligar_para_a_mae.bind(tela)],
		["Melhor guardar pra depois.", _na_cela.bind(tela)]])


func _ligar_para_o_ze(tela: TelaConversa) -> void:
	Estado.preso.ligou = true
	var preco := preco_do_ze()
	if Estado.dinheiro_sujo >= preco:
		tela.dizer("No telefone, o Paulinho: \"Caraca, rodou, foi? Relaxa, meu advogado te tira daí.\nEle cobra %s, do dinheiro sujo.\"" % _reais(preco), [
			["Manda ele vir. (paga %s do sujo)" % _reais(preco), tela.encerrar.bind(_veio_o_advogado.bind(preco))],
			["Tá caro, pô. Deixa.", _na_cela.bind(tela)]])
	else:
		tela.dizer("No telefone, o Paulinho: \"Sem dinheiro sujo não tem advogado, mermão.\nMas ó: chave de fenda abre muita coisa. De noite, mais ainda.\"", [["Valeu pela visão...", _na_cela.bind(tela)]])


func _veio_o_advogado(preco: int) -> void:
	if Estado.pagar(preco, true):
		soltar("O advogado do Paulinho chegou de terno roxo.\nVocê tá solto.")


## A mãe só paga uma vez, e conta para o bairro inteiro.
func _ligar_para_a_mae(tela: TelaConversa) -> void:
	Estado.preso.ligou = true
	if Estado.contadores.has("mae_pagou"):
		tela.dizer("No telefone, a sua mãe: \"De novo?!\nVai ficar aí pensando no que fez.\"", [["Tá bom, mãe.", _na_cela.bind(tela)]])
		return
	tela.dizer("No telefone, a sua mãe: \"PRESO?! Meu filho tá PRESO?!\nEstou indo aí. De chinelo na mão.\"", [
		["Vem, mãe. (ela paga, só desta vez, e conta pro bairro)", tela.encerrar.bind(_veio_a_mae)],
		["Não precisa! Foi engano!", _na_cela.bind(tela)]])


func _veio_a_mae() -> void:
	Estado.contar("mae_pagou")
	Estado.agradar(FOFOCA_DA_MAE)
	soltar("A sua mãe pagou a fiança.\nO bairro inteiro já tá sabendo.")
	mandou_mensagem.emit("Mãe", "Paguei com o dinheiro da minha geladeira nova. Domingo você vem almoçar e a gente conversa. SÉRIO.")


# --- a fuga ---

static func chance_de_fugir() -> float:
	return FUGA_DE_NOITE if _de_noite() else FUGA_DE_DIA


## Com a chave de fenda, uma vez por prisão. Sorte vai de 0 a 1. Devolve se abriu.
func forcar_a_grade(sorte: float) -> bool:
	if Estado.preso.tentou:
		Estado.resposta = "Trocaram o parafuso. Não dá mais."
		return false
	Estado.preso.tentou = true
	Som.tocar("cadeado", 0.0, 0.8)
	if sorte < chance_de_fugir():
		Estado.resposta = "Abriu!"
		Estado.suspeitar(SUSPEITA_DA_FUGA)
		soltar("A grade abriu! Saia andando, como quem não quer nada.\nA suspeita subiu bastante.")
		return true
	Estado.preso.ate += PENA_DA_FUGA * Relogio.MINUTOS_POR_SEGUNDO
	Estado.preso.fianca = roundi(Estado.preso.fianca * FIANCA_DA_FUGA / 10_00) * 10_00
	Estado.resposta = "Fez barulho demais..."
	avisou.emit("A delegada ouviu! A fiança foi para %s,\ne você fica mais um minuto." % _reais(Estado.preso.fianca), 6.0, "gente:%d" % Gente.DELEGADA, "ruim")
	return false


# --- no balcão ---

static func preco_da_ficha() -> int:
	return LIMPAR + LIMPAR_SOBE * maxi(Estado.ficha - 1, 0)


func _no_balcao(tela: TelaConversa) -> void:
	if Estado.carrega_ilegal():
		Estado.suspeitar(CHEIRO)
		tela.dizer("Que cheiro é esse nessa mochila, hein?\nVou piscar. Quando eu abrir o olho, quero ver você longe daqui.", [["Já fui! (a suspeita subiu)", tela.encerrar]])
		return
	var respostas := [["E a minha ficha, como é que tá?", _ver_a_ficha.bind(tela)]]
	if Estado.multa > 0 and Estado.dinheiro_limpo > 0:
		respostas.append(["Vim pagar o que eu devo. (%s de %s)" % [Estado.em_reais(mini(Estado.multa, Estado.dinheiro_limpo)), Estado.em_reais(Estado.multa)], _pagar_a_multa.bind(tela)])
	if Estado.ficha > 0 and Estado.dinheiro_limpo >= preco_da_ficha():
		respostas.append(["Quero limpar uma passagem da ficha. (%s)" % _reais(preco_da_ficha()), _limpar_a_ficha.bind(tela)])
	var lanche := _lanche()
	if lanche and _dia_do_lanche != Relogio.dia():
		respostas.append(["Trouxe um lanche pro plantão: %s." % Itens.LISTA[lanche].nome.to_lower(), _dar_lanche.bind(tela, lanche)])
	if Estado.no_esquema and _dia_do_trote != Relogio.dia():
		respostas.append(["Tem uma briga no fim da rua de baixo! (trote, chance %d%%)" % roundi(TROTE_COLA * 100), _passar_trote.bind(tela)])
	respostas.append(["Nada, não. Só passando.", tela.encerrar])
	tela.dizer("Fala, meu filho. Delegada Sônia.\nÉ furto, briga ou barulho do vizinho?", respostas)


func _ver_a_ficha(tela: TelaConversa) -> void:
	var fala := "Limpinha, por enquanto." if Estado.ficha == 0 else "Você tem %d %s. A próxima fiança começa em %s." % [Estado.ficha, "passagem" if Estado.ficha == 1 else "passagens", _reais(fianca("mochila", 0))]
	if Estado.multa > 0:
		fala += "\nE ainda me deve %s da multa. Eu não esqueço." % Estado.em_reais(Estado.multa)
	elif Estado.suspeita < 25.0:
		fala += "\nNinguém fala de você por aqui. Continue assim."
	elif Estado.suspeita < 60.0:
		fala += "\nMas já ouvi o seu nome no corredor."
	else:
		fala += "\nMas o seu nome tá no quadro. Com foto."
	tela.dizer(fala, [["Obrigado, delegada.", _no_balcao.bind(tela)]])


func _pagar_a_multa(tela: TelaConversa) -> void:
	var parte := mini(Estado.multa, Estado.dinheiro_limpo)
	if not Estado.pagar(parte, false, "Multa da delegacia"):
		return
	Estado.multa -= parte
	tela.dizer("Contado e carimbado.\n%s" % ("Não me deve mais nada. Milagre!" if Estado.multa == 0 else "Ainda falta %s, hein?" % Estado.em_reais(Estado.multa)), [["Obrigado, delegada.", _no_balcao.bind(tela)]])


func _limpar_a_ficha(tela: TelaConversa) -> void:
	if not Estado.pagar(preco_da_ficha(), false, "Taxa da delegacia"):
		return
	Estado.ficha -= 1
	tela.dizer("Pagou, carimbou, tá resolvido.\n%s" % ("Sua ficha tá limpa. Não estraga." if Estado.ficha == 0 else "Ainda sobrou coisa aqui, viu?"), [["Obrigado, delegada.", _no_balcao.bind(tela)]])


static func _lanche() -> String:
	for item in DonaCida.PRESENTES:
		if Estado.tem(item):
			return item
	return ""


func _dar_lanche(tela: TelaConversa, item: String) -> void:
	_dia_do_lanche = Relogio.dia()
	Estado.gastar(item)
	Estado.suspeitar(LANCHE)
	Som.tocar("certo")
	tela.dizer("Isso não é suborno, né? É lanche. Lanche pode!\nVou falar bem de você lá no rádio. (a suspeita desceu)", [["Bom plantão!", _no_balcao.bind(tela)]])


## Se colar, a rua fica um minuto sem polícia.
func _passar_trote(tela: TelaConversa, sorte := randf()) -> void:
	_dia_do_trote = Relogio.dia()
	if sorte >= TROTE_COLA:
		Estado.suspeitar(TROTE_FALHOU)
		tela.dizer("Engraçado... a câmera de lá só mostra um cachorro dormindo.\nTrote é crime, sabia, espertinho? (a suspeita subiu)", [["Ih, devo ter me confundido...", tela.encerrar]])
		return
	for p in gente.policiais():
		if p.fase == Pessoa.Fase.PASSEANDO:
			p.mandar(Pessoa.Fase.INVESTIGANDO, LONGE, PROCURANDO, func(quem: Pessoa) -> void: quem.sair())
	tela.dizer("Atenção, viaturas: briga no fim da rua de baixo!\nObrigada pelo aviso, cidadão.", [["Que isso, eu amo a lei.", tela.encerrar.bind(func() -> void:
		avisou.emit("A polícia foi toda para o fim da rua de baixo.\nAproveite enquanto dura!", 5.0, "policia", "bom"))]])
