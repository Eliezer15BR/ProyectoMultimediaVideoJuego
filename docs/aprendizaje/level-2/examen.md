# Examen: Nivel 2 (La hacienda de ChuChus)

**Sin IA.** Lee `docs/flujo/examen.md` antes de empezar. No abras `respuestas.md` hasta terminar.

## Preguntas

**1. (Dónde)** ¿En qué archivo y en qué función se configura el cielo de atardecer, la luz del sol y la niebla del Nivel 2?

**2. (Dónde)** ¿En qué archivo y en qué función se instancia a General ChuChus al iniciar el Nivel 2 y se emite `Events.level_completed` cuando muere?

**3. (Qué pasa si)** ¿Qué ocurre visualmente si en `skin_level()` de `tools/nivel2_decor.gd` borras las líneas que ponen `visible = false` a `N2_Z1/Visual`?

**4. (Qué pasa si)** ¿Por qué en `tools/build_nivel2.gd` la función `_set_owner()` comprueba `if child.scene_file_path == "":` antes de entrar recursivamente a los hijos? ¿Qué ocurriría si quitáramos ese `if`?

**5. (Qué pasa si)** ¿Qué ocurre en la pelea contra ChuChus si al decorar el Nivel 2 elimináramos los `Marker3D` `N2_PLANTA_1` y `N2_PLANTA_2` (o les quitáramos `metadata/tipo = "cajas_planta"`)?

**6. (Qué pasa si)** ¿Por qué `features/levels/nivel2.gd` hereda de `level_builder.gd` pero al jugar `nivel2.tscn` no duplica el suelo ni las coberturas?

## Prácticas (a mano, unos 5 minutos cada una)

**Práctica 1 (Cambio de atmósfera).** En `tools/nivel2_decor.gd`, cambia el cielo del Nivel 2 a un tono nocturno/azulado (oscurece `sky_top_color`, `sky_horizon_color` y baja `sun.light_energy` a `0.5`). Regenera `nivel2.tscn` ejecutando `tools/build_nivel2.gd` (`Ctrl + Shift + X`) y comprueba el resultado con `F6` en `nivel2.tscn`.

**Práctica 2 (Horizonte).** En `tools/nivel2_horizon.gd`, haz que los cerros lejanos (`FarPeak`) sean más altos (`min_h = 45.0`, `max_h = 75.0`) y con un tono más morado de atardecer. Regenera con `tools/build_nivel2.gd` (`Ctrl + Shift + X`) y comprueba el cambio en `nivel2.tscn`.

**Práctica 3 (Lógica del nivel).** En `features/levels/nivel2.gd`, agrega un `print("[Nivel2] ¡General ChuChus derrotado! Nivel completado.")` justo cuando se emite `Events.level_completed` y comprueba al derrotar a ChuChus que aparece una sola vez en Output.
