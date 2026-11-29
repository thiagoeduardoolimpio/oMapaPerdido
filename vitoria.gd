extends "res://tela.gd"

func _ready() -> void:
	montar_base(Color8(38, 18, 52))
	texto("VOCÊ VENCEU!", 60, Color(1, 0.86, 0.45))
	texto("O portal se abriu com o poder das 4 gemas.", 22)
	texto("Pontuação final: %d" % Globals.pontos, 34)
	texto("Desmaios: %d" % Globals.mortes, 22)
	var denovo := botao("Jogar novamente", jogar_de_novo)
	botao("Menu principal", voltar_ao_menu)
	denovo.grab_focus()

func jogar_de_novo() -> void:
	Globals.reiniciar()
	get_tree().change_scene_to_file("res://mundo.tscn")

func voltar_ao_menu() -> void:
	Globals.reiniciar()
	get_tree().change_scene_to_file("res://menu.tscn")
