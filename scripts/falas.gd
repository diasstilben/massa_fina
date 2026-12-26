class_name Falas
## O que cada um diz. Para criar uma conversa nova, é só pôr mais uma linha.
##
## Cada conversa tem a fala da pessoa, depois a resposta simpática com a reação dela, e
## por último a grosseira com a reação.

## Na ordem das aparências de arte/gente.png: nove do bairro, dois policiais, o suspeito, o Paulinho e quem
## mais aparece na história.
const DE_CAPUZ := "Sujeito de capuz"
const NOMES: Array[String] = ["Juninho", "Bruna", "Tião", "Marquinhos", "Seu Jorge", "Cláudia", "Val", "Dudu", "Rafa",
	"Cabo Nunes", "Sargento Lima", "Sujeito de capuz", "Paulinho 24 Horas", "Assaltante",
	"Dona Cida", "Marreco", "Madrinha", "Seu Biu", "Jéssica", "Tonho",
	"Kelly", "Pastor Élio", "Neide", "Gringo", "Delegada Sônia",
	"Surfista", "Moço do terno", "Metaleiro", "Moça da academia", "Mochileiro",
	"Seu Bené", "Dona Lurdes", "Chico"]

## No balcão, qualquer um pode dizer.
const CLIENTES := [
	["Fala, irmão, beleza? Pô, o dia tá uma correria...", ["Suave! Relaxa que aqui sai rapidão.", "Aí sim, tu é dos meus!"], ["Corrido tá o meu. Fala logo.", "Eita, acordou virado hoje..."]],
	["Boa! Esse cheiro me puxou lá da esquina.", ["É massa fina, feita na hora, pô!", "Já me ganhou."], ["É só o forno queimando.", "Nossa, que animador..."]],
	["E aí, meu querido? Hoje só almocei um pão de queijo.", ["Então vou caprichar no recheio!", "É por isso que eu sempre volto."], ["E o que eu tenho com isso?", "Calma, só tava puxando assunto."]],
	["Socorro. Minha sogra chegou de surpresa.", ["Pizza acalma qualquer sogra!", "Deus te ouça, viu?"], ["Se vira, ué.", "Cê ia se dar bem com ela, hein..."]],
	["Rapaz, que calor do cão! Tem ventilador aí?", ["Tem, e tem pizza quentinha também!", "Tá certo, já tô suando mesmo."], ["Quer vento? A rua é ali.", "Credo, que atendimento."]],
	["Saí agora de um ônibus lotado. Eu mereço, né?", ["Merece a maior fatia da casa!", "Falou tudo. Amei."], ["Todo mundo pega ônibus.", "Nossa, valeu pelo carinho."]],
	["Hoje é dia de pagar boleto. Só pizza me salva.", ["Boleto passa, pizza fica!", "Vou mandar fazer uma camiseta disso."], ["Então paga adiantado.", "Eita, que confiança..."]],
	["Acabou o gás lá em casa. Adivinha quem vai fazer a janta?", ["Eu! Deixa comigo.", "Era isso que eu queria ouvir, pô!"], ["Um botijão novo?", "Nossa, que engraçadão."]],
	["Prometi começar a dieta segunda-feira.", ["Então aproveita até domingo!", "Cê manja de dieta, hein?"], ["Dá pra ver que não começou.", "Olha... essa doeu."]],
	["Meu vizinho tá de churrasco e não me chamou.", ["Come pizza na janela pra ele ver!", "Vingança com borda. Adorei."], ["Eu também não chamaria.", "Já vi que hoje não é meu dia, viu."]],
	["Vim a pé pra abrir o apetite. Morri na ladeira.", ["Senta que eu já trago a força!", "Rápido, que eu tô vendo uma luz."], ["Quem mandou não ter carro?", "Nem uma aguinha você oferece?"]],
	["Fiquei preso no elevador uma hora. Só pensava em pizza.", ["Então ela esperou por você!", "Foi amor de verdade."], ["Devia ter ficado mais um pouco.", "Nossa. Coração de pedra."]],
	["Fui promovido! Agora faço o dobro e ganho a mesma coisa.", ["Parabéns... eu acho! Bora comemorar.", "Bora, que chorar dá fome."], ["Te fizeram de otário.", "Eu sei, pô. Não precisava falar."]],
	["Meu cachorro comeu a minha janta. E ainda arrotou.", ["Pizza eu seguro longe dele!", "Ele tá ali fora me julgando."], ["Bem feito.", "Você não gosta de bicho, né?"]],
	["Falta luz na minha rua. Aqui pelo menos tem.", ["Tem luz, forno e simpatia!", "Tá completo o serviço."], ["Tá na hora de pagar a conta.", "Eu paguei! Eu acho."]],
	["Minha mãe disse que a pizza dela é melhor.", ["Contra mãe eu nem discuto!", "Resposta certa. Mãe é mãe."], ["Então vai comer na casa dela.", "Vou contar isso pra ela, viu?"]],
	["Você viu a novela ontem? O gêmeo era o vilão!", ["Não conta o final, por favor!", "Tá bom, tá bom. Mas foi forte."], ["Eu trabalho, sabia?", "Nossa, só tava conversando."]],
	["Achei cinquenta reais no bolso da calça velha!", ["Isso é um sinal, hein: pizza!", "Foi o que eu pensei!"], ["Devem ser meus.", "Hahaha... não. São meus mesmo."]],
	["Fui cortar só as pontinhas do cabelo. Olha isso.", ["Ficou ótimo! Combinou com você.", "Cê mente bem demais. Valeu!"], ["Cortou com o quê? Garfo?", "Vou comer chorando agora."]],
	["Meu filho pediu um dinossauro de aniversário. Um de verdade.", ["Serve um de calabresa?", "Se rugir, eu levo dois."], ["Compra um e pronto.", "Você não tem filho, né?"]],
	["Fiz amizade com o cobrador do ônibus. Ele me conta a vida.", ["E a vida dele é boa?", "Melhor que novela. Ontem teve casamento."], ["Que fim de linha.", "É no fim da linha que ele conta."]],
	["Comprei um tênis pela internet. Veio só o pé esquerdo.", ["Dança só pra um lado, ué!", "Hahaha! Vou virar passista."], ["Isso que dá ser pão-duro.", "Foi caro, tá? Metade do preço... opa."]],
	["Aprendi a fazer pão na quarentena. Nunca deu certo.", ["Massa é paciência. Eu te ensino!", "Sério? Trago o rolo amanhã!"], ["Deu pra perceber.", "Minha vó gostou. Ela não tem dente."]],
	["O síndico proibiu cantar no chuveiro. E eu canto bem!", ["Canta aqui, que a acústica é boa!", "Eeeevidêeencias... tá, parei."], ["O síndico tem razão.", "Você nem me ouviu ainda!"]],
	["Sonhei que ganhava na loteria e acordei com o despertador.", ["Sonho com pizza se realiza na hora!", "Então hoje eu sou milionário."], ["Acorda pra vida.", "Eu acordei. Foi esse o problema."]],
	["Tá ameaçando chuva, e a roupa tá no varal.", ["Vou correr com o seu pedido!", "Corre que eu vi um relâmpago."], ["Vai lavar de novo, então.", "Que boca, hein?"]],
]

## Só essa pessoa diz.
const DE_CADA_UM := {
	"Kelly": [
		["Fiz a unha de quarenta pessoas essa semana. Sei de TUDO.", ["Conta uma, só uma!", "O 32 separou. De novo. Do mesmo."], ["Que linguaruda.", "Linguaruda, não. Bem informada."]],
		["Quer fazer francesinha? Combina com avental.", ["Se durar até o forno, eu quero!", "Com gel dura até briga de galo."], ["Eu tenho cara disso?", "Tem cara de quem rói. Eu vi."]],
		["Meu cabelo era castanho ontem. Hoje acordei decidida.", ["Rosa ficou lindo! Muito você.", "Brigada! Minha mãe chorou. De emoção."], ["Que cor é essa?", "Cor de quem não te perguntou."]],
	],
	"Pastor Élio": [
		["A paz! Vim abençoar essa casa e o meu estômago.", ["Amém! Os dois tão precisando.", "Então capricha no milagre do queijo."], ["Benção paga conta?", "Paga em outra moeda, irmão."]],
		["Sinto um cheiro de pecado nesta cozinha...", ["É a borda recheada, pastor!", "Ah, essa tentação eu conheço."], ["Cheiro de quê?! Não tem nada aqui!", "Calma, irmão. Quem não deve, não sua."]],
		["O sermão de domingo é sobre a mentira. Vai lá?", ["Vou, se puder levar pizza!", "Deus e eu agradecemos."], ["Tá falando de mim?", "Eu falo de todos. Mas agora fiquei curioso."]],
	],
	"Neide": [
		["Plantão de 24 horas no postinho. Me dá qualquer coisa quente.", ["Senta que hoje quem cuida sou eu!", "Vou chorar, e nem é de dor."], ["Tá com uma cara, hein?", "É a cara do SUS, meu bem."]],
		["Tirei um feijão do nariz de um homem de quarenta anos.", ["E ele guardou?", "Guardou. Deu nome."], ["Que nojo, eu vendo comida!", "Eu também acabei de almoçar."]],
		["Vacinou? Tomou o reforço? Bebeu água hoje?", ["Tomei tudo, menos vergonha na cara!", "Essa não tem no posto."], ["Me deixa em paz.", "Pressão alta. Tô vendo daqui."]],
	],
	"Gringo": [
		["Hello! Eu falar muito bem português. Um pizza de caneta.", ["De calabresa? É pra já, my friend!", "Isso! Calabreza! Muito obrigada!"], ["Fala direito.", "Eu estar falando esquerdo?"]],
		["Eu veio por cinco dias. Já ter três anos.", ["O Brasil abraça e não solta!", "Sim! E a visto venceu. Shhh."], ["E não vai embora por quê?", "Pão de queijo, amigo. Pão de queijo."]],
		["Moço de capuz ofereceu orégano a mim. Muito caro orégano!", ["Aqui o orégano é grátis, na pizza!", "Oh! Melhor. Aquele era estranho."], ["Que moço? Cadê?!", "Você ficou vermelho, amigo."]],
	],
	"Juninho": [
		["E aí, chefe! Matei aula pra vir aqui.", ["Come e volta correndo pra escola!", "Você parece a minha mãe falando."], ["Problema da sua mãe.", "Ela disse isso de você também."]],
		["Tô juntando dinheiro pra uma bicicleta.", ["Boa! Hoje capricho no seu queijo.", "Valeu! Economia com queijo rende mais."], ["Vai demorar, hein?", "Pô, nem pra dar uma força."]],
		["Meu canal tem três inscritos. Posso filmar a pizza?", ["Pode! Filma o meu lado bonito.", "Vai bombar. Quatro inscritos, fácil."], ["Nem pensar. Guarda isso.", "Perdeu a chance de ficar famoso."]],
	],
	"Bruna": [
		["Tô estudando pra prova. Meu cérebro pediu queijo.", ["Queijo é alimento de gênio!", "Vou colocar isso na redação."], ["Desiste que é mais fácil.", "Motivação zero, hein?"]],
		["Terminei o namoro hoje. Quero uma pizza só minha.", ["Pizza nunca some sem responder!", "Hahaha! Verdade. Ela fica."], ["Aposto que a culpa foi sua.", "Uau. Obrigada, viu?"]],
		["Pintei a cozinha de laranja e combinou com o meu cabelo.", ["Deve ter ficado linda!", "Ficou! Só não acho mais o gato, que é laranja."], ["Que mau gosto.", "Falou o homem do chapéu branco."]],
	],
	"Tião": [
		["Vinte anos de táxi e nunca vi um buraco igual ao da esquina.", ["Aquele já tem até nome!", "É o Osvaldo. Fez dois anos ontem."], ["Aprende a desviar.", "Desviar dele cai no outro, amigo."]],
		["Peguei um passageiro que cantou a viagem inteira.", ["Pelo menos era afinado?", "Era não. Mas cantava com fé."], ["Coitado dele.", "Coitado de mim, isso sim!"]],
		["No meu tempo a pizza custava dois reais.", ["E o recheio era a metade!", "Isso é verdade. Era quase um pão."], ["No seu tempo tinha dinossauro.", "Respeita, moleque!"]],
	],
	"Marquinhos": [
		["Opa, chefia! Meu time perdeu de novo.", ["Aqui a massa cura até derrota.", "Só você pra me fazer rir!"], ["Também, com aquele time...", "Pô, até você?"]],
		["Domingo tem pelada. Falta goleiro. E aí?", ["Eu defendo até pênalti com a pá!", "Fechado! Leva a pá."], ["Só jogo com quem sabe.", "Já vi que é perna de pau."]],
		["Fiz um gol de bicicleta ontem. Quer dizer, quase.", ["Quase é o começo do gol!", "Vou tatuar essa frase."], ["Caiu, né?", "...caí. Três dias de gelo."]],
	],
	"Seu Jorge": [
		["Meu joelho tá doendo. Vai chover.", ["Então fica aqui no seco com a gente!", "Menino educado. Ainda existe."], ["Vai ao médico, seu Jorge.", "O médico que me mandou comer fora."]],
		["Joguei dominó a tarde toda e perdi pra Cláudia.", ["Ela rouba, todo mundo sabe!", "Eu falei! Eu FALEI!"], ["O senhor joga mal mesmo.", "Aprendi a jogar antes de você nascer."]],
		["Sabe que aqui, antes, era uma sapataria?", ["Por isso a massa tem boa sola!", "Hahaha! Essa eu conto no dominó."], ["E eu com isso?", "Quem não tem passado não tem recheio."]],
	],
	"Cláudia": [
		["Você não sabe da última. A do 32 pintou o portão de roxo.", ["Roxo?! Me conta tudo!", "Depois eu volto com os detalhes."], ["Não gosto de fofoca.", "Fofoca não, informação."]],
		["Vi um movimento estranho nos fundos daqui, viu?", ["É entrega de farinha, dona Cláudia!", "Ah, bom. Então era farinha... sei."], ["A senhora vê coisa demais.", "Eu vejo é tudo, meu filho."]],
		["Ganhei no dominó de novo. O Jorge tá de bico.", ["Leva um pedaço pra ele fazer as pazes!", "Levo a borda, e olhe lá."], ["Todo mundo diz que a senhora rouba.", "Todo mundo quem? Me dá os nomes."]],
	],
	"Val": [
		["Doze clientes no salão hoje. Não aguento mais secador.", ["Senta, que agora quem atende sou eu!", "Ai, que música pro meu ouvido."], ["Aqui também tem fila.", "Fila? Só tem eu aqui, querido."]],
		["Essa sobrancelha aí... passa no meu salão amanhã.", ["Só se for em troca de pizza!", "Negócio fechado. Sai ganhando você."], ["Cuida da sua.", "Já cuido. E dá pra ver, né?"]],
		["Uma cliente pediu pra ficar igual à atriz da novela.", ["E ficou?", "Ficou igual... à vilã. Mas gostou."], ["Milagre não existe.", "Existe sim. Custa oitenta reais."]],
	],
	"Dudu": [
		["Dez entregas hoje, e a moto pifou na última.", ["Descansa. A próxima entrega é na sua mesa!", "Ser atendido é bom demais."], ["Anda a pé que faz bem.", "Dez quilômetros? Vai você."]],
		["Se precisar de entregador, eu conheço um ótimo. Eu.", ["Vou lembrar disso quando crescer!", "Cresce logo, que eu tenho boleto."], ["Entregador eu quero um rápido.", "Falou o cara da pizza de vinte minutos."]],
		["Entreguei uma pizza da concorrência. Que tristeza.", ["Aqui você come uma de verdade!", "Já senti o cheiro da diferença."], ["Traidor.", "Trabalho é trabalho, pô!"]],
	],
	"Rafa": [
		["Vim testar se a sua pizza roda. Sou de TI.", ["Já tentou comer e comer de novo?", "Funcionou! Chamado encerrado."], ["Aqui só roda a massa.", "Erro 404: educação não encontrada."]],
		["Trabalho de casa. Faz três dias que não vejo gente.", ["Pois hoje viu a melhor!", "Hahaha! Já vale por uma semana."], ["Dá pra notar.", "Tô de camisa limpa, tá?"]],
		["Troquei o café por chá. Tô vendo sons.", ["Você precisa é de carboidrato!", "Finalmente alguém com um diagnóstico."], ["Que frescura.", "Fala baixo que tá ecoando em azul."]],
	],
}

## Quando a pizzaria ainda é pouco conhecida, e quando já ficou famosa.
const DESCONHECIDA := [
	["Ué, aqui é pizzaria? Passo na porta todo dia e nunca vi.", ["Abriu faz pouco! Seja bem-vindo.", "Vou contar lá na rua, viu?"], ["Precisa de óculos?", "Acho que agora sei por que tá vazia."]],
	["Tá meio vazio aqui, né? É boa mesmo?", ["Prova, e depois me conta!", "Gostei da confiança."], ["Se não gostar, a porta é a mesma.", "Que jeito de conquistar cliente..."]],
	["Vi a placa e resolvi arriscar.", ["Arriscou certo! Vou caprichar.", "Tô torcendo por você."], ["Sem reclamar depois, hein?", "Já tô com medo."]],
]
const FAMOSA := [
	["Até que enfim! Só se fala dessa pizzaria no bairro.", ["Fala bem ou fala mal?", "Bem! Até a minha sogra elogiou."], ["Eu sei. Tô cansado.", "A fama subiu à cabeça, foi?"]],
	["Vim lá do outro lado da cidade só pra provar!", ["Então hoje a borda é na faixa!", "Já valeu o ônibus."], ["Podia ter ficado por lá.", "Duas horas de viagem pra isso..."]],
	["Tira uma foto comigo? Minha prima não vai acreditar.", ["Claro! Faz pose de pizza.", "Ficou ótima! Vou postar agora."], ["Foto é dez reais.", "Virou artista mesmo, hein?"]],
]

## Às vezes a conversa continua: a fala e as respostas. Cada resposta tem o texto, a
## reação e se ela agrada (1), tanto faz (0) ou irrita (-1).
const SEGUNDAS := [
	["Tira uma dúvida aqui: ketchup na pizza, pode?", [["Aqui cada um é feliz do seu jeito.", "Falou pouco, mas falou bonito.", 1], ["Pode. Mas eu vou fingir que não vi.", "Hahaha! Justo.", 1], ["Pode, lá fora.", "Eita, mexi num assunto sério.", -1]]],
	["E a borda, você come ou deixa?", [["A borda é a melhor parte!", "Sabia que você era gente boa.", 1], ["Depende do dia.", "Resposta de político.", 0], ["Quem deixa a borda nem devia entrar.", "Eu deixo... desculpa por existir.", -1]]],
	["Cê faz isso faz tempo?", [["Desde que me entendo por massa!", "Essa foi péssima. Adorei.", 1], ["Tempo suficiente.", "Misterioso você, hein?", 0], ["Vai fazer entrevista agora?", "Só queria ser simpático...", -1]]],
	["Maneiro esse chapéu, hein. Comprou onde?", [["Era do meu avô, pizzaiolo também.", "Pô, que história maneira.", 1], ["Veio junto com o forno.", "Promoção boa essa.", 0], ["Não tá à venda.", "Calma, eu nem queria tanto assim.", -1]]],
	["Será que chove hoje?", [["Se chover, a pizza esquenta!", "Olha aí, poeta da massa.", 1], ["Um joelho amigo me disse que sim.", "Joelho não falha!", 1], ["Tenho cara de previsão do tempo?", "Tem cara é de tempo fechado.", -1]]],
	["O que tem lá nos fundos? Ouvi um barulho.", [["É a máquina de lavar. Avental suja muito!", "Ah, faz sentido.", 1], ["Rato não é. Eu acho.", "Não sei se eu fico tranquilo...", 0], ["Nada. Por quê? Quem quer saber?", "Ninguém! Esquece que eu perguntei.", -1]]],
	["Posso dar uma ideia? Pizza de feijoada.", [["Anotado! Você vai ser o primeiro a provar.", "Vou ficar rico em ideia.", 1], ["Vou pensar com carinho.", "Pensa. É o futuro.", 0], ["Que nojo.", "Visionário nunca é entendido.", -1]]],
	["Meia muçarela, meia nada: sai mais barato?", [["Sai mais triste, isso sim!", "Hahaha! Então inteira.", 1], ["O preço é o mesmo.", "Não custava tentar.", 0], ["Pão-duro.", "Eu chamo de planejamento.", -1]]],
	["Se eu comer tudo sozinho, você me julga?", [["Julgo não, aplaudo!", "Então prepara as palmas.", 1], ["Aqui ninguém viu nada.", "Discrição total. Gostei.", 1], ["Julgo sim.", "Vou comer de costas pra você.", -1]]],
	["Tem lugar pra sentar longe da janela? Devo dinheiro pra um ali.", [["Fica tranquilo, eu te aviso se ele vier!", "Você é um anjo de avental.", 1], ["Senta onde quiser.", "Vou de óculos escuros, então.", 0], ["Vou contar pra ele.", "Você não faria isso... faria?", -1]]],
	["Hoje é meu aniversário, sabia?", [["Parabéns! Hoje a fatia maior é sua!", "Ah, assim eu choro.", 1], ["Parabéns.", "Valeu, valeu.", 0], ["E eu ganho o quê com isso?", "Nem um parabéns...", -1]]],
	["Cê dorme alguma hora, cara?", [["Durmo sonhando com queijo!", "Sonho bom da peste.", 1], ["Pouco. Pizzaria dá trabalho.", "Força aí, guerreiro.", 1], ["Dormiria se você pedisse logo.", "Tá bom, tá bom! Já vou pedir.", -1]]],
]

const PEDIDOS: Array[String] = ["Pô, quero uma pizza de %s.", "Então me vê uma de %s aí.", "Hoje eu vou de %s!", "Manda uma de %s, no capricho.",
	"Já decidi: %s.", "Meu coração pediu %s.", "Sai uma de %s aí?", "Vou de %s, que não tem erro.", "Uma de %s. E não economiza no recheio!"]
const VOLTANDO: Array[String] = ["Então, como eu dizia...", "Achei que você tinha me esquecido aqui.", "Voltou! Então vamos lá."]

## Na hora em que a pizza chega à mesa, no balão da pessoa.
const RECEBEU_BEM: Array[String] = ["Que cheiro bom!", "Aí sim!", "Que rapidez!", "Nota dez!", "Já chegou? Amei!", "Olha esse queijo!"]
const RECEBEU: Array[String] = ["Opa, valeu!", "Até que enfim!", "Bora comer, gente!", "Tava com fome!"]
const RECEBEU_MAL: Array[String] = ["Hum. Tá.", "Demorou, hein?", "Pelo menos veio."]
const DESISTIU: Array[String] = ["Cansei! Vou embora.", "Nunca mais volto!", "Vou contar pra rua toda!", "Que demora! Fui."]

## Com policial, a resposta mexe na suspeita.
const POLICIAIS := [
	["Opa, meu querido. Movimento bom, hein?", ["Graças a Deus e ao catupiry!", "Haha! Assim que é bom."], ["Por quê? Quem falou?", "Calma... eu só perguntei."]],
	["O que tem naquela porta dos fundos?", ["Farinha, vassoura e um rato chamado Beto.", "Manda um abraço pro Beto."], ["Que porta? Não tem porta nenhuma.", "Hum. Tô olhando pra ela."]],
	["Esse cheiro diferente aí... o que é?", ["É o orégano da casa, seu guarda!", "E que orégano!"], ["Que cheiro? Não tem cheiro!", "Aham, sei..."]],
	["Plantão de doze horas. Tô só o pó da farinha.", ["Senta, que o descanso é por minha conta!", "Aí, isso que é gente boa."], ["Doze horas aqui na frente?!", "Na cidade toda. Por que o susto?"]],
	["A conta de luz daqui deve ser alta, né?", ["Forno elétrico, geladeira... nem me fala!", "Nem me fala, a de casa também."], ["Quem te mostrou a minha conta?", "Ninguém. Mas agora eu quero ver."]],
	["Andam falando de um sujeito de capuz por aqui.", ["Com esse frio, até eu uso capuz!", "Verdade. Minha mãe também."], ["Eu não conheço ninguém de capuz!", "Eu nem perguntei se conhecia."]],
	["Vi você saindo dos fundos sujo de terra.", ["É a minha horta de manjericão!", "Fresquinho é outra coisa mesmo."], ["Não era eu. Era meu irmão gêmeo.", "Irmão gêmeo. Vou anotar aqui."]],
	["Meu parceiro acha que você esconde alguma coisa.", ["Escondo sim: a receita do molho!", "Haha! Essa ninguém arranca."], ["O que ele sabe?!", "Ele... não sabe nada. Mas eu já desconfio."]],
	["Você tem alvará, não tem?", ["Tá ali na parede, do lado do santo!", "Com santo e alvará, tudo certo."], ["Alva... o quê?", "Alvará. Com A de averiguar."]],
	["Fui eu que multei um Besouro azul na sua porta.", ["Lei é lei! Vai um guaraná?", "Aceito. Sem compromisso, claro."], ["Não tem coisa melhor pra fazer?", "Tem. Posso começar por aqui."]],
]
const BOA_COM_POLICIAL := -2.0
const RUIM_COM_POLICIAL := 4.0

## Quem vem pelo que sai do bunker. Cada um tem o seu jeito de pedir, e qualquer um pode dizer
## as de COMPRADORES; as de SUSPEITOS são do sujeito de capuz.
const COMPRADORES: Array[String] = [
	"Pô, fiquei sabendo que tem um negócio aí... diferente. É aqui mesmo?",
	"Oi! Me falaram que aqui sai mais coisa além da pizza. Procede?",
	"Então... um amigo de um amigo disse que tu arruma um negócio aí.",
	"Hoje não é pizza, não. É daquele outro negócio. Cê sabe.",
	"Tô meio sem graça de pedir... mas ouvi dizer que tem da boa aqui.",
	"Escuta, aquele cardápio que não fica no quadro. Tem hoje?",
	"Passo aqui na porta todo dia. Só ontem me contaram do outro negócio.",
	"Nunca fiz isso, tá? Como é que pede? Tem uma ficha pra preencher?",
	"Minha semana foi tão ruim que pizza sozinha não resolve. Tá ligado?",
]
const COMPRADOR_DIZ := {
	"Tião": ["Vinte anos de táxi, passageiro fala. E falaram de um negócio aí."],
	"Marquinhos": ["Meu time perdeu de novo. Fiquei sabendo que tu tem o remédio."],
	"Seu Jorge": ["É pro joelho, meu filho. Me disseram que tu tem um negócio bom aí."],
	"Cláudia": ["Eu sei de tudo nesse bairro. Achou que eu não ia saber disso?"],
	"Val": ["Uma cliente soltou no salão que aqui tem um negócio pra relaxar."],
	"Dudu": ["Entregador sabe de tudo, pô. Ouvi que rola um negócio aí. Rola?"],
	"Rafa": ["Li num fórum que esse lugar tem um menu escondido. Como acessa?"],
	"Kelly": ["Me contaram enquanto eu fazia uma unha. Tem ou não tem do negócio?"],
	"Pastor Élio": ["Irmão... é para a minha insônia. E isto fica entre nós e Ele."],
	"Neide": ["Saí do plantão agora. Fiquei sabendo que tu tem um negócio pra dormir."],
	"Gringo": ["Hello! My friend falar de um negócio verde. Não é o manjericão, né?"],
	"Surfista": ["E aí, brother! Rolou um papo na praia que aqui tem um negócio irado.", "Altas ondas hoje. Só falta aquele negócio, tá ligado?"],
	"Moço do terno": ["Boa noite. Um colega do escritório comentou de um... serviço à parte.", "Tenho reunião em vinte minutos. Podemos tratar daquele assunto?"],
	"Metaleiro": ["Fala, chefe. Hoje tem show, e fiquei sabendo que tu tem um negócio aí.", "Minha banda ensaia aqui perto. O baterista disse pra falar contigo."],
	"Moça da academia": ["Oi! Sem glúten, sem lactose... e me falaram de um negócio natural aí.", "Treinei perna hoje. Preciso daquele negócio pra relaxar, sabe qual?"],
	"Mochileiro": ["Tô rodando o Brasil a pé. Me disseram pra não pular essa pizzaria.", "Opa! No hostel só se fala que aqui tem um negócio da hora. É verdade?"],
}
const SUSPEITOS: Array[String] = [
	"Coé... suave? Um parceiro falou que aqui tem uma pizza diferenciada.",
	"Psiu. É aqui que sai a... braba da casa?",
	"Ô, do chapéu. O Paulinho que me mandou. Tu tá ligado no que é.",
	"Vim pela pizza não, chefe. Tá me entendendo?",
	"A coruja canta à meia-noite. ...É a senha, pô. Não é? O Paulinho falou que era.",
	"Finge que tá me mostrando o cardápio. Isso. Agora fala: tem da boa?",
	"Não olha agora, mas eu tô de capuz. É pra ninguém me filmar.",
	"Minha vó tá com uma dor nas costas... e só melhora com a braba.",
	"Me vê uma pizza sem massa, sem molho e sem queijo. Pegou a visão?",
	"Já é a terceira pizzaria que eu entro. Nas outra me deram orégano, mó vacilo.",
]
## Quem espera a encomenda na rua. O policial à paisana tenta falar igual, e quase consegue.
const FREGUES_DA_RUA: Array[String] = [
	"Coé. Tu que é o do Paulinho, né? Trouxe o bagulho?",
	"Demorou, hein. Tô aqui faz mó cota.",
	"Fala baixo, pô. Tá contigo?",
	"Até que enfim, cria. Já ia meter o pé.",
	"Anda logo que a minha mina tá me esperando.",
]
const PAISANA: Array[String] = [
	"E aí, meu chapa! Trouxe a... substância?",
	"Câmbio. Digo: coé! Tudo sussa, mano jovem?",
	"Saudações, cidadão. Quer dizer, parceiro. Está com o entorpecente?",
	"Eu adoro usar drogas. Você tem drogas aí, brother?",
	"Fala perto do botão da minha camisa, por gentileza.",
]
## Quando ele pergunta quem mandou.
const FREGUES_RESPONDE: Array[String] = [
	"O Paulinho, ué. Aquele da corrente de ouro. Vai enrolar?",
	"Paulinho 24 Horas, pô. Ele falou que tu ia fazer charme.",
	"Que pergunta é essa? Foi o Paulinho. Tá devendo até pra minha tia.",
]
const PAISANA_RESPONDE: Array[String] = [
	"O senhor José. Do... logradouro. Do beco!",
	"Foi o... aquele elemento lá. O suspeito. O Paulinho!",
	"Ninguém me mandou! Eu vim por livre e espontânea vontade, sem mandado.",
]
const PAISANA_PRENDE: Array[String] = [
	"Perdeu, pizzaiolo! Polícia Civil!\nMão na cabeça e larga essa mochila.",
	"Aqui é polícia! Três semanas com essa roupa nesse calor,\nmas valeu cada minuto.",
]
## A proposta do Paulinho, na primeira vez que ele aparece.
const ZE := {
	"chegada": "Coé, do chapéu! Paulinho 24 Horas, satisfação. Tô ligado que tu tá quebrado.\nTodo dia eu passo aí, e nunca tem ninguém. Quer sair dessa lama?",
	"explica": "Papo reto: tem um bunker debaixo da tua cozinha. Tu planta lá.\nEu te dou a primeira muda e mando os cria comprar. O resto é contigo.",
	"medo": "Só se te pegarem, né, pô. Tranca os fundos e fica na encolha.\nE outra: preso no aluguel tu já tá.",
	"ganho": "Um pacote dá mais grana que quatro pizza, mermão. E o aluguel tá aí, né?\nQuem vai desconfiar de pizzaria? É o disfarce brabo.",
	"fechou": "Aí, moleque! Toma essa muda aqui: a primeira é por minha conta.\nVai pelos fundos da cozinha, que eu vou te dando a visão.",
	"ja_sabe": "Ih, alá, o cara já é do corre! Formou então.\nToma essa muda aqui, por minha conta. Agora é contigo, cria.",
}
const ASSALTO: Array[String] = ["Perdeu, perdeu! Passa a mercadoria, anda!\nE sem gracinha, que eu tô nervosão.", "Boa noite, chefe. É assalto, tá? Nada pessoal.\nVai passando tudo que tem nessa mochila aí."]
const REVISTA := "Encosta aí, cidadão! Mochila no chão.\nQue que tu tá levando aí dentro, hein?"
## O sargento é das antigas, e não cai em papo.
const REVISTA_DO_SARGENTO := "Sargento Lima. Mão na parede e perna aberta.\nTrinta anos de rua, filho. Nem tenta me enrolar."
const ACEITA: Array[String] = ["Tô ligado no que cê quer.", "Fala baixo, pô. Vai querer quanto?", "Brotou no lugar certo."]
const RECUSA: Array[String] = ["Aqui é só pizza, irmão.", "Tô sabendo de nada não. Fé."]
const PECHINCHOU: Array[String] = ["Tá salgado, hein... mas eu pago. Cadê?", "Tu é osso, hein? Fechou. Cadê?", "Vai me quebrar desse jeito. Já é, cadê?"]
const NAO_PAGOU: Array[String] = ["Tá maluco? É %s e já era.", "Por esse preço eu planto em casa, pô. %s e pronto.", "Olha pra minha cara de rico. %s, no máximo."]

## Na rua. A resposta simpática deixa a pizzaria um pouco mais popular.
const NA_RUA := [
	["Opa! Cê não é o cara da pizzaria?", ["Eu mesmo! Aparece lá.", "Vou aparecer, com fome!"], ["Depende. Tá cobrando o quê?", "Nada, ué. Que cara estranho."]],
	["Tá indo trabalhar ou tá fugindo do trabalho?", ["Um pouco dos dois!", "Hahaha! Somos dois."], ["E eu te devo satisfação?", "Tá bom, tá bom. Bom dia pra você também."]],
	["O cachorro caramelo da praça sumiu com o meu chinelo.", ["Se eu achar, devolvo os dois!", "O chinelo já serve."], ["Quem manda andar de chinelo?", "O calor, ué."]],
	["Tão falando que a polícia tá de olho nessa rua.", ["Que bom, rua segura!", "É... vendo por esse lado."], ["Quem disse? Onde? Quando?", "Calma! Foi só o que eu ouvi."]],
	["Que horas abre a pizzaria mesmo?", ["Das dez às onze da noite. Te espero!", "Já marquei aqui na cabeça."], ["Tá escrito na porta.", "Nossa. Perdi até a fome."]],
	["Cê conhece todo mundo por aqui?", ["Só quem gosta de pizza. Todo mundo!", "Hahaha! É verdade."], ["Conheço. E evito.", "Anotado. Tchau."]],
	["Olha esse céu. Dá até vontade de não trabalhar.", ["Com pizza no fim do dia, eu aguento!", "Boa ideia. Hoje eu passo lá."], ["Vai vadiar, então.", "Eita. Bom dia, flor do dia."]],
	["Passaram aqui vendendo pamonha. Você ouviu?", ["Ouvi e quase fechei pra ir atrás!", "Eu fui! Comi três."], ["Ouvi. Odeio aquele carro.", "Quem odeia pamonha não tem alma."]],
	["Tão falando que você faz a melhor massa da rua.", ["Quem falou ganhou uma borda!", "Fui eu! Fui eu que falei!"], ["Só da rua?", "Ih, se achou, hein?"]],
	["Meu gato entrou nos seus fundos e voltou dormindo até agora.", ["Ele comeu pizza demais!", "Três dias sorrindo, o bichano."], ["Que gato? Que fundos?", "Eita. Era só uma história engraçada."]],
	["Você viu quem anda de tênis novo? O Marquinhos. De onde vem?", ["Do trabalho dele, ué!", "Trabalho? Agora fiquei mais curiosa ainda."], ["Cuida da sua vida.", "A minha já tá cuidada, amor."]],
	["Sumiu a lixeira da esquina. A LIXEIRA.", ["Vão usar de vaso, aposto!", "Faz sentido, viu? Era bonita."], ["Eu não peguei nada.", "Eu não disse que foi você..."]],
	["Se eu ganhar na raspadinha, compro essa rua inteira.", ["Me deixa a pizzaria!", "Você vira meu sócio, fechado."], ["Com que sorte?", "Falou o pé-frio."]],
	["Diz que tem um túnel debaixo dessa rua. Do tempo do império.", ["Só se for de esgoto!", "Hahaha! Bem mais provável."], ["TÚNEL? Que túnel? Não tem nada embaixo!", "Nossa... tá bom. Não tem túnel."]],
	["Me empresta cinco conto? Sexta eu devolvo.", ["Melhor: te dou um desconto na pizza, vai!", "Também serve! Até sexta."], ["Sexta de que ano?", "Poxa, assim magoa."]],
]

## Quem já é freguês não precisa nem pedir direito.
const FREGUESES: Array[String] = ["Cheguei! O de sempre, chefe.", "Já sentiu saudade de mim, né?", "Fiquei a semana pensando nessa pizza.",
	"Falei daqui pra família inteira.", "Meu lugar tá livre? Aquele, do cantinho.", "Nem trouxe o cardápio, que eu já sei."]
## E quem foi maltratado não esquece.
const BRAVOS: Array[String] = ["Olha, só voltei porque o outro lugar tava fechado.", "Da última vez eu saí daqui com fome. E com raiva.",
	"Vou te dar mais uma chance. UMA.", "Minha mãe falou pra eu não voltar. Ela tem razão?"]
const PAZES: Array[String] = ["Tá... todo mundo tem dia ruim.", "Opa! Assim a gente volta a ser amigo.", "Nossa. Anota aí logo, então."]
## Quando chove ou tem festa, o assunto é esse.
const DO_MOMENTO := {
	"chuva": [
		["Essa chuva acabou com a minha escova!", ["Ficou ondulado de praia!", "Você salvou o meu dia, sabia?"], ["Quem mandou sair?", "O boleto, meu querido."]],
		["Guarda-chuva de dez reais: abriu, virou, morreu.", ["Descanse em paz, guerreiro.", "Ele viveu cinco minutos intensos."], ["Barato sai caro.", "Caro sai molhado também."]],
		["Com essa chuva não tem nem polícia na rua.", ["Também, quem é que quer se molhar?", "Pois é. Hoje a rua é dos sapos."], ["Por que você tá reparando nisso?", "Eita. Só comentei!"]],
	],
	"jogo": [
		["Corre que o jogo já começou!", ["Quanto foi? Quem fez?", "Zero a zero, mas eu já tô rouco!"], ["Odeio futebol.", "Você precisa é de um abraço."]],
		["Eu não vejo jogo: toda vez que eu olho, o time perde.", ["Obrigado pelo sacrifício!", "Faço isso pela pátria."], ["Que besteira.", "Olha aí, tomamos um gol!"]],
	],
	"festa": [
		["Já comeu paçoca hoje? Hoje pode tudo!", ["Já, e canjica também!", "Olha a cobra! ...É mentira!"], ["Tô de dieta.", "Em festa junina? Coitado."]],
		["Me chamaram pra ser a noiva da quadrilha. De novo.", ["Vai ficar linda de véu!", "O noivo é o seu Jorge. Me deseja sorte."], ["Já passou da idade.", "Passou foi da hora de você dormir."]],
	],
	"feira": [
		["Banana boa, bonita e barata! Igual a mim.", ["Três dúzias dessa alegria!", "Leva quatro e ganha uma piada."], ["Tá meio passada.", "Eu ou a banana?!"]],
		["Olha o pastel! Um pra você, um pro vento.", ["O vento sempre ganha o maior!", "Entendido em pastel, você, hein?"], ["Só tem vento nisso.", "É o segredo da receita."]],
	],
}
const PASSANDO_NO_MOMENTO := {
	"chuva": ["Ai, minha chapinha!", "Corre, corre!", "Molhou até a alma.", "Cadê a sombrinha?"],
	"jogo": ["GOOOL! ...Na trave.", "Vai, Brasil!", "Esse juiz é cego!", "Começou! Começou!"],
	"festa": ["Olha a cobra!", "É mentira!", "Pula a fogueira!", "Cadê o quentão?"],
	"feira": ["Olha a banana!", "Moça bonita não paga!", "E também não leva!", "Hoje tem pastel!"],
}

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


## O assunto na rua. momento: chuva, jogo, festa, feira ou vazio.
static func na_calcada(nome: String, momento: String) -> Array:
	if DO_MOMENTO.has(momento) and randf() < 0.6:
		return sortear("rua_" + momento, DO_MOMENTO[momento])
	if DE_CADA_UM.has(nome) and randf() < 0.3:
		return sortear(nome, DE_CADA_UM[nome])
	return sortear("rua", NA_RUA)


static func de_passagem(momento: String) -> String:
	return sortear("passando_" + momento, PASSANDO_NO_MOMENTO[momento]) if PASSANDO_NO_MOMENTO.has(momento) else sortear("passando", PASSANDO)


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


## Como cada um pede o que sai do bunker.
static func de_comprador(quem: String) -> String:
	if quem == DE_CAPUZ:
		return sortear("suspeito", SUSPEITOS)
	if COMPRADOR_DIZ.has(quem) and randf() < 0.55:
		return COMPRADOR_DIZ[quem].pick_random()
	return sortear("comprador", COMPRADORES)
