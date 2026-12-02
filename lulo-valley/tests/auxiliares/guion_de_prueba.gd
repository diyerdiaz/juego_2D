class_name GuionDePrueba
extends RefCounted
## Guion corto de cuatro pasos para probar la novena sin depender del guion real.


static func paso(
	elfo: int, accion: StringName, frase: String, etapa: StringName = &"gozos"
) -> PasoNovena:
	var nuevo := PasoNovena.new()
	nuevo.elfo = elfo
	nuevo.accion = accion
	nuevo.frase = frase
	nuevo.duracion = 2.0
	nuevo.etapa = etapa
	return nuevo


static func corto() -> GuionNovena:
	var guion := GuionNovena.new()
	guion.bienvenida = "¡Bienvenido!"
	guion.duracion_bienvenida = 2.0
	var pasos: Array[PasoNovena] = [
		paso(PasoNovena.TODOS, &"rezar", "Uno", &"oracion"),
		paso(PasoNovena.TODOS, &"cantar", "Dos", &"gozos"),
		paso(1, &"aplaudir", "Tres", &"villancicos"),
		paso(PasoNovena.TODOS, &"quieto", "", &"pausa"),
	]
	guion.pasos = pasos
	return guion
