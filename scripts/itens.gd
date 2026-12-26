class_name Itens
## Tudo que dá para carregar no jogo. As marcas são inventadas.
##
## O desenho de cada item fica em arte/itens.png, na mesma ordem desta lista. Para
## criar um item: escreva a linha aqui, desenhe em ferramentas/arte_itens.py e rode.
##
## tipo: comida, cozinha, coisa, semente, ilegal ou arma. preco em centavos; sem preco, não
## está à venda. ilegal: a polícia não pode ver. porcoes: é ingrediente, vem com
## tantas unidades e vai direto para a despensa da pizzaria.
## Semente: folha que dá, segundos para crescer e qual planta de arte/plantas.png.
## Arma: a chance de espantar um assaltante e a que distância. gasta: só um uso. barulho:
## levanta suspeita.
## vira: a muda, plantada, segue como esta semente, e só precisa do tempo que falta.
## sabor: ingrediente que só aparece quando a casa já faz essa pizza.
## Folha: em que pacote vira. Pacote: venda, em dinheiro sujo. respeito: o nível que o
## Paulinho exige para vender.

const LISTA := {
	"leite_estragado": {"tipo": "comida", "barriga": 2, "vida": -5, "nome": "Leite vencido", "texto": "Venceu em março. De qual ano, não dá para ler."},
	"cerveja": {"tipo": "comida", "preco": 6_00, "barriga": 5, "nome": "Cerveja Redonda", "texto": "Latão trincando. Mata a sede, não a fome."},
	"x_tudo": {"tipo": "comida", "preco": 26_00, "barriga": 55, "nome": "X-Tudo", "texto": "Do podrão da esquina. Tem tudo mesmo."},
	"coxinha": {"tipo": "comida", "preco": 7_00, "barriga": 25, "nome": "Coxinha", "texto": "De frango com catupiry. Começa pela ponta."},
	"pao_de_queijo": {"tipo": "comida", "preco": 4_00, "barriga": 15, "nome": "Pão de queijo", "texto": "Receita da vó, lá de Minas."},
	"marmita": {"tipo": "comida", "preco": 22_00, "barriga": 70, "vida": 10, "nome": "Marmita", "texto": "Arroz, feijão, bife e salada."},
	"guarana": {"tipo": "comida", "preco": 5_00, "barriga": 10, "energia": 6, "nome": "Guaraná Tucano", "texto": "Geladinho, com gosto de aniversário."},
	"acai": {"tipo": "comida", "preco": 19_00, "barriga": 35, "vida": 5, "nome": "Açaí na tigela", "texto": "Com banana e granola. Dá uma força."},
	"brigadeiro": {"tipo": "comida", "preco": 3_00, "barriga": 8, "nome": "Brigadeiro", "texto": "Sobrou da festa. Ninguém come um só."},
	"pudim": {"tipo": "comida", "preco": 9_00, "barriga": 20, "nome": "Pudim", "texto": "De leite condensado e sem furinho."},
	"pizza": {"tipo": "comida", "barriga": 30, "nome": "Pizza de ontem", "texto": "Fria é até melhor."},
	"pastel": {"tipo": "comida", "preco": 9_00, "barriga": 25, "nome": "Pastel de feira", "texto": "De vento, com um pouco de carne."},
	"caldo_de_cana": {"tipo": "comida", "preco": 8_00, "barriga": 12, "nome": "Caldo de cana", "texto": "O par perfeito do pastel."},
	"cafezinho": {"tipo": "comida", "preco": 2_00, "barriga": 3, "energia": 20, "nome": "Cafezinho", "texto": "Coado na hora. Segura o sono por um tempo."},
	"feijoada": {"tipo": "comida", "preco": 36_00, "barriga": 85, "vida": 5, "energia": -10, "nome": "Feijoada", "texto": "De sábado. Depois, só dormindo."},
	"espetinho": {"tipo": "comida", "preco": 8_00, "barriga": 20, "nome": "Espetinho", "texto": "Dizem que é de carne."},
	"picole": {"tipo": "comida", "preco": 4_00, "barriga": 6, "nome": "Picolé de limão", "texto": "Derrete em um minuto nesse calor."},
	"pacoca": {"tipo": "comida", "preco": 1_50, "barriga": 7, "nome": "Paçoca", "texto": "Esfarela inteira antes da boca."},
	"cachaca": {"tipo": "comida", "preco": 15_00, "barriga": 2, "energia": -10, "nome": "Cachaça Péssima Ideia", "texto": "O nome já avisa."},
	"agua_de_coco": {"tipo": "comida", "preco": 7_00, "barriga": 8, "vida": 5, "nome": "Água de coco", "texto": "Direto do coco, com canudinho."},
	"banana": {"tipo": "comida", "preco": 1_00, "barriga": 12, "vida": 2, "nome": "Banana", "texto": "Preço de banana mesmo."},
	"polvilho": {"tipo": "comida", "preco": 6_00, "barriga": 9, "nome": "Biscoito de polvilho", "texto": "Sabor praia e trânsito parado."},
	"miojo": {"tipo": "comida", "preco": 3_00, "barriga": 28, "nome": "Miojo", "texto": "Três minutos. Janta de fim de mês."},

	"farinha": {"tipo": "cozinha", "preco": 10_00, "porcoes": 5, "nome": "Farinha de trigo", "texto": "A base de toda massa fina."},
	"queijo": {"tipo": "cozinha", "preco": 38_00, "porcoes": 5, "nome": "Queijo muçarela", "texto": "Peça inteira. Com ç, sim."},
	"molho": {"tipo": "cozinha", "preco": 8_00, "porcoes": 5, "nome": "Molho de tomate", "texto": "Finge que é caseiro."},
	"calabresa": {"tipo": "cozinha", "preco": 20_00, "porcoes": 5, "nome": "Calabresa", "texto": "O sabor mais pedido do bairro."},
	"manjericao": {"tipo": "cozinha", "preco": 8_00, "porcoes": 5, "nome": "Manjericão", "texto": "Uma planta que dá para mostrar."},
	"presunto": {"tipo": "cozinha", "preco": 25_00, "porcoes": 5, "nome": "Presunto e ovos", "texto": "Metade da portuguesa está aqui."},
	"frango": {"tipo": "cozinha", "preco": 30_00, "porcoes": 5, "nome": "Frango com catupiry", "texto": "Já vem desfiado. Alguém sofreu por você."},
	"requeijao": {"tipo": "cozinha", "sabor": "quatro_queijos", "preco": 35_00, "porcoes": 5, "nome": "Trio de queijos", "texto": "Provolone, parmesão e requeijão. Com a muçarela, quatro."},
	"goiabada": {"tipo": "cozinha", "sabor": "romeu", "preco": 18_00, "porcoes": 5, "nome": "Goiabada cascão", "texto": "A Julieta que faltava para o queijo."},
	"rucula": {"tipo": "cozinha", "sabor": "verde", "preco": 15_00, "porcoes": 5, "nome": "Rúcula", "texto": "Folha verde, cheirosa e, desta vez, permitida."},
	"caixa_pizza": {"tipo": "cozinha", "preco": 2_00, "nome": "Caixa de pizza", "texto": "Na mochila, disfarça os pacotes da polícia."},

	"lanterna": {"tipo": "coisa", "preco": 90_00, "nome": "Lanterna", "texto": "Use para acender e apagar."},
	"chave_de_fenda": {"tipo": "coisa", "preco": 60_00, "nome": "Chave de fenda", "texto": "Na caixa de luz do bunker, faz um gato."},
	"fita": {"tipo": "coisa", "preco": 35_00, "nome": "Fita isolante", "texto": "Na caixa de luz, segura o disjuntor."},
	"pe_de_cabra": {"tipo": "coisa", "preco": 160_00, "nome": "Pé de cabra", "texto": "Abre caixote, gaveta e problema."},
	"cadeado": {"tipo": "coisa", "preco": 90_00, "nome": "Cadeado", "texto": "Para o que ninguém pode abrir."},
	"vassoura": {"tipo": "coisa", "preco": 50_00, "nome": "Vassoura", "texto": "Varre a casa toda e espanta vizinha curiosa."},
	"regador": {"tipo": "coisa", "preco": 80_00, "nome": "Regador", "texto": "Para o manjericão, claro."},
	"adubo": {"tipo": "coisa", "varios": true, "preco": 45_00, "nome": "Adubo", "texto": "A planta cresce mais rápido e dá mais folha."},
	"radinho": {"tipo": "coisa", "preco": 180_00, "nome": "Radinho de pilha", "texto": "Pega futebol, pagode e a frequência da polícia."},
	"chinelo": {"tipo": "coisa", "preco": 55_00, "nome": "Chinelo", "texto": "Míssil de mãe. Mata praga na hora."},
	"bola": {"tipo": "coisa", "preco": 75_00, "nome": "Bola de futebol", "texto": "Na rua, junta o bairro e distrai a polícia."},
	"camisa": {"tipo": "coisa", "preco": 150_00, "nome": "Camisa amarela", "texto": "Use no dia do jogo do Brasil."},
	"raspadinha": {"tipo": "coisa", "varios": true, "preco": 5_00, "nome": "Raspadinha", "texto": "Use para raspar. Vai que dá."},
	"bigode": {"tipo": "coisa", "preco": 60_00, "nome": "Bigode falso", "texto": "Em cima do outro, engana a polícia."},
	"mochila_grande": {"tipo": "coisa", "preco": 380_00, "nome": "Mochila grande", "texto": "Mais 12 lugares: abre no F. A polícia também olha."},

	"semente": {"tipo": "semente", "preco": 35_00, "ilegal": true, "folha": "folha", "crescer": 240.0, "planta": 0, "nome": "Semente de Prensado", "texto": "O mais fraquinho. Barato e sem frescura, bom para começar."},
	"semente_soltinho": {"tipo": "semente", "respeito": 1, "preco": 65_00, "ilegal": true, "folha": "folha_soltinho", "crescer": 270.0, "planta": 1, "nome": "Semente de Soltinho", "texto": "Um degrau acima do prensado. Esse dá para dichavar."},
	"semente_flor": {"tipo": "semente", "respeito": 2, "preco": 115_00, "ilegal": true, "folha": "folha_flor", "crescer": 300.0, "planta": 2, "nome": "Semente de Flor", "texto": "Custa mais, demora mais e vende bem mais."},
	"semente_gringa": {"tipo": "semente", "respeito": 3, "preco": 225_00, "ilegal": true, "folha": "folha_gringa", "crescer": 360.0, "planta": 3, "nome": "Semente de Gringa", "texto": "Veio de avião, com sotaque e tudo. Não deixe secar."},
	"semente_gorila": {"tipo": "semente", "respeito": 4, "preco": 415_00, "ilegal": true, "folha": "folha_gorila", "crescer": 420.0, "planta": 4, "nome": "Semente de Gorila Roxo", "texto": "A melhor que o Paulinho tem. Roxa de verdade, da folha ao botão."},
	"muda": {"tipo": "semente", "vira": "semente", "ilegal": true, "folha": "folha", "crescer": 150.0, "planta": 0, "nome": "Muda de Prensado", "texto": "Presente do Paulinho. Já vem crescidinha."},
	"folha": {"tipo": "ilegal", "ilegal": true, "pacote": "pacote", "nome": "Folha de Prensado", "texto": "Duas dessas fazem um pacote."},
	"folha_soltinho": {"tipo": "ilegal", "ilegal": true, "pacote": "pacote_soltinho", "nome": "Folha de Soltinho", "texto": "Solta na mão, sem precisar de martelo."},
	"folha_flor": {"tipo": "ilegal", "ilegal": true, "pacote": "pacote_flor", "nome": "Folha de Flor", "texto": "O cheiro chega antes dela."},
	"folha_gringa": {"tipo": "ilegal", "ilegal": true, "pacote": "pacote_gringa", "nome": "Folha de Gringa", "texto": "Fala inglês e não paga imposto."},
	"folha_gorila": {"tipo": "ilegal", "ilegal": true, "pacote": "pacote_gorila", "nome": "Folha de Gorila Roxo", "texto": "Roxa assim, nem precisa de lâmpada."},
	"pacote": {"tipo": "ilegal", "ilegal": true, "venda": 50_00, "nome": "Pacote de Prensado", "texto": "Um tijolinho. Tem mais galho do que devia."},
	"pacote_soltinho": {"tipo": "ilegal", "ilegal": true, "venda": 75_00, "nome": "Pacote de Soltinho", "texto": "Muito bem embrulhado para ser orégano."},
	"pacote_flor": {"tipo": "ilegal", "ilegal": true, "venda": 115_00, "nome": "Pacote de Flor", "texto": "Tem freguês que só pede desse."},
	"pacote_gringa": {"tipo": "ilegal", "ilegal": true, "venda": 200_00, "nome": "Pacote de Gringa", "texto": "Vale mais que o seu forno."},
	"pacote_gorila": {"tipo": "ilegal", "ilegal": true, "venda": 340_00, "nome": "Pacote de Gorila Roxo", "texto": "Bate no peito e derruba qualquer um."},
	"nota_falsa": {"tipo": "ilegal", "preco": 30_00, "ilegal": true, "nome": "Nota de três reais", "texto": "Quase perfeita. Tente passar no mercadinho."},
	"relogio_falso": {"tipo": "ilegal", "preco": 50_00, "ilegal": true, "nome": "Relógio do Paraguai", "texto": "Original de outra fábrica. Vende na calçada."},
	"gatonet": {"tipo": "ilegal", "preco": 140_00, "ilegal": true, "nome": "Gatonet", "texto": "Para a TV da pizzaria. O cliente espera mais."},
	"rg_falso": {"tipo": "ilegal", "preco": 220_00, "ilegal": true, "nome": "RG falso", "texto": "Livra você de uma revista. Só uma."},
	"kit_provas": {"tipo": "ilegal", "preco": 350_00, "ilegal": true, "nome": "Kit some-provas", "texto": "Luva, ímã e água sanitária. Para a caixa de provas da delegacia."},

	"estilingue": {"tipo": "arma", "preco": 25_00, "acerta": 0.5, "alcance": 220.0, "nome": "Estilingue", "texto": "Acerta de longe, quando acerta."},
	"taco": {"tipo": "arma", "preco": 80_00, "acerta": 0.7, "alcance": 65.0, "nome": "Taco de beisebol", "texto": "Assusta ladrão, e a polícia nem liga."},
	"peixeira": {"tipo": "arma", "preco": 95_00, "ilegal": true, "acerta": 0.8, "alcance": 65.0, "nome": "Peixeira", "texto": "Para peixe. É o que se diz."},
	"soco_ingles": {"tipo": "arma", "preco": 120_00, "ilegal": true, "acerta": 0.85, "alcance": 50.0, "nome": "Soco inglês", "texto": "De inglês não tem nada."},
	"spray": {"tipo": "arma", "preco": 90_00, "ilegal": true, "acerta": 1.0, "alcance": 95.0, "gasta": true, "nome": "Spray de pimenta", "texto": "Mais ardido que vatapá. Só dá um uso."},
	"tres_oitao": {"tipo": "arma", "preco": 1500_00, "ilegal": true, "acerta": 1.0, "alcance": 320.0, "barulho": true, "nome": "Três-oitão", "texto": "Um tiro para o alto resolve. E a rua toda ouve."},

	"caderninho": {"tipo": "coisa", "nome": "Caderninho do Paulinho", "texto": "Metade do bairro está aqui."},
	"pasta": {"tipo": "coisa", "nome": "Pasta da polícia", "texto": "Tem o seu nome na capa."},
}


## Pedaço de arte/itens.png com o desenho do item.
static func regiao(item: String) -> Rect2:
	return Rect2(LISTA.keys().find(item) * 32, 0, 32, 32)


## Destes, só se compra um de cada vez. O que se gasta toda hora tem "varios" na lista.
static func um_so(item: String) -> bool:
	return LISTA[item].tipo in ["coisa", "arma", "ilegal"] and not LISTA[item].has("varios")


static func a_venda(tipo: String) -> Array[String]:
	var nomes: Array[String] = []
	for item: String in LISTA:
		if LISTA[item].tipo == tipo and LISTA[item].has("preco"):
			nomes.append(item)
	return nomes


## "+25 barriga  +5 vida" ou "acerta 70%, de perto". Vazio para o que não faz nada disso.
static func efeito(item: String) -> String:
	if LISTA[item].has("acerta"):
		return "acerta %d%%, de %s" % [roundi(LISTA[item].acerta * 100), "longe" if LISTA[item].alcance > 150.0 else "perto"]
	var partes: Array[String] = []
	for o_que: String in ["barriga", "vida", "energia"]:
		if LISTA[item].get(o_que, 0) != 0:
			partes.append("%+d %s" % [LISTA[item][o_que], o_que])
	return "  ".join(partes)
