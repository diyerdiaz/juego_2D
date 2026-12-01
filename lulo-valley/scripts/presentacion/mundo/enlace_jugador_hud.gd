class_name EnlaceJugadorHud
extends Node
## Entrega las herramientas al jugador y muestra la activa en el HUD.
## Debe ir después del jugador y del HUD en la escena.

@export var jugador: Jugador
@export var hud: Hud


func _ready() -> void:
	jugador.configurar_selector(FabricaSelectorHerramientas.crear(EstadoJuego.inventario))
	jugador.herramienta_cambiada.connect(hud.mostrar_herramienta)
	hud.mostrar_herramienta(jugador.herramienta_actual())
