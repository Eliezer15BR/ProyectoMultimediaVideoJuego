# AGENTS.md: reglas para cualquier asistente de IA

Este archivo lo leen todos los agentes (Codex, Cursor, Copilot, Gemini, Claude, etc.). Si eres una IA trabajando en este repositorio, sigue estas reglas. Si eres una persona, también te sirven.

## El proyecto
**La captura del ChuChus**: videojuego 3D en tercera persona (acción y disparos), hecho en **Godot 4.7.2** con **GDScript**. Dos niveles y tres cinemáticas. Estilo low poly, pero **por ahora todo usa placeholders** (cubos, cilindros, cápsulas).

## Por qué este proyecto es especial
En la defensa oral el equipo tendrá que **modificar el proyecto sin IA**. Por eso:
- El código debe ser **simple y fácil de explicar**. Prefiere lo claro a lo ingenioso.
- Tu trabajo no termina con el código: cada feature debe terminar con su explicación y su examen (ver `docs/flujo/terminar_feature.md`).
- Nunca entregues código que la persona no pueda explicar con sus propias palabras.

## Lee esto antes de programar
1. `docs/decisiones.md`: decisiones de diseño y valores de balance iniciales.
2. `docs/niveles.md` y `data/levels/niveles.json`: mapa de niveles con coordenadas.
3. `docs/reparto.md`: quién es dueño de qué y en qué orden se hace cada feature.
4. `docs/contratos.md`: cómo se comunican las features entre sí (daño, grupos, señales, escenas).
5. `docs/flujo/feature.md`: el flujo de trabajo por feature.
6. `docs/capas_colision.md`, `docs/controles.md` y `docs/assets_contrato.md`.
7. `docs/ARQUITECTURA.md`: qué hay ya construido y en qué archivos.

## Estructura de carpetas (por feature)
```
core/        autoloads (events.gd, game.gd) y componentes compartidos
features/    player/  enemies/  weapons/  pickups/  levels/  ui/
             (cada feature con sus escenas y scripts juntos)
data/        archivos .tres de balance y datos de niveles
assets/      modelos, audio, texturas (los maneja la persona de assets)
docs/        documentación, flujo y exámenes (docs/aprendizaje/<feature>/)
tools/       scripts de ayuda y hooks de git
```
Trabaja **solo dentro de la carpeta de tu feature**. Si necesitas cambiar algo de otra carpeta o de `core/`, avisa antes y explica por qué.

## Convenciones de código
- Nombres de variables, funciones, señales y archivos en **inglés**. Comentarios y documentación en **español sencillo**.
- Guía oficial de GDScript: `snake_case` (archivos, variables, funciones), `PascalCase` (clases y nodos), `UPPER_SNAKE_CASE` (constantes). Señales en pasado (`died`, `health_changed`). Miembros privados con prefijo `_`.
- **Tipado explícito en todo**: `var speed: float = 3.0`, `func take_damage(amount: int) -> void:`.
- Un script, una responsabilidad. Máximo unas 150 líneas por script y unas 25 por función. Si crece, divídelo.
- Evita anidar más de 3 niveles de `if` o bucles.
- **Sin números mágicos.** Los valores de balance viven en archivos `.tres` (Resources) en `data/`, editables desde el Inspector. Deben coincidir con `docs/decisiones.md`.
- Composición sobre herencia: componentes pequeños reutilizables (por ejemplo `HealthComponent`, usada por jugador, enemigos y jefes).
- Los enemigos usan una **máquina de estados simple** con `enum` y `match`, sin frameworks.
- Señales hacia arriba, llamadas hacia abajo. Para avisos globales usa `Events`. **Solo hay 2 autoloads:** `Events` y `Game`. No agregues más sin preguntar.
- Controles **solo** con acciones del Input Map (`docs/controles.md`), nunca teclas escritas en el código.
- Los nodos de nivel llevan los IDs de `data/levels/niveles.json` como nombre.
- Cada entidad tiene un nodo hijo `Visual` (el placeholder). La lógica nunca depende de la forma del modelo.

## Cosas que NO debes hacer
- No instales addons, plugins ni librerías sin avisar y justificarlo.
- No edites archivos fuera de la carpeta de tu feature.
- No reescribas completo un archivo que ya existe: haz cambios mínimos.
- No toques `project.godot`, el Input Map, las capas de colisión ni los autoloads sin avisar.
- No edites archivos `.tscn` a mano en texto. Las escenas se crean y editan desde el editor de Godot; si hace falta una escena nueva, explica los pasos para crearla en el editor o genérala con un script de editor.
- No inventes datos de diseño. Si el GDD o `docs/decisiones.md` no lo dice, pregunta.
- Si dudas de cómo funciona la API de Godot 4.7, consulta la documentación oficial (docs.godotengine.org). No mezcles sintaxis de Godot 3 (`export`, `onready`, `yield`, `KinematicBody`).

## Flujo de trabajo (resumen)
Una feature = una rama corta `<dueño>/<feature>` (por ejemplo `eliseo/shooting`) creada desde `main`. Pasos: mini-especificación, implementación en pasos pequeños con un commit por paso, explicación, examen, Pull Request, revisión de un compañero. Detalle en `docs/flujo/`.

## Definición de terminado
Una feature está terminada solo si: funciona al jugar, pasa `gdlint` y `gdformat`, el proyecto abre sin errores, existe su carpeta `docs/aprendizaje/<feature>/` con `explicacion.md`, `examen.md` y `respuestas.md`, el desarrollador aprobó el examen completo, y `docs/ARQUITECTURA.md` está actualizado.

## Comandos útiles
- Activar hooks de git (una vez): `sh tools/setup.sh`
- Revisar estilo: `gdlint .` y `gdformat --check .` (se instalan con `pip install "gdtoolkit==4.*"`)
- Abrir sin ventana para detectar errores: `godot --headless --path . --quit`
