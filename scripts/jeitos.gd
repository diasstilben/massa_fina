class_name Jeitos
## O que só dá para fazer com cada morador, parando ele na calçada: o Tião conta onde está a
## polícia, a Val muda o seu cabelo, o Seu Jorge joga dominó. Uma vez por dia com cada um, e o
## dia fica em Estado.jeitos.
##
## pede: o que o personagem fala. custa: em centavos, do dinheiro limpo. crime: só depois do
## acordo com o Paulinho. chance: a de dar certo; se der errado, vale "errado". Os outros
## campos são o que muda.

const K := Gente.NOVOS
const LISTA := {
	0: {"pede": "Duvido você fazer dez embaixadinhas!", "diz": "Oito... nove... DEZ! Aê!\nVou contar na escola que foi aqui na pizzaria.", "popularidade": 2.0},
	1: {"pede": "Te ajudo na prova: quanto é meia pizza mais um quarto?", "diz": "Seis fatias de oito! Agora eu entendi fração.\nVou falar de você pra turma toda.", "popularidade": 2.0},
	2: {"pede": "Viu polícia por aí, Tião?", "diz": "Taxista vê tudo, meu amigo.\nMarquei no teu mapa onde eles estão.", "radio": 90.0},
	3: {"pede": "Dez conto que o meu time ganha hoje!", "custa": 10_00, "chance": 0.45, "diz": "GOOOL! Não acredito. Toma, vinte conto.\nNunca mais aposto contigo.", "errado": "Perdeu de três a zero, chefia!\nPassa pra cá os meus dez conto.", "dinheiro": 20_00},
	4: {"pede": "Bora uma partidinha de dominó?", "chance": 0.5, "diz": "Bateu de carroça?! Menino, você joga direito.\nVou espalhar lá na praça.", "errado": "Bati! Aprende com o velho aqui.\nMas volta amanhã, que eu gostei.", "popularidade": 3.0},
	5: {"pede": "Dona Cláudia, qual é a última?", "diz": "Senta, que essa é boa.", "boato": true},
	6: {"pede": "Dá um trato no meu cabelo?", "custa": 25_00, "diz": "Prontinho! Nem a sua mãe te reconhece.\nE nem quem tava te procurando.", "suspeita": -8.0},
	7: {"pede": "Leva uns panfletos meus nas tuas entregas?", "custa": 20_00, "diz": "Fechado! Um em cada portão.\nAmanhã o bairro todo sabe da tua pizza.", "popularidade": 4.0},
	8: {"pede": "Some com a gravação da câmera da rua?", "custa": 70_00, "crime": true, "diz": "Que câmera? Que gravação? Erro 404.\nReiniciei tudo, por via das dúvidas.", "suspeita": -15.0},
	K: {"pede": "Faz a minha unha? Tá precisando.", "custa": 15_00, "diz": "Relaxa essa mão... pronto, um brinco!\nVocê até cochilou, viu?", "energia": 20.0},
	K + 1: {"pede": "Pastor, faz uma oração por mim?", "diz": "Já fiz. Era das compridas.\nO que você me contou fica entre nós três.", "suspeita": -4.0, "energia": 5.0},
	K + 2: {"pede": "Dá uma olhada na minha pressão, Neide?", "diz": "Doze por oito, depois do curativo.\nBebe água e para de apanhar por aí.", "vida": 30.0},
	K + 3: {"pede": "Foto com o pizzaiolo? Dez reais, my friend!", "diz": "Oh, yes! Muito típico! Toma dez reais.\nMinha mãe vai amar esse chapéu.", "dinheiro": 10_00},
}


static func pode(quem: int) -> bool:
	return LISTA.has(quem) and Estado.jeitos.get(quem, 0) != Relogio.dia() and Estado.dinheiro_limpo >= LISTA[quem].get("custa", 0) \
		and (Estado.no_esquema or not LISTA[quem].has("crime"))


## O que aparece nas respostas, com o preço.
static func texto(quem: int) -> String:
	var custa: int = LISTA[quem].get("custa", 0)
	return LISTA[quem].pede + (" (%s)" % Estado.em_reais(custa).trim_suffix(",00") if custa else "")


## Faz e devolve o que a pessoa diz. Sorte vai de 0 a 1.
static func fazer(quem: int, sorte: float) -> String:
	var j: Dictionary = LISTA[quem]
	Estado.jeitos[quem] = Relogio.dia()
	if j.has("custa"):
		Estado.pagar(j.custa, false, Falas.NOMES[quem])
	Estado.contar("jeito")
	if sorte >= j.get("chance", 1.0):
		return j.errado
	if j.has("dinheiro"):
		Estado.ganhar(j.dinheiro, false, Falas.NOMES[quem])
	Estado.agradar(j.get("popularidade", 0.0))
	Estado.suspeitar(j.get("suspeita", 0.0))
	Estado.vida = minf(Estado.vida + j.get("vida", 0.0), Estado.MAXIMO)
	Estado.energia = minf(Estado.energia + j.get("energia", 0.0), Estado.MAXIMO)
	if j.has("radio"):
		Estado.radio_ate = maxf(Estado.radio_ate, Relogio.minutos + j.radio)
	if j.has("boato"):
		var boato := Boatos.um()
		return j.diz + "\n" + (boato if boato else "O 32 tá de namorada nova. A quarta do ano!")
	return j.diz
