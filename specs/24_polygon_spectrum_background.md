# Spec 24 — Fondo Reactivo `"Espectro"` (Espectro Simétrico Neón)

## 1. Nombre y Objetivo
- **Nombre:** Nuevo estilo de fondo reactivo **`"Espectro"`** (ID interno persistido `polygon` para compatibilidad hacia atrás con `user_settings.cfg`; acepta alias `"espectro"`, `"poligono"`, `"polígono"`).
- **Objetivo:** Añadir un quinto estilo de fondo seleccionable en Ajustes que renderice el espectro de frecuencias de la canción como una **curva/polígono continuo tipo histograma suavizado**, **simétrico desde el eje horizontal central** (graves al centro, medios y agudos hacia ambos bordes), con coloreado neón controlado que respete la legibilidad de las notas, intensificación de brillo y blur multicapa en Drops, adaptación fluida a relaciones de aspecto `9:16` y `16:9`, integración nativa con la compuerta de silencio de Spec 23 y **0 alocaciones por frame**.

---

## 2. Alcance Exacto y Exclusiones

### Archivos Inspeccionados
- `AGENTS.md`
- `specs/23_silence_gate_no_ghost_beats.md`
- `core/audio/audio_analyzer.gd`
- `vfx/reactive_background_config.gd`
- `vfx/reactive_background.gd`
- `gameplay/game_session.gd`
- `ui/main_menu.gd`

### Archivos Creados / Modificados
| Acción | Archivo | Propósito |
| :--- | :--- | :--- |
| **CREAR** | `specs/24_polygon_spectrum_background.md` | Contrato SDD del espectro multibanda aditivo, curva simétrica, reglas de estética/legibilidad, responsividad `9:16`/`16:9` y pruebas. |
| **MODIFICAR** | `core/audio/audio_analyzer.gd` | Añadir señal aditiva y bajo demanda `spectrum_bands_updated(bands: PackedFloat32Array)` de `16` bandas logarítmicas (`32 Hz .. 12800 Hz`) con compensación perceptual y buffer preasignado. Activa solo cuando `multi_band_enabled == true`. |
| **MODIFICAR** | `vfx/reactive_background_config.gd` | Registrar `STYLE_POLYGON = "polygon"` en `SUPPORTED_STYLES`, `sanitize_style()` (aceptando `"polygon"`, `"poligono"`, `"polígono"`, `"espectro"`) y `style_to_label()` (`"Espectro"`). |
| **MODIFICAR** | `vfx/reactive_background.gd` | Implementar estado, envolvente temporal por banda, suavizado espacial + spline Catmull-Rom simétrico desde el centro, renderizado de polígono relleno + eco + blur neón multicapa en Drop, activación automática de `multi_band_enabled` y soporte completo de `EFECTO DE ACIERTO` encima. |
| **MODIFICAR** | `ui/main_menu.gd` | Añadir el botón `"Espectro"` en `ESTILO DE FONDO` dentro de Ajustes (`bg_style_rows`) manteniendo layout compacto y `MOUSE_FILTER_PASS`. |

### Exclusiones Explícitas
- **NO** se edita ningún archivo `.tscn`.
- **NO** se modifica la firma ni el comportamiento de `AudioAnalyzer.spectrum_updated(bass, mid, high, total)`.
- **NO** se altera la calibración visual ni el costo de CPU de `Clásico`, `Nebulosa`, `Aurora` ni `Eclipse` (`multi_band_enabled` permanece `false` cuando otro fondo está activo).
- **NO** se modifica `vfx/reactive_backdrop.gdshader`.

---

## 3. Contrato de Espectro Multibanda Bajo Demanda (`AudioAnalyzer`)
- **Constantes:**
  - `MULTI_BAND_COUNT: int = 16`
  - `MULTI_BAND_MIN_HZ: float = 32.0`
  - `MULTI_BAND_MAX_HZ: float = 12800.0`
- **Bandas logarítmicas:** bordes precalculados una sola vez como progresión geométrica $f_k = f_{\min} \cdot (f_{\max}/f_{\min})^{k / 16}$ para $k \in [0..16]$.
- **Compensación perceptual:** lectura `MAGNITUDE_AVERAGE` por banda logarítmica con ganancia suave creciente desde graves (`~0.88`) hacia agudos (`~1.24`) y curva `pow(v, 1.05)` para evitar que mezclas densas (EDM/Dubstep con *supersaws* y *leads* constantes) saturen todas las bandas al `1.0`.
- **Integración con compuerta de silencio:** si `not is_audio_present()`, el buffer emitido contiene `0.0` en todas las bandas.
- **API pública:**
  - `signal spectrum_bands_updated(bands: PackedFloat32Array)`
  - `@export var multi_band_enabled: bool = false`
  - `func set_multi_band_enabled(p_enabled: bool) -> void`
  - `func is_multi_band_enabled() -> bool`
  - `func get_multi_band_edges_hz() -> PackedFloat32Array`

---

## 4. Diseño Visual, Estética y Responsividad (`ReactiveBackground`)

### 4.1 Simetría desde el Centro y Responsividad (`9:16` ↔ `16:9`)
- **Mapeo simétrico:**
  - Las `16` bandas (`0..15`, graves → agudos) se reflejan horizontalmente desde `x = width * 0.5`:
    - Banda `0` (sub-graves) en el centro (`x = 0.5 * w`).
    - Bandas `1..15` hacia la derecha (`0.5 * w .. w`) y reflejadas exactamente hacia la izquierda (`0.5 * w .. 0.0`).
  - Se aplica un **realce musical adaptativo anti-meseta** (`density_factor = smoothstep(0.48, 0.82, mean_band)` + contraste relativo a la media + techo suave `tanh` sobre `0.76`) que eleva picos, valles y faldas en pistas dinámicas y preserva el relieve vivo en pistas EDM densas sin aplastarse en una meseta (convergiendo exactamente a `0.0` en silencio), **2 pasadas de suavizado Gaussiano simétrico de 5 puntos** (`[0.10, 0.22, 0.36, 0.22, 0.10]`) sobre el perfil espejado de `31` puntos y una atenuación suave (`smoothstep` a `0.62`) sobre las últimas `3` bandas exteriores.
  - Los `31` puntos de control simétricos se interpolan mediante **Catmull-Rom** (`4` subdivisiones por tramo → `121` puntos finales en buffers preasignados, 0 alocaciones por frame).
- **Adaptación a relación de aspecto (`_aspect_ratio = w / h`):**
  - `aspect_t = clampf((_aspect_ratio - 0.5625) / (1.7778 - 0.5625), 0.0, 1.0)`
  - Altura máxima de pico relativa al alto actual del viewport: `lerpf(0.48, 0.54, aspect_t) * h`, anclada en el borde inferior (`y = h`) para enmarcar la zona baja/media con valles y faldas elevados sin invadir la zona superior de lectura de notas.
  - Radios de blur escalados proporcionalmente a `scale_unit = clampf(minf(w, h) / 1080.0, 0.55, 1.35)` para verse igual de equilibrado en `1080×1920` (móvil 9:16) y `1920×1080` (PC 16:9 fullscreen).

### 4.2 Protección de Estética y Legibilidad (Anti-Jitter y Anti-Bleach-Out)
- **Envolvente temporal asimétrica por banda:** ataque fluido (`13.5/s`) y caída suave (`4.4/s`, `7.8/s` en silencio) para eliminar temblor y dientes de sierra de la FFT cruda.
- **Paleta neón controlada (`POLYGON_MAX_RGB_CHANNEL = 0.92`):**
  - Centro (graves): cian-turquesa neón (`Color(0.14, 0.88, 0.92, 1.0)`).
  - Flancos medios: azul eléctrico (`Color(0.24, 0.54, 0.92, 1.0)`).
  - Extremos (agudos): violeta neón (`Color(0.60, 0.24, 0.92, 1.0)`).
  - En **Drop** y beats, la luminosidad y saturación se elevan de forma uniforme en **todo el cuerpo** con canales capados `<= 0.92` (sin saturar a blanco puro).
- **Capas de renderizado (sin contorno de línea — cuerpo uniforme + blur atmosférico continuo):**
  1. Gradiente vertical oscuro base (`POLYGON_BASE_TOP_COLOR` → `POLYGON_BASE_BOTTOM_COLOR`).
  2. Velo atmosférico difuso detrás del espectro (se intensifica en beats y +25 % en Drops, alpha `<= 0.225`).
  3. Halo de blur atmosférico amplio proyectado suavemente hacia arriba desde toda la silueta mediante `GradientTexture2D` (`_polygon_blur_up_texture`), expandiéndose con beats y Drops (`<= 0.225`).
  4. Halo difuminado de transición continua pegado a la cresta (`0` líneas/trazos de contorno, `<= 0.425` en Drop).
  5. Cuerpo uniforme luminoso (`_polygon_body_texture`, `alpha <= 0.46` en Drop) desde la curva hasta el borde inferior, cuya intensidad y color reaccionan por completo a beats y Drops.
  6. `_draw_global_note_hit_flashes(bounds)` para compatibilidad total con los efectos de acierto (`Clásico`, `Estrella`, `Corona`).

### 4.3 Integración con Compuerta de Silencio (Spec 23)
- En silencio (`not _audio_audible`), las 16 bandas suavizadas decaen limpiamente a `0.0`, `_polygon_drop_boost` decae a `0.0` y los beats fantasma son ignorados (`_polygon_pulse_count` no aumenta).

---

## 5. Criterios de Aceptación Verificables
1. **Persistencia y sanitización:** `ReactiveBackgroundConfig` acepta `"polygon"`, `"poligono"`, `"polígono"` y `"espectro"`, lo guarda y carga correctamente en `user_settings.cfg` y devuelve etiqueta `"Espectro"`.
2. **Multibanda bajo demanda:** `AudioAnalyzer.is_multi_band_enabled()` es `true` solo cuando el estilo activo es `polygon`, y `false` al cambiar a `classic`, `nebula`, `aurora` o `eclipse`. Las `16` bandas logarítmicas cubren estrictamente `32 Hz .. 12800 Hz` en orden creciente.
3. **Simetría exacta y responsividad:** Tanto en `1080×1920` (`9:16`) como en `1920×1080` (`16:9`), los puntos de la curva generados en `_polygon_curve_pts` son horizontalmente simétricos respecto a `width * 0.5` (`abs(y[i] - y[N - 1 - i]) < 0.01`), respetan la cota de altura máxima (`y >= h * (1.0 - max_height_ratio)`) y mantienen RGB `<= 0.92`.
4. **Efecto Drop:** Al activar un Drop audible, aumentan el brillo/glow (`get_polygon_glow_intensity()` hasta `1.25`) y el multiplicador de blur (`get_polygon_blur_multiplier()`), manteniendo `fill_alpha <= 0.46` y RGB `<= 0.92`.
5. **Silencio limpio:** En silencio sostenido, todas las bandas suavizadas convergen a `0.0`, el drop boost converge a `0.0` y los beats de `DSPClock` no disparan pulsos en `"Espectro"`.
6. **UI de Ajustes:** `MainMenu` crea el botón `BackgroundStyle_polygon` con etiqueta `"Espectro"` y al seleccionarlo aplica el estilo en vivo y lo persiste.
