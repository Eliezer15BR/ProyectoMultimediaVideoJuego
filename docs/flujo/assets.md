# Flujo para assets (modelos, audio, texturas)

Para quien hace los assets. **No hace falta programar ni hacer el examen.** Tampoco se trabaja directo en `main`.

## Entregar assets
1. Crea una rama desde `main` actualizado: `<dueño>/<lote>`, por ejemplo `docmasita/models-enemies`.
   ```
   git switch main
   git pull
   git switch -c docmasita/models-enemies
   ```
   (Con GitHub Desktop: "New branch" desde `main`. Desde la web: "Add file > Upload files" y elegir "Create a new branch".)
2. Pon los archivos en `assets/` siguiendo `docs/assets_contrato.md`: modelos `.glb` en `assets/models/`, texturas en `assets/textures/`, audio en `assets/audio/`. Nombres en inglés y minúsculas.
3. Haz commit y push, y abre un Pull Request hacia `main`. En la lista de control del PR, ignora las casillas de examen y de `gdlint`: no aplican a assets.
4. Un programador revisa que se cumpla el contrato (escala, origen en los pies, nombres de animación) y lo une a `main`.

## Poner un modelo en el juego
El dueño de la escena (por ejemplo, quien hizo al enemigo) reemplaza el nodo `Visual` (el placeholder) por el modelo. Quien entrega el asset **no edita escenas**: así nadie pisa el trabajo de otro.

## Archivos grandes
Si un archivo pesa más de unos 50 MB, avisa antes de subirlo al equipo de desarrollo.
