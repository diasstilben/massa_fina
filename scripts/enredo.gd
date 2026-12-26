class_name Enredo
extends Node
## O que as pessoas da história têm em comum: chegar a algum lugar, puxar conversa cara a
## cara e mandar recado. Quem usa: propina.gd, rival.gd, dona_cida.gd e missoes.gd.

## Mesmos dados de Avisos.avisar().
signal avisou(texto: String, tempo: float, icone: String, tom: String)
signal quer_conversar(quem: Pessoa)
## Para o celular entregar: quem mandou e o texto.
signal mandou_mensagem(de: String, texto: String)

const ZE := "Paulinho 24 Horas"

var gente: Gente
var pizzaria: Pizzaria
var policia: Policia


## Alguém que vem e espera em um ponto. conversa recebe a TelaConversa e diz a primeira
## fala; ao_chegar é chamado uma vez, com a pessoa.
func _receber(aparencia: int, de: Vector2i, paradas: Array[Vector2i], conversa: Callable, dica: String, ao_chegar := Callable()) -> Pessoa:
	var p := gente.criar_visita(de, aparencia)
	_mandar(p, paradas, conversa, dica, ao_chegar)
	return p


func _mandar(p: Pessoa, paradas: Array[Vector2i], conversa: Callable, dica: String, ao_chegar := Callable()) -> void:
	p.mandar(Pessoa.Fase.VISITA, paradas, 1.0, func(quem: Pessoa) -> void:
		quem.parar()
		if ao_chegar.is_valid():
			ao_chegar.call(quem))
	p.conversa = conversa
	p.ao_falar = quer_conversar.emit
	p.dica_da_visita = dica


static func _aqui(p: Variant) -> bool:
	return is_instance_valid(p) and not p.is_queued_for_deletion() and p.fase == Pessoa.Fase.VISITA


static func _entre(das: float, ate: float) -> bool:
	var hora := Relogio.hora()
	return hora >= das and hora < ate if das < ate else hora >= das or hora < ate


static func _reais(centavos: int) -> String:
	return Estado.em_reais(centavos).trim_suffix(",00")
