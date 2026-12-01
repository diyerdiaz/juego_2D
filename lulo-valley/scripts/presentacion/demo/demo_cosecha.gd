class_name DemoCosecha
extends DemoAgricultura
## Demostración guionizada de la cosecha y el inventario. Hereda las piezas de la demo
## de agricultura (jugador, campo, HUD, narración) y solo cambia el guion.

const HERRAMIENTA_CANASTA: int = 3
const PUNTO_DE_PARADA_ABAJO_Y: float = 48.0
const PUNTO_DE_PARADA_ARRIBA_Y: float = 16.0
const PAUSA_INVENTARIO: float = 2.0

@onready var _inventario_ui: InventarioUi = $CapaInventario/InventarioUi


func _ejecutar() -> void:
	var madura := _campo.get_child(0) as ParcelaVista
	await _narrar("1. Esta parcela ya creció (días acelerados por código)", 0.8)
	_madurar(madura.parcela)
	await _caminar_hasta_la_parcela()
	await _usar(HERRAMIENTA_CANASTA, "2. Canasta: cosecha y sube el contador de lulos")
	await _mostrar_inventario()
	await _caminar_vertical(Vector2.DOWN, PUNTO_DE_PARADA_ABAJO_Y)
	await _usar(HERRAMIENTA_AZADA, "4. En otra parcela: prepara la tierra")
	await _usar(HERRAMIENTA_SEMILLAS, "5. Siembra: las semillas bajan de 10 a 9")
	await _usar(HERRAMIENTA_REGADERA, "6. Riega la nueva siembra")
	await _caminar_vertical(Vector2.UP, PUNTO_DE_PARADA_ARRIBA_Y)
	await _repetir_hasta_el_rebrote(madura)
	await _usar(HERRAMIENTA_CANASTA, "8. Cosecha otra vez: el lulo es perenne")
	await _narrar("Fin de la demostración", 1.0)
	demo_terminada.emit()
	if salir_al_terminar:
		get_tree().quit()


func _madurar(parcela: Parcela) -> void:
	var cultivo: DatosCultivo = FabricaSelectorHerramientas.CULTIVO_INICIAL
	var dia: int = 0
	parcela.preparar()
	parcela.sembrar(cultivo)
	while not parcela.puede_cosechar() and dia < MAX_DIAS:
		parcela.regar()
		parcela.avanzar_dia()
		dia += 1


func _mostrar_inventario() -> void:
	await _narrar("3. Abre el inventario (I): lulos y semillas", 0.4)
	_inventario_ui.abrir()
	await _esperar(PAUSA_INVENTARIO)
	_inventario_ui.cerrar()
	await _esperar(0.3)


func _caminar_vertical(direccion: Vector2, destino_y: float) -> void:
	var restante: float = TIEMPO_MAXIMO_CAMINATA
	_jugador.entrada_externa = direccion
	while signf(destino_y - _jugador.position.y) == direccion.y and restante > 0.0:
		await get_tree().physics_frame
		restante -= get_physics_process_delta_time()
	_jugador.entrada_externa = Vector2.ZERO
	_jugador.mirar_hacia(Vector2.RIGHT)
	await get_tree().physics_frame
	await get_tree().physics_frame
	await _esperar(0.4)


func _repetir_hasta_el_rebrote(vista: ParcelaVista) -> void:
	var dia: int = 0
	while not vista.parcela.puede_cosechar() and dia < MAX_DIAS:
		dia += 1
		_jugador.seleccionar_herramienta(HERRAMIENTA_REGADERA)
		await _esperar_libre()
		_jugador.usar_herramienta()
		await _pasar_dia("7. La planta cosechada rebrota: riega y pasa el día %d" % dia)
