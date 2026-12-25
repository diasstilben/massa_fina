class_name Missoes
extends Enredo
## A história do Zé, uma missão de cada vez. Em qual ele está fica em Estado.missao, e se
## já começou, em Estado.missao_ativa. Para criar outra, ponha mais uma linha em LISTA.

## pede: pacotes vendidos para a missão aparecer. tipo:
##   achar: pegar icone em ponto. precisa: item para conseguir, que não se gasta.
##   entregar: levar quantos de item até quem espera em ponto.
##   contar: fazer conta tantas vezes.
## das e ate: só nessas horas. premio em centavos, sujo. fim: o que o Zé diz depois.
const LISTA := [
	{"nome": "O caderninho", "pede": 3, "tipo": "achar", "icone": "caderninho", "ponto": Vector2i(53, 41), "pegar": "pegar o caderninho do Zé",
		"texto": "Deu ruim: perdi na praça o caderninho com o nome de todo mundo que me deve. Acha antes da polícia!",
		"dica": "Caiu em algum canto da praça. Está marcado no mapa.", "premio": 120_00, "respeito": 2,
		"fim": "Você salvou a minha vida. E a sua: o seu nome estava na página 2."},
	{"nome": "A Madrinha", "pede": 8, "tipo": "entregar", "item": "pacote", "quantos": 3, "icone": "pacote", "ponto": Vector2i(72, 28), "quem": 16,
		"texto": "Quem manda no bairro é a Madrinha, e ela quer provar o seu produto. Leva 3 pacotes de Verdinha no fim da rua de baixo.",
		"dica": "Leve 3 pacotes de Verdinha para a Madrinha, no ponto do mapa.", "premio": 350_00, "respeito": 4,
		"chega": "Então é você o famoso pizzaiolo.\nO Zé fala muito. Vamos ver se o produto fala também.", "falta": "Três pacotes, meu filho. Eu não repito pedido.",
		"recebe": "Hum. Limpo, seco e bem embalado.\nVocê tem futuro. Só não me faça perder tempo.",
		"fim": "Ela gostou! Da última pessoa que ela não gostou, ninguém mais ouviu falar. Mudou para Curitiba."},
	{"nome": "Tem dedo-duro na rua", "pede": 14, "tipo": "contar", "conta": "conversa", "quantos": 4, "icone": "perigo",
		"texto": "Alguém anda contando as nossas coisas para a polícia. Conversa com 4 pessoas na rua e escuta o que elas dizem.",
		"dica": "Converse com quem passa na calçada.", "premio": 150_00, "respeito": 4, "efeito": "dedo_duro",
		"fim": "Todo mundo falou o mesmo nome: Marreco. Ele quer a sua praça e está usando a polícia para isso."},
	{"nome": "A pasta da delegacia", "pede": 22, "tipo": "achar", "icone": "pasta", "ponto": Vector2i(60, 12), "pegar": "pegar a pasta com o seu nome", "precisa": "pe_de_cabra", "das": 22.0, "ate": 5.0,
		"texto": "Tem uma pasta com o seu nome na mesa do delegado. Entra lá depois das 22h e pega. Leva um pé de cabra, que a gaveta é trancada.",
		"dica": "Só entre 22h e 5h, com um pé de cabra na mochila. É a sala do fundo da delegacia.", "premio": 200_00, "respeito": 6, "efeito": "pasta",
		"fim": "Li a sua pasta inteira. A foto ficou péssima. Já virou cinza."},
	{"nome": "Carga da madrugada", "pede": 35, "tipo": "entregar", "item": "pacote_dourada", "quantos": 4, "icone": "pacote_dourada", "ponto": Vector2i(4, 50), "quem": 11, "das": 0.0, "ate": 5.0,
		"texto": "Freguês de fora, dinheiro grosso: 4 pacotes de Dourada, depois da meia-noite, no fim da rua de baixo. Vai descansado.",
		"dica": "Entre 0h e 5h, com 4 pacotes de Dourada. Cuidado com assalto.", "premio": 1600_00, "respeito": 8,
		"chega": "Você é o do Zé? Mostra.\nEu tenho um ônibus às cinco.", "falta": "Eu disse quatro. De Dourada.\nVolta quando tiver.",
		"recebe": "Coisa fina. Na minha cidade não tem isso.\nVocê nunca me viu.",
		"fim": "O homem já pediu mais. O seu nome passou da ponte, parceiro."},
	{"nome": "Pudim com a Madrinha", "pede": 50, "tipo": "entregar", "item": "pudim", "quantos": 1, "icone": "pudim", "ponto": Vector2i(21, 15), "quem": 16, "das": 14.0, "ate": 22.0,
		"texto": "A Madrinha vai aí na pizzaria, em pessoa. Ela só fecha negócio comendo pudim. Arruma um pudim, pelo amor de Deus.",
		"dica": "Com um pudim na mochila, fale com ela no balcão, entre 14h e 22h.", "premio": 500_00, "respeito": 12, "efeito": "socio",
		"chega": "Bonita, a sua fachada. Quase acreditei que era uma pizzaria.\nCadê o meu pudim?", "falta": "Sem pudim, sem negócio.",
		"recebe": "Sem furinho. Perfeito.\nA partir de hoje, você é meu sócio. Todo mundo vai pagar mais caro.",
		"fim": "Sócio da Madrinha! Eu que te ensinei tudo. Não esquece de mim, hein?"},
]
const FOLGA := 420.0 # minutos do jogo entre uma e outra
const VISTA := 200.0
const FLAGRADO := 20.0

var raiz: Node2D # onde pôr o que é para achar
var _coisa: Achado
var _quem: Pessoa
var _folga_ate := 0.0


static func atual() -> Dictionary:
	return LISTA[Estado.missao] if Estado.missao < LISTA.size() else {}


static func na_hora() -> bool:
	return not atual().has("das") or _entre(atual().das, atual().ate)


static func quanto_fez() -> int:
	return Estado.contadores.get(atual().conta, 0) - Estado.missao_desde


## Para o mapa e a seta, ou INF.
func onde() -> Vector2:
	return (Vector2(atual().ponto) + Vector2(0.5, 0.5)) * 32.0 if Estado.missao_ativa and atual().has("ponto") and na_hora() else Vector2.INF


## "Converse com quem passa na calçada. (2 de 4)"
static func dica() -> String:
	return atual().dica + (" (%d de %d)" % [quanto_fez(), atual().quantos] if atual().tipo == "contar" else "")


func _physics_process(_delta: float) -> void:
	if gente == null or not Estado.no_esquema or atual().is_empty():
		return
	if not Estado.missao_ativa:
		if Estado.contadores.get("especial", 0) >= atual().pede and Relogio.minutos >= _folga_ate and not Metas.no_tutorial() and Relogio.sossegado():
			comecar()
		return
	match atual().tipo:
		"contar":
			if quanto_fez() >= atual().quantos:
				concluir()
		"achar":
			if na_hora() and not is_instance_valid(_coisa):
				_coisa = Achado.novo(onde(), atual().icone, atual().pegar, _pegar)
				raiz.add_child(_coisa)
			elif not na_hora() and is_instance_valid(_coisa):
				_coisa.queue_free()
		"entregar":
			if na_hora() and not policia.em_batida and not _aqui(_quem):
				var ponto := gente.livre_perto(atual().ponto)
				# No bairro, ela já espera lá; na pizzaria, chega andando
				var no_balcao := pizzaria.dentro(ponto)
				_quem = _receber(atual().quem, Historia.RUA if no_balcao else ponto, [ponto] as Array[Vector2i], _conversar, "E: falar com " + ("a Madrinha" if atual().quem == Gente.MADRINHA else "o freguês"),
					func(p: Pessoa) -> void:
						if no_balcao:
							p.olhar_para_cima()
							Som.tocar("campainha"))
			elif not na_hora() and _aqui(_quem) and not _quem.conversando:
				_ir()


func comecar() -> void:
	Estado.missao_ativa = true
	Estado.missao_desde = Estado.contadores.get(atual().get("conta", ""), 0)
	mandou_mensagem.emit(ZE, atual().texto)


func _pegar() -> void:
	if atual().has("precisa") and not Estado.tem(atual().precisa):
		avisou.emit("Está trancado. Precisa de: %s." % Itens.LISTA[atual().precisa].nome.to_lower(), 4.0, atual().precisa, "ruim")
		return
	if gente.policiais().any(func(p: Pessoa) -> bool: return p.position.distance_to(_coisa.position) < VISTA):
		Estado.suspeitar(FLAGRADO)
		avisou.emit("Um policial viu você mexendo ali!", 4.0, "policia", "ruim")
	_coisa.queue_free()
	Som.tocar("abrir")
	concluir()


func _conversar(tela: TelaConversa) -> void:
	var m := atual()
	if Estado.quantos_tem(m.item) < m.quantos:
		tela.dizer(m.falta, [["Já volto.", tela.encerrar]])
		return
	tela.dizer(m.chega, [["Está aqui: %d × %s." % [m.quantos, Itens.LISTA[m.item].nome.to_lower()], _entregar.bind(tela)], ["Ainda não.", tela.encerrar]])


func _entregar(tela: TelaConversa) -> void:
	var m := atual()
	for i in m.quantos:
		Estado.gastar(m.item)
	# Já entregou: sair com Esc também conclui
	tela.ao_desistir = _acabou
	tela.dizer(m.recebe, [["Foi um prazer.", tela.encerrar.bind(_acabou)]])


func _acabou() -> void:
	_ir()
	concluir()


func concluir() -> void:
	var m := atual()
	Estado.missao += 1
	Estado.missao_ativa = false
	_folga_ate = Relogio.minutos + FOLGA
	Estado.contar("missao")
	Estado.ganhar(m.premio, true)
	match m.get("efeito", ""):
		"pasta": Estado.suspeitar(-60.0)
		"socio": Estado.contar("socio")
		"dedo_duro": Estado.rival = maxf(Estado.rival - 15.0, 5.0) if Estado.rival > 0.0 else 0.0
	Som.tocar("meta")
	avisou.emit("Missão cumprida: %s!\n+%s" % [m.nome, _reais(m.premio)], 6.0, m.icone if Itens.LISTA.has(m.icone) else "sujo", "sujo")
	mandou_mensagem.emit(ZE, m.fim)
	Estado.respeitar(m.respeito)


func _ir() -> void:
	if is_instance_valid(_quem) and _quem.fase == Pessoa.Fase.VISITA:
		_quem.sair()
	_quem = null
