extends Node2D
# Regras da partida.

const Orc := preload("res://orc.gd")
const Portal := preload("res://portal.gd")

# ---- ajustes de dificuldade ----
const CHANCE_ORC := 0.15
const MAX_ORCS_POR_CAVERNA := 3

# ---- posições na ilha central ----
const POSICAO_PORTAL := Vector2(1344, 960)

var jogador: CharacterBody2D
var portal: Area2D
var orcs: Array = []
var venceu := false

func _ready() -> void:
	y_sort_enabled = true
	jogador = get_tree().get_first_node_in_group("jogador")

	portal = Portal.new()
	add_child(portal)
	portal.global_position = POSICAO_PORTAL
	print("Portal criado em ", POSICAO_PORTAL)
	portal.body_entered.connect(_ao_entrar_no_portal)

	var geodos := get_parent().get_node_or_null("geodos")
	if geodos:
		geodos.geodo_quebrado.connect(_ao_quebrar_geodo)
	else:
		push_warning("Nó 'geodos' não encontrado no mundo.")

	Globals.gemas_atualizadas.connect(_ao_ganhar_gema)

func _ao_quebrar_geodo(posicao: Vector2, nome_caverna: String) -> void:
	orcs = orcs.filter(func(o): return is_instance_valid(o))
	var nesta_caverna := orcs.filter(func(o): return o.get_meta("caverna") == nome_caverna)
	if nesta_caverna.size() < MAX_ORCS_POR_CAVERNA and randf() < CHANCE_ORC:
		criar_orc(posicao + Vector2(0, -20), nome_caverna)

func criar_orc(posicao: Vector2, nome_caverna: String) -> CharacterBody2D:
	var orc: CharacterBody2D = Orc.new()
	orc.jogador = jogador
	orc.set_meta("caverna", nome_caverna)
	orc.position = to_local(posicao)
	add_child(orc)
	orcs.append(orc)
	avisar("Um orc saiu do geodo! Fuja!", 2.0)
	return orc

func _ao_ganhar_gema(total: int) -> void:
	if total >= Globals.TOTAL_GEMAS:
		portal.ativar()
		avisar("As 4 gemas são suas! O portal da ilha central acendeu.", 5.0)
	else:
		avisar("Gema encontrada! Agora explore outra caverna.", 4.0)

func _ao_entrar_no_portal(corpo: Node2D) -> void:
	if venceu or not corpo.is_in_group("jogador"):
		return
	if Globals.gemas < Globals.TOTAL_GEMAS:
		avisar("O portal está apagado. Faltam %d gemas." % (Globals.TOTAL_GEMAS - Globals.gemas))
		return
	venceu = true
	jogador.set_physics_process(false)
	get_tree().change_scene_to_file.call_deferred("res://vitoria.tscn")

func avisar(mensagem: String, _duracao := 3.0) -> void:
	print(mensagem)
