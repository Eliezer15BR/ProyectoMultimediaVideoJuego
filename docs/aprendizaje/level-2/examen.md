# Examen: Nivel 2 (La hacienda de ChuChus)

**Sin IA.** Lee `docs/flujo/examen.md` antes de empezar. No abras `respuestas.md` hasta terminar.

## Preguntas

**1. (Dónde)** ¿En qué escena y en qué nodos se configuran el cielo de atardecer, la luz del sol y la niebla del Nivel 2?

**2. (Dónde)** ¿En qué archivo y en qué función se instancia a General ChuChus al iniciar el Nivel 2 y se emite `Events.level_completed` cuando muere?

**3. (Qué pasa si)** En `_spawn_chuchus()`, ¿por qué se asigna la posición del jefe **antes** de `add_child(boss)`?

**4. (Qué pasa si)** ¿Para qué sirve la variable `_completed` en `nivel2.gd`? ¿Qué podría pasar sin ella?

**5. (Qué pasa si)** ¿Qué ocurre en la pelea contra ChuChus si borras los `Marker3D` `N2_PLANTA_1` y `N2_PLANTA_2` (o les quitas `metadata/tipo = "cajas_planta"`)?

**6. (Qué pasa si)** Pones `bonus_ammo = 1000` en `data/levels/nivel2_stats.tres`. ¿El jugador empieza el Nivel 2 con 1000 balas de reserva? ¿Por qué?

## Prácticas (a mano, unos 5 minutos cada una)

**Práctica 1 (Cambio de atmósfera).** En `nivel2.tscn`, cambia el ambiente a uno nocturno: baja la energía del nodo `Sun` a `0.5`, ponle un color azulado y oscurece el cielo del `WorldEnvironment`. Comprueba con `F6`.

**Práctica 2 (Horizonte).** En `nivel2.tscn`, haz más altos los cerros lejanos (`ChapareHorizon` → nodos `FarPeak*`, escala Y mayor). Comprueba con `F6`.

**Práctica 3 (Lógica del nivel).** En `features/levels/nivel2.gd`, agrega un `print("[Nivel2] ¡General ChuChus derrotado! Nivel completado.")` justo cuando se emite `Events.level_completed` y comprueba al derrotar a ChuChus que aparece una sola vez en Output.
