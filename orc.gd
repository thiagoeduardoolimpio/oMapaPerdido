extends CharacterBody2D
# Orc: cada um sorteia um comportamento. O jogador não consegue matá-lo, só fugir.

signal acertou

enum Tipo { CACADOR, EMBOSCADA, ANDARILHO }

const PASTA := "res://assets/npc/Orc1/With_shadow/orc1_%s_with_shadow.png"
const DIRECOES := ["down", "up", "left", "right"]
const ALCANCE_ATAQUE := 44.0
const ALCANCE_GOLPE := 58.0
const DISTANCIA_DESISTIR := 520.0

var jogador: Node2D
var tipo: Tipo
var velocidade := 0.0
var sprite: AnimatedSprite2D
var direcao := "down"
var surgindo := 1.0
var recarga := 0.0
var atacando := 0.0
var golpe_dado := false
var cacando := false
var passeio := Vector2.ZERO
var tempo_passeio := 0.0
var desvio := Vector2.ZERO
var tempo_desvio := 0.0

func _ready() -> void:
	tipo = [Tipo.CACADOR, Tipo.EMBOSCADA, Tipo.ANDARILHO].pick_random()
	velocidade = randf_range(115.0, 175.0)
	# fica numa camada própria: não empurra o jogador nem ativa saídas ou gemas
	collision_layer = 8
	collision_mask = 1
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	add_collision_exception_with(jogador)

	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = criar_animacoes()
	sprite.scale = Vector2(2, 2)
	sprite.position = Vector2(0, 4)
	add_child(sprite)
	sprite.play("idle_down")

	var forma := CollisionShape2D.new()
	var retangulo := RectangleShape2D.new()
	retangulo.size = Vector2(22, 24)
	forma.shape = retangulo
	forma.position = Vector2(0, 12)
	add_child(forma)

	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.6)
	mostrar_alerta()

func criar_animacoes() -> SpriteFrames:
	var quadros := SpriteFrames.new()
	for dados in [["idle", 4, 6.0, true], ["walk", 6, 9.0, true], ["attack", 8, 12.0, false]]:
		var folha: Texture2D = load(PASTA % dados[0])
		for linha in DIRECOES.size():
			var nome: String = dados[0] + "_" + DIRECOES[linha]
			quadros.add_animation(nome)
			quadros.set_animation_speed(nome, dados[2])
			quadros.set_animation_loop(nome, dados[3])
			for coluna in dados[1]:
				var recorte := AtlasTexture.new()
				recorte.atlas = folha
				recorte.region = Rect2(coluna * 64, linha * 64, 64, 64)
				quadros.add_frame(nome, recorte)
	return quadros

func mostrar_alerta() -> void:
	var alerta := Label.new()
	alerta.text = "!"
	alerta.position = Vector2(-6, -62)
	alerta.add_theme_font_size_override("font_size", 28)
	alerta.add_theme_color_override("font_color", Color(1, 0.35, 0.25))
	alerta.add_theme_constant_override("outline_size", 8)
	alerta.add_theme_color_override("font_outline_color", Color.BLACK)
	add_child(alerta)
	var tween := create_tween()
	tween.tween_interval(0.9)
	tween.tween_callback(alerta.queue_free)

func _physics_process(delta: float) -> void:
	recarga = max(recarga - delta, 0.0)
	velocity = Vector2.ZERO
	if surgindo > 0.0:
		surgindo -= delta
		return

	var ate_jogador := jogador.global_position - global_position
	var distancia := ate_jogador.length()

	if atacando > 0.0:
		atacando -= delta
		# o dano só acontece no meio do golpe, então dá para escapar
		if not golpe_dado and sprite.frame >= 3:
			golpe_dado = true
			if distancia <= ALCANCE_GOLPE:
				acertou.emit()
		return

	decidir(delta, distancia)

	if cacando and distancia <= ALCANCE_ATAQUE:
		if recarga <= 0.0 and jogador.is_physics_processing():
			atacar(ate_jogador)
		else:
			animar("idle", ate_jogador)
		return

	if cacando:
		velocity = ate_jogador.normalized() * velocidade
		if tempo_desvio > 0.0:
			tempo_desvio -= delta
			velocity = desvio * velocidade
	elif tipo != Tipo.EMBOSCADA:
		velocity = passeio * velocidade * 0.4

	var antes := global_position
	move_and_slide()
	# se enganchou na parede enquanto persegue, tenta contornar
	if cacando and tempo_desvio <= 0.0 and global_position.distance_to(antes) < velocidade * delta * 0.3:
		desvio = ate_jogador.normalized().orthogonal() * [-1.0, 1.0].pick_random()
		tempo_desvio = 0.5

	animar("walk" if velocity.length() > 5.0 else "idle", velocity if velocity.length() > 5.0 else ate_jogador)

func decidir(delta: float, distancia: float) -> void:
	if distancia > DISTANCIA_DESISTIR:
		cacando = false
	elif tipo == Tipo.CACADOR:
		cacando = true
	elif tipo == Tipo.EMBOSCADA and distancia < 110.0:
		cacando = true

	tempo_passeio -= delta
	if tempo_passeio <= 0.0:
		tempo_passeio = randf_range(0.8, 2.2)
		passeio = Vector2.ZERO if randf() < 0.35 else Vector2.RIGHT.rotated(randf() * TAU)
		# o andarilho muda de ideia de tempos em tempos
		if tipo == Tipo.ANDARILHO and distancia < 200.0:
			cacando = randf() < 0.45

func atacar(ate_jogador: Vector2) -> void:
	golpe_dado = false
	atacando = 8.0 / 12.0
	recarga = randf_range(1.4, 2.0)
	animar("attack", ate_jogador)
	sprite.frame = 0

func animar(acao: String, para_onde: Vector2) -> void:
	if abs(para_onde.x) >= abs(para_onde.y):
		direcao = "right" if para_onde.x > 0 else "left"
	else:
		direcao = "down" if para_onde.y > 0 else "up"
	sprite.play(acao + "_" + direcao)
