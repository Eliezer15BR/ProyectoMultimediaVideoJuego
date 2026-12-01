# Especificación de niveles: La captura del ChuChus

Fuente de verdad para construir los niveles en Godot 4.7.2. Los datos exactos están en `niveles.json`; los dibujos `docs/imagen_mapa/nivel1.png` y `docs/imagen_mapa/nivel2.png` salen de ese mismo archivo. Si algo no coincide, manda el JSON.

## Convenciones
- Unidades: metros. Ejes de Godot: X derecha, Y arriba, Z hacia atrás. **Avanzar en el nivel = Z negativo.** Origen (0,0,0) = inicio del jugador.
- Todas las posiciones son `[x, y, z]` con `y = 0` (suelo). Ajustar la altura al terreno si hay desniveles.
- En los dibujos, arriba = avanzar (se dibuja -Z hacia arriba).

## Cómo construirlo (nivel gris / greybox)
1. Escena `nivel1.tscn` y `nivel2.tscn`, cada una con un `Node3D` raíz.
2. Suelo y zonas: un `CSGBox3D` o `MeshInstance3D` plano por zona (tamaño `tam`, centro `centro`). Nombre del nodo = ID de la zona.
3. Coberturas: `StaticBody3D` con caja de colisión, tamaño `tam`, rotación `rot_y` (grados). Nombre = ID.
4. Spawns: un `Marker3D` por enemigo, botiquín y Docmasita, con el **mismo ID** del JSON como nombre. El script lee los marcadores; no codificar posiciones a mano en scripts.
5. Triggers: `Area3D` con `CollisionShape3D` del tamaño indicado.
6. Límites: muros invisibles (`StaticBody3D`) en los límites `x` y `z` del nivel.
7. Todo es provisional: el compañero de assets reemplazará las cajas por modelos sin tocar la lógica.
8. Docmasita: al iniciar el Nivel 1, elegir al azar UNO de los 3 `docmasita_candidatos` (izquierda, derecha y llegando al final) y colocar ahí la estatua.

## Nivel 1: Infiltración en el Chapare
Recorrido de unos 350 m, de abajo hacia arriba en el dibujo. Camino de tierra de 8 m de ancho (`camino_tierra`).

| Zona | Nombre | Centro (x, z) | Tamaño (x, z) | Enemigos | Coberturas |
|---|---|---|---|---|---|
| N1_Z1 | Campos de entrada | (0, -50) | 90 x 100 | 3 palo; 1 armado | 8 |
| N1_Z2 | Campamento | (0, -150) | 90 x 100 | 3 palo; 2 armado | 10 |
| N1_Z3 | Pueblo | (0, -245) | 90 x 90 | 2 palo; 3 armado | 10 |
| N1_Z4 | Puerta de la hacienda | (0, -320) | 70 x 60 | 1 leojobs | 6 |

Totales: 14 enemigos comunes (8 con palo, 6 armados) + Leojobs, 3 botiquines, 3 posiciones posibles de la Docmasita.

Flujo: el jugador empieza en `N1_T_START`. Al cruzar `N1_T_LEOJOBS` aparece Leojobs. Al derrotarlo y llegar a `N1_T_FIN` (puerta de la hacienda) se pasa a la cinemática 2 y al Nivel 2.
Supuesto: el GDD lista como objetivos llegar a la puerta y derrotar a Leojobs; aquí la pelea ocurre justo frente a la puerta.

Comportamiento: los de palo patrullan en un radio de 5 m y persiguen al detectar al jugador (20 m). Los armados se quedan en su sitio y usan cobertura. Los guardias son un tipo distinto con las mismas estadísticas que el armado, y solo aparecen como refuerzos en la fase 2 de ChuChus.

## Nivel 2: La hacienda de ChuChus
Arena plana de 70 x 70 m, centrada en (0,0,0). El jugador empieza al sur (0,0,32). Al fondo (norte) están el helicóptero y las cajas de planta, solo como decorado.
- `N2_BOSS_CHUCHUS` aparece en (0,0,-12).
- 12 coberturas repartidas (`N2_C01` a `N2_C12`) y 3 botiquines (`N2_M01` a `N2_M03`).
- Fase 2 (ChuChus a 500 de vida): aparecen `N2_R01` a `N2_R08` (hasta 5 por el tope de enemigos generados: guardia y mono alternados, `SpawnLimit.MAX_ALIVE`). ChuChus es invulnerable mientras haya refuerzos vivos.
- Fase 3: se define en el GDD (6.2). Fin del nivel al llegar ChuChus a 0 de vida (cinemática 3).

## Dibujos
`docs/imagen_mapa/nivel1.png` y `docs/imagen_mapa/nivel2.png`. Códigos: rojo = hombre con palo, morado = armado/guardia, naranja = mono, estrella negra = jefe, cruz verde = botiquín, estrella amarilla = posible Docmasita, cuadro gris = cobertura, cuadro azul = inicio.
