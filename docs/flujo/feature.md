# Flujo de trabajo por feature

Una **feature** es una pieza pequeña y completa del juego (por ejemplo: "movimiento del jugador", "disparo con fusil", "enemigo con palo"). Cada feature tiene su rama, su explicación y su examen.

## Ramas
- Nombre: `<dueño>/<feature>`, donde `<dueño>` es tu nombre de pila (`eliseo`, `leonel`, `edwin`, `joel`), todo en minúsculas y con guiones. Ejemplos: `eliseo/movement`, `edwin/phase-two`, `leonel/enemy-club`.
- Siempre salen de `main` actualizado y se borran al unirse.
- Nunca se trabaja directo en `main`.

## Pasos

1. **Tomar la feature.** Sale de la lista de Issues de GitHub (plantilla "Feature"). Una persona por feature.
2. **Actualizar y ramificar.**
   ```
   git switch main
   git pull
   git switch -c <dueño>/<feature>
   ```
3. **Mini-especificación.** Antes de programar, escribe con tu IA media página: qué hace la feature, cómo se prueba y qué archivos toca (usa `docs/flujo/plantilla_feature.md`). Tú la apruebas. Si no la entiendes, no se programa.
4. **Implementar en pasos pequeños.** Un paso = una cosa que se puede probar jugando. Después de cada paso: probar en Godot y hacer un commit (`feat: ...`, `fix: ...`).
5. **Terminar la feature.** Sigue `docs/flujo/terminar_feature.md`: se generan `explicacion.md`, `examen.md` y `respuestas.md`.
6. **Examen.** Sigue `docs/flujo/examen.md`: se hace en una rama temporal `exam/<feature>`, sin IA, y se descarta. Hay que **aprobar todo**.
7. **Pull Request.**
   ```
   git push -u origin <dueño>/<feature>
   ```
   Abre el PR hacia `main` con la plantilla. Las verificaciones deben pasar.
8. **Revisión de un compañero** (unos 10 minutos): lee los cambios, abre el proyecto, prueba la feature. Si todo está bien, se une a `main` y se borra la rama.
9. **Actualizar `docs/ARQUITECTURA.md`** con la feature nueva y sus archivos (puede ir en el mismo PR).

## Reglas para evitar conflictos
- Haz `git pull` de `main` al empezar el día y antes de abrir tu PR. Si hay cambios, únelos a tu rama (`git merge main`).
- Una escena (`.tscn`) tiene **un solo dueño**. Si necesitas cambiarla, habla con su dueño.
- No cambies `project.godot`, el Input Map, las capas ni `core/` sin avisar al equipo.
- Los PR son pequeños. Una feature grande se parte en varias.
- `main` siempre debe abrir sin errores.
