extends "res://tela.gd"

var instrucoes: Label

func _ready() -> void:
	montar_base(Color8(24, 92, 104))
	texto("CRISTALIS", 64, Color(1, 0.86, 0.45))
	texto("Encontre as 4 gemas e abra o portal", 22)
	var jogar := botao("Jogar", iniciar)
	botao("Como jogar", alternar_instrucoes)
	botao("Sair", func(): get_tree().quit())
	instrucoes = texto("Setas: andar     E: minerar\nCada caverna tem uma gema escondida em um geodo.\nFuja dos orcs: cada golpe tira 0.5 de vida.\nCom 4 gemas, entre no portal da ilha central.", 18)
	instrucoes.visible = false
	jogar.grab_focus()

func iniciar() -> void:
	Globals.reiniciar()
	get_tree().change_scene_to_file("res://mundo.tscn")

func alternar_instrucoes() -> void:
	instrucoes.visible = not instrucoes.visible
