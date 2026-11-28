# Cómo hacer el examen de una feature

**Sin IA.** Solo tú, Godot, el código y el archivo `examen.md`. La IA no responde, no corrige y no sugiere.

## Preparación
Con tu feature terminada y guardada (todo con commit):
```
git switch -c exam/<feature>
```
Esta rama es temporal: **nunca se sube a GitHub y nunca se une a nada**.

## Hacer el examen
1. Abre `docs/aprendizaje/<feature>/examen.md`.
2. Responde las preguntas de "dónde" y "qué pasa si" por escrito, en una hoja o en un archivo fuera del repositorio.
3. Haz las **prácticas a mano** en la rama `exam/<feature>`. Prueba cada cambio jugando. Ponte un límite de unos 5 minutos por práctica.
4. Solo cuando termines todo, abre `respuestas.md` y corrige.

## Aprobar
- Hay que **aprobar todo**: cada pregunta y cada práctica correctas.
- Si fallas algo: lee la explicación, anota el fallo en `docs/aprendizaje/<feature>/repaso.md` (qué fallaste y por qué) y repite **solo lo fallado** hasta acertarlo, sin mirar la respuesta mientras lo haces.

## Volver al estado original
Al terminar (aprobado o para repetir), descarta todos los cambios del examen:
```
git restore .
git switch <dueño>/<feature>
git branch -D exam/<feature>
```
Si por error hiciste commits en la rama de examen, igual se descartan al borrar la rama. Revisa con `git status` que tu rama de feature queda limpia.

## Después
Marca la casilla "Examen aprobado" en el Pull Request. Un compañero revisa; el PR no se une sin esa marca.
