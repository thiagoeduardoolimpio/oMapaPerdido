extends Control
# Base das telas de menu e de vitória.

var coluna: VBoxContainer

func montar_base(cor_fundo: Color) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fundo := ColorRect.new()
	fundo.color = cor_fundo
	add_child(fundo)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var centro := CenterContainer.new()
	add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	coluna = VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 16)
	centro.add_child(coluna)

func texto(conteudo: String, tamanho: int, cor := Color.WHITE) -> Label:
	var rotulo := Label.new()
	rotulo.text = conteudo
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotulo.add_theme_font_size_override("font_size", tamanho)
	rotulo.add_theme_color_override("font_color", cor)
	rotulo.add_theme_constant_override("outline_size", 8)
	rotulo.add_theme_color_override("font_outline_color", Color.BLACK)
	coluna.add_child(rotulo)
	return rotulo

func botao(conteudo: String, acao: Callable) -> Button:
	var novo := Button.new()
	novo.text = conteudo
	novo.custom_minimum_size = Vector2(280, 52)
	novo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	novo.add_theme_font_size_override("font_size", 24)
	novo.pressed.connect(acao)
	coluna.add_child(novo)
	return novo
