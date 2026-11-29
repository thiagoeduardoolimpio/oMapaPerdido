extends Node

signal gemas_atualizadas(total: int)
signal vidas_atualizadas(total: int)
signal pontos_atualizados(total: int)

const TOTAL_GEMAS := 4

var gemas := 0
var vidas := 3
var pontos := 0

func registrar_gema(nome_gema: String) -> void:
	gemas += 1
	print("Gema coletada: ", nome_gema)
	print("Total de gemas: ", gemas)
	gemas_atualizadas.emit(gemas)
	somar_pontos(100)

func somar_pontos(quantidade: int) -> void:
	pontos = max(pontos + quantidade, 0)
	pontos_atualizados.emit(pontos)

func alterar_vidas(quantidade: int) -> void:
	vidas = max(vidas + quantidade, 0)
	vidas_atualizadas.emit(vidas)

func reiniciar() -> void:
	gemas = 0
	vidas = 3
	pontos = 0
	gemas_atualizadas.emit(gemas)
	vidas_atualizadas.emit(vidas)
	pontos_atualizados.emit(pontos)
