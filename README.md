# NOCHES DE DICIEMBRE

Juego 2D de granja hecho con **Godot 4**. Cuidas una pequeña finca colombiana donde se cultiva lulo, montas a caballo y, en diciembre, vives la Navidad colombiana con los elfos de la granja: la alborada, las velitas, la novena, Nochebuena y Año Nuevo.

Todo el arte y el sonido son propios, generados por código. No usa imágenes ni música con derechos de autor.

## Cómo abrirlo

1. Instala **Godot 4.7** o una versión más nueva.
2. En la carpeta del proyecto, ejecuta:

   ```bash
   ./jugar.sh
   ```

   El script prepara los recursos y abre el juego. También puedes abrir la carpeta `lulo-valley/` desde el editor de Godot y pulsar "Ejecutar".

## Controles

| Acción | Teclas |
|---|---|
| Caminar | W A S D o flechas |
| Hablar, recoger, entregar, montar o bajar del caballo | E |
| Usar la herramienta (sembrar, regar, abonar, cosechar) | Clic izquierdo o Espacio |
| Cambiar de herramienta | Rueda del ratón |
| Inventario | I o Tab |
| Pausa | Esc o P |
| Ver cualquier evento navideño sin esperar la fecha | F9 |

**En celular (Android o navegador del celular)** aparecen controles en pantalla: un joystick abajo a la izquierda para caminar y, a la derecha, los botones Usar, E, Cambiar (herramienta), Mochila (inventario) y Eventos (el menú F9). Se pueden usar varios dedos a la vez. En PC con teclado no se muestran. El juego se abre en horizontal y la pantalla se adapta al celular. El menú F9 tiene un botón Cerrar para usarlo con el dedo.

## Cómo funciona

### La granja

- **El tiempo pasa solo.** Un minuto del juego dura un segundo real. El día va de las 6:00 a las 2:00 de la madrugada; a esa hora el personaje se va a dormir y empieza un día nuevo.
- **El calendario sigue la fecha real.** Si juegas el 7 de diciembre, en la granja también es 7 de diciembre.
- **Cultivo de lulo.** Siembras semillas en las parcelas, las riegas y las abonas, y día a día las plantas crecen hasta dar lulos que se guardan en el inventario.
- **Caballo.** Acércate y pulsa E para montarlo. Así recorres la granja más rápido.
- **Bordes y bosque.** La granja tiene cerca y bosque alrededor, así que no te puedes salir del mapa.

### La temporada navideña

En diciembre la granja cambia sola:

- El campo de lulo se vuelve un **camino navideño** con adoquines nevados, farolitos, guirnaldas y un arbolito. Cuando pasa la temporada, vuelve el cultivo tal como estaba.
- El jugador y el jinete del caballo se visten con **gorro, saco y bufanda navideños**.
- Aparecen los **elfos** de la granja y un **pesebre** con su estrella.
- Suena un **villancico** (una versión de "Noche de paz") durante los eventos.

### Los eventos de diciembre

Cada evento empieza con un cartel que muestra la fecha y explica qué se celebra ese día en Colombia.

| Fecha | Evento | Qué haces |
|---|---|---|
| 1 de diciembre, 20:00 | **Alborada** | Lleva las 4 cervezas de la mesa de la casa a los elfos. En el camino, Los Gruñones te las roban y huyen al bosque: atrápalos, recupéralas y entrégalas. Los elfos brindan y lanzan pólvora. |
| 7 de diciembre, 18:00 | **Día de las velitas** | Busca las 10 velitas escondidas por la granja (se recogen solas al pasar cerca) y llévalas a los elfos. Ellos las ponen en el camino y las prenden. |
| 16 al 24 de diciembre, 20:00 | **Novena de aguinaldos** | Los elfos rezan y cantan junto al pesebre cada noche. |
| 16 de diciembre, 21:00 | **José y María** | José y María caminan hacia la novena y Los Gruñones los atacan. Ve a buscarlos, protégelos atrapando a los Gruñones y, al llegar, cantan con los elfos. |
| 24 de diciembre, 0:00 | **Nochebuena** | Papá Noel llega en su trineo con renos, deja 4 regalos y se va. Los Gruñones los roban: persíguelos antes del amanecer. Al amanecer llegan 4 elfos y cada uno recibe su regalo. |
| 1 de enero, 0:00 | **Año Nuevo** | Los elfos despiden el año con pólvora y el año nuevo aparece escrito en el cielo. |

Ninguno de los retos tiene prisa: puedes tomarte la noche entera.

**Los Gruñones** son unos ladrones verdes y gruñones, personajes originales de este juego. Se atrapan tocándolos o pulsando E a su lado.

### Probar los eventos sin esperar

Pulsa **F9** en cualquier momento. Se abre una lista con todos los eventos; al elegir uno, el juego salta a esa fecha y hora para que lo veas enseguida.

## Sonido

- La pólvora suena: cada cohete silba al subir y estalla en el cielo.
- Los eventos de diciembre tienen música de villancico, que se apaga sola cuando el evento termina, cuando cambia el día o cuando sales de la granja.

## Para desarrolladores

- Motor: Godot 4.7, GDScript con tipado estricto.
- Código en capas: `scripts/dominio` (reglas del juego, sin nodos), `scripts/presentacion` (escenas y dibujo) y `scripts/autoload` (servicios globales como el sonido).
- Pruebas automáticas con GUT y revisión de estilo con gdtoolkit. Para correr todo:

  ```bash
  python3 -m venv .venv && .venv/bin/pip install 'gdtoolkit==4.*'   # solo la primera vez
  ./scripts_dev/check.sh
  ```

- Agregar un evento nuevo: escena en `lulo-valley/scenes/eventos/`, ficha `.tres` en `lulo-valley/datos/eventos/` y su entrada en `lulo-valley/datos/eventos/indice_eventos.tres`.
- Créditos del arte y el audio: [`docs/CREDITOS.md`](docs/CREDITOS.md).

## Crear las versiones para descargar

Un solo comando genera las versiones para descargar (Web, Windows, Linux y Android) en la carpeta `builds/`:

```bash
./scripts_dev/exportar.sh
```

Necesita las plantillas de exportación de Godot de la misma versión del motor, y para Android un JDK 17 y el SDK de Android configurados en el editor de Godot. Las credenciales de firma de Android no van en el repositorio: se leen de las variables `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER` y `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD` (o de un archivo local indicado en `LULO_CREDENCIALES`). Ese archivo lleva una línea `CLAVE=valor` por cada una de esas tres variables, no se ejecuta como script y debe tener permisos 600 (`chmod 600 archivo`); si no, el script se detiene. Si falta algo, el script se detiene y explica qué.

Resultado: `builds/noches-de-diciembre-web.zip`, `builds/noches-de-diciembre-windows.zip`, `builds/noches-de-diciembre-linux.zip` y `builds/noches-de-diciembre-android.apk`.

## Publicar una versión nueva

1. `./scripts_dev/exportar.sh` crea los 4 archivos en `builds/`.
2. En GitHub, en **Releases → Draft a new release**, crea una versión (por ejemplo `v1.0.0`) y adjunta `noches-de-diciembre-web.zip`, `noches-de-diciembre-android.apk`, `noches-de-diciembre-windows.zip` y `noches-de-diciembre-linux.zip`. Publícala como versión normal (no borrador ni "pre-release").
3. Los botones de descarga de la página apuntan siempre al último Release, así que no hay que cambiar nada más.

## Página de descargas con Docker (Coolify)

La carpeta `pagina/` tiene la página navideña (solo de la temporada de Navidad). El `Dockerfile` baja la versión Web del último Release y la sirve con nginx en `/jugar/`; las descargas se bajan directo del Release. `builds/` no se sube a git.

- En Coolify: crea el recurso desde este repositorio con **Docker Compose** (`compose.yaml`) y asígnale un dominio; el contenedor escucha en el puerto 8056.
- `./scripts_dev/probar_docker.sh` construye la imagen, comprueba que responda en http://localhost:8056 y la apaga.
- **Sin Docker:** `./scripts_dev/ver_pagina.sh` muestra la página en http://localhost:8056 usando el servidor que trae Python (necesita `builds/web`).
