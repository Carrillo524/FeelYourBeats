# Spec 26 — Fase 3 (Opción A): Separación por Contexto, Impactos Unificados (`6` estilos) y Pulido Integral de VFX

## 1. Arquitectura de Separación por Contexto (Opción A)
Para eliminar definitivamente las colisiones visuales entre efectos en el punto de impacto (p. ej. `Onda` pisando `FireWork` o `Zoom + Fade`), el sistema separa los VFX por **contexto de entrada**:

1. **En Menú y en toques sobre carriles vacíos (sin nota acertada):**
   - Se renderiza el **`EFECTO TÁCTIL (MENÚ)`** (`touch_effect`: `Onda`, `Doble Rombo`, `Figura Musical`) en la posición exacta del toque.
2. **Al acertar una nota (`PERFECT`, `GREAT`, `GOOD`):**
   - El toque crudo de ese mismo frame **se suprime antes de dibujarse** en `LaneField` para no superponerse jamás con el impacto de la nota.
   - Solo conviven **2 capas estrictamente ortogonales**:
     - **Capa 1 — `EFECTO DE ACIERTO` (Carril, `ReactiveBackground`):** `Clásico`, `Estrella`, `Corona` (vive en el eje del carril, con 0 primitivas de línea).
     - **Capa 2 — `EFECTO DE IMPACTO` (Nota, `LaneField`):** **`FireWork`**, **`Zoom + Fade`**, **`Fractura`**, **`Onda`**, **`Doble Rombo`**, **`Figura Musical`** (`6` estilos mutuamente excluyentes en el punto de impacto de la nota).

---

## 2. Pulido Integral de TODOS los Efectos (0 alocaciones por frame)

### 2.1 `EFECTO DE ACIERTO` (`vfx/reactive_background.gd`)
- `LANE_FLASH_DECAY_PER_SEC = 4.6` y seguimiento de grado por carril (`_lane_flash_grades`).
- **`Clásico`:** barra horizontal nítida en el receptor (`_hit_beam_vertical_texture`, 0 líneas) + columna ascendente contrastada diferenciada por grado (`PERFECT` turquesa-blanco, `GREAT` cian eléctrico, `GOOD` azul suave).
- **`Estrella`:** 4 brazos diagonales con la misma composición luminosa difuminada de destello que `Clásico` (mismo color unificado `beam_col`, haces paralelos suaves con `_hit_beam_texture`, núcleo radial difuso y desvanecimiento proporcional a `e`) y tamaño reducido un 20 % (`upper = 2.28 × lane_w`, `lower = 1.28 × lane_w`, `outer_hw = 0.38..0.48`, `core_hw = 0.19..0.24`).
- **`Corona`:** pilares verticales neón confinados al carril `[lane_left, lane_right]` con modulación de intensidad/matiz por grado (`PERFECT` 1.0x luminoso, `GREAT` 0.88x, `GOOD` 0.72x).

### 2.2 `EFECTO DE IMPACTO` (`gameplay/lane_field.gd` + `vfx/touch_effect_renderer.gd`)
1. **`FireWork`:** radio de explosión ampliado para escapar del pulgar (`PERFECT 170 px`, `GREAT 144 px`, `GOOD 118 px`), gotas alargadas más gruesas (`FIREWORK_DROPLET_BASE_RADIUS_PX = 8.0`) y estelas neón más largas (`28..44 px`).
2. **`Zoom + Fade`:** conservado con su comportamiento original sólido (`1.0 → 1.35` en `0.22 s`, relleno luminoso blanqueado + halo exterior que se desvanece suavemente de `1.0 → 0.0`).
3. **`Fractura`:** caída rápida con peso real (`vy = 480..820 px/s`, `g = 3000 px/s²`, rotación `±9.5 rad/s`, vida `0.52 s`), opacidad alta (`0.92 → 0.82`) durante el trayecto, fade rápido solo en el último `22 %` cerca del borde inferior (`size.y`) y reciclaje al salir por abajo.
4. **`Onda`:** doble anillo concéntrico desfasado (`148 px` exterior + `114 px` interior tras `t > 0.14`) en blanco-hielo / azul eléctrico, con tinte sutil por grado al usarse como impacto.
5. **`Doble Rombo`:** radio ampliado para escapar del pulgar en móvil (`rombo trasero 22 → 112 px` CCW contorno nítido; `rombo delantero 14 → 64 px` CW sólido con desvanecimiento fluido, `0.40 s`).
6. **`Figura Musical`:** elevación `108 px`, leve destello radial inicial (`t < 0.25`) y variación sutil de tono neón por figura musical.

---

## 3. Archivos Modificados

| Archivo | Cambio |
| :--- | :--- |
| `vfx/gameplay_effects_config.gd` | Ampliar `SUPPORTED_VANISH_EFFECTS` a 6 estilos (`firework`, `zoom_fade`, `fracture`, `wave`, `double_diamond`, `musical_note`) con sanitización y etiquetas completas, preservando compatibilidad con `user_settings.cfg`. |
| `vfx/touch_effect_renderer.gd` | Pulir `Onda` (doble anillo `148/114 px`), `Doble Rombo` (`112/64 px`, `0.40 s`) y `Figura Musical` (`108 px` + destello inicial + variación sutil de tono). |
| `vfx/reactive_background.gd` | Pulir `Clásico`, `Estrella` y `Corona` con contraste por grado y 0 primitivas de línea. |
| `gameplay/lane_field.gd` | Suprimir el ripple táctil crudo en el mismo frame de un acierto (`PERFECT/GREAT/GOOD`), soportar los 6 estilos de impacto (usando `_rip_style` preasignado para `Onda`/`Doble Rombo`/`Figura Musical`), pulir `FireWork`, `Zoom + Fade` confinado en X y `Fractura` rápida. |
| `ui/main_menu.gd` | Mostrar `EFECTO DE ACIERTO` (3), `EFECTO DE IMPACTO` (2 filas × 3 = 6 botones) y `EFECTO TÁCTIL (MENÚ)` (3) en Ajustes con `MOUSE_FILTER_PASS` y vista previa táctil en menú. |

---

## 4. Criterios de Aceptación Verificables
1. `GameplayEffectsConfig.SUPPORTED_VANISH_EFFECTS` contiene los 6 estilos, los persiste y sanitiza correctamente.
2. En `LaneField`, un toque en carril vacío genera el `touch_effect` configurado, mientras que un toque que acierta una nota **suprime** el ripple táctil crudo y emite **únicamente** el `vanish_effect` elegido (0 colisión `Onda` + `FireWork` o `Onda` + `Zoom + Fade`).
3. `Zoom + Fade` mantiene su comportamiento original (`compute_zoom_fade_scale(1.0) == 1.35`, `ZOOM_FADE_DURATION_SEC == 0.22`, relleno sólido con halo desvaneciente).
4. `FireWork` alcanza `>= 160 px` en `PERFECT` con radio `8.0 px`; `Doble Rombo` alcanza `>= 105 px`; `Onda` alcanza `148 px`; `Figura Musical` sube `108 px`; `Fractura` cae rápido hasta el borde inferior con fade solo en el último 22 %.
5. `Clásico`, `Estrella` y `Corona` diferencian visualmente `PERFECT`/`GREAT`/`GOOD` sin primitivas de línea.
6. `MainMenu` expone los `3 + 6 + 3` botones en Ajustes con `MOUSE_FILTER_PASS` y 0 errores en Godot 4.7.2 headless.
