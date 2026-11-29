extends Node

signal gemas_atualizadas(total: int)
signal vidas_atualizadas(total: float)
signal pontos_atualizados(total: int)

const VIDA_MAXIMA := 3.0
const TOTAL_GEMAS := 4

var gemas := 0
var vidas := VIDA_MAXIMA
var pontos := 0
var mortes := 0

func registrar_gema(nome_gema: String) -> void:
	gemas += 1
	print("Gema coletada: ", nome_gema)
	print("Total de gemas: ", gemas)
	somar_pontos(100)
	gemas_atualizadas.emit(gemas)

func somar_pontos(quantidade: int) -> void:
	pontos = max(pontos + quantidade, 0)
	pontos_atualizados.emit(pontos)

func alterar_vidas(quantidade: float) -> void:
	vidas = clampf(vidas + quantidade, 0.0, VIDA_MAXIMA)
	vidas_atualizadas.emit(vidas)

func reiniciar() -> void:
	gemas = 0
	vidas = VIDA_MAXIMA
	pontos = 0
	mortes = 0
	gemas_atualizadas.emit(gemas)
	vidas_atualizadas.emit(vidas)
	pontos_atualizados.emit(pontos)
