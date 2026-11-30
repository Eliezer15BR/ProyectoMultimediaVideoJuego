# Respuestas: cuerpo a cuerpo y cambio de arma

1. Porque el alcance (1,8 m) se mide desde el cuerpo. La cámara está unos 3 m detrás del jugador: un rayo de 1,8 m desde ahí ni siquiera llegaría delante de él.
2. Es la dirección "adelante" del cuerpo del jugador. En Godot, adelante es el eje -Z, por eso el signo menos. Como el mouse gira el cuerpo, es hacia donde mira.
3. Mantener el clic golpearía solo cada 0,6 s (por el timer), como un arma automática. Con `just_pressed` hay que hacer un clic por golpe.
4. 20. El primer golpe arranca el `CooldownTimer` de 0,6 s y los otros dos llegan mientras corre, así que `try_hit()` sale sin hacer nada.
5. Deja de llamar a su `_process`, así que no lee el clic. Evita que un clic dispare el fusil y golpee a la vez, o que se gasten balas con el cuerpo a cuerpo en la mano.
6. No. Al cambiar de arma, `_equip()` llama `_rifle.cancel_reload()`, que detiene el `ReloadTimer` con `stop()`. Como `stop()` no emite `timeout`, las balas quedan como estaban y hay que volver a pulsar R. Sin eso, la recarga terminaría igual, porque el timer es un nodo propio y no depende de `set_process`.
7. `"rifle"` o `"melee"`: sale del nombre del nodo (`Rifle`, `Melee`) con `name.to_lower()` en `_equip()`.
8. Mueve el cubito hacia adelante y lo devuelve, para que se vea el golpe. No afecta al daño: el daño lo hace el rayo.

Práctica: 1 y 3 en `data/weapons/melee.tres` (`max_range`, `cooldown`). 2: en `player.gd`, `_ready()`, cambiar `_equip(_rifle)` por `_equip(_melee)`.
