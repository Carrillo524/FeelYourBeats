# Spec 25 — Bloqueo de Entrada en Pausa y Detección Mejorada de Notas (Intros Suaves y Piano)

## 1. Propósito
Resolver dos puntos críticos previos a la Fase 3, manteniendo intacta la separación por capas (`platform/`, `core/audio/`, `core/chart/`, `gameplay/`, `ui/`):

1. **Bloqueo total de entrada táctil y de teclado en pausa / cuenta regresiva / resultados:**
   - Mientras el juego está pausado, durante la cuenta regresiva `3-2-1` de reanudación, o en la pantalla de resultados/fallo, `RhythmInputAdapter` no debe emitir `lane_input_pressed`, `lane_input_released` ni `touch_ripple_triggered` ante toques (`InputEventScreenTouch`) o teclas (`D/F/J/K` y flechas).
   - La tecla `ESC` / botón *Atrás* de Android sigue siendo gestionada por `GameSession` para abrir/cerrar pausa.
2. **Detección mejorada de notas en pasajes de bajo volumen (intros largas como *Goodbye* de Toe) y canciones de solo piano / melódicas:**
   - Eliminar el "apagón" de notas en intros con rango dinámico alto (-20 dB a -30 dB respecto al clímax) donde la normalización lineal global aplastaba los ataques de guitarra y batería suave.
   - Mejorar la sensibilidad ante notas de solo piano con pedal de sostén (*legato* / ataques de martillo suaves) separando el rango medio en sub-bandas espectrales y capturando ataques de 1 y 2 frames.
   - Mantener una compuerta de piso de silencio absoluto y relativo para garantizar **0 notas fantasma** en silencios reales o ruido de fondo (`<= -52 dB`).
   - Incrementar `ChartCacheRepository.CACHE_SCHEMA_VERSION` (`v6` → `v7`) para regenerar automáticamente charts cacheados con el nuevo motor de detección sin perder récords guardados.

---

## 2. Alcance de Archivos

| Acción | Archivo | Cambio |
| :--- | :--- | :--- |
| **MODIFICAR** | `vfx/reactive_background_config.gd` | Renombrar etiqueta visible de `STYLE_POLYGON` a `"Espectro"` y aceptar `"espectro"` en `sanitize_style()`. |
| **MODIFICAR** | `platform/rhythm_input_adapter.gd` | Añadir compuerta `set_input_enabled(bool)`, `is_input_enabled()`, `can_accept_input()` (verificando también `dsp_clock.is_paused()`), limpiando estado activo al deshabilitar. |
| **MODIFICAR** | `ui/safe_hud.gd` | Deshabilitar `input_adapter` al abrir pausa, durante cuenta regresiva, al mostrar resultados y al navegar; rehabilitar únicamente al completar la cuenta regresiva tras `dsp_clock.resume()`. |
| **MODIFICAR** | `gameplay/game_session.gd` | Habilitar `input_adapter` al iniciar sesión y deshabilitarlo en background, danger overflow y salida al menú. |
| **MODIFICAR** | `core/audio/audio_analyzer.gd` | Añadir 2 filtros IIR intermedios (`620 Hz` y `5000 Hz`) para 5 sub-bandas de onset (conservando `bass_frames`, `mid_frames`, `high_frames` intactos), compresión logarítmica perceptual (`ln(1 + gamma * x)`), flujo positivo `1-frame + 0.30 * 2-frame`, piso de silencio real (`-52 dB` abs / `-42 dB` rel) y normalización híbrida global + AGC local acotada. |
| **MODIFICAR** | `core/chart/auto_chart_generator.gd` | Recalibrar `threshold_bias` y `local_mean_weight` en Tiers `0..1` para no doble-penalizar intros tranquilas ni piano suave, respetando `min_note_gap_sec`, piso de silencio y ergonomía estricta a 2 pulgares. |
| **MODIFICAR** | `core/chart/chart_cache_repository.gd` | Subir `CACHE_SCHEMA_VERSION` de `"v6"` a `"v7"`. |
| **MODIFICAR** | `docs/teoria_generador_notas_audio_analyzer.md` | Actualizar la documentación técnica del pipeline de 5 sub-bandas, compresión logarítmica y AGC local acotada. |

---

## 3. Contratos y Criterios de Aceptación

### 3.1 Bloqueo de Entrada en Pausa (`RhythmInputAdapter` + `SafeHud` + `GameSession`)
- `RhythmInputAdapter` sigue aislado en `platform/` (cero dependencias hacia `ui/` o `gameplay/`).
- Nueva API pública en `RhythmInputAdapter`:
  - `func set_input_enabled(p_enabled: bool) -> void`
  - `func is_input_enabled() -> bool`
  - `func can_accept_input() -> bool`
- Cuando `is_input_enabled() == false` o `(dsp_clock != null and dsp_clock.is_paused())`:
  - Ningún `InputEventScreenTouch` ni `InputEventKey` emite `lane_input_pressed`, `lane_input_released` ni `touch_ripple_triggered`.
  - Si existían dedos o teclas retenidas al pausar, `set_input_enabled(false)` ejecuta `reset_input_state()` de forma limpia para evitar carriles atascados.
- Durante la cuenta regresiva `3-2-1` tras pulsar "REANUDAR", la entrada permanece bloqueada hasta que `_on_resume_countdown_finished()` llama a `dsp_clock.resume()` y `input_adapter.set_input_enabled(true)`.

### 3.2 Detección de Notas en Intros Suaves y Solo Piano
- **Compuerta de silencio offline:**
  - `OFFLINE_SILENCE_ABS_RMS = 0.0025` (`~ -52 dB` en señal normalizada `-1..1`).
  - `OFFLINE_SILENCE_REL_RMS = 0.008` (`~ -42 dB` respecto al pico RMS de la pista).
  - Un archivo de silencio puro o ruido de fondo `-58 dB` genera **0 notas** incluso en `HARD`.
- **Flujo espectral logarítmico en 5 sub-bandas:**
  - Cortes IIR: `200 Hz`, `620 Hz`, `2200 Hz`, `5000 Hz`.
  - Compresión logarítmica: `L = ln(1 + 28 * E) / ln(29)`.
  - Captura de ataques percusivos y de martillo/cuerda suave: `max(0, L[i] - L[i-1]) + 0.30 * max(0, L[i] - L[i-2])`.
  - Pesos equilibrados: `[1.25, 1.15, 1.15, 1.10, 0.95]`.
- **AGC local acotada (ventana deslizante `±2.0 s`, O(N) con deque monótona):**
  - Piso de denominador `0.24 * global_max` para impedir amplificar ruido de fondo.
  - Mezcla híbrida: `onset[i] = lerp(global_norm, local_norm, 0.55)`.
- **Verificación cuantitativa:**
  1. En la pista sintética de intro suave (-22 dB, 20 s) + clímax fuerte (-3 dB, 16 s): `sil_pre == 0`, `sil_post == 0`, e `intro(20s)` detecta notas musicales consistentes en `EASY`, `NORMAL` y `HARD` (antes: `0` en las tres dificultades).
  2. En pista sintética de solo piano con pedal de sostén y dinámica `pp -> ff -> mp`: detecta notas de manera consistente tanto en `pp` como en `ff`, manteniendo BPM exacto y 0 violaciones ergonómicas de 2 pulgares.
  3. En las 6 pistas integradas (`assets/songs/*.ogg`): mantiene BPM preciso, densidades jugables y tiempo de análisis rápido.
  4. `ChartCacheRepository.CACHE_SCHEMA_VERSION == "v7"`.
