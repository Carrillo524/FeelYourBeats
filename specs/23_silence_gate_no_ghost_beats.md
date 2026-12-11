# Spec 23 — Compuerta de Silencio y Eliminación de Beats Fantasmas

## 1. Nombre y Objetivo
- **Nombre:** Compuerta de Silencio (*Silence / Energy Gate* con histéresis) para eliminar beats fantasmas en silencios musicales.
- **Objetivo:** Garantizar que ningún elemento reactivo al ritmo (fondos `Clásico`, `Nebulosa`, `Aurora`, `Eclipse`, partículas reactivas, divisores de carril y pulso del menú) genere pulsos, sacudidas, zoom, brillo de drop ni respiración ambiental cuando la pista de audio esté en silencio real (intros mudos, pausas dramáticas / *breaks*, finales en silencio, pausa o lead-in). Toda reacción rítmica debe responder **únicamente** cuando exista energía de audio real.

---

## 2. Alcance Exacto y Exclusiones

### Archivos Inspeccionados
- `AGENTS.md`
- `core/audio/audio_analyzer.gd`
- `core/audio/dsp_clock.gd`
- `vfx/reactive_background.gd`
- `vfx/reactive_backdrop.gdshader`
- `vfx/reactive_particles_layer.gd`
- `gameplay/lane_field.gd`
- `gameplay/game_session.gd`
- `ui/main_menu.gd`

### Archivos Creados / Modificados
| Acción | Archivo | Propósito |
| :--- | :--- | :--- |
| **CREAR** | `specs/23_silence_gate_no_ghost_beats.md` | Contrato SDD de compuerta de silencio, histéresis, comportamiento por capa y criterios de aceptación. |
| **MODIFICAR** | `core/audio/audio_analyzer.gd` | Incorporar compuerta de silencio determinista con histéresis (`evaluate_silence_gate`, `is_audio_present`, señal `audio_presence_changed(is_audible: bool)`), manteniendo intacta la firma de `spectrum_updated`. |
| **MODIFICAR** | `vfx/reactive_background.gd` | Filtrar `_on_beat_pulsed` y `_on_intensity_changed` por presencia de audio real; escalar pisos mínimos (`CLASSIC_*_FLOOR`), respiración ambiental (`ambient_breath`, `ambient_swell`), deriva y `tier_drop` por `_audio_activity_weight` para reposo total en silencio en los 4 estilos. |
| **MODIFICAR** | `vfx/reactive_backdrop.gdshader` | Filtrar el brillo base residual de `grid_shimmer` cuando todas las energías espectrales y de beat son `0.0`, evitando vibración visual en silencio. |
| **MODIFICAR** | `vfx/reactive_particles_layer.gd` | Filtrar `_on_dsp_beat_pulsed`, `_on_dsp_intensity_changed`, `_on_bass_kick_pulsed` y `_drop_tier_level` mediante la presencia de audio real para que `_current_drive` decaiga a `0.0` en silencio. |
| **MODIFICAR** | `gameplay/lane_field.gd` | Filtrar `_on_beat_pulsed` y `_on_intensity_changed` de los divisores por presencia de audio real y escalar la sacudida según energía real sin piso artificial. |
| **MODIFICAR** | `ui/main_menu.gd` | Respetar `audio_analyzer.is_audio_present()` al modular el pulso reactivo del título cuando el BGM del menú atraviesa un silencio. |

### Exclusiones Explícitas
- **NO** se edita ningún archivo `.tscn`.
- **NO** se modifica la lógica determinística de tiempo/sincronización de notas de `DSPClock` ni las ventanas de juicio de `HitJudge`.
- **NO** se cambia la firma de la señal `AudioAnalyzer.spectrum_updated(bass_energy, mid_energy, high_energy, total_energy)`.
- **NO** se altera `core/chart/` ni el generador automático de charts.

---

## 3. Diseño de la Compuerta de Silencio (Dominio de Audio)

### 3.1 Parámetros de Histéresis (`AudioAnalyzer`)
- `SILENCE_OPEN_TOTAL_THRESHOLD: float = 0.045`
- `SILENCE_OPEN_BASS_THRESHOLD: float = 0.055`
- `SILENCE_CLOSE_TOTAL_THRESHOLD: float = 0.025`
- `SILENCE_CLOSE_BASS_THRESHOLD: float = 0.030`
- `SILENCE_CLOSE_HOLD_SEC: float = 0.14` (evita parpadeos en micro-valles entre golpes consecutivos)
- `SILENCE_FAST_ZERO_EPSILON: float = 0.002`
- `SILENCE_FAST_CLOSE_HOLD_SEC: float = 0.05` (cierre rápido ante silencio digital absoluto)

### 3.2 Máquina de Estados
1. Estado inicial: `_is_audio_present = false`, `_silence_hold_sec = 0.0`.
2. **Apertura inmediata:** Si `total_energy >= SILENCE_OPEN_TOTAL_THRESHOLD` o `bass_energy >= SILENCE_OPEN_BASS_THRESHOLD`, entonces `_is_audio_present = true` y `_silence_hold_sec = 0.0`.
3. **Cierre con histéresis:** Si actualmente está abierto y `total_energy < SILENCE_CLOSE_TOTAL_THRESHOLD` y `bass_energy < SILENCE_CLOSE_BASS_THRESHOLD`, se acumula `_silence_hold_sec += maxf(0.0, dt)`.
   - Si ambos valores son `<= SILENCE_FAST_ZERO_EPSILON`, el umbral temporal de cierre es `SILENCE_FAST_CLOSE_HOLD_SEC` (`0.05 s`).
   - En caso contrario, el umbral temporal de cierre es `SILENCE_CLOSE_HOLD_SEC` (`0.14 s`).
   - Al alcanzar el umbral temporal, `_is_audio_present = false`.
4. **Reset explícito:** `set_live_monitoring(false)` invoca `reset_silence_gate()`, llevando `_is_audio_present` a `false` y emitiendo `audio_presence_changed(false)` si estaba abierto.
5. **Orden de emisión en `_process(delta)`:** `evaluate_silence_gate(...)` se ejecuta **antes** de emitir `spectrum_updated(...)`, de modo que todo consumidor observe el estado actualizado.

---

## 4. Contrato por Capa Consumidora (VFX / Gameplay / UI)

### 4.1 `ReactiveBackground` (`vfx/reactive_background.gd` + `reactive_backdrop.gdshader`)
- Mantiene estado sincronizado de compuerta (`_audio_audible: bool`, `_audio_activity_weight: float`) actualizado tanto por `audio_analyzer.audio_presence_changed` como por `_on_spectrum_updated(...)` (garantizando consistencia en pruebas directas con `inject_audio_metrics`).
- `_audio_activity_weight` converge suavemente hacia `1.0` cuando `_audio_audible == true` (ataque rápido `14.0/s`) y hacia `0.0` cuando `_audio_audible == false` (liberación `6.5/s`, snap a `0.0` bajo `0.002`).
- `_on_beat_pulsed`:
  - Si `not _is_audio_audible_for_beats()`, **se descarta completamente** (no incrementa `_beat_pulse_count`, no dispara zoom/shake/edge/wave ni emite `bass_kick_pulsed`).
  - Cuando es audible, exige energía real mínima (`BEAT_MIN_LIVE_ENERGY = 0.06`) y calcula `kick_strength` proporcional a la energía real de graves/total sin piso fijo artificial (`0.42`).
- `_on_intensity_changed`:
  - Almacena el tier del bloque (`_current_tier`), pero **no** dispara impulsos de shake/wave/`bass_kick_pulsed`/drop boost si el audio está en silencio.
- Pisos mínimos, drops y movimiento ambiental:
  - En `Clásico`: `pulse_floor`, `bass_floor`, `energy_floor` y `classic_ambient` se multiplican por `_audio_activity_weight`. El detector de drop sostenido (`raw_drop_condition`) exige `_audio_audible == true` y energía real (nunca solo `_current_tier >= 3` en silencio). En el shader, la componente idle `0.04` de `grid_shimmer` se atenúa a `0.0` cuando no hay energía.
  - En `Nebulosa`, `Aurora` y `Eclipse`: `tier_drop`, `ambient_breath`, `ambient_swell` y velocidades de deriva/color se multiplican por `_audio_activity_weight`, logrando reposo visual limpio durante silencios y reactivación inmediata al volver la música.

### 4.2 `ReactiveParticlesLayer` (`vfx/reactive_particles_layer.gd`)
- Mantiene estado de compuerta sincronizado con `AudioAnalyzer` y `_on_spectrum_updated(...)`.
- `_on_dsp_beat_pulsed`: se descarta completamente si `not _audio_active` o `not _is_live_audio_audible()`. Cuando hay música, calcula la fuerza proporcional a la energía real en lugar del valor fijo `0.82`.
- `_on_dsp_intensity_changed`: registra `_drop_tier_level`, pero no dispara `trigger_beat_impulse(0.95)` en silencio; en `step_simulation()`, el aporte de `_drop_tier_level` se multiplica por `_live_audio_activity`.
- En silencio sostenido, `_beat_impulse`, `_smoothed_audio_energy`, `_sustained_energy_drive` y `_current_drive` decaen a `0.0`.

### 4.3 `LaneField` (`gameplay/lane_field.gd`)
- Mantiene estado de compuerta para los divisores de carril (`_divider_audio_audible`, `_divider_silence_hold_sec`, `_divider_live_total`).
- `_on_beat_pulsed`: se descarta si `not _is_divider_audio_audible()` o si la energía real está por debajo de `0.06`; cuando es audible, la sacudida escala con la energía real sin piso artificial `0.45`.
- `_on_intensity_changed`: registra `_divider_tier` pero no dispara `_divider_drop_intensity` ni sacudida en silencio.

### 4.4 `MainMenu` (`ui/main_menu.gd`)
- Modula el pulso reactivo del título y botón `PLAY` comprobando también `audio_analyzer.is_audio_present()` cuando el monitoreo en vivo está activo, evitando saltos durante silencios del BGM.

---

## 5. Criterios de Aceptación Verificables
1. **Silencio absoluto en gameplay (todos los estilos):** Al recibir `spectrum_updated(0, 0, 0, 0)` durante `>= 0.20 s` y emitir múltiples `dsp_clock.beat_pulsed` e `intensity_changed(tier=3)`:
   - `ReactiveBackground`: `beat_pulse_count` no aumenta, `beat_pulse == 0.0`, `classic_bass == 0.0`, `zoom_bounce == 0.0`, `shake_offset == Vector2.ZERO`, `drop_halo_amount == 0.0`, `bass_kick_pulsed` no se emite, y en `Nebulosa`/`Aurora`/`Eclipse` los `*_pulse_count` no aumentan y `eclipse_breath_scale` converge a `ECLIPSE_SCALE_IDLE`.
   - `ReactiveParticlesLayer`: `beat_trigger_count` no aumenta y `current_drive == 0.0`.
   - `LaneField`: `get_divider_beat_pulse() == 0.0`, `get_divider_shake_offset_x() == 0.0` y `get_divider_drop_intensity() == 0.0`.
2. **Reactividad intacta con música real:** Al inyectar energía espectral real (`bass >= 0.55`, `total >= 0.45`) y emitir `beat_pulsed`:
   - La compuerta abre de inmediato (`is_audio_present() == true`).
   - `ReactiveBackground`, `ReactiveParticlesLayer` y `LaneField` responden con pulsos, zoom/shake/drive proporcionales y emiten señales reactivas normalmente.
3. **Transición Música → Silencio → Música:**
   - Tras un tramo musical activo, al caer a silencio (`0.0`) durante `>= 0.25 s`, todos los valores reactivos decaen limpiamente a reposo (`0.0`) y los beats posteriores quedan bloqueados; al regresar un golpe real (`bass = 0.72`, `total = 0.58`), todo reacciona de inmediato en el mismo frame.
4. **Histéresis anti-parpadeo:** Un único frame aislado de energía baja (`0.015` durante `0.016 s`) en medio de una canción activa NO cierra prematuramente la compuerta.
5. **Tipado estricto y cero regresiones:** 0 errores de compilación/análisis en Godot 4.7.2 headless y sin tocar archivos `.tscn`.
