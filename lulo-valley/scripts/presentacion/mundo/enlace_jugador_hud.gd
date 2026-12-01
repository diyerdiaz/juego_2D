class_name EnlaceJugadorHud
extends Node
## Entrega las herramientas al jugador y conecta el inventario con el HUD y su panel.
## Debe ir después del jugador y del HUD en la escena.

@export var jugador: Jugador
@export var hud: Hud
@export var inventario_ui: InventarioUi


func _ready() -> void:
	var inventario: Inventario = EstadoJuego.inventario
	var cultivo: DatosCultivo = FabricaSelectorHerramientas.CULTIVO_INICIAL
	jugador.configurar_selector(FabricaSelectorHerramientas.crear(inventario))
	jugador.herramienta_cambiada.connect(hud.mostrar_herramienta)
	hud.mostrar_herramienta(jugador.herramienta_actual())
	hud.configurar_calendario(EstadoJuego.calendario)
	hud.configurar_contadores(inventario, cultivo.item_semilla, cultivo.item_cosecha)
	inventario_ui.configurar(inventario)
