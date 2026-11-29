extends Control

@onready var contador_gemas: Label = $container/gemas_container/gema_contador
@onready var contador_vidas: Label = $container/hp_container/hp_contador

var contador_pontos: Label

func _ready() -> void:
	criar_contador_pontos()
	Globals.gemas_atualizadas.connect(atualizar_gemas)
	Globals.vidas_atualizadas.connect(atualizar_vidas)
	Globals.pontos_atualizados.connect(atualizar_pontos)
	atualizar_gemas(Globals.gemas)
	atualizar_vidas(Globals.vidas)
	atualizar_pontos(Globals.pontos)

# a pontuação fica no topo, no centro, com a mesma fonte do contador de gemas
func criar_contador_pontos() -> void:
	contador_pontos = Label.new()
	contador_pontos.name = "pontos_contador"
	contador_pontos.add_theme_font_override("font", contador_gemas.get_theme_font("font"))
	contador_pontos.add_theme_font_size_override("font_size", 34)
	contador_pontos.add_theme_constant_override("outline_size", 6)
	contador_pontos.add_theme_color_override("font_outline_color", Color.BLACK)
	contador_pontos.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(contador_pontos)
	contador_pontos.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	contador_pontos.offset_top = 10

func atualizar_gemas(total: int) -> void:
	contador_gemas.text = "%04d" % total

func atualizar_vidas(total: float) -> void:
	contador_vidas.text = "%.1f" % total

func atualizar_pontos(total: int) -> void:
	contador_pontos.text = "PONTOS %04d" % total
