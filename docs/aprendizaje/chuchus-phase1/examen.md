# Examen: ChuChus (Fase 1)

**Sin IA.** Lee `docs/flujo/examen.md` antes de empezar. No abras `respuestas.md` hasta terminar.

## Preguntas

**1. (Dónde)** ¿Qué archivo y qué campos cambias para que la molotov haga `50` de daño en un radio de `6` metros y el vuelo tarde como máximo `0,9 s`, sin tocar ningún script `.gd`?

**2. (Dónde)** ¿En qué archivo y en qué función se calcula la velocidad inicial del arco parabólico de los objetos lanzados?

**3. (Qué pasa si)** ¿Qué ocurre si en `chuchus.gd` borras la conexión `_thrower.throw_finished.connect(_on_throw_finished)`?

**4. (Qué pasa si)** ¿Qué ocurre en el HUD si borras `_announce_boss.call_deferred()` en `chuchus.gd`? ¿Y si además borras `Events.boss_health_changed.emit(...)` en `_on_health_changed()`?

**5. (Qué pasa si)** ¿Qué ocurre si cambias el `collision_mask` de `thrown_object.tscn` de `3` (`world + player`) a `2` (solo `player`)? Piensa tanto en las coberturas como en la molotov.

**6. (Qué pasa si)** ¿Por qué en `_on_health_changed()` de `chuchus.gd` se excluye `State.THROW` antes de reproducir `"hit"`, y qué pasa si quitas `_impacted` en `thrown_object.gd`?

## Prácticas (a mano, unos 5 minutos cada una)

**Práctica 1 (Balance sin código).** Sin tocar ningún `.gd`, haz que ChuChus lance objetos cada `1,5 s`, que tenga `400` de vida y que la lata haga `25` de daño. Pruébalo en `features/enemies/chuchus/test/chuchus_test.tscn` (comprueba con la tecla `K` que ahora muere en 2 golpes y que lanza más seguido).

**Práctica 2 (Cambio visual y de lógica).** En `thrown_object.tscn` (nodo `Visual/Crate`, desde el editor), haz que la **caja** sea de color **verde brillante** (con emisión activada) y en `thrown_object.gd` imprime en consola al impactar `"[Prueba] Impacto de tipo: <kind> con daño <damage>"`. Pruébalo jugando en `chuchus_test.tscn` y comprueba el color verde de la caja y el mensaje en Output.

**Práctica 3 (Comportamiento en código).** Haz que ChuChus lance **únicamente molotovs** (nunca cajas ni latas) tocando una sola línea de `thrown_object.gd`, y comprueba en `chuchus_test.tscn` que todos sus lanzamientos explotan en área.
