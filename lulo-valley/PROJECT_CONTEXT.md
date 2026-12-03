# PROJECT_CONTEXT: Noches de Diciembre

Contexto fijo para cualquier asistente de IA. Léelo antes de escribir código. Plan completo: `../docs/plan-lulo-valley.md`.

## Motor y versión
- **Godot 4.7** (edición Standard, GDScript, sin .NET). Usar **solo APIs que existan desde Godot 4.3**.
- Renderizador GL Compatibility. Resolución 960×540, `canvas_items` + `integer`, filtro de textura Nearest (pixel art).
- Antes de usar un nodo o método, verifica que existe en 4.x (V.E.R.A.). No inventes APIs.

## Prohibido (sintaxis de Godot 3 y malas prácticas)
- `KinematicBody2D` (usar `CharacterBody2D`), `export var` y `onready var` sin `@` (usar `@export`, `@onready`).
- `move_and_slide(velocity)` con argumento: usar `velocity = ...` y `move_and_slide()` sin argumentos.
- `yield` (usar `await`), `connect("senal", obj, "metodo")` (usar `senal.connect(callable)`), `NetworkedMultiplayerENet`.
- `get_node("/root/...")`: se comunica con señales y con los autoloads declarados.
- Lógica de cultivo en el jugador: cada parcela es su propia escena (`parcela.tscn`) con su `Parcela` de dominio, y el jugador solo llama a `recibir_herramienta()`.

## Convenciones
- Archivos y carpetas en `snake_case` minúsculas (Linux distingue mayúsculas). Un archivo por clase.
- Clases `PascalCase` con `class_name`. Funciones y variables `snake_case`. Constantes `MAYUSCULAS`. Privados con prefijo `_`. Identificadores en español.
- **Tipado estático en todo.** Los avisos `untyped_declaration`, `unsafe_method_access`, `unsafe_property_access` y `unsafe_call_argument` son **error** (excepto en `res://addons`).
- Movimiento: `Input.get_vector(...)` y `move_and_slide()` en `_physics_process`. Todo el tiempo depende de `delta`, nunca de los FPS.
- Sin números mágicos: valores de juego en `datos/*.tres` o `const`.
- Funciones de unas 20 líneas como máximo. Dependencias por `_init()` (dominio) o `@export` (escenas).

## Señales (obligatorio)
- "Llama hacia abajo, señal hacia arriba". Un hijo nunca busca a su padre por ruta.
- Señales en participio pasado (`cultivo_cosechado`, `dia_cambiado`).
- Señales globales solo en el autoload `BusEventos`. HUD y audio escuchan el bus; no consultan nodos del mundo.
- Autoloads permitidos: `EstadoJuego`, `BusEventos`, `GestorGuardado`, `GestorEscenas`.

## Capas de arquitectura (dependencias hacia abajo)
1. **Presentación**: nodos y escenas (`scripts/presentacion/`, `scenes/`). Solo dibuja, lee entrada y reenvía acciones.
2. **Aplicación**: casos de uso `RefCounted` (`scripts/aplicacion/`): LabrarParcela, SembrarCultivo, RegarParcela, CosecharParcela, VenderItem, ComprarItem, AvanzarDia.
3. **Dominio**: `RefCounted` y `Resource`, sin nodos (`scripts/dominio/`): Calendario, Granja, EstadoParcela, Inventario, Billetera, ReglasCrecimiento, Mercado.
4. **Infraestructura**: implementa contratos del dominio (`scripts/infraestructura/`), p. ej. `RepositorioPartidaJson` en `user://`.

Guardado en JSON con `version_esquema` (no `ResourceSaver`). Datos de cultivos e ítems en `datos/` como `.tres`.

## Capas de colisión (provisional, ampliar solo con justificación)
Las capas de la guía de referencia, para Fase 2 en adelante:

| Capa | Nombre |
|---|---|
| 1 | Muros / obstáculos |
| 2 | Jugador |
| 3 | Interactuables (cama, caja de venta) |
| 4 | Enemigos (reservada, sin uso en el slice) |
| 5 | Salidas / zonas de transición |

Todo `CollisionObject2D` debe tener forma de colisión (ERR-02). Nombrar las capas en Project Settings cuando se usen.

## InputMap (acciones en español)
`mover_arriba`, `mover_abajo`, `mover_izquierda`, `mover_derecha` (WASD y flechas), `interactuar` (E), `usar_herramienta` (clic izquierdo, Espacio), `herramienta_siguiente` / `herramienta_anterior` (rueda), `abrir_inventario` (I, Tab), `pausar` (Esc, P), `menu_eventos` (F9: vista previa de eventos festivos, pausa el juego). Los nodos de UI con pausa usan `process_mode = PROCESS_MODE_ALWAYS`; restaurar `get_tree().paused = false` antes de cambiar de escena.

## Controles táctiles
- `ControlesTactiles` (`scenes/ui/controles_tactiles.tscn`, CanvasLayer capa 100, `PROCESS_MODE_ALWAYS`, hijo de la granja) crea por código un `JoystickTactil` (abajo izquierda) y `BotonTactil` para `usar_herramienta`, `interactuar`, `herramienta_siguiente`, `abrir_inventario`, `menu_eventos` (etiqueta "Eventos", bajo la barra del HUD; no hay botón de pausa porque nada escucha `pausar`). Arte propio dibujado con `_draw`.
- Solo se ve si el detector inyectable (`configurar(Callable)`, por defecto `DeteccionTactil.hay_pantalla_tactil()`: `is_touchscreen_available` o features `mobile`/`web_android`/`web_ios`) devuelve true. Para ver los controles en PC, inyecta `func() -> bool: return true`.
- Multitáctil: `_input` asigna cada índice de toque a un control (`procesar_evento`). `LogicaJoystick` (RefCounted) calcula vector analógico y zona muerta. `EmisorAccion` usa `Input.action_press/release` más `parse_input_event(InputEventAction)`: así valen `is_action_pressed` por consulta y por evento (`_unhandled_input`).
- Los controles tienen `mouse_filter` STOP para que el ratón emulado del toque no dispare `usar_herramienta`. `MenuEventos` tiene un botón Cerrar. `project.godot`: stretch `canvas_items` + aspect `expand`, orientación horizontal, `emulate_mouse_from_touch`.

## Flujo y verificación
- TDD con GUT 9.7.x: primero el test (`test:`), luego el código (`feat:`), luego `refactor:`. Tests en `tests/unit/` (dominio y aplicación) y `tests/integracion/`.
- Verificación única desde la raíz del repo: `./scripts_dev/check.sh` (importación, compilación de scripts, GUT, `gdlint`, `gdformat --check`).
- Solo se formatean y lintan `scripts/` y `tests/`; `addons/` queda fuera.
- Conventional Commits. Arte y audio solo propios o CC0 verificado, anotados en `docs/CREDITOS.md`.

## Nodos estacionales (temporada navideña)
`InterruptorTemporada` (con `invertido = true` oculta en temporada, p. ej. el cultivo bajo el camino navideño) y `TexturaEstacional` se unen al grupo `estacionales`. El `GestorEventos` llama `aplicar` sobre ese grupo al forzar o soltar la fecha de una vista previa (F9), así que todo lo estacional reacciona al instante. Un nodo desactivado por temporada (`PROCESS_MODE_DISABLED`) no avanza con el día: las parcelas ocultas conservan su estado. Los tests que usan `granja.tscn` y siembran deben forzar una `fecha_forzada` fuera de temporada.

`RopaEstacional` (hijo del jugador, grupo `estacionales`) cambia los `SpriteFrames` del jugador entre `jugador_frames.tres` y `jugador_navidad_frames.tres` (mismas animaciones) conservando animación y cuadro. La hoja navideña se regenera con `scripts_dev/generar_sprites_jugador_navidad.gd`. El caballo lleva su propio `RopaEstacional` (`caballo_frames.tres` / `caballo_navidad_frames.tres`): el jinete va dibujado en la hoja del caballo, así que la hoja navideña (`generar_sprites_caballo_navidad.gd`) lo viste igual que al jugador; las prendas están en `scripts_dev/ropa_navidena.gd`, compartido por ambos generadores.

## Cómo añadir un evento festivo (3 pasos)
1. Crear su escena en `scenes/eventos/` (un `EventoFestivo`), o dejar un nodo residente en la granja.
2. Crear su ficha `datos/eventos/<id>.tres` (`DatosEventoFestivo`: fecha, hora, escena, posición).
3. Añadir la ficha a `eventos` en `datos/eventos/indice_eventos.tres`. El registro no lista carpetas (falla en el juego exportado); si se olvida, `test_registro_eventos` falla indicando la ficha que falta.

## Noche larga: Nochebuena (24 de diciembre)
- El día de juego va de 6:00 a 2:00 (`MINUTOS_HORA_LIMITE` = 1560) y a esa hora se manda a dormir. Nochebuena empieza a las 00:00 (minuto 1440) y dura hasta el amanecer (minuto 1800 = `PersecucionRegalos.MINUTO_AMANECER`), así que su ficha lleva `extiende_noche_hasta` (1890): el `GestorEventos` llama `Calendario.postergar_hora_limite()` al lanzar el evento y `restaurar_hora_limite()` al terminar, retirarlo o salir del árbol. Al soltarla, si el reloj ya pasó las 2:00, se manda a dormir enseguida ("Día N"). `dormir()` también restaura el límite. La vista previa F9 funciona igual (adelanta a 00:00).
- Dominio sin nodos: `PersecucionRegalos` (estado de cada regalo, contador x/4, victoria o derrota al amanecer, reparto a los elfos), `DatosNochebuena` (textos y un comentario por regalo) y `Huida` (geometría de la huida de los Gruñones).
- Presentación: `EventoNochebuena` (un `EventoConElfos`; los elfos solo se crean al amanecer), `TrineoPapaNoel`, `Regalo` y `Grunon` (Area2D en el grupo `interactuables`, capa 4, que detecta al jugador con máscara 2: contacto o E lo atrapan). La demo es `scenes/demo/demo_nochebuena.tscn`.
- Primero el cartel, después Papá Noel: el `GestorEventos` asigna `evento.cartel` (propiedad de `EventoFestivo`, nula en pruebas aisladas) y emite `evento_iniciado` (que muestra el cartel) ANTES de llamar a `iniciar()`, así el evento ya ve si el cartel está visible. Por eso, con la fecha real o con F9, Papá Noel llega unos segundos más tarde (lo que dure el cartel, `CartelEvento.DURACION_TOTAL` = 6 s). `EventoNochebuena` espera la señal `CartelEvento.ocultado` (se emite al terminar el desvanecido o al llamar `ocultar()`) y solo entonces llama a Papá Noel; sin cartel, o con el cartel ya oculto, llega enseguida (la llamada es idempotente). Es igual con la fecha real y con F9, y sigue la duración real del cartel sin números mágicos.
- `TrineoPapaNoel`: el sprite (`generar_sprites_nochebuena.gd`) está dibujado mirando a la IZQUIERDA, con los renos delante y sus cabezas hacia allá. Al volar hacia la derecha se voltea (`flip_h`) y el `PuntoGlobo` (sobre la cabeza de Papá Noel, x = 16) cambia de lado y arrastra al globo ya creado, así los renos siempre van en la dirección del vuelo y el globo queda sobre Papá Noel.

## Reto de las velitas (7 de diciembre, 18:00)
- Ya no hay colocación por temporizador: las 10 velitas están escondidas por la granja (`puntos_escondite` de `scenes/eventos/velitas.tscn`, relativos a la posición del evento (96, 64)). El jugador las recoge con E (`VelitaPerdida`: Area2D en `interactuables`, capa 3, luz que titila para verse de noche) y las entrega con E junto a los elfos (`ZonaEntrega`, también `interactuable`). Cada entrega es incremental: entrega todas las que lleva; por cada una `EventoVelitas.colocar_siguiente()` pone una `Velita` en el camino y un elfo la prende (cola por elfo, y vuelve a su puesto). Las `Velita` del camino NO son interactuables, para que E junto a los elfos siempre entregue.
- Dominio sin nodos: `BusquedaVelitas` (total, encontradas, en mano, entregadas, completado). El avance se ve en el `Marcador` del evento (`%Contador` "Velitas: 3 / 10  (llevas 2)" y `%Mensaje`), no en el HUD superior. Los elfos avisan al inicio y si el jugador llega sin velitas.
- Sin prisa: la ficha `datos/eventos/velitas.tres` lleva `duracion_minutos = 0` (el gestor solo lo cierra si cambia el día) y `extiende_noche_hasta = 1890` (7:30 del día siguiente, como Nochebuena): al lanzarlo se aplaza la hora límite y no se manda a dormir a las 2:00. Con 1 minuto de juego por segundo real, de las 18:00 a las 31:30 hay 13,5 minutos reales de búsqueda tranquila. Al completarse, celebran (`pausa_tras_celebrar`) y el propio evento llama a `finalizar()`; `_soltar_noche` restaura la hora límite. F9 retira el evento entero (escondidas y zona incluidas).
- Los tests `test_velitas_escondites` exigen que cada escondite esté dentro de `BordesMapa`, fuera de muros/obstáculos y del campo (que se oculta en temporada) y sea alcanzable a pie (búsqueda en anchura sobre la física). La demo es `scenes/demo/demo_velitas.tscn`.
- La vista previa F9 de las velitas (sin prisa) dura hasta completar el reto, dormir (el día cambia y el gestor la cierra, soltando la fecha forzada y la hora límite) o elegir otra vista previa con F9 (retira todo lo anterior). No hay tope de tiempo propio.
- Si hay menos `puntos_escondite` que `puntos_velitas`, el total del reto es el menor de los dos (así siempre se puede ganar). Los elfos que quedan libres vuelven a su puesto; una entrega nueva corta ese regreso, y al completarse el reto quedan quietos celebrando.

## Reto de la alborada (1 de diciembre, 20:00)
- La alborada ya no es solo un brindis: es un reto sin prisa. Ficha `datos/eventos/alborada_diciembre.tres` con `duracion_minutos = 0` y `extiende_noche_hasta = 1890` (mismo mecanismo que las velitas: no se cierra por tiempo ni se manda a dormir a las 2:00). Los elfos esperan quietos; la pólvora (`polvora_al_iniciar = false` en `EventoConElfos`) solo sale al completar el reto.
- Dominio sin nodos: `RetoCervezas` (4 cervezas: `EN_MESA`, `EN_MANO`, `ROBADA`, `RECUPERADA`, `ENTREGADA`; las recuperadas cuentan como llevadas). El avance se ve en el `Marcador` del evento (`%Contador` "Cervezas: 2 / 4  (llevas 1, robadas 1)" y `%Mensaje`), no en el HUD superior.
- Flujo: (1) la mesa junto a la casa (`MesaCasa`, global (-36,-72)) tiene 4 botellas; E recoge una por pulsación (`ZonaEntrega` con callable, igual que las velitas). (2) Regla del robo: la `LineaEmboscada` es una franja vertical (global x = 336, de borde a borde del mapa, máscara jugador + caballo) que hay que cruzar para llegar a los elfos. Cada cruce con cervezas en la mano las deja caer dentro del bosque y manda un `Grunon` (el mismo de Nochebuena) por cada una; las `RECUPERADA` no se vuelven a robar. La emboscada se hace con `call_deferred` (la física no deja crear áreas dentro de un contacto). Avisan el `Marcador`, un globo sobre un Gruñón y el elfo portavoz. (3) Los Gruñones huyen por el rectángulo del bosque (`zona_grunones`) y se atrapan con contacto o E; al atrapar, la cerveza vuelve a la mano y el Gruñón se va por `ruta_escape_grunones`. (4) E junto a los elfos (`ZonaEntrega` en el origen del evento) entrega todo lo que lleve; cada elfo recibe una cerveza y brinda; solo el portavoz agradece con un globo (`celebracion.frases_entrega`, una frase distinta por entrega) para que no se tapen. Con las 4 entregadas: pólvora, `pausa_tras_celebrar` y `finalizar()`.
- Reutilización: `ZonaEntregaVelitas` se renombró a `ZonaEntrega` (genérica, con callable); `Grunon` roba cualquier `Node2D` (`ir_por`, `botin_llevado()`; `regalo_llevado()` sigue para Nochebuena). Las posiciones (mesa, botellas, línea, entrada, zona y ruta de huida) están en la escena `scenes/eventos/alborada_diciembre.tscn`.
- Duración: el reto dura hasta que termina el día de juego (o la noche extendida de la ficha); si el día cambia sin completarlo, el evento termina como cualquier otro (comportamiento intencionado, sin cambios).
- Tests de posiciones: `test_alborada_puntos` (dentro de `BordesMapa`, fuera de muros, alcanzables con `AlcanceMapa`, y los elfos no se alcanzan sin cruzar la línea). `test_alborada_gestor` cubre F9 hacia otro evento (no queda nada suelto, ni hora límite ni fecha forzada ajenas). Los tests que instancian la granja fijan `fecha_forzada` al 1 de diciembre. La demo es `scenes/demo/demo_alborada.tscn`; arte propio en `scripts_dev/generar_sprites_alborada.gd`.


## Primera noche de la novena: José y María (16 de diciembre, 21:00)
- **Versión actual:** caminata larga (~1337 px, de (-400,320) en el suroeste al pesebre). José y María esperan quietos al inicio (el marcador manda a buscarlos); al entrar el jugador en `ZonaLlamado` (radio 90) piden protección en un globo (`empezar_marcha()`, idempotente) y echan a andar. Hay 5 ataques (`hitos_acecho` 0.12, 0.3, 0.5, 0.7, 0.88) y cada Gruñón sale SOBRE la ruta, `separacion_acecho` px delante o detrás de José (`punto_de_aparicion()`), siempre en sitio alcanzable a pie (test con celdas alcanzables). Si un Gruñón amenaza más de `tiempo_maximo_amenaza` (25 s) se rinde y huye y la marcha sigue; los que huyen así o al llegar suman al contador ("Gruñones atrapados: n / 5, ahuyentados m"). Lo que sigue describe el diseño base; donde difiera (ruta corta, 3 hitos, Gruñones al costado), manda este párrafo.
- Evento `novena_jose_maria` (escena `scenes/eventos/novena_jose_maria.tscn`, ficha `datos/eventos/novena_jose_maria.tres`, textos en `datos/eventos/celebraciones/novena_jose_maria.tres`). Sin límite de tiempo: `duracion_minutos = 0` y `extiende_noche_hasta = 1890` (como velitas y alborada).
- **Choque con la novena del 16 (decisión):** la novena residente (16 al 24, 20:00) se queda como está y SE ENCADENA: su cartel sale a las 20:00 y el de este evento a las 21:00 (`CartelEvento` reemplaza al anterior, por eso no comparten hora). La ficha lleva `nodo_anfitrion = &"Novena"`: el `GestorEventos` asigna `evento.anfitrion` (propiedad de `EventoFestivo`, nula en pruebas aisladas) ANTES de `iniciar()`. El evento llama `Novena.pausar_guion()` (calla a los elfos y cierra sus globos) y `reanudar_guion()` al terminar, en `finalizar()` y también en `_exit_tree` (F9 hacia otro evento retira con `queue_free()`). Los elfos que cantan son los de la novena; sin anfitrión cantan solo José y María. La pausa la pide solo el evento, nunca la fecha: 17 al 24 y el F9 de la novena no cambian.
- Dominio sin nodos (`scripts/dominio/eventos/`): `RutaCaminata` (geometría de la ruta), `EscoltaNovena` (avance, María va `rezago` px detrás, fases CAMINANDO / ASUSTADOS / LLEGARON, amenazas, hitos de salida de Gruñones), `CoroNovena` (un verso a la vez, voces por turnos) y `DatosNovenaJoseMaria` (textos).
- Presentación: `NovenaJoseMaria` (un `EventoFestivo`; NO hereda de `EventoConElfos`). José y María son la escena `scenes/entidades/peregrino.tscn` (reutiliza `elfo.gd` con dos variantes de `SpriteFrames`: caminar, quieto, asustado, cantar; arte de `scripts_dev/generar_sprites_jose_maria.gd` en `assets/sprites/jose_maria/`). `Elfo` ganó `voltear()` y `cerrar_globo()`.
- **Gruñón en modo acecho:** `Grunon.acechar(victima)` (estados `ACECHANDO` y `AMENAZANDO`): se acerca a José o María sin robarlos (no los reparenta), se queda amenazando a `DISTANCIA_ACOSO` y emite `objetivo_alcanzado`; se le atrapa con contacto o E en cualquiera de los dos estados (huye sin botín, `atrapado(grunon, null)`). El comportamiento por defecto (`ir_por`, atrapar solo huyendo con botín) no cambió.
- **Qué pasa si un Gruñón los alcanza (decisión):** no hay derrota. Se detienen y gritan asustados (animación `asustado`, una frase de susto) hasta que el jugador atrapa a ese Gruñón; entonces dicen una frase de alivio y siguen caminando. Si lo atrapas antes de que llegue, no se detienen. Si llegan a la novena con Gruñones aún cerca, estos huyen. Los Gruñones salen en los hitos `hitos_acecho` (fracciones 0..1, por defecto 5).
- **Un solo globo a la vez en todo el evento:** `_decir()` cierra el globo del hablante anterior antes de dar la palabra; el canto espera `duracion_globo + pausa_entre_versos` entre versos. Los tests muestrean que nunca haya más de un `GloboDialogo` visible (en la marcha y en el canto).
- Marcador del evento (`%Contador` "Gruñones atrapados: n / 3" y `%Mensaje`). Tests: `test_novena_jose_maria_marcha`, `_canto`, `_granja` (ficha, cartel, F9, ruta dentro del mapa y libre de muros) y `test_demo_novena_jose_maria`. La base común es `tests/auxiliares/base_test_novena_jm.gd` (fecha fija 16 de diciembre). Demo: `scenes/demo/demo_novena_jose_maria.tscn`.
