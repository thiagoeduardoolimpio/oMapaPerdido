extends Area2D
# Portal final no chão. Fica apagado até o jogador ter as 4 gemas.

const RAIO := 54.0
const PEDRAS := 10

var ativo := false
var tempo := 0.0

func _ready() -> void:
	z_index = -1
	var forma := CollisionShape2D.new()
	var circulo := CircleShape2D.new()
	circulo.radius = 30.0
	forma.shape = circulo
	add_child(forma)

func ativar() -> void:
	ativo = true
	queue_redraw()

func _process(delta: float) -> void:
	if ativo:
		tempo += delta
		queue_redraw()

func _draw() -> void:
	var pulso := (sin(tempo * 4.0) + 1.0) / 2.0
	var centro := Color("24344a")
	var espiral := Color("5b7390")
	var runa := Color("7f93a8")
	if ativo:
		centro = Color("123f8c").lerp(Color("1c6fd0"), pulso)
		espiral = Color("7df3ff")
		runa = Color("c8fbff")
		draw_circle(Vector2.ZERO, RAIO + 14.0 + 6.0 * pulso, Color(0.35, 0.9, 1.0, 0.22))

	draw_circle(Vector2.ZERO, RAIO, Color("2b2833"))
	draw_circle(Vector2.ZERO, RAIO - 12.0, centro)

	# redemoinho
	for braco in 3:
		var pontos := PackedVector2Array()
		for i in 22:
			var t := i / 21.0
			var angulo := braco * TAU / 3.0 + t * 3.6 - tempo * 2.5
			pontos.append(Vector2.from_angle(angulo) * (4.0 + t * (RAIO - 19.0)))
		draw_polyline(pontos, espiral, 3.0)
	draw_circle(Vector2.ZERO, 6.0 + 3.0 * pulso, runa)

	# anel de pedras com runas
	for i in PEDRAS:
		var lugar := Vector2.from_angle(i * TAU / PEDRAS) * (RAIO - 5.0)
		draw_circle(lugar, 10.0, Color("34303d"))
		draw_circle(lugar + Vector2(-1, -2), 7.5, Color("9b96a6"))
		draw_circle(lugar, 2.5, runa)
