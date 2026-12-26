class_name Saves
## Os jogos salvos. São três espaços, cada um em um arquivo na pasta do usuário. O jogo
## salva sozinho quando ele dorme e quando sai, no espaço em que está jogando, e à mão pelo
## menu do Esc, em qualquer um deles.
##
## Tudo de estado.gd entra sozinho. Uma variável nova em outro nó, que precise durar, vai
## em DA_CENA.

const VAGAS := 3
const VERSAO := 3
const MARCA := "MASSAFINA"
## Na versão 1 eram três plantas, e estas duas tinham outro nome.
const TROCADOS := {"_braba": "_flor", "_dourada": "_gringa"}
## Até a versão 2, o Paulinho tinha outro nome.
const NOMES_TROCADOS := {"Zé do Beco": "Paulinho 24 Horas", "Zé": "Paulinho"}
## O que cada nó da cidade precisa lembrar.
const DA_CENA := {
	"Bicicleta": ["position"], "Disjuntor": ["cai_em", "ligado"],
	"Pizzaria": ["aberta", "_aberta_hoje", "interditada_ate", "_proximo_comprador"],
	"Portas/PortaDosFundos": ["aberta", "trancada"],
	"Bunker": ["_praga_em"],
	"Bunker/Lavadora": ["valor", "resta"],
	"Bunker/QuadroDeLuz": ["gasto", "cai_em", "cortada", "ligado"],
	"Encomendas": ["_folga_ate"], "Missoes": ["_folga_ate"], "Propina": ["_devida"], "Rival": ["_hoje_nao", "_vendidos"],
	"Parceiro": ["_dia_do_toque", "_dia_do_despiste"], "DonaCida": ["_papo_do_dia", "_fofoca_do_dia", "_folga"], "Usos": ["_dia_da_bola", "_dia_da_camisa", "_dia_da_nota"], "Policia": ["_folga"],
	"Assaltantes": ["_folga"], "Equipe": ["_viu"], "Prisao": ["_dia_do_lanche", "_dia_do_trote"], "Entregas": ["_pausa"], "Carga": ["_folga_ate"], "Metas": ["_tempo"],
	"Tela/Celular": ["_recebidas", "_do_ze", "_fila", "_conversas", "_ordem", "_digitando"],
}
## O mesmo para cada filho destes.
const DOS_FILHOS := {
	"Bunker/Canteiros": ["fase", "semente", "crescimento", "agua", "sede", "adubado", "praga", "espalhou", "_catadas"],
	"Geladeiras": ["estoque", "_tempo"],
}

## Onde ficam os arquivos. Os testes usam outra pasta.
static var pasta := "user://saves"
## Em qual espaço ele está jogando, de 1 a VAGAS. Em 0, nada se salva sozinho: é quando a
## cidade abre direto pela Godot.
static var vaga := 0
## O que ainda falta devolver aos nós da cidade, depois de abrir um jogo salvo.
static var _cena := {}


static func arquivo(qual: int) -> String:
	return "%s/jogo_%d.save" % [pasta, qual]


## Começa do zero neste espaço.
static func novo(qual: int) -> void:
	vaga = qual
	_cena = {}
	Estado.recomecar()
	Relogio.minutos = Relogio.INICIO
	Relogio.calma = 0.0


## Por que não dá para salvar agora, ou vazio.
static func impede(cidade: Node) -> String:
	if cidade.get_node("Policia").em_batida:
		return "No meio da batida, não!"
	if cidade.get_node("Policia").perseguindo() or cidade.get_node("Assaltantes").assaltando():
		return "Agora não: tem gente atrás de você!"
	return ""


## Devolve se salvou.
static func gravar(qual: int, cidade: Node) -> bool:
	var dados := {"versao": VERSAO, "minutos": Relogio.minutos, "estado": Estado.para_salvar(), "cena": _da_cena(cidade), "resumo": {
		"dia": Relogio.dia(), "hora": Relogio.texto(), "semana": Relogio.dia_da_semana(), "limpo": Estado.dinheiro_limpo, "sujo": Estado.dinheiro_sujo,
		"titulo": Obras.titulo(), "no_esquema": Estado.no_esquema, "quando": Time.get_unix_time_from_system()}}
	DirAccess.make_dir_recursive_absolute(pasta)
	var certo := arquivo(qual)
	# Primeiro em outro arquivo: se faltar luz no meio, o save de antes continua inteiro
	if not _escrever(certo + ".novo", dados) or _ler_arquivo(certo + ".novo").is_empty():
		return false
	if FileAccess.file_exists(certo) and _ler_arquivo(certo):
		DirAccess.rename_absolute(certo, certo + ".antes")
	return DirAccess.rename_absolute(certo + ".novo", certo) == OK


static func _escrever(onde: String, dados: Dictionary) -> bool:
	var f := FileAccess.open(onde, FileAccess.WRITE)
	if f == null:
		return false
	var tudo := var_to_bytes(dados)
	f.store_line(MARCA)
	f.store_line(_conta(tudo))
	f.store_buffer(tudo)
	return f.get_error() == OK


## Para saber se o arquivo está inteiro.
static func _conta(tudo: PackedByteArray) -> String:
	var h := HashingContext.new()
	h.start(HashingContext.HASH_MD5)
	h.update(tudo)
	return h.finish().hex_encode()


## O que está no arquivo, ou vazio se ele não existe ou está estragado.
static func _ler_arquivo(onde: String) -> Dictionary:
	var f := FileAccess.open(onde, FileAccess.READ) if FileAccess.file_exists(onde) else null
	if f == null or f.get_length() < 45 or f.get_buffer(MARCA.length()).get_string_from_ascii() != MARCA:
		return {}
	f.get_line()
	var conta := f.get_line()
	var tudo := f.get_buffer(f.get_length() - f.get_position())
	if tudo.is_empty() or _conta(tudo) != conta:
		return {}
	var dados: Variant = bytes_to_var(tudo)
	return dados if dados is Dictionary and dados.get("versao", 0) is int and dados.get("versao", 0) in range(1, VERSAO + 1) else {}


## O jogo do espaço, ou vazio. Se o arquivo estragou, vale o save anterior a ele.
static func ler(qual: int) -> Dictionary:
	var dados := _ler_arquivo(arquivo(qual))
	return dados if dados else _ler_arquivo(arquivo(qual) + ".antes")


## Esvazia o espaço, sem volta. Devolve se deu certo.
static func excluir(qual: int) -> bool:
	# O principal por último: se ele saísse antes, o save anterior apareceria no lugar
	for fim: String in [".antes", ".novo", ""]:
		var onde := arquivo(qual) + fim
		if FileAccess.file_exists(onde) and DirAccess.remove_absolute(onde) != OK:
			return false
	return true


## O que a lista de jogos mostra de cada espaço, em ordem. Vazio: ninguém usou ainda.
static func resumos() -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for i in VAGAS:
		lista.append(ler(i + 1).get("resumo", {}))
	return lista


## Volta ao jogo salvo. Depois disso é preciso abrir a cidade, que chama devolver().
static func abrir(qual: int) -> bool:
	var dados := ler(qual)
	if dados.is_empty():
		return false
	if dados.versao < VERSAO:
		dados = _atualizar(dados)
	novo(qual)
	Estado.devolver(dados.estado)
	Relogio.minutos = dados.minutos
	_cena = dados.cena
	return true


## Troca os nomes antigos das plantas e das pessoas em tudo o que foi salvo.
static func _atualizar(o_que: Variant) -> Variant:
	if o_que is Dictionary:
		for chave: Variant in o_que.keys():
			var valor: Variant = _atualizar(o_que[chave])
			o_que.erase(chave)
			o_que[_atualizar(chave) if chave is String else chave] = valor
	elif o_que is Array:
		for i in o_que.size():
			o_que[i] = _atualizar(o_que[i])
	elif o_que is String:
		for coisa: String in ["semente", "folha", "pacote"]:
			for antigo: String in TROCADOS:
				if o_que == coisa + antigo:
					return coisa + TROCADOS[antigo]
		for antigo: String in NOMES_TROCADOS:
			o_que = o_que.replace(antigo, NOMES_TROCADOS[antigo])
	return o_que


# --- a cidade ---

static func _da_cena(cidade: Node) -> Dictionary:
	var nos := {}
	for caminho: String in DA_CENA:
		nos[caminho] = _do_no(cidade.get_node(caminho), DA_CENA[caminho])
	for pai: String in DOS_FILHOS:
		for no in cidade.get_node(pai).get_children():
			nos[pai + "/" + no.name] = _do_no(no, DOS_FILHOS[pai])
	var jogador: Jogador = cidade.get_node("Jogador")
	return {"nos": nos, "onde": jogador.position, "roupa": jogador.roupa}


static func _do_no(no: Node, nomes: Array) -> Dictionary:
	var dados := {}
	for nome: String in nomes:
		dados[nome] = no.get(nome)
	return dados


## Os nomes que não existem mais, de um save antigo, ficam de fora.
static func por_em(quem: Object, dados: Dictionary) -> void:
	for nome: String in dados:
		if nome not in quem:
			continue
		var de_agora: Variant = quem.get(nome)
		if de_agora is Array or de_agora is Dictionary:
			# As listas são as mesmas em todo o jogo: muda só o que tem dentro
			de_agora.assign(dados[nome])
		else:
			quem.set(nome, dados[nome])


## No fim do _ready da cidade. Devolve se tinha um jogo para continuar.
static func devolver(cidade: Node) -> bool:
	if _cena.is_empty():
		return false
	for caminho: String in _cena.nos:
		if cidade.has_node(caminho):
			por_em(cidade.get_node(caminho), _cena.nos[caminho])
	var jogador: Jogador = cidade.get_node("Jogador")
	jogador.position = _cena.onde
	jogador.vestir(_cena.roupa)
	_cena = {}
	return true
