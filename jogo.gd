extends Node2D
# Regras da partida.

const Orc := preload("res://orc.gd")
const Portal := preload("res://portal.gd")
const Guia := preload("res://guia.gd")

# ---- ajustes de dificuldade ----
const CHANCE_ORC := 0.15
const MAX_ORCS_POR_CAVERNA := 3
const DANO_ORC := 0.5
const PROTECAO_APOS_DANO := 1.0
const PROTECAO_APOS_RENASCER := 2.0
const PENALIDADE_MORTE := 50

# ---- posições na ilha central ----
const POSICAO_PORTAL := Vector2(1344, 960)

var jogador: CharacterBody2D
var guia: CanvasLayer
var portal: Area2D
var orcs: Array = []
var cavernas_visitadas := {}
var protecao := 0.0
var morrendo := false
var venceu := false

func _ready() -> void:
	y_sort_enabled = true
	jogador = get_tree().get_first_node_in_group("jogador")

	guia = Guia.new()
	guia.jogador = jogador
	add_child(guia)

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
	baixar_plantas()

# plantas sem colisão ficam no chão, para o jogador passar por cima
func baixar_plantas() -> void:
	for nome in ["ilha_central", "ilha_sul", "ilha_leste", "ilha_oeste"]:
		var objetos := get_parent().get_node_or_null(nome + "/objetos")
		if objetos == null:
			continue
		for objeto in objetos.get_children():
			if not objeto is StaticBody2D:
				objeto.z_index = -2

func _process(delta: float) -> void:
	if protecao > 0.0:
		protecao -= delta
		# pisca enquanto está protegido
		jogador.modulate.a = 0.45 if int(protecao * 10.0) % 2 == 0 else 1.0
		if protecao <= 0.0:
			jogador.modulate.a = 1.0
	avisar_primeira_visita()

func caverna_atual(posicao: Vector2) -> String:
	var cavernas := get_parent().get_node_or_null("cavernas")
	if cavernas == null or posicao.y < 6000.0:
		return ""
	for caverna in cavernas.get_children():
		if caverna is Node2D and Rect2(caverna.global_position, Vector2(1664, 1216)).has_point(posicao):
			return caverna.name
	return ""

func avisar_primeira_visita() -> void:
	var nome := caverna_atual(jogador.global_position)
	if nome != "" and not cavernas_visitadas.has(nome):
		cavernas_visitadas[nome] = true
		guia.avisar("Procure a gema: chegue perto de um geodo e aperte E.", 4.0)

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
	orc.acertou.connect(causar_dano.bind(DANO_ORC))
	add_child(orc)
	orcs.append(orc)
	guia.avisar("Um orc saiu do geodo! Fuja!", 2.0)
	return orc

func causar_dano(dano: float) -> void:
	if protecao > 0.0 or morrendo or venceu or not jogador.is_physics_processing():
		return
	protecao = PROTECAO_APOS_DANO
	Globals.alterar_vidas(-dano)
	piscar_vermelho()
	if Globals.vidas <= 0.0:
		morrer()

func piscar_vermelho() -> void:
	var sprite := jogador.get_node("AnimatedSprite2D")
	sprite.modulate = Color(1, 0.25, 0.25)
	create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.4)

func morrer() -> void:
	morrendo = true
	Globals.mortes += 1
	Globals.somar_pontos(-PENALIDADE_MORTE)
	jogador.set_physics_process(false)
	guia.avisar("Você desmaiou! -%d pontos" % PENALIDADE_MORTE, 3.0)

	var camada := CanvasLayer.new()
	camada.layer = 4
	add_child(camada)
	var cortina := ColorRect.new()
	cortina.color = Color.BLACK
	cortina.modulate.a = 0.0
	camada.add_child(cortina)
	cortina.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await create_tween().tween_property(cortina, "modulate:a", 1.0, 0.8).finished
	await get_tree().create_timer(0.8).timeout

	for orc in orcs:
		if is_instance_valid(orc):
			orc.queue_free()
	orcs.clear()
	var inicio: Node2D = get_parent().get_node("ilha_central/spawn_jogador")
	jogador.global_position = inicio.global_position
	jogador.get_node("Camera2D").reset_smoothing()
	Globals.alterar_vidas(Globals.VIDA_MAXIMA)
	await get_tree().physics_frame

	await create_tween().tween_property(cortina, "modulate:a", 0.0, 0.6).finished
	camada.queue_free()
	protecao = PROTECAO_APOS_RENASCER
	morrendo = false
	jogador.set_physics_process(true)

func _ao_ganhar_gema(total: int) -> void:
	if total >= Globals.TOTAL_GEMAS:
		portal.ativar()
		guia.avisar("As 4 gemas são suas! O portal da ilha central acendeu.", 5.0)
	else:
		guia.avisar("Gema encontrada! Agora explore outra caverna.", 4.0)

func _ao_entrar_no_portal(corpo: Node2D) -> void:
	if venceu or not corpo.is_in_group("jogador"):
		return
	if Globals.gemas < Globals.TOTAL_GEMAS:
		guia.avisar("O portal está apagado. Faltam %d gemas." % (Globals.TOTAL_GEMAS - Globals.gemas))
		return
	venceu = true
	jogador.set_physics_process(false)
	get_tree().change_scene_to_file.call_deferred("res://vitoria.tscn")
