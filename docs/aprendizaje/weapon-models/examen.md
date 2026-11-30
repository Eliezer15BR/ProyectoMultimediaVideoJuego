# Examen: modelos de las armas del jugador

Responde **sin IA**, con tus palabras. Después compara con `respuestas.md`.

## Preguntas
1. ¿Qué hace un `BoneAttachment3D` y por qué el fusil se mueve con las animaciones?
2. ¿Por qué `RifleInHand` se crea por código en `player.gd` y no se añade en el editor dentro de `Visual`?
3. Cambias a cuerpo a cuerpo con Q. Sigue el camino: ¿qué función emite qué señal y qué línea oculta el M4A1?
4. Si borras `rifle_model.tscn`, ¿el fusil sigue disparando? ¿Por qué?
5. ¿Qué se quitó de `melee.gd` y por qué el golpe se sigue viendo?

## Práctica (en el editor, sin IA)
1. Abre `features/weapons/rifle_model.tscn` y mueve un poco el `Visual` en el Inspector para que el arma quede más adelantada en la mano. Juega `player_test.tscn` con F6 y comprueba el cambio.
2. Cambia el modelo por el `SCAR.fbx` (misma carpeta) sin tocar código. Pista: en `rifle_model.tscn`, cambia la escena instanciada de `Visual` y ajusta su transform. Luego vuelve al M4A1.
