# LULO VALLEY: plan de arquitectura y desarrollo

Estado: **APROBADO el 2026-12-01**. Decisiones: P1 = baldosas de 32×32 para todo; P2 = arte provisional CC0; P3 = datos del lulo inventados para el juego (marcados como provisionales); P4 = cada regla con su test en vez de un % de cobertura.
Especificación base: `docs/guia-artnati.md` (guía juegos.artnati.org). Si este plan contradice la guía, aquí se explica el motivo.

---

## 1. Análisis del proyecto

| Aspecto | Decisión |
|---|---|
| Género | Simulación y administración agrícola. Vista top-down 2D en pixel art. |
| Núcleo jugable (bucle de 30 s) | Labrar → sembrar lulo → regar → dormir (pasa el día) → cosechar → vender → comprar semillas o mejoras. |
| Motor | Godot **4.7.2** (versión instalada en este equipo). Solo se usan APIs que existen desde 4.3, como pide la guía. |
| Lenguaje | GDScript con tipado estático en todo. |
| Plataformas | Linux y Windows (exportación de escritorio). |
| Renderizador | GL Compatibility (guía, Módulo 5). Es suficiente para 2D y funciona en equipos modestos. |
| Resolución base | 960×540, con escalado `canvas_items` y `scale_mode = integer` para que el pixel art no se deforme. `default_texture_filter = Nearest`. |
| Originalidad | Usamos mecánicas genéricas del género. **No se copian** nombres, interfaz, sistemas exclusivos, arte ni música de ningún juego concreto. La identidad propia sale del lulo, del clima andino y de la cultura colombiana. |

### Qué tiene de especial este género (y qué condiciona la arquitectura)
1. **Estado persistente por parcela.** Cada parcela recuerda si está labrada, regada o sembrada y en qué etapa va el cultivo. **Decisión (2026-12-01, a petición del usuario):** cada parcela es su propia escena (`parcela.tscn`, Area2D) y contiene su objeto de dominio `Parcela`, que administra su estado. Es válido para campos de cientos de parcelas. Si se necesitan miles (riesgo R3), se migra a un diccionario `Vector2i → Parcela` + `TileMapLayer`, sin tocar el dominio.
2. **El tiempo manda.** El cultivo crece por días de juego, no por fotogramas. El crecimiento se calcula **una vez al cambiar de día** (por evento) y no en cada fotograma.
3. **Economía y datos.** Precios, tiempos de crecimiento y rendimientos se definen como **datos** (archivos `.tres`), no dentro del código. Así se equilibra el juego sin programar.
4. **Guardado robusto.** Una partida de granja dura horas: el guardado debe tener versión y validarse.

---

## 2. Arquitectura: capas

Es el equivalente en Godot de las capas Domain / Application / Infrastructure / Http del manual de trabajo.

```
┌─────────────────────────────────────────────────────────┐
│ PRESENTACIÓN (Nodos y escenas .tscn)                    │
│ Jugador, GranjaVista (TileMapLayer), HUD, menús, audio  │
│ → Solo dibuja, lee la entrada y reenvía acciones.       │
├─────────────────────────────────────────────────────────┤
│ APLICACIÓN (casos de uso, RefCounted)                   │
│ LabrarParcela, SembrarCultivo, RegarParcela,            │
│ CosecharParcela, VenderItem, ComprarItem, AvanzarDia    │
├─────────────────────────────────────────────────────────┤
│ DOMINIO (RefCounted y Resource, SIN nodos)              │
│ Calendario, Granja, EstadoParcela, Inventario,          │
│ Billetera, ReglasCrecimiento, Mercado                   │
│ Datos: DatosCultivo, DatosItem (Resource .tres)         │
├─────────────────────────────────────────────────────────┤
│ INFRAESTRUCTURA                                         │
│ RepositorioPartidaJson (user://), migrador de esquema   │
└─────────────────────────────────────────────────────────┘
```

**Por qué así:**
- La lógica de dominio no depende de nodos ni de escenas. Por eso **se prueba con tests unitarios en modo headless**, en milisegundos y sin abrir el juego. Esto hace posible el TDD que pide el manual de trabajo.
- Los nodos quedan como una capa delgada. Si mañana cambia la interfaz o el arte, la lógica no se toca.
- Dependencias hacia abajo solamente: Presentación → Aplicación → Dominio. La infraestructura implementa un contrato del dominio (`RepositorioPartida`), y así los tests usan un repositorio falso en memoria.
- GDScript no tiene interfaces formales. El "contrato" se modela como una clase base con métodos que fallan con `push_error` si no se sobrescriben, y se inyecta por constructor (`_init`).

### Autoloads (singletons globales): mínimos y con un solo propósito
| Autoload | Responsabilidad | Motivo |
|---|---|---|
| `EstadoJuego` | Tiene la partida en curso: Calendario, Granja, Inventario y Billetera. Expone los casos de uso. | La guía (Módulo 6) lo exige. El estado sobrevive a los cambios de escena. |
| `BusEventos` | Solo declara señales globales (`dia_cambiado`, `dinero_cambiado`, `inventario_cambiado`, `parcela_cambiada`). | Desacopla el HUD, el audio y el mundo. Evita `get_node("/root/...")`, que la guía prohíbe. |
| `GestorGuardado` | Guarda y carga a través de `RepositorioPartida`. | Un único punto de E/S. |
| `GestorEscenas` | Cambia de escena con transición. Restaura `get_tree().paused = false`. | Evita el error ERR-03 de la guía y duplicación de código. |

No hay más autoloads sin justificación (YAGNI). El audio puede ir dentro de `GestorEscenas` o en un nodo del mundo hasta que haga falta separarlo.

### Patrones elegidos (solo donde aportan)
- **Strategy (herramientas):** clase base `Herramienta` con `usar(parcela)`. Las implementaciones son `Azadon`, `Regadera`, `BolsaSemillas` y `Mano` (cosechar). Para añadir una herramienta no se modifica el jugador (abierto/cerrado).
- **Data-driven con Resource:** `DatosCultivo` lleva `id`, `nombre`, `etapas`, `dias_por_etapa`, `necesita_riego_diario`, `rinde_cantidad`, `regenera` y `precio_semilla`. El lulo es **un archivo `.tres`**, no código.
- **Observer:** señales de Godot más `BusEventos`.
- **Repository:** `RepositorioPartida` es el contrato. `RepositorioPartidaJson` implementa el guardado real y `RepositorioPartidaMemoria` se usa en los tests.
- **Máquina de estados simple** (enum) para el jugador: QUIETO, CAMINANDO, USANDO_HERRAMIENTA.

---

## 3. Escenas principales

| Escena | Raíz | Contenido |
|---|---|---|
| `scenes/arranque.tscn` | Node | Carga la configuración y pasa al menú. Es la escena principal del proyecto. |
| `scenes/ui/menu_principal.tscn` | Control | Nueva partida, Continuar, Opciones, Salir. |
| `scenes/mundo/granja.tscn` | Node2D | `CapaSuelo` y `CapaCultivos` (TileMapLayer), `Jugador`, objetos (cama, caja de venta), `Camera2D` limitada al mapa. |
| `scenes/entidades/jugador.tscn` | CharacterBody2D | AnimatedSprite2D, CollisionShape2D, `Marker2D` que apunta a la baldosa objetivo. |
| `scenes/objetos/cama.tscn`, `caja_venta.tscn` | Area2D / StaticBody2D | Puntos de interacción. |
| `scenes/ui/hud.tscn` | CanvasLayer | Día, hora, dinero y herramienta activa. Ocupa menos del 10 % superior de la pantalla, según la guía. |
| `scenes/ui/barra_herramientas.tscn` | Control | Selección rápida de herramienta (1–4 y rueda del ratón). |
| `scenes/ui/inventario.tscn` | Control | Rejilla de ítems. |
| `scenes/ui/tienda.tscn` | Control | Comprar semillas y vender cosecha. |
| `scenes/ui/menu_pausa.tscn` | Control | Con `process_mode = ALWAYS`. |
| `scenes/ui/resumen_dia.tscn` | Control | Ganancias del día al dormir. |

Después del vertical slice (fuera del alcance inicial): `pueblo.tscn`, interior de la casa, personajes del pueblo.

---

## 4. Sistemas

| # | Sistema | Capa | Notas |
|---|---|---|---|
| S1 | Entrada (InputMap) | Presentación | Acciones en español: `mover_arriba/abajo/izquierda/derecha`, `interactuar`, `usar_herramienta`, `herramienta_siguiente/anterior`, `abrir_inventario`, `pausar`. |
| S2 | Movimiento y cámara | Presentación | `Input.get_vector()` + `move_and_slide()` (guía). Camera2D con suavizado y límites. |
| S3 | Calendario y reloj | Dominio | Minutos de juego acumulados con `delta`, independientes de los FPS. Día, hora y temporada (**lluvias / seca**, como en Colombia, no cuatro estaciones). |
| S3b | Calendario: decisiones | Dominio | TODO de diseño: al llegar a las 2:00 el jugador se desmaya y se llama a `dormir()` igual, sin castigo (pendiente decidir: pérdida de dinero o energía). `MINUTOS_JUEGO_POR_SEGUNDO_REAL = 1.0` es provisional (día de 6:00 a 2:00 ≈ 20 min reales). La cama vive dentro de la casa, instanciada en `granja.tscn` (no se cambia de escena para no perder el estado de las parcelas). |
| S4 | Granja / parcelas | Dominio + vista | `Dictionary[Vector2i, EstadoParcela]`. La vista usa `local_to_map()` y `set_cell()` del TileMapLayer, ambos verificados en 4.7. |
| S5 | Cultivos y crecimiento | Dominio | `ReglasCrecimiento.avanzar_dia(granja, clima)`. Se ejecuta una vez por día. |
| S6 | Herramientas | Aplicación | Patrón Strategy. |
| S7 | Inventario | Dominio | Pilas por `id` con tope por espacio. |
| S8 | Economía y tienda | Dominio | `Billetera` y `Mercado` (precios desde los datos). |
| S9 | Guardado y carga | Infraestructura | JSON en `user://partida.json` con `version_esquema`. Se valida con `FileAccess.file_exists` y `TYPE_DICTIONARY` (guía, ERR-05). |
| S10 | UI / HUD | Presentación | Escucha `BusEventos`; nunca consulta nodos del mundo. |
| S11 | Audio | Presentación | WAV para efectos, OGG para música (guía). Buses Master, Música y Efectos. |
| S12 | Escenas y transiciones | Autoload | `GestorEscenas`. |

**Decisión: JSON y no `ResourceSaver` para las partidas.** Cargar un `.tres` o `.res` desde `user://` puede ejecutar scripts incrustados (riesgo de seguridad si alguien comparte partidas modificadas). Además, JSON es legible y fácil de migrar entre versiones.

---

## 5. Estructura de carpetas

```
lulo-valley/
├── project.godot
├── .gitignore              # .godot/, builds/, export_presets.cfg, *.tmp (guía)
├── .gutconfig.json         # configuración de tests
├── PROJECT_CONTEXT.md      # contexto fijo para la IA (guía, Módulo 5)
├── docs/                   # GDD.md, ADRs, este plan
├── addons/gut/             # framework de tests (tercero, no se edita)
├── assets/
│   ├── sprites/            # personajes, objetos (snake_case)
│   ├── tilesets/           # suelo, cultivos
│   ├── ui/
│   ├── fuentes/
│   └── audio/{efectos,musica}/
├── datos/
│   ├── cultivos/lulo.tres
│   └── items/
├── scenes/
│   ├── arranque.tscn
│   ├── mundo/  entidades/  objetos/  ui/
├── scripts/
│   ├── autoload/           # estado_juego.gd, bus_eventos.gd, gestor_*.gd
│   ├── dominio/            # calendario.gd, granja.gd, inventario.gd, ...
│   ├── aplicacion/         # casos de uso y herramientas
│   ├── infraestructura/    # repositorio_partida_json.gd
│   └── presentacion/       # scripts de nodos (jugador.gd, hud.gd, ...)
├── tests/
│   ├── unit/               # dominio y aplicación (la mayoría)
│   └── integracion/        # escenas instanciadas, guardado real
└── builds/                 # ignorado por git
```

**Motivo de separar `scripts/` por capa en vez de colocarlos junto a cada escena:** la capa queda visible en la ruta, los tests apuntan claramente a `dominio/` y se evita que la lógica se "pegue" a los nodos.

---

## 6. Convenciones de programación

- **Nombres:** archivos y carpetas en `snake_case` minúsculas (guía, ERR-08, crítico en Linux). Clases en `PascalCase` con `class_name`. Funciones y variables en `snake_case`. Constantes en `MAYUSCULAS`. Privados con prefijo `_`. Señales en participio pasado (`cultivo_cosechado`). Identificadores en español, como en la guía.
- **Tipado estático obligatorio:** `var x: int`, retornos `-> void`. En `project.godot`, los avisos `untyped_declaration`, `unsafe_method_access`, `unsafe_property_access` y `unsafe_call_argument` se configuran como **error**. Es el equivalente de `strict_types` (nombres verificados en 4.7).
- **Solo Godot 4:** prohibidos `KinematicBody2D`, `export var` y `onready var` sin @, `move_and_slide(arg)` y `yield` (usar `await`).
- **Comunicación:** "llama hacia abajo, señal hacia arriba". Un hijo nunca busca a su padre por ruta. Nada de `get_node("/root/...")`.
- **Dependencias:** inyección por `_init()` en el dominio y por `@export` en las escenas.
- **Funciones pequeñas** (≤ ~20 líneas) y un archivo por clase.
- **Sin números mágicos:** los valores de juego van en `datos/*.tres` o en `const`.
- **Formato y lint:** `gdformat` y `gdlint` (gdtoolkit 4.x). **[POR CONFIRMAR]** que soporte la sintaxis de 4.7 sin falsos positivos; se valida en la Fase 0.
- **Commits:** Conventional Commits, con el ciclo TDD visible (`test:` → `feat:` → `refactor:`).
- **Prompts a la IA:** CRTT+L con "Godot 4.7, API ≥ 4.3" en el contexto, y verificación V.E.R.A. antes de cada commit.

---

## 7. Calidad, TDD y flujo de trabajo

- **Framework de tests: GUT 9.7.x** (rama `godot_4_7`, que el README de GUT lista como compatible con 4.7.x). Se ejecuta headless:
  `godot --headless -d -s --path . addons/gut/gut_cmdln.gd -gexit`
  El comando exacto y los códigos de salida se confirman al instalarlo en la Fase 0.
  - Alternativa descartada: gdUnit4. No se encontró una versión declarada para 4.7 (la última vista apunta a 4.5).
- **Comando único de verificación** (`./scripts_dev/check.sh`): tests, `gdlint`, `gdformat --check` e importación headless del proyecto sin errores.
- **Cobertura:** no existe una herramienta madura de cobertura de líneas para GDScript. Ver riesgo R2.
- **Git (manual de trabajo §1):** `main` (versiones estables) ← `develop` ← `feat/<nombre>`. Cada fase es una rama en un worktree aislado. Máximo 2 agentes a la vez. Merge `--no-ff` a `develop` tras la verificación y la auditoría.
- **Agentes:** el catálogo no tiene un especialista en Godot. Propuesta:
  - Implementación: `general-purpose`, con este plan y `PROJECT_CONTEXT.md` como contexto obligatorio.
  - Tests adicionales: `test-generator`.
  - Auditoría obligatoria: `code-reviewer`.
  - Rendimiento en la Fase 10: `performance-engineer`.
  - Interfaz: `ui-polisher`.

---

## 8. Riesgos técnicos

| # | Riesgo | Impacto | Mitigación |
|---|---|---|---|
| R1 | Herramientas de terceros (GUT, gdtoolkit) atrasadas respecto a Godot 4.7. | Bloquea el TDD o el lint. | Validar en la Fase 0 antes de escribir lógica. Plan B: lint solo con los avisos del propio Godot. |
| R2 | No hay cobertura medible del 85 % en GDScript. | Choca con el manual de trabajo. | Medir por casos: toda regla de dominio tiene un test. Documentarlo en un ADR. **Requiere tu aceptación.** |
| R3 | Rendimiento con mapas grandes (miles de parcelas). | Tirones. | Datos en un diccionario, un solo TileMapLayer y crecimiento calculado una vez al día. Test de rendimiento con 10 000 parcelas. |
| R4 | Corrupción o incompatibilidad de partidas entre versiones. | Pérdida del progreso del jugador. | `version_esquema`, migradores, escritura a un archivo temporal y luego renombrado, y validación de tipos. |
| R5 | Mayúsculas en los nombres de archivo (Linux distingue, Windows no). | Funciona en un sistema y falla en el otro. | snake_case obligatorio. El lint revisa los nombres. Pruebas en Linux, que es el sistema más estricto. |
| R6 | Pixel art borroso o deformado al escalar. | Mal aspecto. | Filtro Nearest, escalado entero, cámara con `position_smoothing` y snapping de píxel **[POR CONFIRMAR en la Fase 2]**. |
| R7 | Tiempo dependiente de los FPS. | Días más cortos en PCs rápidos (ERR-07). | Reloj basado en `delta`, con test unitario de 30 FPS frente a 144 FPS. |
| R8 | Datos agronómicos del lulo inventados. | Contenido incorrecto o culturalmente pobre. | Valores de juego simplificados y marcados [POR CONFIRMAR]. Ver la pregunta abierta P3. |
| R9 | Crecimiento del alcance (pueblo, personajes, plagas, clima...). | El proyecto nunca termina. | Regla del vertical slice de la guía: primero 1 granja completa y jugable. |
| R10 | Arte y audio con licencia dudosa. | Problemas legales. | Solo material propio o CC0 verificado (Kenney, OpenGameArt). Archivo `docs/CREDITOS.md` con cada recurso. |
| R11 | Plantillas de exportación de 4.7 para Windows y Linux. | No se puede publicar. | Instalarlas y probar una exportación vacía en la Fase 0. |

---

## 9. Fases (cada una es una rama `feat/*` con TDD)

**Vertical slice = Fases 0–10.** Al terminar, un día completo es jugable de principio a fin.

| Fase | Rama | Entregable | "Terminado cuando..." |
|---|---|---|---|
| 0 | `chore/configuracion-inicial` | Repo git (`main`/`develop`), `project.godot` (960×540, GL Compatibility, Nearest, avisos como error), `.gitignore`, GUT, gdtoolkit, `check.sh`, `PROJECT_CONTEXT.md`, exportación vacía para Linux y Windows. | Un test de ejemplo pasa en headless y se generan los dos ejecutables. |
| 1 | `docs/gdd` | `docs/GDD.md` de 1 página (plantilla de la guía) y ADR-001 de la arquitectura. | Tú lo apruebas. |
| 2 | `feat/jugador-movimiento` | Jugador en 8 direcciones, animación, cámara con límites, InputMap. | Tests de normalización diagonal y de velocidad independiente de los FPS. |
| 3 | `feat/granja-parcelas` | Dominio `Granja`/`EstadoParcela`, vista TileMapLayer, herramientas azadón y regadera. | Tests: labrar tierra válida, no labrar caminos, regar solo lo labrado. |
| 4 | `feat/calendario` | Reloj, días, dormir en la cama, cambio de día. | Tests de avance de tiempo y de la señal `dia_cambiado`. |
| 5 | `feat/crecimiento-lulo` | `DatosCultivo`, `lulo.tres`, `ReglasCrecimiento`, sembrar. | Tests: crece solo si se regó, etapas correctas, el riego se reinicia cada día. |
| 6 | `feat/cosecha-inventario` | Cosechar e inventario. | Tests de pilas, límites y cosecha solo en la etapa madura. |
| 7 | `feat/economia-tienda` | Billetera, caja de venta, tienda de semillas. | Tests: no comprar sin dinero, venta al final del día. |
| 8 | `feat/guardado` | Repositorio JSON, guardado al dormir, Continuar en el menú. | Tests de ida y vuelta, archivo inexistente, JSON corrupto y versión antigua. |
| 9 | `feat/hud-menus` | HUD, pausa, menú principal, resumen del día. | Test de integración: el HUD reacciona a `BusEventos`. La pausa no se congela. |
| 10 | `feat/pulido-slice` | Audio, partículas, game feel, prueba con 3 personas (guía, Módulo 7). | Partida jugable de 3 días sin errores. Exportaciones para Linux y Windows probadas. |

**Después del slice** (se decide contigo): temporadas de lluvia y seca, mejoras de la granja, pueblo y personajes, plagas (con datos reales), más cultivos colombianos (mora, tomate de árbol, café...).

---

## 10. Preguntas abiertas (necesitan tu decisión)

- **P1. Tamaño de baldosa.** La guía usa 48×48 para las baldosas y 32×32 para los personajes. En los juegos de granja es común usar 16×16 o 32×32. Recomendación: **32×32 para todo** (parcela = personaje). Encaja mejor en una granja y la resolución 960×540 sigue siendo la de la guía. Alternativa: respetar 48×48 al pie de la letra.
- **P2. Origen del arte.** Recomendación: empezar con arte provisional CC0 (Kenney) y sustituirlo después por arte propio del lulo.
- **P3. Datos del lulo.** ¿Tienes conocimiento o fuentes sobre su cultivo (tiempos, plagas, clima)? Si no, usamos valores de juego simplificados, marcados como provisionales.
- **P4. Cobertura (R2).** ¿Aceptas medir la calidad por "toda regla con su test" en lugar de un porcentaje de cobertura?
