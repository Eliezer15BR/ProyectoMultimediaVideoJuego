# Issues de features (listos para copiar a GitHub)
 
Cada bloque es un Issue con la plantilla de feature. Orden y prioridades en `docs/reparto.md`. Antes de empezar, el dueño revisa la mini-especificación con su IA (`docs/flujo/feature.md`).
 
## Feature 1: HealthComponent
 
**Dueño:** Eliseo (antes Edwin)  
**Rama:** `eliseo/health-component`
 
**Qué hace:** Componente reutilizable de vida y chaleco. Lo usan jugador, enemigos y jefes. Cumple la API de `docs/contratos.md` (sección 1).
 
**Cómo se prueba:** Escena de prueba con un nodo `HealthComponent`: llamar `take_damage(30)` baja el chaleco primero, luego la vida; al llegar a 0 emite `died` una sola vez; `invulnerable = true` ignora el daño.
 
**Archivos que toca:** `core/health_component.gd`
 
**Valores de balance:** Ninguno (los valores iniciales se pasan por `@export`).
 
**Dependencias:** Nada.
 
**Fuera de alcance:** Lógica de muerte de cada entidad (cada dueño reacciona a `died`).
 
## Feature 2: Input Map
 
**Dueño:** Eliseo  
**Rama:** `eliseo/input-map`
 
**Qué hace:** Crear en el editor las acciones de `docs/controles.md` con los nombres exactos.
 
**Cómo se prueba:** Abrir Proyecto > Configuración > Mapa de entradas y ver todas las acciones. Una escena de prueba imprime la acción al presionar cada tecla.
 
**Archivos que toca:** `project.godot` (solo la sección `[input]`)
 
**Valores de balance:** Ninguno.
 
**Dependencias:** Nada.
 
**Fuera de alcance:** Soporte de mando completo (si sobra tiempo).
 
## Feature 3: Movimiento y cámara
 
**Dueño:** Eliseo  
**Rama:** `eliseo/movement`
 
**Qué hace:** Jugador (`CharacterBody3D`, grupo `player`) con caminar, correr, saltar y cámara en tercera persona con el mouse. (Agacharse se quitó después.)
 
**Cómo se prueba:** En una escena de prueba con suelo, el jugador camina a 3 m/s, corre a 6 m/s con Shift, salta con Espacio y la cámara gira con el mouse.
 
**Archivos que toca:** `features/player/player.tscn`, `player.gd`, escena de prueba
 
**Valores de balance:** `data/player/player_stats.tres`: velocidades y salto (`docs/decisiones.md`).
 
**Dependencias:** Input Map (2).
 
**Fuera de alcance:** Disparo, vida y animaciones.
 
## Feature 4: Base de enemigo y hombre con palo
 
**Dueño:** Leonel  
**Rama:** `leonel/enemy-club`
 
**Qué hace:** Enemigo con estados (`enum` + `match`): patrulla, persigue, ataca, muere. Detecta al jugador a 20 m y lo pierde a 30 m. El hombre con palo golpea a 1,6 m. Emite `enemy_died` al morir.
 
**Cómo se prueba:** Con un blanco fijo en el grupo `player`: el enemigo patrulla, lo persigue al acercarse, le baja vida con `take_damage(15)` y, si se le baja la vida a 0, desaparece y emite `enemy_died`.
 
**Archivos que toca:** `features/enemies/club/`, `features/enemies/enemy_base.gd`
 
**Valores de balance:** `data/enemies/club.tres` (60 de vida, 15 de daño, 2 / 4,5 m/s).
 
**Dependencias:** `HealthComponent` (1).
 
**Fuera de alcance:** Armas de fuego, otros tipos de enemigo.
 
## Feature 5: Constructor de niveles y Nivel 2
 
**Dueño:** Edwin  
**Rama:** `edwin/level-builder`
 
**Qué hace:** Script que lee `data/levels/niveles.json` y genera suelo, zonas, coberturas, `Marker3D` por spawn (con su ID) y disparadores. Se usa primero para armar la arena del Nivel 2.
 
**Cómo se prueba:** Abrir `nivel2.tscn`: se ve la arena de 70x70 m con las 12 coberturas, el inicio del jugador, los botiquines y los puntos de refuerzo, todo con las posiciones del JSON.
 
**Archivos que toca:** `nivel2.tscn` (el constructor `level_builder.gd` se borró después; el nivel quedó guardado en la escena)
 
**Valores de balance:** `data/levels/niveles.json` (ya existe).
 
**Dependencias:** Nada.
 
**Fuera de alcance:** Enemigos y lógica del jefe.
 
## Feature 6: Fusil
 
**Dueño:** Eliseo  
**Rama:** `eliseo/rifle`
 
**Qué hace:** Disparo con raycast desde la cámara, munición (cargador y reserva), recarga y apuntar. Hace daño con `HealthComponent`. Emite `player_ammo_changed`.
 
**Cómo se prueba:** En la escena de prueba con un blanco con `HealthComponent`: cada disparo baja 25; al vaciar el cargador (30) hay que recargar con R (2 s); la reserva baja al recargar.
 
**Archivos que toca:** `features/weapons/rifle.gd`, `rifle.tscn`
 
**Valores de balance:** `data/weapons/rifle.tres` (25 de daño, 6/s, 30, 90, máx 180, 2 s, 60 m).
 
**Dependencias:** `HealthComponent` (1), movimiento (3).
 
**Fuera de alcance:** Cuerpo a cuerpo.
 
## Feature 7: Vida, chaleco y muerte del jugador
 
**Dueño:** Eliseo  
**Rama:** `eliseo/player-health`
 
**Qué hace:** El jugador usa `HealthComponent` (100 de vida, chaleco 100 máx, empieza en 50). Emite `player_health_changed` y `player_vest_changed`. Al morir emite `player_died`.
 
**Cómo se prueba:** `take_damage(40)` al jugador baja el chaleco de 50 a 10 y no toca la vida; otro golpe de 40 baja chaleco a 0 y vida a 70; al llegar a 0 emite `player_died`.
 
**Archivos que toca:** `features/player/player.gd`
 
**Valores de balance:** `data/player/player_stats.tres`.
 
**Dependencias:** `HealthComponent` (1), movimiento (3).
 
**Fuera de alcance:** Pantalla de Game Over (la hace Edwin).
 
## Feature 8: Enemigo armado y guardia
 
**Dueño:** Leonel  
**Rama:** `leonel/enemy-armed`
 
**Qué hace:** Se queda en su sitio, usa cobertura y dispara proyectiles (bala a 40 m/s) al jugador a 25 m, una cada 1,2 s. Misma escena para `armado` y `guardia`; cada tipo usa su propio `.tres` (`armed.tres` y `guard.tres`, hoy con los mismos valores) asignado a `@export var stats`.
 
**Cómo se prueba:** Con el blanco fijo: el enemigo dispara, la bala viaja y le baja 10 de vida al llegar. Si el blanco se esconde detrás de una cobertura, la bala no pasa.
 
**Archivos que toca:** `features/enemies/armed/`, `features/enemies/projectile/`
 
**Valores de balance:** `data/enemies/armed.tres` y `data/enemies/guard.tres` (ambos: 60, 10, 25 m, 1,2 s, 40 m/s).
 
**Dependencias:** Base de enemigo (4).
 
**Fuera de alcance:** Objetos lanzados de ChuChus (los hace Edwin).
 
## Feature 9: ChuChus, fase 1
 
**Dueño:** Edwin  
**Rama:** `edwin/chuchus-phase1`
 
**Qué hace:** Jefe con 1000 de vida. Persigue, golpea cuerpo a cuerpo (30 cada 1,2 s) y lanza objetos cada 3 s: molotov 35, caja 20, lata 10. Emite `boss_health_changed` y `enemy_died`.
 
**Cómo se prueba:** En `nivel2.tscn` con el jugador de prueba: ChuChus persigue, lanza objetos que bajan vida, y al llegar a 0 muere. Los objetos hacen distinto daño.
 
**Archivos que toca:** `features/enemies/chuchus/`
 
**Valores de balance:** `data/bosses/chuchus.tres`.
 
**Dependencias:** `HealthComponent` (1), constructor de niveles (5).
 
**Fuera de alcance:** Fase 2 y 3 (feature 16).
 
## Feature 10: Nivel 1
 
**Dueño:** Leonel  
**Rama:** `leonel/level-1`
 
**Qué hace:** Armar `nivel1.tscn` con el constructor: 4 zonas, camino de tierra, 34 coberturas, enemigos (8 con palo y 6 armados), botiquines y disparadores. Malla de navegación horneada. Deja los triggers preparados: `N1_T_LEOJOBS` queda sin efecto hasta la feature 15, y `N1_T_FIN` carga el Nivel 2 **sin condición** de forma temporal para poder probar el flujo. La feature 15 agrega la condición de que Leojobs esté derrotado.
 
**Cómo se prueba:** Jugar `nivel1.tscn` de punta a punta: los enemigos están en sus posiciones, persiguen sin atravesar paredes y llegar a `N1_T_FIN` carga el Nivel 2 (sin esperar a Leojobs, todavía).
 
**Archivos que toca:** `features/levels/nivel1.tscn`
 
**Valores de balance:** `data/levels/niveles.json`.
 
**Dependencias:** Enemigo palo (4), constructor (5). El armado (8) se suma cuando esté.
 
**Fuera de alcance:** Leojobs (feature 15) y objetos (14).
 
## Feature 11: HUD
 
**Dueño:** Edwin  
**Rama:** `edwin/hud`
 
**Qué hace:** Interfaz con vida, chaleco, munición, arma actual, Docmasita y barra del jefe. Solo escucha señales de `Events`, no conoce al jugador.
 
**Cómo se prueba:** Con las señales emitidas desde una escena de prueba, las barras y números cambian en pantalla.
 
**Archivos que toca:** `features/ui/hud.tscn`, `hud.gd`
 
**Valores de balance:** Ninguno.
 
**Dependencias:** Rifle (6) y vida del jugador (7).
 
**Fuera de alcance:** Menús (feature 12).
 
## Feature 12: Pantallas y flujo
 
**Dueño:** Edwin  
**Rama:** `edwin/screens-flow`
 
**Qué hace:** Menú principal, ayuda, créditos, pausa (Esc), Game Over (reiniciar nivel o juego), victoria y transición entre niveles con `Game`.
 
**Cómo se prueba:** Desde el menú se juega, se pausa, al morir aparece Game Over con sus dos opciones y al terminar el Nivel 2 aparece victoria.
 
**Archivos que toca:** `features/ui/`, `core/game.gd`
 
**Valores de balance:** Ninguno.
 
**Dependencias:** Constructor de niveles (5).
 
**Fuera de alcance:** Cinemáticas (cuando Joel tenga el contenido).
 
## Feature 13: Cuerpo a cuerpo y cambio de arma
 
**Dueño:** Eliseo  
**Rama:** `eliseo/melee`
 
**Qué hace:** Golpe de 20 cada 0,6 s a 1,8 m y cambio entre fusil y cuerpo a cuerpo con Q.
 
**Cómo se prueba:** Con Q se cambia de arma; con clic se golpea y un blanco a menos de 1,8 m pierde 20 de vida.
 
**Archivos que toca:** `features/weapons/melee.gd`, `player.gd`
 
**Valores de balance:** `data/weapons/melee.tres`.
 
**Dependencias:** Fusil (6).
 
**Fuera de alcance:** Armas nuevas.
 
## Feature 14: Objetos recogibles y drops
 
**Dueño:** Eliseo  
**Rama:** `eliseo/pickups`
 
**Qué hace:** Botiquín (+40 vida, 3 por nivel fijos), balas (+15, 40% por enemigo muerto), escudo (+25 chaleco, 25%). Se recogen con E. Escucha `enemy_died` para soltar drops.
 
**Cómo se prueba:** Al morir un enemigo puede soltar un objeto; al recogerlo se suma el valor. Los botiquines del nivel están fijos.
 
**Archivos que toca:** `features/pickups/`
 
**Valores de balance:** `data/pickups/*.tres`.
 
**Dependencias:** Vida del jugador (7), un enemigo (4).
 
**Fuera de alcance:** Docmasita (feature 18).
 
## Feature 15: Leojobs
 
**Dueño:** Leonel  
**Rama:** `leonel/leojobs`
 
**Qué hace:** Minijefe de 500 vida, 4 m/s, golpe de 25 cada 1,2 s a 2 m. Aparece al cruzar `N1_T_LEOJOBS` (activa el trigger que dejó preparado la feature 10). Al derrotarlo, `N1_T_FIN` solo carga el Nivel 2 si Leojobs está derrotado (esta feature agrega esa condición).
 
**Cómo se prueba:** En el Nivel 1, al acercarse a la puerta aparece Leojobs y persigue; antes de derrotarlo, cruzar `N1_T_FIN` no hace nada; al derrotarlo, cruzarlo carga el Nivel 2.
 
**Archivos que toca:** `features/enemies/leojobs/`
 
**Valores de balance:** `data/enemies/leojobs.tres`.
 
**Dependencias:** Base de enemigo (4), Nivel 1 (10).
 
**Fuera de alcance:** Fases (solo tiene una).
 
## Feature 16: ChuChus, fases 2 y 3
 
**Dueño:** Edwin  
**Rama:** `edwin/chuchus-phase2-3`
 
**Qué hace:** Fase 2 al vaciar su barra: aparecen hasta 5 refuerzos (guardias y monos) y ChuChus es invulnerable mientras queden vivos. Fase 3: +20% de velocidad y daño. Emite `boss_phase_changed`.
 
**Cómo se prueba:** En el Nivel 2, al bajar a 500 aparecen los refuerzos en los puntos `N2_R01..R08`; ChuChus no recibe daño hasta eliminarlos; después sube la velocidad y el daño.
 
**Archivos que toca:** `features/enemies/chuchus/`
 
**Valores de balance:** `data/bosses/chuchus.tres`.
 
**Dependencias:** Armado (8), fase 1 (9). El mono (17) se suma cuando esté.
 
**Fuera de alcance:** Cinemáticas.
 
## Feature 17: Mono
 
**Dueño:** Leonel  
**Rama:** `leonel/enemy-monkey`
 
**Qué hace:** Enemigo rápido con cuchillo: 12 de daño cada 0,8 s a 1,4 m, 3 / 5,5 m/s.
 
**Cómo se prueba:** Con el blanco fijo: persigue rápido y corta con el intervalo correcto.
 
**Archivos que toca:** `features/enemies/monkey/`
 
**Valores de balance:** `data/enemies/monkey.tres`.
 
**Dependencias:** Base de enemigo (4).
 
**Fuera de alcance:** Nada más.
 
## Feature 18: Docmasita
 
**Dueño:** Eliseo  
**Rama:** `eliseo/docmasita`
 
**Qué hace:** Estatua coleccionable en un punto al azar del Nivel 1 (de los 5 candidatos). Al usarla con F da 10 s de inmunidad (`invulnerable = true`).
 
**Cómo se prueba:** Aparece en uno de los 5 puntos; al recogerla y presionar F el jugador no recibe daño por 10 s.
 
**Archivos que toca:** `features/pickups/docmasita.*`
 
**Valores de balance:** `data/pickups/docmasita.tres`.
 
**Dependencias:** Objetos (14).
 
**Fuera de alcance:** Nada más.
 