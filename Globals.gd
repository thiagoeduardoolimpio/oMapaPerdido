extends Node

var gemas := 0

func registrar_gema(nome_gema: String):
	gemas += 1
	print("Gema coletada: ", nome_gema)
	print("Total de gemas: ", gemas)
