class_name Falas
## O que cada um diz. Para criar uma conversa nova, é só pôr mais uma linha.
##
## Cada conversa tem a fala da pessoa, depois a resposta simpática com a reação dela, e
## por último a grosseira com a reação.

## Na ordem das aparências de arte/gente.png: nove do bairro, dois policiais, o suspeito, o Zé e quem
## mais aparece na história.
const NOMES: Array[String] = ["Juninho", "Bruna", "Tião", "Marquinhos", "Seu Jorge", "Cláudia", "Val", "Dudu", "Rafa",
	"Cabo Nunes", "Sargento Lima", "Sujeito de capuz", "Zé do Beco", "Assaltante",
	"Dona Cida", "Marreco", "Madrinha"]

## No balcão, qualquer um pode dizer.
const CLIENTES := [
	["Fala, irmão, beleza? Pô, o dia tá corrido hoje...", ["Beleza! Relaxa que aqui sai rápido.", "Aí sim, você é dos meus!"], ["Corrido está o meu. Fala logo.", "Eita, acordou virado hoje..."]],
	["Boa! Esse cheiro me puxou lá da esquina.", ["É massa fina, feita na hora!", "Ganhou minha freguesia."], ["É só o forno queimando.", "Nossa, que animador..."]],
	["E aí, meu querido? Hoje só almocei um pão de queijo.", ["Então vou caprichar no recheio!", "Por isso que eu volto sempre."], ["E o que eu tenho com isso?", "Calma, só estava puxando assunto."]],
	["Socorro. Minha sogra chegou de surpresa.", ["Pizza acalma qualquer sogra!", "Deus te ouça, viu?"], ["Problema seu.", "Você ia gostar dela, hein..."]],
	["Rapaz, que calor é esse? Tem ventilador aí?", ["Tem, e tem pizza quentinha também!", "Tá certo, já estou suando mesmo."], ["Quer vento? A rua é ali.", "Credo, que atendimento."]],
	["Saí agora de um ônibus lotado. Eu mereço, né?", ["Merece a maior fatia da casa!", "Falou bonito. Amei."], ["Todo mundo pega ônibus.", "Nossa, valeu pelo carinho."]],
	["Hoje é dia de pagar boleto. Só pizza me salva.", ["Boleto passa, pizza fica!", "Vou mandar fazer uma camiseta disso."], ["Então paga adiantado.", "Eita, que confiança..."]],
	["Acabou o gás lá em casa. Adivinha quem vai fazer a janta?", ["Eu! Deixa comigo.", "Era isso que eu queria ouvir."], ["Um botijão novo?", "Muito engraçado você."]],
	["Prometi começar a dieta segunda-feira.", ["Então aproveita até domingo!", "Você entende de dieta, hein?"], ["Dá para ver que não começou.", "Olha... essa doeu."]],
	["Meu vizinho está de churrasco e não me chamou.", ["Come pizza na janela para ele ver!", "Vingança com borda. Adorei."], ["Eu também não chamaria.", "Já vi que hoje não é meu dia."]],
	["Vim a pé para abrir o apetite. Morri na ladeira.", ["Senta que eu já trago a força!", "Rápido, que eu estou vendo uma luz."], ["Quem mandou não ter carro?", "Nem água você oferece?"]],
	["Fiquei preso no elevador uma hora. Só pensava em pizza.", ["Então ela esperou por você!", "Foi amor de verdade."], ["Devia ter ficado mais um pouco.", "Nossa. Coração de pedra."]],
	["Hoje eu fui promovido! Agora faço o dobro pelo mesmo salário.", ["Parabéns... eu acho! Bora comemorar.", "Bora, que chorar dá fome."], ["Te enganaram direitinho.", "Eu sei. Não precisava falar."]],
	["Meu cachorro comeu a minha janta. E ainda arrotou.", ["Pizza eu seguro longe dele!", "Ele está ali fora me julgando."], ["Bem feito.", "Você não gosta de bicho, né?"]],
	["Falta luz na minha rua. Aqui pelo menos tem.", ["Tem luz, forno e simpatia!", "Está completo o serviço."], ["Está na hora de pagar a conta.", "Eu paguei! Eu acho."]],
	["Minha mãe disse que a pizza dela é melhor.", ["Contra mãe eu nem discuto!", "Resposta certa. Mãe é mãe."], ["Então vai comer na casa dela.", "Vou contar isso para ela, viu?"]],
	["Você viu a novela ontem? O gêmeo era o vilão!", ["Não conta o final, por favor!", "Tá bom, tá bom. Mas foi forte."], ["Eu trabalho, sabia?", "Nossa, só estava conversando."]],
	["Achei cinquenta reais no bolso da calça velha!", ["Isso é um sinal: pizza!", "Foi o que eu pensei!"], ["Devem ser meus.", "Hahaha... não. São meus mesmo."]],
	["Fui cortar só as pontinhas do cabelo. Olha isso.", ["Ficou ótimo! Combinou com você.", "Você mente muito bem. Obrigado!"], ["Cortou com o quê? Garfo?", "Vou comer chorando agora."]],
	["Está ameaçando chuva, e a roupa está no varal.", ["Vou correr com o seu pedido!", "Corre que eu vi um relâmpago."], ["Vai lavar de novo, então.", "Que boca, hein?"]],
]

## Só essa pessoa diz.
const DE_CADA_UM := {
	"Juninho": [
		["Bom dia, chefe! Faltei na aula para vir aqui.", ["Come e volta correndo para a escola!", "Você parece a minha mãe falando."], ["Problema da sua mãe.", "Ela disse isso de você também."]],
		["Estou juntando dinheiro para uma bicicleta igual à sua.", ["Boa! Hoje capricho no seu queijo.", "Valeu! Economia com queijo rende mais."], ["Vai demorar, hein?", "Pô, nem para dar uma força."]],
		["Meu canal tem três inscritos. Posso filmar a pizza?", ["Pode! Filma o meu lado bonito.", "Vai bombar. Quatro inscritos, fácil."], ["Nem pensar. Guarda isso.", "Perdeu a chance de ficar famoso."]],
	],
	"Bruna": [
		["Estou estudando para a prova. Meu cérebro pediu queijo.", ["Queijo é alimento de gênio!", "Vou colocar isso na redação."], ["Desiste que é mais fácil.", "Motivação zero, hein?"]],
		["Terminei o namoro hoje. Quero uma pizza só minha.", ["Pizza nunca some sem responder!", "Hahaha! Verdade. Ela fica."], ["Aposto que a culpa foi sua.", "Uau. Obrigada, viu?"]],
		["Pintei a cozinha de laranja e combinou com o meu cabelo.", ["Deve ter ficado linda!", "Ficou! Só não acho mais o gato, que é laranja."], ["Que mau gosto.", "Falou o homem do chapéu branco."]],
	],
	"Tião": [
		["Vinte anos de táxi e nunca vi um buraco igual ao da esquina.", ["Aquele já tem até nome!", "É o Osvaldo. Fez dois anos ontem."], ["Aprende a desviar.", "Desviar dele cai no outro, amigo."]],
		["Peguei um passageiro que cantou a viagem inteira.", ["Pelo menos era afinado?", "Era não. Mas cantava com fé."], ["Coitado dele.", "Coitado de mim, isso sim!"]],
		["No meu tempo a pizza custava dois reais.", ["E o recheio era a metade!", "Isso é verdade. Era quase um pão."], ["No seu tempo tinha dinossauro.", "Respeita, moleque!"]],
	],
	"Marquinhos": [
		["Opa, chefia! Meu time perdeu de novo.", ["Aqui a massa cura até derrota.", "Só você para me fazer rir!"], ["Também, com aquele time...", "Pô, até você?"]],
		["Domingo tem pelada. Falta goleiro. E aí?", ["Eu defendo até pênalti com a pá!", "Fechado! Leva a pá."], ["Só jogo com quem sabe.", "Já vi que é perna de pau."]],
		["Fiz um gol de bicicleta ontem. Quer dizer, quase.", ["Quase é o começo do gol!", "Vou tatuar essa frase."], ["Caiu, né?", "...caí. Três dias de gelo."]],
	],
	"Seu Jorge": [
		["Meu joelho está doendo. Vai chover.", ["Então fica aqui no seco com a gente!", "Menino educado. Ainda existe."], ["Vai ao médico, seu Jorge.", "O médico que me mandou comer fora."]],
		["Joguei dominó a tarde toda e perdi para a Cláudia.", ["Ela rouba, todo mundo sabe!", "Eu falei! Eu FALEI!"], ["O senhor joga mal mesmo.", "Aprendi a jogar antes de você nascer."]],
		["Sabe que aqui, antes, era uma sapataria?", ["Por isso a massa tem boa sola!", "Hahaha! Essa eu conto no dominó."], ["E eu com isso?", "Quem não tem passado não tem recheio."]],
	],
	"Cláudia": [
		["Você não sabe da última. A do 32 pintou o portão de roxo.", ["Roxo?! Me conta tudo!", "Depois eu volto com os detalhes."], ["Não gosto de fofoca.", "Fofoca não, informação."]],
		["Vi um movimento estranho nos fundos daqui, viu?", ["É entrega de farinha, dona Cláudia!", "Ah, bom. Então era farinha... sei."], ["A senhora vê coisa demais.", "Eu vejo é tudo, meu filho."]],
		["Ganhei no dominó de novo. O Jorge está de bico.", ["Leva um pedaço para ele fazer as pazes!", "Levo a borda, e olhe lá."], ["Todo mundo diz que a senhora rouba.", "Todo mundo quem? Me dá os nomes."]],
	],
	"Val": [
		["Doze clientes no salão hoje. Não aguento mais secador.", ["Senta, que agora quem atende sou eu!", "Ai, que música para o meu ouvido."], ["Aqui também tem fila.", "Fila? Só tem eu aqui, querido."]],
		["Essa sobrancelha aí... passa no meu salão amanhã.", ["Só se for em troca de pizza!", "Negócio fechado. Sai ganhando você."], ["Cuida da sua.", "Já cuido. E dá para ver, né?"]],
		["Uma cliente pediu para ficar igual à atriz da novela.", ["E ficou?", "Ficou igual... à vilã. Mas gostou."], ["Milagre não existe.", "Existe sim. Custa oitenta reais."]],
	],
	"Dudu": [
		["Dez entregas hoje, e a moto pifou na última.", ["Descansa. A próxima entrega é na sua mesa!", "Ser atendido é bom demais."], ["Anda a pé que faz bem.", "Dez quilômetros? Vai você."]],
		["Se precisar de entregador, eu conheço um ótimo. Eu.", ["Vou lembrar disso quando crescer!", "Cresce logo, que eu tenho boleto."], ["Entregador eu quero um rápido.", "Falou o cara da pizza de vinte minutos."]],
		["Entreguei uma pizza da concorrência. Que tristeza.", ["Aqui você come uma de verdade!", "Já senti o cheiro da diferença."], ["Traidor.", "Trabalho é trabalho, pô!"]],
	],
	"Rafa": [
		["Vim testar se a sua pizza roda. Sou de TI.", ["Já tentou comer e comer de novo?", "Funcionou! Chamado encerrado."], ["Aqui só roda a massa.", "Erro 404: educação não encontrada."]],
		["Trabalho de casa. Faz três dias que não vejo gente.", ["Pois hoje viu a melhor!", "Hahaha! Já vale por uma semana."], ["Dá para notar.", "Estou de camisa limpa, tá?"]],
		["Troquei o café por chá. Estou vendo sons.", ["Você precisa é de carboidrato!", "Finalmente alguém com um diagnóstico."], ["Que frescura.", "Fala baixo que está ecoando em azul."]],
	],
}

## Quando a pizzaria ainda é pouco conhecida, e quando já ficou famosa.
const DESCONHECIDA := [
	["Ué, aqui é pizzaria? Passo na porta todo dia e nunca vi.", ["Abriu faz pouco! Seja bem-vindo.", "Vou contar lá na rua, viu?"], ["Precisa de óculos?", "Acho que agora sei por que está vazia."]],
	["Está meio vazio aqui, né? É boa mesmo?", ["Prova, e depois me conta!", "Gostei da confiança."], ["Se não gostar, a porta é a mesma.", "Que jeito de conquistar cliente..."]],
	["Vi a placa e resolvi arriscar.", ["Arriscou certo! Vou caprichar.", "Estou torcendo por você."], ["Sem reclamar depois, hein?", "Já estou com medo."]],
]
const FAMOSA := [
	["Até que enfim! Só se fala dessa pizzaria no bairro.", ["Fala bem ou fala mal?", "Bem! Até a minha sogra elogiou."], ["Eu sei. Estou cansado.", "A fama subiu à cabeça, foi?"]],
	["Vim lá do outro lado da cidade só para provar!", ["Então hoje a borda é por minha conta!", "Já valeu o ônibus."], ["Podia ter ficado por lá.", "Duas horas de viagem para isso..."]],
	["Tira uma foto comigo? Minha prima não vai acreditar.", ["Claro! Faz pose de pizza.", "Ficou ótima! Vou postar agora."], ["Foto é dez reais.", "Virou artista mesmo, hein?"]],
]

## Às vezes a conversa continua: a fala e as respostas. Cada resposta tem o texto, a
## reação e se ela agrada (1), tanto faz (0) ou irrita (-1).
const SEGUNDAS := [
	["Me tira uma dúvida: ketchup na pizza, pode?", [["Aqui cada um é feliz do seu jeito.", "Sábio. Muito sábio.", 1], ["Pode. Mas eu vou fingir que não vi.", "Hahaha! Justo.", 1], ["Pode, lá fora.", "Eita, mexi num assunto sério.", -1]]],
	["E a borda, você come ou deixa?", [["A borda é a melhor parte!", "Sabia que você era gente boa.", 1], ["Depende do dia.", "Resposta de político.", 0], ["Quem deixa a borda nem devia entrar.", "Eu deixo... desculpa por existir.", -1]]],
	["Você faz isso há muito tempo?", [["Desde que me entendo por massa!", "Essa foi péssima. Adorei.", 1], ["Tempo suficiente.", "Misterioso você, hein?", 0], ["Vai fazer entrevista agora?", "Só queria ser simpático...", -1]]],
	["Que chapéu bonito. Onde comprou?", [["Era do meu avô, pizzaiolo também.", "Que história linda, rapaz.", 1], ["Veio junto com o forno.", "Promoção boa essa.", 0], ["Não está à venda.", "Calma, eu nem queria tanto assim.", -1]]],
	["Será que chove hoje?", [["Se chover, a pizza esquenta!", "Olha aí, poeta da massa.", 1], ["Um joelho amigo me disse que sim.", "Joelho não falha!", 1], ["Tenho cara de previsão do tempo?", "Tem cara é de tempo fechado.", -1]]],
	["O que tem lá nos fundos? Ouvi um barulho.", [["É a máquina de lavar. Avental suja muito!", "Ah, faz sentido.", 1], ["Rato não é. Eu acho.", "Não sei se eu fico tranquilo...", 0], ["Nada. Por quê? Quem quer saber?", "Ninguém! Esquece que eu perguntei.", -1]]],
	["Aceita uma sugestão? Pizza de feijoada.", [["Anotado! Você vai ser o primeiro a provar.", "Vou ficar rico em ideia.", 1], ["Vou pensar com carinho.", "Pensa. É o futuro.", 0], ["Que nojo.", "Visionário nunca é entendido.", -1]]],
	["Meia muçarela, meia nada: sai mais barato?", [["Sai mais triste, isso sim!", "Hahaha! Então inteira.", 1], ["O preço é o mesmo.", "Não custava tentar.", 0], ["Pão-duro.", "Eu chamo de planejamento.", -1]]],
	["Se eu comer tudo sozinho, você me julga?", [["Julgo não, aplaudo!", "Então prepara as palmas.", 1], ["Aqui ninguém viu nada.", "Discrição total. Gostei.", 1], ["Julgo sim.", "Vou comer de costas para você.", -1]]],
	["Tem lugar para sentar longe da janela? Devo dinheiro para um ali.", [["Fica tranquilo, eu te aviso se ele vier!", "Você é um anjo de avental.", 1], ["Senta onde quiser.", "Vou de óculos escuros, então.", 0], ["Vou contar para ele.", "Você não faria isso... faria?", -1]]],
	["Hoje é meu aniversário, sabia?", [["Parabéns! Hoje a fatia maior é sua!", "Ah, assim eu choro.", 1], ["Parabéns.", "Valeu, valeu.", 0], ["E eu ganho o quê com isso?", "Nem um parabéns...", -1]]],
	["Você dorme alguma hora?", [["Durmo sonhando com queijo!", "Sonho bom da peste.", 1], ["Pouco. Pizzaria dá trabalho.", "Força aí, guerreiro.", 1], ["Dormiria se você pedisse logo.", "Tá bom, tá bom! Já vou pedir.", -1]]],
]

const PEDIDOS: Array[String] = ["Pô, quero uma pizza de %s.", "Então me vê uma de %s, por favor.", "Hoje eu vou de %s!", "Manda uma de %s, no capricho.",
	"Já decidi: %s.", "Meu coração pediu %s.", "Sai uma de %s aí?", "Vou de %s, que não tem erro.", "Uma de %s. E não economiza no recheio!"]
const VOLTANDO: Array[String] = ["Então, como eu dizia...", "Achei que você tinha me esquecido aqui.", "Voltou! Então vamos lá."]

## Na hora em que a pizza chega à mesa, no balão da pessoa.
const RECEBEU_BEM: Array[String] = ["Que cheiro bom!", "Aí sim!", "Que rapidez!", "Nota dez!", "Já chegou? Amei!", "Olha esse queijo!"]
const RECEBEU: Array[String] = ["Opa, valeu!", "Até que enfim!", "Bora comer!", "Estava com fome!"]
const RECEBEU_MAL: Array[String] = ["Hum. Tá.", "Demorou, hein?", "Pelo menos veio."]
const DESISTIU: Array[String] = ["Cansei! Vou embora.", "Nunca mais volto!", "Vou contar pra rua toda!", "Que demora! Fui."]

## Com policial, a resposta mexe na suspeita.
const POLICIAIS := [
	["Opa, cidadão. Movimento bom, hein?", ["Graças a Deus e ao catupiry!", "Haha! Assim que é bom."], ["Por quê? Quem falou?", "Calma... eu só perguntei."]],
	["O que tem naquela porta dos fundos?", ["Farinha, vassoura e um rato chamado Beto.", "Manda um abraço para o Beto."], ["Que porta? Não tem porta nenhuma.", "Hum. Estou olhando para ela."]],
	["Esse cheiro diferente aí... o que é?", ["É o orégano da casa, seu guarda!", "E que orégano!"], ["Que cheiro? Não tem cheiro!", "Sei... interessante."]],
	["Plantão de doze horas. Estou só o pó da farinha.", ["Senta, que o descanso é por minha conta!", "Você é um cidadão de bem."], ["Doze horas aqui na frente?!", "Na cidade toda. Por que o susto?"]],
	["A conta de luz daqui deve ser alta, né?", ["Forno elétrico, geladeira... nem me fala!", "Nem me fala, a de casa também."], ["Quem te mostrou a minha conta?", "Ninguém. Mas agora eu quero ver."]],
	["Andam falando de um sujeito de capuz por aqui.", ["Com esse frio, até eu uso capuz!", "Verdade. Minha mãe também."], ["Eu não conheço ninguém de capuz!", "Eu nem perguntei se conhecia."]],
	["Vi você saindo dos fundos sujo de terra.", ["É a minha horta de manjericão!", "Fresquinho faz diferença mesmo."], ["Não era eu. Era meu irmão gêmeo.", "Irmão gêmeo. Vou anotar aqui."]],
	["Meu parceiro acha que você esconde alguma coisa.", ["Escondo sim: a receita do molho!", "Haha! Essa ninguém arranca."], ["O que ele sabe?!", "Ele... não sabe nada. Mas eu já desconfio."]],
	["Você tem alvará, não tem?", ["Está ali na parede, do lado do santo!", "Com santo e alvará, tudo certo."], ["Alva... o quê?", "Alvará. Com A de averiguar."]],
	["Fui eu que multei um Besouro azul na sua porta.", ["Lei é lei! Vai um guaraná?", "Aceito. Sem compromisso, claro."], ["Não tem coisa melhor para fazer?", "Tem. Posso começar por aqui."]],
]
const BOA_COM_POLICIAL := -2.0
const RUIM_COM_POLICIAL := 4.0

const SUSPEITOS: Array[String] = [
	"E aí... tranquilo? Um amigo meu disse que aqui tem uma pizza diferente.",
	"Psiu. É aqui que vende a... especial da casa?",
	"Ô, do chapéu. O Zé me mandou aqui. Você sabe do que eu estou falando.",
	"Eu não vim pela pizza. Se é que você me entende.",
	"A coruja canta à meia-noite. ...É a senha. Não é? O Zé disse que era.",
	"Finge que está me mostrando o cardápio. Isso. Agora: tem da boa?",
	"Não olha agora, mas eu estou de capuz. É para ninguém me notar.",
	"Minha avó está com uma dor nas costas... e só melhora com a especial.",
	"Quero uma pizza sem massa, sem molho e sem queijo. Entendeu?",
	"Já é a terceira pizzaria que eu entro. Nas outras me deram orégano.",
]
## A proposta do Zé, na primeira vez que ele aparece.
const ZE := {
	"chegada": "E aí, do chapéu! Zé do Beco, prazer. Loja bonita... e vazia.\nTô com um negócio bom ali, se você quiser sair do aperto.",
	"explica": "Embaixo da sua cozinha tem um bunker. Usa ele para plantar.\nEu te arrumo a semente e mando os fregueses. Você cuida do resto.",
	"medo": "Só dá se pegarem. Tranca os fundos e anda na linha.\nE cadeia por cadeia, o aluguel já te prendeu, né?",
	"ganho": "Um pacote rende mais que quatro pizzas. E o aluguel já vence, né?\nNinguém desconfia de uma pizzaria. É a fachada perfeita.",
	"fechou": "Sabia que você era esperto! Deixei duas sementes no baú do bunker.\nVai pelos fundos da cozinha. Eu te explico cada passo.",
	"ja_sabe": "Ah, então você é do ramo! Melhor ainda.\nTem duas sementes no baú do bunker. O resto é contigo, parceiro.",
}
const ASSALTO: Array[String] = ["Perdeu, perdeu! Passa a mercadoria.\nE sem gracinha, que eu estou nervoso.", "Boa noite. Isso aqui é um assalto, com todo o respeito.\nVai passando tudo o que tem na mochila."]
const REVISTA := "Parado aí, cidadão! Mochila no chão.\nO que é que tem aí dentro?"
const ACEITA: Array[String] = ["Sei do que você está falando.", "Fala baixo. Quanto você quer?", "Chegou no lugar certo."]
const RECUSA: Array[String] = ["Aqui só vende pizza, amigo.", "Não sei de nada. Boa noite."]
const PECHINCHOU: Array[String] = ["Tá caro, hein... mas eu pago. Cadê?", "Você é osso duro. Fechou. Cadê?", "Assim eu vou à falência. Tá bom, cadê?"]
const NAO_PAGOU: Array[String] = ["Tá maluco? É %s ou nada.", "Por esse preço eu planto em casa. %s e pronto.", "Olha a minha cara de rico. %s, no máximo."]

## Na rua. A resposta simpática deixa a pizzaria um pouco mais popular.
const NA_RUA := [
	["Opa! Você não é o da pizzaria?", ["Eu mesmo! Aparece lá.", "Vou aparecer, com fome!"], ["Depende. Está cobrando o quê?", "Nada, ué. Que pessoa estranha."]],
	["Está indo trabalhar ou está fugindo do trabalho?", ["Um pouco dos dois!", "Hahaha! Somos dois."], ["Não é da sua conta.", "Tá bom, tá bom. Bom dia para você também."]],
	["O cachorro caramelo da praça sumiu com o meu chinelo.", ["Se eu achar, devolvo os dois!", "O chinelo já serve."], ["Quem manda andar de chinelo?", "O calor, ué."]],
	["Dizem que a polícia anda de olho nesta rua.", ["Que bom, rua segura!", "É... vendo por esse lado."], ["Quem disse? Onde? Quando?", "Calma! Foi só o que eu ouvi."]],
	["A que horas abre a pizzaria mesmo?", ["Das dez às onze da noite. Te espero!", "Já marquei aqui na cabeça."], ["Está escrito na porta.", "Nossa. Perdi até a fome."]],
	["Você conhece todo mundo por aqui?", ["Só quem gosta de pizza. Todo mundo!", "Hahaha! É verdade."], ["Conheço. E evito.", "Anotado. Tchau."]],
	["Olha esse céu. Dá até vontade de não trabalhar.", ["Com pizza no fim do dia, eu aguento!", "Boa ideia. Hoje eu passo lá."], ["Vai vadiar, então.", "Eita. Bom dia, flor do dia."]],
	["Passaram aqui vendendo pamonha. Você ouviu?", ["Ouvi e quase fechei para ir atrás!", "Eu fui! Comi três."], ["Ouvi. Odeio aquele carro.", "Quem odeia pamonha não tem alma."]],
	["Estão falando que você faz a melhor massa da rua.", ["Quem falou ganhou uma borda!", "Fui eu! Fui eu que falei!"], ["Só da rua?", "Humildade passou longe, hein?"]],
	["Me empresta cinco reais? Sexta eu devolvo.", ["Melhor: te dou um desconto na pizza!", "Também serve! Até sexta."], ["Sexta de que ano?", "Poxa, assim magoa."]],
]

## Quem passa perto do personagem na calçada solta uma destas.
const PASSANDO: Array[String] = ["Eita, que fome!", "Opa, bom dia!", "Olha o pizzaiolo!", "Que calor, meu Deus.", "Cadê meu ônibus?", "Hoje tem jogo!",
	"Ó o cheirinho...", "Perdi a chave de novo.", "Já é sexta?", "Que preguiça.", "Tá caro o tomate, né?", "Esqueci o arroz no fogo!"]

## Ainda não ditas, por assunto: ninguém repete antes de passar por todas.
static var _restam: Dictionary[String, Array] = {}


## Uma da lista, sem repetir até acabar.
static func sortear(assunto: String, lista: Array) -> Variant:
	if _restam.get(assunto, []).is_empty():
		_restam[assunto] = range(lista.size())
		_restam[assunto].shuffle()
	return lista[_restam[assunto].pop_back()]


## O que essa pessoa diz ao chegar no balcão.
static func conversa(nome: String, policial: bool, popularidade: float) -> Array:
	if policial:
		return sortear("policial", POLICIAIS)
	var sorte := randf()
	if sorte < 0.4 and DE_CADA_UM.has(nome):
		return sortear(nome, DE_CADA_UM[nome])
	if sorte < 0.55 and popularidade < 20.0:
		return sortear("desconhecida", DESCONHECIDA)
	if sorte < 0.55 and popularidade >= 70.0:
		return sortear("famosa", FAMOSA)
	return sortear("cliente", CLIENTES)
