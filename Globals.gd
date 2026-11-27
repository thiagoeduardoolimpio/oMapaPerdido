extends Node

signal gemas_atualizadas(total: int)
signal vidas_atualizadas(total: int)

var gemas := 0
var vidas := 3

func registrar_gema(nome_gema: String) -> void:
	gemas += 1
	print("Gema coletada: ", nome_gema)
	print("Total de gemas: ", gemas)
	gemas_atualizadas.emit(gemas)

func alterar_vidas(quantidade: int) -> void:
	vidas = max(vidas + quantidade, 0)
	vidas_atualizadas.emit(vidas)
