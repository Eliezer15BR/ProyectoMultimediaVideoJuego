# Terminar una feature: explicación y examen

Instrucciones para la IA (y para la persona). Cuando el desarrollador diga que la feature está lista, se generan **tres archivos** en `docs/aprendizaje/<feature>/`.

**Importante para la IA:** hazlo de preferencia en una **sesión nueva**, leyendo el código real de la rama (`git diff main...HEAD`), no de memoria. El examen debe salir de lo que realmente hay en el código.

## 1. `explicacion.md`
Escrita para alguien que no vio cómo se programó. Español sencillo. Debe incluir:
- **Qué hace la feature**, en 3 a 5 frases.
- **Mapa de archivos:** cada archivo nuevo o cambiado, con una línea sobre su responsabilidad.
- **Cómo funciona, paso a paso:** el recorrido de una acción (por ejemplo, de "presionar clic" a "el enemigo pierde vida"), nombrando las funciones y señales involucradas.
- **Dónde viven los valores:** qué `.tres` o `@export` controla cada número.
- **Cómo cambiar X:** una lista de 5 a 8 cambios típicos con el archivo y el lugar exacto. Ejemplos: "subir el daño", "cambiar la tecla", "cambiar el color del placeholder", "hacer al enemigo más lento".
- **Qué pasa si se borra o rompe cada pieza importante.**

## 2. `examen.md`
Solo preguntas, **sin respuestas**. Cantidad según el tamaño de la feature: **3 preguntas** si es pequeña, **hasta 8** si es grande. Mezcla tres tipos:
- **Dónde:** "¿Qué archivo y qué valor cambias para que el mono sea más lento?"
- **Qué pasa si:** "¿Qué ocurre si borras la línea que emite la señal `player_died`?"
- **Práctica (obligatorias, mínimo 1, ideal 2 a 3):** cambios que se hacen **a mano, sin IA**, en unos 5 minutos, como en la defensa. Ejemplo: "La moneda es roja. Haz que sea verde y que valga el doble." Cada práctica debe tocar solo código o datos de esta feature, ser comprobable jugando y no romper el resto del proyecto.

Las preguntas deben ser concretas y verificables, no de opinión.

## 3. `respuestas.md`
Respuestas del examen, **en un archivo aparte**. Para cada pregunta: la respuesta, el archivo y la línea o valor exacto, y para las prácticas, los pasos del cambio. El desarrollador **no lo abre hasta terminar el examen**.

## Cierre
Cuando existan los tres archivos, el desarrollador sigue `docs/flujo/examen.md`. Mientras no apruebe todo, la feature no se une a `main`.
