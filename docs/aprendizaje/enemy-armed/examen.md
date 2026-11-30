# Examen: Enemigo armado y guardia

**Sin IA.** Lee `docs/flujo/examen.md` antes de empezar. Responde por escrito fuera del repositorio y haz las prácticas en la rama temporal `exam/enemy-armed`. No abras `respuestas.md` hasta terminar.

## Preguntas

**1. (Dónde)** ¿Qué archivo y qué campo cambias para que la bala del enemigo armado viaje a 60 m/s en vez de 40 m/s?

**2. (Qué pasa si)** ¿Qué ocurre si quitas la capa `world` de la máscara del proyectil (`projectile.tscn`)?

**3. (Dónde)** ¿En qué función y en qué archivo se instancia el proyectil? ¿Por qué se agrega al `root` de la escena y no como hijo del enemigo?

**4. (Qué pasa si)** ¿Qué pasa si borras `queue_free()` al final de `_on_body_entered` en `projectile.gd`?

**5. (Dónde)** El guardia debe hacer 15 de daño por bala (en vez de 10) sin que el armado cambie. ¿Qué archivo tocas y qué campo cambias?

## Prácticas (a mano, unos 5 minutos cada una)

**Práctica 1.** Sin tocar ningún `.gd`, haz que el enemigo armado dispare cada 0,5 s (el doble de rápido). Pruébalo en `armed_test.tscn` y vuelve al valor original.

**Práctica 2.** Cambia el color del placeholder de la bala (en `projectile.tscn`) a rojo. Comprueba en `armed_test.tscn` que se ve roja al disparar. Luego vuelve al color original.
