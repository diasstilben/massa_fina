class_name Itens
## Tudo que dá para carregar no jogo. As marcas são inventadas.
##
## O desenho de cada item fica em arte/itens.png, na mesma ordem desta lista. Para
## criar um item: escreva a linha aqui, desenhe em ferramentas/arte_itens.py e rode.
##
## tipo: comida, cozinha, coisa, ilegal ou arma. preco em centavos; sem preco, não
## está à venda. ilegal: a polícia não pode ver. porcoes: é ingrediente, vai direto
## para a cozinha da pizzaria e dá para tantas pizzas.

const LISTA := {
	"cerveja": {"tipo": "comida", "preco": 6_00, "barriga": 5, "nome": "Cerveja Redonda", "texto": "Latão trincando. Mata a sede, não a fome."},
	"x_tudo": {"tipo": "comida", "preco": 22_00, "barriga": 55, "nome": "X-Tudo", "texto": "Do podrão da esquina. Tem tudo mesmo."},
	"coxinha": {"tipo": "comida", "preco": 7_00, "barriga": 25, "nome": "Coxinha", "texto": "De frango com catupiry. Começa pela ponta."},
	"pao_de_queijo": {"tipo": "comida", "preco": 4_00, "barriga": 15, "nome": "Pão de queijo", "texto": "Receita da vó, lá de Minas."},
	"marmita": {"tipo": "comida", "preco": 18_00, "barriga": 70, "vida": 10, "nome": "Marmita", "texto": "Arroz, feijão, bife e salada."},
	"guarana": {"tipo": "comida", "preco": 5_00, "barriga": 10, "nome": "Guaraná Tucano", "texto": "Geladinho, com gosto de aniversário."},
	"acai": {"tipo": "comida", "preco": 16_00, "barriga": 35, "vida": 5, "nome": "Açaí na tigela", "texto": "Com banana e granola. Dá uma força."},
	"brigadeiro": {"tipo": "comida", "preco": 3_00, "barriga": 8, "nome": "Brigadeiro", "texto": "Sobrou da festa. Ninguém come um só."},
	"pudim": {"tipo": "comida", "preco": 9_00, "barriga": 20, "nome": "Pudim", "texto": "De leite condensado e sem furinho."},
	"pizza": {"tipo": "comida", "barriga": 30, "nome": "Pizza de ontem", "texto": "Fria é até melhor."},
	"pastel": {"tipo": "comida", "preco": 9_00, "barriga": 25, "nome": "Pastel de feira", "texto": "De vento, com um pouco de carne."},
	"caldo_de_cana": {"tipo": "comida", "preco": 8_00, "barriga": 12, "nome": "Caldo de cana", "texto": "O par perfeito do pastel."},
	"cafezinho": {"tipo": "comida", "preco": 2_00, "barriga": 3, "vida": 2, "nome": "Cafezinho", "texto": "Coado na hora, no copo americano."},
	"feijoada": {"tipo": "comida", "preco": 30_00, "barriga": 85, "vida": 5, "nome": "Feijoada", "texto": "De sábado. Depois, só dormindo."},
	"espetinho": {"tipo": "comida", "preco": 8_00, "barriga": 20, "nome": "Espetinho", "texto": "Dizem que é de carne."},
	"picole": {"tipo": "comida", "preco": 4_00, "barriga": 6, "nome": "Picolé de limão", "texto": "Derrete em um minuto nesse calor."},
	"pacoca": {"tipo": "comida", "preco": 1_50, "barriga": 7, "nome": "Paçoca", "texto": "Esfarela inteira antes da boca."},
	"cachaca": {"tipo": "comida", "preco": 15_00, "barriga": 2, "nome": "Cachaça Péssima Ideia", "texto": "O nome já avisa."},
	"agua_de_coco": {"tipo": "comida", "preco": 7_00, "barriga": 8, "vida": 5, "nome": "Água de coco", "texto": "Direto do coco, com canudinho."},
	"banana": {"tipo": "comida", "preco": 1_00, "barriga": 12, "vida": 2, "nome": "Banana", "texto": "Preço de banana mesmo."},
	"polvilho": {"tipo": "comida", "preco": 6_00, "barriga": 9, "nome": "Biscoito de polvilho", "texto": "Sabor praia e trânsito parado."},
	"miojo": {"tipo": "comida", "preco": 3_00, "barriga": 28, "nome": "Miojo", "texto": "Três minutos. Janta de fim de mês."},

	"farinha": {"tipo": "cozinha", "preco": 6_00, "porcoes": 5, "nome": "Farinha de trigo", "texto": "A base de toda massa fina."},
	"queijo": {"tipo": "cozinha", "preco": 25_00, "porcoes": 5, "nome": "Queijo muçarela", "texto": "Peça inteira. Com ç, sim."},
	"molho": {"tipo": "cozinha", "preco": 5_00, "porcoes": 5, "nome": "Molho de tomate", "texto": "Finge que é caseiro."},
	"calabresa": {"tipo": "cozinha", "preco": 14_00, "porcoes": 5, "nome": "Calabresa", "texto": "O sabor mais pedido do bairro."},
	"manjericao": {"tipo": "cozinha", "preco": 3_00, "porcoes": 5, "nome": "Manjericão", "texto": "Uma planta que dá para mostrar."},
	"presunto": {"tipo": "cozinha", "preco": 12_00, "porcoes": 5, "nome": "Presunto e ovos", "texto": "Metade da portuguesa está aqui."},
	"frango": {"tipo": "cozinha", "preco": 16_00, "porcoes": 5, "nome": "Frango com catupiry", "texto": "Já vem desfiado. Alguém sofreu por você."},
	"caixa_pizza": {"tipo": "cozinha", "preco": 2_00, "nome": "Caixa de pizza", "texto": "Cabe uma pizza. Ou outra coisa."},

	"lanterna": {"tipo": "coisa", "preco": 35_00, "nome": "Lanterna", "texto": "Use para acender e apagar."},
	"chave_de_fenda": {"tipo": "coisa", "preco": 12_00, "nome": "Chave de fenda", "texto": "Resolve metade dos problemas."},
	"fita": {"tipo": "coisa", "preco": 8_00, "nome": "Fita isolante", "texto": "Resolve a outra metade."},
	"pe_de_cabra": {"tipo": "coisa", "preco": 45_00, "nome": "Pé de cabra", "texto": "Para abrir caixotes. Só caixotes."},
	"cadeado": {"tipo": "coisa", "preco": 20_00, "nome": "Cadeado", "texto": "Para o que ninguém pode abrir."},
	"vassoura": {"tipo": "coisa", "preco": 15_00, "nome": "Vassoura", "texto": "Atrás da porta, espanta visita."},
	"regador": {"tipo": "coisa", "preco": 18_00, "nome": "Regador", "texto": "Para o manjericão, claro."},
	"adubo": {"tipo": "coisa", "preco": 22_00, "nome": "Adubo", "texto": "Cheira mal, mas funciona."},
	"radinho": {"tipo": "coisa", "preco": 40_00, "nome": "Radinho de pilha", "texto": "Pega só futebol e pagode."},
	"chinelo": {"tipo": "coisa", "preco": 25_00, "nome": "Chinelo", "texto": "Calçado e míssil de mãe."},
	"bola": {"tipo": "coisa", "preco": 30_00, "nome": "Bola de futebol", "texto": "Quem é dono da bola joga."},
	"camisa": {"tipo": "coisa", "preco": 60_00, "nome": "Camisa amarela", "texto": "Usada de quatro em quatro anos."},
	"raspadinha": {"tipo": "coisa", "preco": 5_00, "nome": "Raspadinha", "texto": "Use para raspar. Vai que dá."},
	"bigode": {"tipo": "coisa", "preco": 10_00, "nome": "Bigode falso", "texto": "Para pôr em cima do outro."},

	"semente": {"tipo": "ilegal", "preco": 20_00, "ilegal": true, "nome": "Semente estranha", "texto": "Verde-água. Não é de manjericão."},
	"folha": {"tipo": "ilegal", "ilegal": true, "nome": "Folha verde-água", "texto": "Colhida lá nos fundos."},
	"pacote": {"tipo": "ilegal", "ilegal": true, "nome": "Pacote suspeito", "texto": "Muito bem embrulhado para ser orégano."},
	"nota_falsa": {"tipo": "ilegal", "preco": 30_00, "ilegal": true, "nome": "Nota de três reais", "texto": "Quase perfeita."},
	"relogio_falso": {"tipo": "ilegal", "preco": 50_00, "ilegal": true, "nome": "Relógio do Paraguai", "texto": "Original de fábrica. De outra fábrica."},
	"gatonet": {"tipo": "ilegal", "preco": 90_00, "ilegal": true, "nome": "Gatonet", "texto": "Todos os canais, nenhuma conta."},
	"rg_falso": {"tipo": "ilegal", "preco": 150_00, "ilegal": true, "nome": "RG falso", "texto": "A foto nem parece com você."},

	"estilingue": {"tipo": "arma", "preco": 15_00, "nome": "Estilingue", "texto": "Terror das vidraças da rua."},
	"taco": {"tipo": "arma", "preco": 50_00, "nome": "Taco de bete", "texto": "Também serve para jogar bete."},
	"peixeira": {"tipo": "arma", "preco": 60_00, "ilegal": true, "nome": "Peixeira", "texto": "Para peixe. É o que se diz."},
	"soco_ingles": {"tipo": "arma", "preco": 80_00, "ilegal": true, "nome": "Soco inglês", "texto": "De inglês não tem nada."},
	"spray": {"tipo": "arma", "preco": 70_00, "ilegal": true, "nome": "Spray de pimenta", "texto": "Mais ardido que vatapá."},
	"tres_oitao": {"tipo": "arma", "preco": 900_00, "ilegal": true, "nome": "Três-oitão", "texto": "Velho, pesado e uma péssima ideia."},
}


## Pedaço de arte/itens.png com o desenho do item.
static func regiao(item: String) -> Rect2:
	return Rect2(LISTA.keys().find(item) * 32, 0, 32, 32)


static func a_venda(tipo: String) -> Array[String]:
	var nomes: Array[String] = []
	for item: String in LISTA:
		if LISTA[item].tipo == tipo and LISTA[item].has("preco"):
			nomes.append(item)
	return nomes


## "+25 barriga  +5 vida", ou vazio para o que não se come.
static func efeito(item: String) -> String:
	var partes: Array[String] = []
	for o_que: String in ["barriga", "vida"]:
		if LISTA[item].get(o_que, 0) > 0:
			partes.append("+%d %s" % [LISTA[item][o_que], o_que])
	return "  ".join(partes)
