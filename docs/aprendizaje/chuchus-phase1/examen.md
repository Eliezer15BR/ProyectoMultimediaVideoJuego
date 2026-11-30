# Examen: ChuChus (Fase 1)

**Sin IA.** Lee `docs/flujo/examen.md` antes de empezar. No abras `respuestas.md` hasta terminar.

## Preguntas

**1. (Dónde)** ¿Qué archivo y qué dos campos cambias para que la molotov haga `50` de daño en un radio de `6` metros, sin tocar ningún script `.gd`?

**2. (Dónde)** ¿En qué archivo y en qué función se calcula la velocidad inicial del arco parabólico de los objetos lanzados?

**3. (Qué pasa si)** ¿Qué ocurre en el HUD si borras la línea `_announce_boss.call_deferred()` en `chuchus.gd`? ¿Qué pasa si además borras `Events.boss_health_changed.emit(...)` en `_on_health_changed()`?

**4. (Qué pasa si)** ¿Qué ocurre si cambias el `collision_mask` de `thrown_object.tscn` de `3` (`world + player`) a `2` (solo `player`)? Piensa tanto en las coberturas como en la molotov.

**5. (Qué pasa si)** ¿Por qué en `_on_health_changed()` de `chuchus.gd` se comprueba `_state not in [State.DEAD, State.THROW]` antes de reproducir la animación `"hit"`? ¿Qué pasaría si quitáramos `State.THROW` de esa condición?

**6. (Qué pasa si)** ¿Qué ocurre si quitas la bandera `_impacted` en `_on_body_entered()` de `thrown_object.gd` cuando la molotov choca contra el suelo o el jugador?

## Prácticas (a mano, unos 5 minutos cada una)

**Práctica 1 (Balance sin código).** Sin tocar ningún `.gd`, haz que ChuChus lance objetos cada `1,5 s` (el doble de seguido), que tenga `400` de vida y que la lata haga `25` de daño. Pruébalo en `features/enemies/chuchus/test/chuchus_test.tscn` (comprueba con la tecla `K` que ahora muere en 2 golpes y que lanza más rápido).

**Práctica 2 (Cambio visual y de lógica).** En `thrown_object.gd`, haz que la **caja** (`Kind.CRATE`) sea de color **verde brillante** (con emisión activada) y que al impactar imprima en consola `"[Prueba] Impacto de tipo: <kind> con daño <damage>"`. Pruébalo jugando en `chuchus_test.tscn` y comprueba el color verde de la caja y el mensaje en Output.

**Práctica 3 (Comportamiento en código).** Haz que ChuChus lance **únicamente molotovs** (nunca cajas ni latas) tocando una sola línea de `thrown_object.gd`, y comprueba en `chuchus_test.tscn` que todos sus lanzamientos explotan en área.
