# Guía de referencia: "Videojuegos desde Cero con IA"

Fuente: https://juegos.artnati.org/ (leída el 2026-12-01, 15 páginas). Glosario leído de forma parcial: faltan sus 26 términos completos. El Tramo 2 (Web3) no se leyó.

## Propósito
Ruta autoguiada de unas 30 h, pensada para funcionar sin conexión (offline-first), para crear juegos 2D y 3D con **Godot 4.3+** (edición Standard, GDScript, sin .NET) con ayuda de asistentes de IA.
- Prompts con el método **CRTT+L**: Contexto (archivos, motor y versión), Rol, Tarea, Tono (es-CO) y Límites, en ese orden.
- Verificación **V.E.R.A.**:
  - Verificar que los nodos y métodos existen en la versión.
  - Examinar: probar con F5.
  - Revisar licencias y seguridad.
  - Atribuir: hacer un commit de Git como punto de guardado.
- Juego de práctica: **Centinela del Faro** (`centinela-del-faro/`), un 2D top-down. Tiene una guardiana, cristales, un dron patrullero y una baliza de salida.

## Convenciones técnicas obligatorias
- Resolución 960×540. Renderizador GL Compatibility. `default_texture_filter = 0` (pixel art nítido).
- Godot 4 solamente. Está prohibido usar `KinematicBody2D`, `export var` u `onready var` sin @, `move_and_slide(velocity)` con argumento, `NetworkedMultiplayerENet` y `get_node("/root/...")`.
- Movimiento: `Input.get_vector(...)` (la diagonal queda normalizada) y `move_and_slide()` sin argumentos, dentro de `_physics_process`. Siempre se multiplica por `delta` si no se usa velocity.
- Comunicación entre nodos con señales y grupos ("jugador", "cristales") y un Autoload `EstadoJuego`.
- Nombres de archivo en snake_case y minúsculas (si no, falla en Web e itch.io).
- InputMap: `mover_arriba`, `mover_abajo`, `mover_izquierda`, `mover_derecha` (WASD y flechas) y `pausar` (Esc o P).
- `.gitignore` con `.godot/`, `builds/`, `export_presets.cfg` y `*.tmp`.
- `PROJECT_CONTEXT.md` fija la versión de Godot, la convención snake_case y el uso obligatorio de señales.

```gdscript
extends CharacterBody2D
@export var velocidad: float = 210.0
func _physics_process(_delta: float) -> void:
	velocity = Input.get_vector("mover_izquierda", "mover_derecha", "mover_arriba", "mover_abajo") * velocidad
	move_and_slide()
```

## Estructura del proyecto
`scenes/` (`niveles/`, `ui/hud.tscn`, `entidades/jugador.tscn`, `menu_principal.tscn`), `scripts/` (`autoload/estado_juego.gd`), `assets/` (sprites, audio, models), `docs/GDD.md`, `builds/`.

## Arte, UI y audio (Módulo 4)
- Entidades de 32×32 px y baldosas de 48×48. La hoja de sprites usa cuadros de 32×32 (por ejemplo, 128×32 con 4 cuadros).
- Paleta de 5 colores (Verde Salvia: #407156, #F6F8F5, #F59E0B; borde #1B2A22). No se mezclan estilos.
- Imágenes en PNG RGBA. Efectos de sonido en WAV sin silencio inicial y música en OGG. No usar MP3 para efectos.
- Solo activos propios o CC0 verificados: Kenney.nl, OpenGameArt, Freesound o jsfxr. Nunca imágenes sacadas de buscadores.
- TileMapLayer de 48×48 con colisión, AnimatedSprite2D y CPUParticles2D.
- El HUD va en un CanvasLayer y ocupa menos del 10 % superior de la pantalla.

## GDD mínimo (Módulo 3), plantilla `docs/GDD.md`
```
# GDD Mínimo · [Nombre de tu juego]
- Bucle de 30 s: Moverse -> Esquivar peligro -> Recoger objetivo -> Cruzar salida.
- Cámara y vista: 2D Top-Down fija/suave a 960×540.
- Controles: WASD / Flechas para moverse; Esc / P para pausar.
- Victoria: Reunir todos los cristales de las zonas definidas.
- Derrota: Perder las 3 vidas disponibles.
- Alcance Vertical Slice: 1 nivel completo con HUD, audio y reinicio antes de crear el nivel 2.
```
- Usar el marco MDA y la regla de los 4 pasos de nivel: zona segura, primer reto aislado, combinación de riesgo y recompensa, y clímax con salida.
- Nada de mundo abierto ni multijugador desde el primer día. Un nivel completo vale más que 15 niveles vacíos.

## Construcción en 8 micro-hitos (Módulo 6)
1. Autoload `EstadoJuego`: vidas = 3, cristales, mejor puntaje y nivel actual. Guarda en `user://save.json` y valida con `FileAccess.file_exists` y `TYPE_DICTIONARY`.
2. Jugador: CharacterBody2D con un rectángulo de colisión de 24×24 y Camera2D con suavizado 6.0. Grupo "jugador". Velocidad 210 e invulnerabilidad de 1.1 s con parpadeo.
3. Nivel: Node2D, suelo y `Muros` (StaticBody2D).
4. Cristal: Area2D con círculo de radio 14 y señal `recolectado(valor: int)`. Usar `set_deferred("monitoring", false)` y luego `queue_free()`.
5. Dron: CharacterBody2D con círculo de radio 12 y `ZonaImpacto` de radio 16. Máquina de estados PATRULLA, PERSECUCION y RETORNO. Detecta a 180, patrulla a 95 y persigue a 135 (siempre más lento que el jugador).
6. HUD: CanvasLayer con `process_mode = ALWAYS` y panel de pausa. Poner `paused = false` antes de cambiar de escena.
7. Baliza de salida: se desbloquea cuando se recogen todos los cristales. La transición de nivel se hace en `nivel_base.gd`. Luego se crea el nivel 2.
8. Menú principal y pantalla final, con `change_scene_to_file()`.

Capas de colisión: Muros 1, Jugador 2, Cristales 3, Enemigos 4 y Baliza 5.

## Game feel y depuración (Módulo 7)
- Cámara con suavizado, invulnerabilidad con parpadeo, partículas y sonido inmediato al recibir golpes o recoger cosas.
- Pulso de daño: `Color(1, 0.45, 0.45)` durante 0,15 s. Coyote time de 0,1 s en juegos de plataformas.
- Playtesting con 3 personas sin darles ayuda verbal.
- Si un arreglo falla 2 veces, usar `git diff` o volver al último punto sano.

## 3D (Módulo 8)
- Equivalencias 2D→3D: CharacterBody3D, MeshInstance3D (.glb), SpringArm3D con Camera3D.
- Modelos en glTF binario (.glb). Menos de 150 k triángulos. Colisión con el sufijo `-col`.

## Publicación (Módulo 9)
- Instalar las plantillas de exportación.
- Web: `builds/web/index.html` con Thread Support desactivado.
- Windows: `builds/windows/`.
- itch.io: subir un .zip con `index.html` en la raíz y marcar "played in the browser".
- Probar en una carpeta limpia.

## Multijugador (Módulo 10)
- Herramientas: `ENetMultiplayerPeer`, `MultiplayerSpawner` y `MultiplayerSynchronizer` a 20 Hz (`replication_interval = 0.05`).
- El servidor manda: un `@rpc("any_peer")` siempre valida con `multiplayer.is_server()`. No confiar en el cliente para el puntaje ni la vida.

## IA de enemigos (Módulo 11)
- NavigationRegion2D, NavigationAgent2D y RayCast2D.
- Estados: PATRULLA, ALERTA (0,5 s), PERSECUCION, BUSQUEDA y RETORNO.
- La ruta se recalcula con un Timer cada 0,15–0,25 s, no en cada fotograma.

## Errores frecuentes (glosario)
- ERR-01: `move_and_slide` con argumentos.
- ERR-02: falta la forma de colisión.
- ERR-03: la pausa se congela (falta PROCESS_MODE_ALWAYS).
- ERR-04: `export` u `onready` sin @.
- ERR-05: no se valida el save la primera vez.
- ERR-06: no hay invulnerabilidad.
- ERR-07: no se usa `delta`.
- ERR-08: mayúsculas en los nombres de archivo.
