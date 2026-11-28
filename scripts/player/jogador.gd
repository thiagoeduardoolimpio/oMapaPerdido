extends CharacterBody2D

const SPEED = 300.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var direcao := "down"

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector(
		"ui_left",
		"ui_right",
		"ui_up",
		"ui_down"
	)

	velocity = direction * SPEED

	move_and_slide()
	atualizar_animacao(direction)

func atualizar_animacao(direction: Vector2) -> void:
	if direction != Vector2.ZERO:
		if abs(direction.x) >= abs(direction.y):
			direcao = "right" if direction.x > 0 else "left"
		else:
			direcao = "down" if direction.y > 0 else "up"
		sprite.play("walk_" + direcao)
	elif sprite.sprite_frames.has_animation("idle_" + direcao):
		sprite.play("idle_" + direcao)
	elif direcao == "down":
		sprite.play("idle")
	else:
		sprite.animation = "walk_" + direcao
		sprite.stop()
