# Spec 26 — Fase 3: Separación Visual de VFX de Gameplay y Mejora Física de `Fractura`

## 1. Propósito y Diagnóstico
En dispositivos móviles verticales (`1080×1920`), la yema del pulgar cubre `~160–220 px` alrededor de la línea de juicio mientras los ojos del jugador apuntan hacia arriba (carriles y combo). Varios efectos anteriores compartían el mismo radio pequeño, color cian difuso y zona de impacto, haciéndose indistinguibles en móvil.

**Solución por territorio visual y silueta distintiva (0 alocaciones por frame, 100 % procedural):**
1. **Efecto Táctil (`TouchEffectRenderer`) → Escapar del radio del pulgar:**
   - **`Onda`:** subir el radio final de `78 px` a **`148 px`** (`WAVE_END_RADIUS_PX = 148.0`) y renderizar **doble onda concéntrica desfasada** (anillo exterior rápido y nítido en blanco-hielo / azul eléctrico + segundo anillo más fino detrás tras `t > 0.14`).
   - **`Figura Musical`:** subir `NOTE_FLOAT_RISE_PX` de `58 px` a **`108 px`** para que flote claramente por encima del pulgar.
2. **Efecto de Acierto (`ReactiveBackground`) → Vivir hacia arriba con contraste y silueta definida:**
   - Ajustar `LANE_FLASH_DECAY_PER_SEC` de `5.5` a **`4.6`** (`~0.22 s`) para lectura clara sin ensuciar streams rápidos.
   - Registrar el grado de juicio por carril (`_lane_flash_grades`) en `_on_note_judged()` para diferenciar visualmente `PERFECT` (turquesa-blanco luminoso), `GREAT` (cian eléctrico) y `GOOD` (azul suave).
   - **`Clásico`:** añadir una **base horizontal nítida en el receptor** (usando `_hit_beam_vertical_texture`, 0 primitivas de línea) + columna ascendente más contrastada visible en la línea de visión superior.
   - **`Estrella`:** afilar drásticamente los 4 brazos diagonales en `X` mediante puntas cónicas (`p_tip_half_width_ratio`), núcleo brillante compacto y brazos superiores más largos (`2.85 × lane_w`) para sobresalir claramente por encima del pulgar como *starburst* nítido.
3. **Efecto de Desvanecimiento / Impacto (`LaneField`) → Transformación inconfundible de la nota:**
   - **`Zoom + Fade`:** aumentar escala de `1.0 → 1.35` a **`1.0 → 1.90`** en `0.24 s`, con leve elevación (`~18 px`), cambiando a un **marco/contorno luminoso hueco** cuyo relleno interno se vacía en los primeros **`0.06 s`** para emerger alrededor del pulgar sin tapar notas entrantes.
   - **`Fractura`:** caída rápida con peso real (`vy` inicial `480..820 px/s`, `FRACTURE_GRAVITY_PX_PER_SEC2 = 3000.0 px/s²`, chasquido lateral y rotación ágil, vida `0.52 s`), manteniendo opacidad alta (`~0.92..0.82`) durante la caída y desvaneciéndose **solo en el último ~22 % cerca del borde inferior** (`size.y`), reciclándose al salir por abajo.

---

## 2. Archivos Modificados

| Archivo | Cambios |
| :--- | :--- |
| `vfx/touch_effect_renderer.gd` | `WAVE_END_RADIUS_PX = 148.0`, `WAVE_DURATION_SEC = 0.36`, doble anillo concéntrico desfasado en blanco-hielo/azul eléctrico; `NOTE_FLOAT_RISE_PX = 108.0`. |
| `vfx/reactive_background.gd` | `LANE_FLASH_DECAY_PER_SEC = 4.6`, `_lane_flash_grades` por carril, base horizontal en receptor + contraste por grado en `Clásico`, brazos cónicos afilados y alargados hacia arriba en `Estrella` (0 primitivas de línea). |
| `gameplay/lane_field.gd` | `ZOOM_FADE_MAX_SCALE = 1.90`, `ZOOM_FADE_DURATION_SEC = 0.24`, marco hueco expansivo con vaciado en `0.06 s` y elevación `18 px`; `Fractura` con `vy = 480..820`, gravedad `3000.0`, duración `0.52 s`, desvanecimiento ligado al borde inferior y culling fuera de pantalla. |

### Exclusiones
- **NO** se edita ningún `.tscn`.
- **NO** se modifica `vfx/reactive_backdrop.gdshader`.
- **NO** se alteran `Corona`, `Doble Rombo` ni `FireWork`.
- **0 alocaciones por frame** en todos los pools y buffers de dibujo.

---

## 3. Criterios de Aceptación Verificables
1. **Táctil (`Onda` y `Figura Musical`):** `WAVE_END_RADIUS_PX >= 135.0` (`148.0`), `NOTE_FLOAT_RISE_PX >= 100.0` (`108.0`), y la segunda onda concéntrica se activa de forma desfasada (`t > 0.14`) con tinte azul eléctrico/blanco-hielo (`b > r`).
2. **Acierto (`Clásico` y `Estrella`):** `ReactiveBackground` distingue colores por grado (`PERFECT` vs `GREAT` vs `GOOD`), `Estrella` usa brazos cónicos delgados (`outer_hw <= 0.32 * lane_w`) con longitud superior `>= 2.6 * lane_w` y sigue sin usar `draw_line`/`draw_polyline`/`draw_arc`.
3. **Desvanecimiento (`Zoom + Fade`):** `compute_zoom_fade_scale(1.0) == 1.90`, el relleno se vacía a `0.0` después de `0.06 s` y el marco sube hacia `-Y` (`~18 px`).
4. **Desvanecimiento (`Fractura`):** velocidad inicial `>= 480 px/s`, gravedad `3000.0 px/s²`, en un viewport `1080×1920` los fragmentos recorren `> 350 px` hacia abajo llegando cerca del borde inferior, mantienen opacidad `>= 0.78` a mitad de caída (`y_norm = 0.50`) y decaen a `< 0.15` en el último 5 % del borde inferior (`y_norm = 0.96`).
5. **Estrés y compilación:** 40 impactos consecutivos sin errores ni fugas de pool, y todos los scripts cargan limpiamente en Godot 4.7.2 headless.
