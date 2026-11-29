extends Node2D
# Espalha os geodos nas cavernas, controla a mineração (tecla E) e solta as gemas.

signal geodo_quebrado(posicao: Vector2, caverna: String)

const CENA_GEMA := preload("res://gema.tscn")
const GEMAS := {
	"caverna_central": ["Gema Verde", "idle_gemaVerde"],
	"caverna_sul": ["Gema Amarela", "idle_gemaAmarela"],
	"caverna_leste": ["Gema Azul", "idle_gemaAzul"],
	"caverna_oeste": ["Gema Arco-íris", "idle_gemaArcoiris"],
}
# 20 posições de geodo em cada caverna (relativas à própria caverna)
const POSICOES := {
	"caverna_central": [
		Vector2(272, 404), Vector2(336, 340), Vector2(368, 884), Vector2(400, 436), Vector2(432, 340),
		Vector2(464, 884), Vector2(752, 756), Vector2(784, 212), Vector2(816, 692), Vector2(912, 692),
		Vector2(912, 788), Vector2(1072, 276), Vector2(1072, 404), Vector2(1168, 404), Vector2(1232, 276),
		Vector2(1232, 948), Vector2(1264, 404), Vector2(1328, 276), Vector2(1360, 372), Vector2(1360, 916),
	],
	"caverna_sul": [
		Vector2(240, 340), Vector2(272, 436), Vector2(304, 532), Vector2(336, 884), Vector2(368, 308),
		Vector2(432, 692), Vector2(432, 884), Vector2(496, 820), Vector2(720, 436), Vector2(752, 948),
		Vector2(784, 500), Vector2(848, 404), Vector2(848, 948), Vector2(944, 372), Vector2(1168, 372),
		Vector2(1200, 244), Vector2(1328, 276), Vector2(1360, 724), Vector2(1424, 244), Vector2(1456, 660),
	],
	"caverna_leste": [
		Vector2(272, 948), Vector2(336, 884), Vector2(400, 244), Vector2(400, 948), Vector2(464, 564),
		Vector2(464, 916), Vector2(496, 980), Vector2(528, 884), Vector2(560, 404), Vector2(560, 564),
		Vector2(592, 468), Vector2(624, 532), Vector2(816, 916), Vector2(880, 948), Vector2(944, 980),
		Vector2(1040, 468), Vector2(1104, 500), Vector2(1136, 436), Vector2(1392, 212), Vector2(1424, 276),
	],
	"caverna_oeste": [
		Vector2(240, 340), Vector2(240, 884), Vector2(272, 436), Vector2(304, 532), Vector2(336, 340),
		Vector2(336, 884), Vector2(656, 788), Vector2(784, 340), Vector2(880, 340), Vector2(976, 308),
		Vector2(1072, 948), Vector2(1136, 756), Vector2(1136, 852), Vector2(1168, 980), Vector2(1232, 820),
		Vector2(1264, 948), Vector2(1392, 340), Vector2(1392, 468), Vector2(1392, 596), Vector2(1488, 468),
	],
}
const BATIDAS := 3
const ALCANCE := 60.0
const INTERVALO := 0.25
const PONTOS_GEODO := 10

var geodos: Array[StaticBody2D] = []
var texturas: Array[Texture2D] = []
var jogador: Node2D
var aviso: Label
var espera := 0.0

func _ready() -> void:
	jogador = get_tree().get_first_node_in_group("jogador")

	# remove a gema de teste, caso ela ainda esteja no mundo
	var gema_teste := get_parent().get_node_or_null("gema")
	if gema_teste:
		gema_teste.queue_free()

	for estagio in BATIDAS:
		texturas.append(desenhar_geodo(estagio))

	var cavernas := get_parent().get_node_or_null("cavernas")
	if cavernas == null:
		push_warning("Nó 'cavernas' não encontrado no mundo.")
		return
	for nome_caverna in GEMAS:
		var caverna := cavernas.get_node(nome_caverna)
		var posicoes: Array = POSICOES[nome_caverna]
		var premiado := randi_range(0, posicoes.size() - 1)
		for i in posicoes.size():
			criar_geodo(caverna.global_position + posicoes[i], nome_caverna, i == premiado)

	criar_aviso()

func criar_geodo(posicao: Vector2, nome_caverna: String, tem_gema: bool) -> void:
	var geodo := StaticBody2D.new()
	add_child(geodo)
	geodo.global_position = posicao
	geodo.set_meta("caverna", nome_caverna)
	geodo.set_meta("tem_gema", tem_gema)
	geodo.set_meta("batidas", 0)

	var sprite := Sprite2D.new()
	sprite.name = "sprite"
	sprite.texture = texturas[0]
	sprite.scale = Vector2(2, 2)
	sprite.position = Vector2(0, -13)
	geodo.add_child(sprite)

	var forma := CollisionShape2D.new()
	var retangulo := RectangleShape2D.new()
	retangulo.size = Vector2(28, 16)
	forma.shape = retangulo
	forma.position = Vector2(0, -7)
	geodo.add_child(forma)
	geodos.append(geodo)

func criar_aviso() -> void:
	aviso = Label.new()
	aviso.text = "E - minerar"
	aviso.z_index = 50
	aviso.add_theme_font_size_override("font_size", 14)
	aviso.add_theme_constant_override("outline_size", 5)
	aviso.add_theme_color_override("font_outline_color", Color.BLACK)
	aviso.visible = false
	add_child(aviso)

func geodo_proximo() -> StaticBody2D:
	var escolhido: StaticBody2D = null
	var menor := ALCANCE
	for geodo in geodos:
		var distancia := jogador.global_position.distance_to(geodo.global_position + Vector2(0, -8))
		if distancia < menor:
			menor = distancia
			escolhido = geodo
	return escolhido

func _process(delta: float) -> void:
	espera = max(espera - delta, 0.0)
	if aviso == null or jogador == null:
		return
	var geodo := geodo_proximo()
	aviso.visible = geodo != null
	if geodo:
		aviso.global_position = geodo.global_position + Vector2(-38, -52)

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.physical_keycode != KEY_E or espera > 0.0 or jogador == null:
		return
	var geodo := geodo_proximo()
	if geodo:
		bater(geodo)

func bater(geodo: StaticBody2D) -> void:
	espera = INTERVALO
	var batidas: int = geodo.get_meta("batidas") + 1
	geodo.set_meta("batidas", batidas)
	soltar_lascas(geodo.global_position + Vector2(0, -14), 5)
	if batidas >= BATIDAS:
		quebrar(geodo)
		return
	var sprite: Sprite2D = geodo.get_node("sprite")
	sprite.texture = texturas[batidas]
	var tremor := create_tween()
	for deslocamento in [4.0, -4.0, 2.0, 0.0]:
		tremor.tween_property(sprite, "position:x", deslocamento, 0.04)

func quebrar(geodo: StaticBody2D) -> void:
	var posicao := geodo.global_position
	var nome_caverna: String = geodo.get_meta("caverna")
	var tem_gema: bool = geodo.get_meta("tem_gema")
	geodos.erase(geodo)
	geodo.queue_free()
	soltar_lascas(posicao + Vector2(0, -12), 14)
	Globals.somar_pontos(PONTOS_GEODO)
	texto_flutuante("+%d" % PONTOS_GEODO, posicao + Vector2(22, -26))
	if tem_gema:
		soltar_gema(posicao, nome_caverna)
	geodo_quebrado.emit(posicao, nome_caverna)

func soltar_gema(posicao: Vector2, nome_caverna: String) -> void:
	var gema: Area2D = CENA_GEMA.instantiate()
	gema.nome_gema = GEMAS[nome_caverna][0]
	gema.animacao = GEMAS[nome_caverna][1]
	gema.monitoring = false
	gema.scale = Vector2(1.4, 1.4)
	add_child(gema)
	gema.global_position = posicao + Vector2(0, -8)
	texto_flutuante(GEMAS[nome_caverna][0] + "!", posicao + Vector2(-44, -64))
	# a gema salta antes de poder ser coletada
	var salto := create_tween()
	salto.tween_property(gema, "position:y", gema.position.y - 34, 0.3).set_ease(Tween.EASE_OUT)
	salto.tween_property(gema, "position:y", gema.position.y, 0.3).set_ease(Tween.EASE_IN)
	await salto.finished
	gema.set_deferred("monitoring", true)

func texto_flutuante(texto: String, posicao: Vector2) -> void:
	var rotulo := Label.new()
	rotulo.text = texto
	rotulo.z_index = 60
	rotulo.add_theme_font_size_override("font_size", 18)
	rotulo.add_theme_constant_override("outline_size", 6)
	rotulo.add_theme_color_override("font_outline_color", Color.BLACK)
	add_child(rotulo)
	rotulo.global_position = posicao
	var tween := create_tween().set_parallel()
	tween.tween_property(rotulo, "position:y", rotulo.position.y - 30, 0.9)
	tween.tween_property(rotulo, "modulate:a", 0.0, 0.9)
	tween.chain().tween_callback(rotulo.queue_free)

func soltar_lascas(posicao: Vector2, quantidade: int) -> void:
	for i in quantidade:
		var lasca := Polygon2D.new()
		lasca.polygon = PackedVector2Array([Vector2(-3, -2), Vector2(2, -3), Vector2(3, 2), Vector2(-2, 3)])
		lasca.color = [Color("8d8794"), Color("5f5a68"), Color("b9b3c0")].pick_random()
		lasca.z_index = 40
		add_child(lasca)
		lasca.global_position = posicao
		var destino := lasca.position + Vector2(randf_range(-30, 30), randf_range(-24, 14))
		var tween := create_tween().set_parallel()
		tween.tween_property(lasca, "position", destino, 0.35)
		tween.tween_property(lasca, "modulate:a", 0.0, 0.35)
		tween.chain().tween_callback(lasca.queue_free)

# desenha a pedra em pixel art; a cada estágio aparecem mais rachaduras
func desenhar_geodo(estagio: int) -> Texture2D:
	var imagem := Image.create(18, 15, false, Image.FORMAT_RGBA8)
	for y in 15:
		for x in 18:
			var d := Vector2((x - 8.5) / 8.4, (y - 7.4) / 6.6).length()
			if d > 1.0:
				continue
			var cor := Color("77727f")
			if x + y < 13:
				cor = Color("a09aa8")
			elif x + y > 20:
				cor = Color("55505e")
			if d > 0.82:
				cor = Color("24202a")
			imagem.set_pixel(x, y, cor)
	# brilho de cristal igual em todos, para a gema continuar sendo surpresa
	for p in [Vector2i(5, 6), Vector2i(6, 5), Vector2i(11, 9), Vector2i(12, 8)]:
		imagem.set_pixelv(p, Color("d9f4ff"))
	var rachaduras := [
		[Vector2i(9, 2), Vector2i(9, 3), Vector2i(8, 4), Vector2i(8, 5), Vector2i(9, 6), Vector2i(10, 7)],
		[Vector2i(10, 8), Vector2i(9, 9), Vector2i(8, 10), Vector2i(8, 11), Vector2i(7, 6), Vector2i(6, 7), Vector2i(5, 8), Vector2i(4, 8), Vector2i(11, 6), Vector2i(12, 5), Vector2i(13, 5)],
	]
	for i in estagio:
		for p in rachaduras[i]:
			imagem.set_pixelv(p, Color("17131c"))
	return ImageTexture.create_from_image(imagem)