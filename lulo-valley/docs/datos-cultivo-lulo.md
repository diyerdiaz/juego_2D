# Datos del cultivo de lulo

> **TODOS LOS VALORES SON PROVISIONALES E INVENTADOS.** No son datos agronómicos reales.
> Están pensados para que el juego se pueda probar. Se ajustarán más adelante con información
> agrícola confiable. Para cambiarlos no hace falta tocar código: se editan en los archivos
> `.tres` (en Godot, desde el Inspector, o con un editor de texto).

## Dónde están los datos

| Archivo | Qué contiene |
|---|---|
| `datos/cultivos/lulo.tres` | El cultivo completo: las 7 etapas, las reglas de salud y las texturas. |
| `datos/items/abono.tres` | El ítem de abono y cuántos nutrientes aporta. |
| `datos/items/lulo.tres`, `datos/items/semilla_lulo.tres` | Los ítems que se cosechan y se siembran. |

## Cómo funciona el ciclo (resumen)

Cada planta tiene su propia edad, etapa, salud y estado (sana, marchita o muerta). El suelo de
cada parcela tiene **agua** y **nutrientes**, ambos entre 0 y 1.

Cada día que pasa:

1. La planta mira el agua y los nutrientes del suelo.
2. Si el agua es menor que `agua_minima_para_crecer` de su etapa, no crece y pierde salud.
3. Si los nutrientes son menores que `umbral_nutrientes_bajos`, pierde salud (pero sigue creciendo
   si tiene agua y está sana).
4. Si tiene agua y nutrientes suficientes, recupera salud.
5. Si la salud queda por debajo de `umbral_marchita`, se marchita: no crece hasta recuperarse.
6. Si la salud llega a 0, muere. Una planta muerta no crece ni se cosecha; se limpia con la azada.
7. Si está sana y con agua, suma un día en su etapa. Al cumplir `duracion_dias` pasa a la siguiente.
8. El suelo pierde agua y nutrientes según el consumo de la etapa.

La última etapa (Maduración) significa lista para cosechar. Al cosechar, la planta vuelve a la
etapa `indice_etapa_tras_cosecha`.

## Campos de cada etapa (`DatosEtapaCultivo`)

| Campo | Significado |
|---|---|
| `id` | Identificador interno de la etapa (sin espacios ni tildes). |
| `nombre` | Nombre que se muestra al jugador. |
| `duracion_dias` | Días de buen cuidado que la planta necesita en esta etapa antes de avanzar. Debe ser mayor que 0. En la última etapa no se usa para avanzar, pero debe ser mayor que 0. |
| `textura` | Imagen de la planta en esa etapa. |
| `agua_minima_para_crecer` | Agua del suelo (0 a 1) a partir de la cual la planta puede crecer. También decide si la tierra se dibuja húmeda o seca. |
| `consumo_agua_diario` | Cuánta agua (0 a 1) gasta la planta del suelo cada día. |
| `consumo_nutrientes_diario` | Cuántos nutrientes (0 a 1) gasta la planta del suelo cada día. |

Las 7 etapas, en orden: Semilla, Germinación, Plántula, Crecimiento vegetativo, Floración,
Fructificación y Maduración. El orden en la lista `etapas` es el orden del ciclo.

## Campos del cultivo (`DatosCultivo`)

| Campo | Significado |
|---|---|
| `etapas` | Lista ordenada de etapas (mínimo 2; la última es la de cosecha). |
| `indice_etapa_tras_cosecha` | Posición (empezando en 0) de la etapa a la que vuelve la planta al cosechar. En el lulo es 5 (Fructificación). Debe ser menor que la última etapa. |
| `rendimiento` | Cuántos frutos da cada cosecha. |
| `item_cosecha`, `item_semilla` | Ítems que se obtienen y que se siembran. |
| `reglas_salud` | Las reglas de salud (ver abajo). |
| `textura_marchita`, `textura_muerta` | Imágenes de la planta marchita y de la planta muerta. |

## Reglas de salud (`ReglasSalud`)

| Campo | Significado |
|---|---|
| `salud_maxima` | Salud con la que nace la planta y tope de recuperación. Salud 0 significa muerta. |
| `dano_por_dia_sin_agua` | Salud que se pierde cada día si el agua está por debajo del mínimo de la etapa. |
| `dano_por_dia_sin_nutrientes` | Salud que se pierde cada día si los nutrientes están bajos. Se suma al daño por falta de agua. |
| `umbral_nutrientes_bajos` | Nutrientes (0 a 1) por debajo de los cuales se consideran bajos. |
| `recuperacion_diaria_bien_cuidada` | Salud que se recupera cada día si tiene agua y nutrientes suficientes. |
| `umbral_marchita` | Con salud por debajo de este valor la planta se ve marchita y no crece. |

## Abono (`DatosAbono`)

| Campo | Significado |
|---|---|
| `nutrientes_aportados` | Cuántos nutrientes (0 a 1) suma un abono a la parcela. El total nunca pasa de 1. |

## Suelo (`DatosSuelo`, `datos/agricultura/suelo_base.tres`)

| Campo | Significado |
|---|---|
| `nutrientes_iniciales_suelo` | Nutrientes (0 a 1) que tiene la tierra en el momento de prepararla con la azada, antes de abonar. Valor provisional: 0.6. |

## Valores provisionales actuales

Con estos valores una planta bien cuidada tarda 12 días en madurar (1+2+2+3+2+2). Una planta regada
pero sin abono madura igual: el suelo empieza con 0.6 de nutrientes, baja de 0.3 hacia el día 9
y la planta pierde algo de salud, pero llega sana a Maduración (salud 6 de 10). Con abono cuando
los nutrientes bajan, mantiene la salud máxima. Una planta sin agua pierde 2 de salud por día
(más 1 si además le faltan nutrientes): se marchita al tercer día y muere al quinto.
Un riego dura unos 3 días para la planta; un abono suma 0.5.

## Decisiones de diseño anotadas

- Una planta **marchita** todavía se puede cosechar si está en Maduración; solo la muerta no.
- El suelo **sin planta no pierde agua ni nutrientes** (no hay dato de evaporación). Solo consume
  la planta, según su etapa.

Al ajustar valores, conviene comprobar que el juego sigue siendo jugable y ejecutar las pruebas
(`./scripts_dev/check.sh`): hay pruebas que validan que el archivo tenga 7 etapas, duraciones
mayores que 0 y un índice de cosecha válido, y que una planta regada sin abono madure sana.
