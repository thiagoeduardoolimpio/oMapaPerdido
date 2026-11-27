extends Control

@onready var contador_gemas: Label = $container/gemas_container/gema_contador
@onready var contador_vidas: Label = $container/hp_container/hp_contador

func _ready() -> void:
	Globals.gemas_atualizadas.connect(atualizar_gemas)
	Globals.vidas_atualizadas.connect(atualizar_vidas)
	atualizar_gemas(Globals.gemas)
	atualizar_vidas(Globals.vidas)

func atualizar_gemas(total: int) -> void:
	contador_gemas.text = "%04d" % total

func atualizar_vidas(total: int) -> void:
	contador_vidas.text = str(total)

