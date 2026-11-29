extends CanvasLayer
# Orienta o jogador: história no começo, objetivo no topo e avisos rápidos.

const PAGINAS := [
	"CRISTALIS\n\nQuatro gemas estão escondidas nas cavernas destas ilhas.\nCom elas, o portal da ilha central se abre.",
	"COMO JOGAR\n\nSetas: andar\nE: minerar os geodos\n\nCada caverna esconde uma gema em um dos geodos.",
	"CUIDADO\n\nAlguns geodos acordam orcs.\nVocê não tem arma: fuja!\nSe perder toda a vida, volta para a ilha central.",
]

var jogador: Node2D
var pagina := 0
var painel: PanelContainer
var texto_painel: Label
var objetivo: Label
var aviso: Label
var tween_aviso: Tween

func _ready() -> void:
	layer = 5
	objetivo = criar_rotulo(18, Color(1, 0.93, 0.65))
	objetivo.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	objetivo.offset_top = 56

	aviso = criar_rotulo(22, Color.WHITE)
	aviso.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	aviso.offset_top = -110
	aviso.offset_bottom = -30
	aviso.modulate.a = 0.0

	criar_painel()
	atualizar_objetivo(Globals.gemas)
	Globals.gemas_atualizadas.connect(atualizar_objetivo)
	mostrar_pagina()
	jogador.set_physics_process(false)

func criar_rotulo(tamanho: int, cor: Color) -> Label:
	var rotulo := Label.new()
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rotulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rotulo.add_theme_font_size_override("font_size", tamanho)
	rotulo.add_theme_color_override("font_color", cor)
	rotulo.add_theme_constant_override("outline_size", 6)
	rotulo.add_theme_color_override("font_outline_color", Color.BLACK)
	add_child(rotulo)
	return rotulo

func criar_painel() -> void:
	painel = PanelContainer.new()
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.1, 0.07, 0.06, 0.94)
	estilo.border_color = Color(0.82, 0.62, 0.32)
	estilo.set_border_width_all(4)
	estilo.set_corner_radius_all(10)
	estilo.set_content_margin_all(24)
	painel.add_theme_stylebox_override("panel", estilo)
	painel.custom_minimum_size = Vector2(620, 240)
	add_child(painel)
	painel.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)
	painel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	painel.grow_vertical = Control.GROW_DIRECTION_BOTH

	texto_painel = Label.new()
	texto_painel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto_painel.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	texto_painel.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto_painel.add_theme_font_size_override("font_size", 22)
	painel.add_child(texto_painel)

func mostrar_pagina() -> void:
	texto_painel.text = PAGINAS[pagina] + "\n\n[ Enter ou Espaço para continuar ]"

func _input(event: InputEvent) -> void:
	if not painel.visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			get_viewport().set_input_as_handled()
			pagina += 1
			if pagina < PAGINAS.size():
				mostrar_pagina()
			else:
				painel.visible = false
				jogador.set_physics_process(true)

func atualizar_objetivo(total: int) -> void:
	if total >= Globals.TOTAL_GEMAS:
		objetivo.text = "Objetivo: volte à ilha central e entre no portal"
	else:
		objetivo.text = "Objetivo: encontre as gemas nas cavernas (%d de %d)" % [total, Globals.TOTAL_GEMAS]

func avisar(mensagem: String, duracao := 3.0) -> void:
	aviso.text = mensagem
	if tween_aviso:
		tween_aviso.kill()
	aviso.modulate.a = 1.0
	tween_aviso = create_tween()
	tween_aviso.tween_interval(duracao)
	tween_aviso.tween_property(aviso, "modulate:a", 0.0, 0.5)
