# Reparto de trabajo

**Supuesto de calendario:** son 4 días y hoy (viernes 27) es el Día 1. Si la entrega es distinta, avisen para reordenar. Cada uno decide cuándo trabajar; lo importante es el orden de las dependencias.

## Dueños y terrenos
| Dueño | Personaje | Terreno | Carpetas |
|---|---|---|---|
| Eliseo | Protagonista | Jugador, armas, objetos, HealthComponent | `core/health_component.gd`, `features/player`, `features/weapons`, `features/pickups`, `data/player`, `data/weapons`, `data/pickups` |
| Leonel | Leojobs | Enemigos comunes, Leojobs, Nivel 1 | `features/enemies/{club,armed,monkey,leojobs}`, `data/enemies`, `features/levels/nivel1*` |
| Edwin | ChuChus | Jefe final, Nivel 2, constructor de niveles, interfaz | `features/enemies/chuchus`, `data/bosses`, `features/levels/{level_builder,nivel2*}`, `features/ui`, `core/game.gd` |
| Joel | Docmasita | Assets (no programa) | `assets/` |

**Carpetas compartidas, división por archivo:** en `features/levels/` y `data/levels/` el dueño es por archivo, no por carpeta. Edwin: `level_builder.gd`, `nivel2*` y la estructura de `niveles.json`. Leonel: `nivel1*` y las entradas `N1_*` de `niveles.json`. Detalle en `docs/contratos.md` sección 8.

## Features, orden y prioridad
Prioridad: **M** = imprescindible (sin esto no hay juego), **S** = importante, **C** = si sobra tiempo.

| # | Dueño | Feature (rama `<dueño>/<nombre>`) | Prio | Depende de | Día |
|---|---|---|---|---|---|
| 1 | Eliseo (antes Edwin) | `health-component` (`core/health_component.gd`) | M | nada | 1 |
| 2 | Eliseo | `input-map` | M | nada | 1 |
| 3 | Eliseo | `movement` (caminar, correr, saltar, cámara; agacharse al final) | M | 2 | 1 a 2 |
| 4 | Leonel | `enemy-club` (base de enemigo + hombre con palo) | M | 1 | 1 a 2 |
| 5 | Edwin | `level-builder` (constructor de niveles y Nivel 2 arena) | M | nada | 2 |
| 6 | Eliseo | `rifle` (disparo, munición, recarga) | M | 1, 3 | 2 |
| 7 | Eliseo | `player-health` (vida, chaleco, muerte) | M | 1, 3 | 2 |
| 8 | Leonel | `enemy-armed` (armado y guardia, con proyectiles) | M | 4 | 2 |
| 9 | Edwin | `chuchus-phase1` (cuerpo a cuerpo y lanzar objetos) | M | 1, 5 | 2 a 3 |
| 10 | Leonel | `level-1` (Nivel 1 con el constructor; deja los triggers preparados) | M | 4, 5 | 2 a 3 |
| 11 | Edwin | `hud` (vida, chaleco, munición, jefe) | M | 6, 7 | 3 |
| 12 | Edwin | `screens-flow` (menú, Game Over, pausa, victoria, transiciones) | M | 5 | 3 |
| 13 | Eliseo | `melee` (cuerpo a cuerpo y cambio de arma) | S | 6 | 3 |
| 14 | Eliseo | `pickups` (botiquines, balas, escudos, drops) | S | 4, 7 | 3 |
| 15 | Leonel | `leojobs` (activa la condición de la puerta) | S | 4, 10 | 3 |
| 16 | Edwin | `chuchus-phase2-3` (refuerzos, fase 3) | S | 8, 9 | 3 a 4 |
| 17 | Leonel | `enemy-monkey` | C | 4 | 3 a 4 |
| 18 | Eliseo | `docmasita` (estatua, inmunidad 10 s) | C | 14 | 4 |

**Día 4:** integración, balance, errores y defensa simulada. No se empiezan features nuevas después del mediodía.

**Si el tiempo aprieta**, se recorta en este orden: mando, agacharse, mono, Docmasita, pulido de pantallas, fase 3 de ChuChus.

## Joel (assets)
Sin depender de código. En orden:
1. Materiales de placeholder en `assets/placeholders/` (colores de `docs/assets_contrato.md`) para que se vean los tipos.
2. Imágenes de las 3 cinemáticas, texto del narrador y voces.
3. Música y sonidos (disparo, golpe, pasos, ambiente).
4. Modelos `.glb` según el contrato, empezando por jugador, enemigo común y ChuChus. Flujo: `docs/flujo/assets.md`.

## Puntos de integración
- **Cuello de botella 1:** `health-component` e `input-map` (Eliseo) el Día 1, lo antes posible. Con PR pequeño y revisión rápida, porque los demás dependen.
- **Cuello de botella 2:** `level-builder` (Edwin) el Día 2 por la mañana, para que Leonel arme el Nivel 1.
- **Cierre de cada día:** todos hacen `git pull` de `main` y juegan el estado actual 10 minutos. Los errores se anotan como Issues.

## Reglas para no pisarse
- Cada uno trabaja solo en sus carpetas. Lo compartido se rige por `docs/contratos.md`.
- `core/events.gd`: solo se añaden líneas al final, con PR pequeño y avisado.
- `project.godot`, Input Map y capas: solo Eliseo el Día 1; después, avisando.
- `docs/ARQUITECTURA.md`: cada uno añade su fila al final de la tabla.
- Una escena `.tscn` tiene un solo dueño.
- Las features que dependen de otra pueden probar con un **objeto de prueba** (un blanco fijo, un jugador falso) mientras no se une la otra.