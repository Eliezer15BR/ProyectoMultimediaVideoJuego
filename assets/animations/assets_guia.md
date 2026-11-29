# Guía de modelos y animaciones (`assets/`)

Documentación para el equipo de programación sobre cómo están organizados los modelos 3D y las 56 animaciones del proyecto **La captura del ChuChus**, y cómo integrarlos en **Godot 4.7.2**.

---

## 1. Formato y convenciones

- **Modelos en `.glb` (recomendado) y `.fbx`:** Los 5 personajes ya fueron reexportados desde Blender en formato **`.glb` con texturas PBR embebidas/extraídas (`Color` + `NormalGL`)**, que es el formato recomendado para usar en Godot 4.7 y coincide con `docs/assets_contrato.md`. Se conservan los `.fbx` originales como respaldo y las 56 animaciones permanecen en `.fbx` dentro de `assets/animations/`.
- **Nombres de archivos:**
  - En `assets/models/`: en **inglés y minúsculas** (sin espacios).
  - En `assets/animations/`: se reemplazaron todos los espacios por un solo guion bajo `_`, manteniendo las palabras y mayúsculas originales.

---

## 2. Modelos disponibles en `assets/models/`

| Archivo principal (`.glb`) | Respaldo | Entidad | Uso |
|---|---|---|---|
| `eliseo.glb` | `eliseo.fbx` | Jugador (Eliseo) | Protagonista jugable |
| `chuchus.glb` | `chuchus.fbx` | General ChuChus | Jefe final (Nivel 2) |
| `leojobs.glb` | `leojobs.fbx` | Leojobs | Minijefe (Nivel 1) |
| `monkey.glb` | `monkey.fbx` | Mono | Enemigo rápido con cuchillo (Nivel 2) |
| `doctormasita.glb` | `doctormasita.fbx` | Docmasita | Estatua coleccionable de inmunidad (usado en el Tótem 3D del HUD) |
| *(pendiente)* | — | Enemigo común (`npc`) | Para `palo`, `armado` y `guardia` (se agregará pronto) |

---

## 3. Estructura de `assets/animations/` (56 archivos)

| Carpeta | Archivos | Contenido |
|---|---|---|
| `locomotion/` | 15 | Idles generales, caminar, correr y desplazamientos agachado (sin disparar) |
| `rifle/` | 12 | Todo lo del fusil: idle, apuntar, caminar, correr, saltar, disparar, recargar y agachado |
| `melee/` | 13 | Puñetazos, combos, ganchos, patadas, apuñalar, ataques con palo, ataques mutantes y embestida (`Charge`) |
| `special_actions/` | 6 | Lanzar objetos, rugido/power up, arrodillarse (`Kneeling_Down`), sostener abajo (`Holding_Down`) |
| `reactions_deaths/` | 10 | Reacciones de impacto (`hit`) y todas las animaciones de muerte (`die`) |

### Aclaración de archivos duplicados
Existían dos archivos llamados `Running.fbx` en carpetas distintas; se conservaron ambos con sufijo numérico:
- `locomotion/Running_1.fbx` → proviene de **`boss/`** (para **ChuChus**).
- `locomotion/Running_2.fbx` → proviene de **`npc/`** (para **enemigos comunes**).

---

## 4. Mapeo por personaje hacia el contrato (`docs/assets_contrato.md`)

El contrato define estos nombres exactos de animación en el `AnimationPlayer`:
- **Comunes:** `idle`, `walk`, `run`, `shoot`, `melee`, `hit`, `die`
- **Jefes (adicionales):** `throw`, `phase_change`

### A. Eliseo (Jugador)
| Estado contrato | Archivo `.fbx` recomendado | Opciones extra disponibles |
|---|---|---|
| `idle` | `rifle/Rifle_Idle.fbx` | `rifle/Rifle_Aiming_Idle.fbx`, `locomotion/Fighting_Idle.fbx` |
| `walk` | `rifle/Rifle_Walk.fbx` | `rifle/Firing_Rifle_walk.fbx`, `locomotion/Walk_Crouching_*.fbx` |
| `run` | `rifle/Rifle_Run.fbx` | `rifle/Firing_Rifle_run.fbx` |
| `shoot` | `rifle/Firing_Rifle.fbx` | `rifle/Firing_Rifle_walk.fbx`, `rifle/Firing_Rifle_run.fbx` |
| `melee` | `melee/Punching.fbx` | `melee/Cross_Punch.fbx`, `melee/Hook.fbx`, `melee/Combo_Punch.fbx` |
| `hit` | `reactions_deaths/Hit_Reaction.fbx` | `Hit_Reaction_run.fbx`, `Hit_Reaction_crouching.fbx` |
| `die` | `reactions_deaths/Death.fbx` | — |
| **Extras jugador** | `rifle/Rifle_Jump.fbx`, `rifle/Rifle_Idle_To_Crouch.fbx`, `rifle/Reload.fbx`, `rifle/Reloading.fbx`, `rifle/Reload_crouching.fbx`, `special_actions/Sword_And_Shield_Power_Up.fbx` (activar Docmasita) | — |

### B. Enemigos comunes (`palo`, `armado`, `guardia` — origen `npc/`)
| Estado contrato | Archivo `.fbx` recomendado | Notas |
|---|---|---|
| `idle` | `locomotion/Standing_Idle.fbx` | Para `armado`/`guardia` con fusil también puede usarse `rifle/Rifle_Idle.fbx` |
| `walk` | `locomotion/Walking.fbx` | Patrulla |
| `run` | `locomotion/Running_2.fbx` | Persecución (origen `npc/`) |
| `shoot` | `rifle/Firing_Rifle.fbx` | Solo `armado` y `guardia` |
| `melee` | `melee/Standing_Melee_Attack_Horizontal.fbx` | Alternativas: `Standing_Melee_Attack_Downward.fbx`, `Standing_Melee_Combo_Attack_Ver._3.fbx`, `Kick_To_The_Groin.fbx` |
| `hit` | `reactions_deaths/Reaction_hit.fbx` | — |
| `die` | `reactions_deaths/Death_From_The_Front.fbx` | Alternativa: `reactions_deaths/Death_From_Right.fbx` |

### C. Mono (origen `mono/`)
| Estado contrato | Archivo `.fbx` recomendado | Notas |
|---|---|---|
| `idle` | `locomotion/Mutant_Idle.fbx` | Alternativa: `locomotion/Zombie_Idle.fbx` |
| `walk` / `run` | `locomotion/Fast_Run.fbx` | El mono es enemigo rápido |
| `melee` | `melee/Stabbing.fbx` | Ataque con cuchillo; alternativa: `melee/Mutant_Jump_Attack.fbx` |
| `hit` | `reactions_deaths/Standing_React_Large_From_Front.fbx` | — |
| `die` | `reactions_deaths/Flying_Back_Death.fbx` | — |

### D. Leojobs (Minijefe — origen `miniboss/`)
| Estado contrato | Archivo `.fbx` recomendado | Notas |
|---|---|---|
| `idle` | `locomotion/Mutant_Idle.fbx` o `locomotion/Orc_Idle.fbx` | Compartido según preferencia visual |
| `walk` / `run` | `locomotion/Mutant_Run.fbx` | — |
| `melee` | `melee/Mutant_Punch.fbx` | Alternativa: `melee/Mutant_Swiping.fbx` |
| `hit` | `reactions_deaths/Standing_React_Large_From_Front.fbx` | Reacción compartida |
| `die` | `reactions_deaths/Mutant_Dying.fbx` | — |

### E. General ChuChus (Jefe final — origen `boss/`)
| Estado contrato | Archivo `.fbx` recomendado | Notas |
|---|---|---|
| `idle` | `locomotion/Orc_Idle.fbx` | — |
| `walk` / `run` | `locomotion/Running_1.fbx` | Origen `boss/` |
| `melee` | `melee/Charge.fbx` | Alternativas: `melee/Mutant_Swiping.fbx`, `melee/Mutant_Punch.fbx` |
| `throw` | `special_actions/Throw_Object.fbx` | Alternativa: `special_actions/Throw.fbx` |
| `phase_change` | `special_actions/Mutant_Roaring.fbx` | Extras de fase/cinemática: `Kneeling_Down.fbx`, `Holding_Down.fbx` |
| `hit` | `reactions_deaths/Standing_React_Large_From_Front.fbx` | Reacción compartida |
| `die` | `reactions_deaths/Mutant_Dying.fbx` | Muerte compartida |

---

## 5. Cómo usar las animaciones en Godot 4.7

> **Regla importante:** Quien arma cada escena (`.tscn`) reemplaza el nodo `Visual` y configura las animaciones dentro de su escena, sin editar archivos de `assets/` ni las escenas de otros compañeros.

1. **Importar animaciones como `AnimationLibrary`:**
   - Selecciona el `.fbx` de la animación en el *Sistema de archivos* de Godot.
   - En la pestaña **Importar**, cambia **Importar como** a `Animation Library` (o extrae la animación desde el importador avanzado) y haz clic en **Reimportar**.
2. **Configurar bucle (Loop):**
   - Activa **Loop** (`Linear`) para animaciones continuas: `idle`, `walk`, `run`, `Walk_Crouching_*`, `Rifle_Aiming_Idle`, `Holding_Down`.
   - Deja **Loop desactivado** (one-shot) para acciones puntuales: `shoot`, `melee`, `hit`, `die`, `throw`, `phase_change`, `Reload*`, `Rifle_Jump`.
3. **Cargar en el `AnimationPlayer` del personaje:**
   - En la escena del personaje, dentro de su nodo `Visual` (instancia del modelo `.fbx`), agrega o abre el `AnimationPlayer`.
   - Carga las librerías necesarias desde **Animación → Gestionar animaciones → Cargar biblioteca** (o asigna los clips a la librería principal).
   - Asegúrate de que los nombres de los clips coincidan exactamente con `docs/assets_contrato.md` (`idle`, `walk`, `run`, `shoot`, `melee`, `hit`, `die`, `throw`, `phase_change`).
4. **Orientación y raíz (Root Motion):**
   - Verifica que el nodo `Visual` mire hacia `-Z` (si el `.fbx` viene mirando hacia `+Z`, rota el nodo `Visual` `180°` en Y dentro de tu `.tscn`).
   - El desplazamiento real lo controla el `CharacterBody3D` por código, no la animación (desactiva root motion si alguna animación intenta desplazar el nodo raíz).
