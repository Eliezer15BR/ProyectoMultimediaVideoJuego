# Examen: ChuChus (Fases 2 y 3)

**Sin IA.** Lee `docs/flujo/examen.md` antes de empezar. No abras `respuestas.md` hasta terminar.

## Preguntas

**1. (Dónde)** ¿Qué archivo y qué dos campos cambias para que los guardias de la Fase 2 disparen desde `30 m` y ChuChus entre en Fase 2 a los `700` de vida, sin tocar ningún script `.gd`?

**2. (Dónde)** ¿En qué archivo y en qué función se asigna `guard.tres` a los guardias y se duplica su recurso en memoria para no alterar los archivos de Leonel?

**3. (Qué pasa si)** ¿Qué ocurre si en `_enter_phase3()` de `chuchus_phases.gd` borras la línea `_health.invulnerable = false`?

**4. (Qué pasa si)** ¿Qué ocurre si en `_spawn_one()` de `chuchus_reinforcements.gd` borras `enemy.add_to_group(group_name)`?

**5. (Qué pasa si)** ¿Por qué en `_spawn_one()` se asigna `enemy.position = pos` **antes** de `scene.add_child(enemy)`? ¿Qué pasaría si invirtiéramos el orden?

**6. (Qué pasa si)** ¿Qué ocurre en la Fase 2 si en `_on_throw_finished()` de `chuchus.gd` cambiamos la línea para que siempre ponga `_state = State.CHASE` sin comprobar `_phases.phase == 2`?

## Prácticas (a mano, unos 5 minutos cada una)

**Práctica 1 (Balance sin código).** Sin tocar ningún `.gd`, haz que ChuChus entre a Fase 2 a los `800` de vida, que su velocidad en Fase 3 sea el doble (`2.0`) y que los guardias solo detecten a `25 m`. Pruébalo en `features/enemies/chuchus/test/chuchus_test.tscn` (comprueba que con un solo pulso de `K` ya activa Fase 2, y al pulsar `L` 8 veces entra a Fase 3 corriendo el doble de rápido).

**Práctica 2 (Cambio visual de fase).** En `chuchus.tscn` (nodos `ShieldAura` y `RageAura`, desde el editor), haz que el escudo de la **Fase 2** sea de color **amarillo dorado** y el aura de la **Fase 3** sea **morada**. Pruébalo jugando en `chuchus_test.tscn` verificando ambos colores al pasar por Fase 2 y Fase 3.

**Práctica 3 (Comportamiento en código).** Haz que al entrar a **Fase 3**, ChuChus recupere `100` de vida (`_health.heal(100)`) y muestre en consola `"[Prueba] ChuChus entra en Fase 3 con vida: <vida>"`. Comprueba en `chuchus_test.tscn` que al caer el 8.º refuerzo la barra del HUD sube `+100` y sale el mensaje en Output.
