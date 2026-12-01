# Decisiones de diseño y valores de balance

Fuente: GDD (versión 0.1) y acuerdos del equipo. Los valores de balance son una **propuesta inicial**: se ajustan al probar. Cuando cambies uno, cámbialo en el archivo `.tres` y anótalo aquí.

## Equipo y personajes
- Personajes: **Eliseo** (protagonista, único jugable), **General ChuChus** (jefe final), **Leojobs** (minijefe del Nivel 1), **Docmasita** (estatua coleccionable que da inmunidad temporal).

## Jugador (Eliseo)
- Cámara en tercera persona. Arma: fusil + cuerpo a cuerpo. Munición limitada.
- Vida (botiquines) + chaleco (los escudos lo recargan). El chaleco absorbe el daño antes que la vida.
- Sin sigilo. Cajas, maderas y rocas sirven de cobertura.
- Al morir: Game Over con dos opciones, reiniciar nivel o reiniciar juego. No hay guardado.

## Valores de balance iniciales
- **Jugador:** vida 100, chaleco 100 máx (empieza en 50). Velocidad: caminar 3, correr 6 m/s (sin agacharse: se quitó). Salto: impulso 5 m/s (unos 1,2 m). Docmasita: 10 s de inmunidad.
  - Ajustes técnicos (no del GDD, propuestos por el equipo): altura 1,8 m; sensibilidad del mouse 0,002 rad/píxel; giro con el stick derecho 3 rad/s; mirar de -60° a +40°; cámara a 3 m detrás y 0,5 m al hombro. En el aire se mantiene la velocidad del despegue (no se empieza a correr en pleno salto).
- **Fusil:** 25 de daño, 6 disparos/s (automático), cargador 30, reserva inicial 90 (máx 240), recarga 2 s, alcance 60 m, disparo instantáneo con raycast.
  - Apuntar (propuesto por el equipo, no del GDD): mantener `aim` baja el campo de visión de 75° a 50° de forma suave y el jugador camina (3 m/s) mientras apunta. Con el cargador vacío, al intentar disparar recarga solo.
- **Cuerpo a cuerpo:** 20 de daño, 1 golpe cada 0,6 s, alcance 1,8 m.
- **Enemigos comunes:** 60 de vida, detección 20 m (la pierden a 30 m).
  - Hombre con palo: 15 de daño, alcance 1,6 m, velocidad 2 / 4,5 m/s (patrulla / persecución), 1 golpe por segundo.
  - Armado: 10 por bala, alcance 25 m, 1 bala cada 1,2 s, bala a 40 m/s, velocidad 2 / 3,5 m/s. Se queda en su sitio y usa cobertura (Nivel 1).
  - Guardia: mismos valores que el armado, pero es un tipo distinto: refuerzo de élite que aparece en la fase 2 de ChuChus (Nivel 2).
  - Mono: 15 por corte, alcance 1,4 m, 1 corte cada 0,8 s, velocidad 3 / 5,5 m/s.
- **Leojobs:** 1000 de vida, 4 m/s, golpe de 25 cada 1,2 s, alcance 2 m. Una sola fase: muere al llegar a 0 (`has_phase2 = false`).
  - Segunda fase (propuesta por Leonel, PR #27): al llegar a 0 de vida se queda quieto e invulnerable 3 s, recupera los 1000 de vida y suelta 3 monos cada 15 s hasta morir.
- **ChuChus:** Fase 1 con 1000 de vida (`phase1_health`), 4,5 m/s. Cuerpo a cuerpo 30 cada 1,2 s (alcance 2 m). Lanza un objeto cada 3 s a 20 m: molotov 35, caja 20, lata 10. Fase 2 al vaciar su barra (0 de vida): aparecen hasta 5 refuerzos (guardias y monos) y es invulnerable mientras queden vivos. Fase 3: sube a 3000 de vida (`max_health`), +20% de velocidad y daño (5,4 m/s y 36 de daño).
  - Oleadas (propuestas por Leonel, PR #27): en Fase 1 aparecen 5 hombres con palo a su alrededor al empezar y luego cada 30 s. En Fase 3 aparecen 5 monos al empezar la fase y luego cada 15 s. En Fase 3 solo lanza molotovs y sigue avanzando hacia el jugador mientras lanza (al 75 % de su velocidad).
  - Ajustes técnicos (no del GDD, propuestos por el equipo): detección en toda la arena 60 m; lanzamiento al azar con arco parabólico (velocidad base 18 m/s, gravedad 9,8 m/s², tiempo de vuelo entre 0,4 y 1,25 s); molotov con daño en área de radio 2,4 m. En Fase 2 (con escudo en reservas): rango de lanzamiento ×2 (40 m), detección de monos en toda la arena (80 m) y detección/disparo de guardias a 45 m.
- **Objetos:** balas 40% de probabilidad por enemigo (+15 a la reserva). Escudo 25% (+25 de chaleco). Botiquín: 3 por nivel, fijos (+40 de vida). Docmasita: 1 en el Nivel 1, en un punto al azar.
  - Reglas (acordadas por el equipo): cada enemigo suelta **como mucho un objeto** (un solo número al azar: 0-40 % balas, 40-65 % escudo, resto nada). Si el jugador ya tiene el máximo (vida, chaleco o reserva 240), el objeto **no se recoge** y se queda en el suelo. Se recogen con E.
- **Cada nivel empieza con:** vida 100, chaleco 50, cargador 30, reserva 90.
  - Nivel 2: al empezar se suman 150 balas a la reserva (90 + 150 = 240, el máximo). La capacidad máxima (240) es fija para todo el juego y nunca cambia durante la partida.
- **Oleadas de monos en el Nivel 1** (propuestas por Leonel, PR #27): cada 30 s salen 4 monos por los lados del camino, cerca del jugador, y lo persiguen.
- **Enemigos por nivel:** Nivel 1 unos 14 (8 con palo, 6 armados) más Leojobs. Nivel 2: ChuChus y refuerzos de la fase 2.
- **Tope de enemigos generados:** nunca hay más de 5 enemigos generados vivos a la vez (oleadas de monos y refuerzos de jefes; los del mapa no cuentan). La Fase 2 de ChuChus saca hasta 5 refuerzos alternando guardia y mono (`SpawnLimit.MAX_ALIVE`).
- **Rodear al jugador:** cada enemigo persigue un punto propio a `flank_radius` (1,2 m) del jugador en un ángulo al azar, así llegan por lados distintos. Leojobs usa 0 (va directo).
- **Seguidor / no seguidor:** cada enemigo tiene `follow_mode` (Inspector). `NON_FOLLOWER` (no seguidor, por defecto) patrulla y solo persigue si te detecta. `FOLLOWER` (seguidor) te persigue siempre, a cualquier distancia; un armado seguidor camina hasta tenerte a tiro. Los generados en el Nivel 2 (oleadas y refuerzos de ChuChus) son seguidores.

## Enemigos
- Mismos atributos base; cambia el arma. Excepción propuesta: los monos son más rápidos.
- `armado` y `guardia` son tipos distintos en `niveles.json`: comparten estadísticas, pero el armado es enemigo del Nivel 1 y el guardia es refuerzo del Nivel 2.
- Objetos de ChuChus, de más a menos daño: molotov, cajas, latas.

## Niveles
- Unos 4 minutos por nivel, más 1 a 2 minutos de pelea con jefe.
- **Nivel 1:** llegar a la puerta de la hacienda y derrotar a Leojobs, que aparece frente a la puerta.
- **Nivel 2:** arena de la hacienda, pelea en 3 fases contra ChuChus.
- Mapa y coordenadas exactas: `docs/niveles.md` y `data/levels/niveles.json`.

## Presentación
- Pantallas: menú, ayuda, créditos, pausa, game over, victoria y transición entre niveles.
  - Ajustes técnicos (propuestos por el equipo, editables en `data/ui/screens_flow.tres`): pantalla de carga de 5 s mínimos al iniciar cada nivel (`transition_min_seconds`), fade de modales de 0,18 s (`modal_fade_seconds`) y fade de pantallas completas de 0,35 s (`screen_fade_seconds`).
- HUD: vida, chaleco, munición, arma actual, Docmasita y barra del jefe.
- Cinemáticas (3): imágenes, texto y voz del narrador. Guion pendiente.
- Música y audio (sonidos de Joel, PR #26; conectados en `eliseo/audio-hooks`):
  - Buses: `Master` → `Music`, `SFX` y `UI` (`default_bus_layout.tres`). El slider "Volumen Maestro" controla Master.
  - Música: menú `menu.mp3`; Nivel 1 `battle1.mp3` + viento de fondo; Nivel 2 `battle2.mp3`, que cambia a `battle3.mp3` cuando ChuChus entra en Fase 3; Victoria `end_title_theme.mp3` + voz "you win". Game Over: voz "game over". La música del nivel se pausa con el juego.
  - Sonidos: disparo y recarga del fusil, cuchillo, pasos (hierba en el Nivel 1, concreto en el Nivel 2, uno cada 1,8 m), salto, daño del jugador, Docmasita, golpe, muerte y ataque de cada enemigo, explosión del molotov, recoger objeto y clic de botones.
  - No hay voz "fight" al empezar un nivel.
- Assets: por ahora placeholders.
