# Teoría del Analizador de Audio y Generador de Notas (`AudioAnalyzer` + `AutoChartGenerator`)

Este documento explica el fundamento teórico de procesamiento digital de señales (**DSP**) y recuperación de información musical (**MIR**) detrás del generador automático de notas de **FeelYourBeats (FyB)**.

El pipeline está dividido en dos capas estrictamente desacopladas:

1. **Extracción de características de audio (`AudioAnalyzer`)** — [`core/audio/audio_analyzer.gd`](../core/audio/audio_analyzer.gd): transforma la onda sonora cruda en curvas de energía por bandas, envolvente de ataques (*onsets*), tempo estimado (BPM) y fase del pulso.
2. **Traducción musical y ergonómica (`AutoChartGenerator`)** — [`core/chart/auto_chart_generator.gd`](../core/chart/auto_chart_generator.gd): convierte esas señales en notas jugables (`Tap`, `Hold`, `Double Tap`) alineadas al ritmo y adaptadas físicamente a 2 pulgares.

---

## Flujo General del Pipeline

```mermaid
flowchart TD
    A["Audio (.wav / .ogg / .mp3)"] --> B["Ventaneo temporal 20 ms + Mezcla Mono"]
    B --> C["Banco de Filtros IIR (Bass / Mid / High) + RMS Normalizado"]
    C --> D["Flujo de Ataque Rectificado (onset_frames)"]
    C --> E["Segmentación RMS en Bloques de 8 Beats"]
    D --> F["Autocorrelación Armónica + Rayleigh en Ventanas -> BPM"]
    D --> G["Kernel Gaussiano Circular -> Fase del Beat (phi)"]
    E --> H["IntensityBlocks (Tiers 0..3)"]
    D --> I["Peak Picking Local + Parábola Sub-Frame"]
    F --> J["Cuantización Elástica en Fase + Supresión de Pre-Transientes"]
    G --> J
    H --> I
    I --> J
    J --> K["Mapeo Espectral a 4 Carriles + Holds (RMS) + Doubles (Percentil)"]
    K --> L["Sanitización Ergonómica a 2 Pulgares + ChartData.validate()"]
    L --> M["Chart Jugable (ChartData)"]
```

---

## Parte 1: Teoría del `AudioAnalyzer` (De onda sonora a rasgos musicales)

> **Nota arquitectónica:** `AudioAnalyzer` opera en dos modos independientes:
> - **Monitoreo en vivo (FFT):** mediante `AudioEffectSpectrumAnalyzer` en el bus de audio, utilizado únicamente para VFX reactivos durante la partida.
> - **Análisis offline (descrito aquí):** procesa la pista completa antes de jugar para construir el chart de forma determinista.

### 1.1 Ventaneo temporal (*Framing*) y reducción a mono
El audio —decodificado directamente desde PCM en `.wav` o mediante `AudioStreamPlayback.mix_audio()` en `.ogg`/`.mp3`— se mezcla a mono promediando los canales estéreo:

$$x[n] = \frac{L[n] + R[n]}{2}$$

La señal se divide en ventanas consecutivas de paso fijo **`hop_sec = 0.02 s` (20 ms, equivalente a 50 cuadros por segundo)**. Cada cuadro resume la energía instantánea de ese intervalo.

---

### 1.2 Separación multibanda con filtros IIR de 1.er orden (sin FFT)
En lugar de calcular una FFT costosa en cada ventana offline, el analizador utiliza cuatro **filtros paso-bajos recursivos de primer orden** (equivalente discreto de un filtro RC analógico o media móvil exponencial):

$$y[n] = y[n-1] + \alpha \cdot \big(x[n] - y[n-1]\big), \qquad \alpha = \frac{2\pi f_c}{2\pi f_c + f_s}$$

Con frecuencias de corte por defecto $f_0 = 200\text{ Hz}$, $f_1 = 620\text{ Hz}$, $f_2 = 2200\text{ Hz}$ y $f_3 = 5000\text{ Hz}$, se mantienen las 3 bandas clásicas (`bass`, `mid`, `high`) para el mapeo ergonómico a carriles y, adicionalmente, se extraen **5 sub-bandas espectrales** para la detección de ataques:

| Sub-banda | Rango aproximado | Contenido musical típico |
| :--- | :--- | :--- |
| **0 · Graves (`Bass`)** | `20 – 200 Hz` | Bombos (*kick*), sub-bajos |
| **1 · Medios-Graves (`Mid-Lo`)** | `200 – 620 Hz` | Mano izquierda de piano, cuerpo de guitarra y caja |
| **2 · Medios-Altos (`Mid-Hi`)** | `620 – 2200 Hz` | Melodía de piano, guitarra limpia, voces |
| **3 · Presencia (`High-Lo`)** | `2200 – 5000 Hz` | Ataque de martillo de piano, púa de guitarra, chasquido de caja |
| **4 · Brillo (`High-Hi`)** | `> 5000 Hz` | Hi-hats, platillos, aire |

En cada ventana de 20 ms se calcula el valor **RMS (*Root Mean Square*)** de la señal total y de cada banda:

$$\text{RMS}[i] = \sqrt{\frac{1}{M}\sum_{n=0}^{M-1} s[n]^2}$$

Antes de normalizar se evalúa una **compuerta de piso de silencio** (`OFFLINE_SILENCE_ABS_RMS = 0.0025` $\approx -52\text{ dB}$ y `OFFLINE_SILENCE_REL_RMS = 0.008` $\approx -42\text{ dB}$ respecto al pico global) para garantizar `0` notas fantasma en silencios reales o ruido de fondo.

---

### 1.3 Detección de ataques (*Log-Compressed Onset Strength* + AGC Local Acotada)
En un juego de ritmo las notas deben coincidir con el **inicio de un golpe nuevo** (*transiente* o *onset*), tanto en clímax fuertes como en intros suaves de gran rango dinámico o piezas de solo piano con pedal de sostén.

1. **Compresión logarítmica perceptual (Ley de Weber-Fechner):** cada sub-banda normalizada $E_b[i] \in [0, 1]$ se comprime antes de derivar ($\gamma = 28.0$):
   $$L_b[i] = \frac{\ln(1 + \gamma\,E_b[i])}{\ln(1 + \gamma)}$$
   Así, un arpegio suave a $-22\text{ dB}$ conserva un salto perceptual claro mientras el piso de ruido permanece próximo a cero.
2. **Flujo positivo de 1 y 2 frames:** para capturar tanto golpes percusivos instantáneos como ataques ligeramente más graduales (martillo de piano, guitarra limpia):
   $$d_b[i] = \max(0,\,L_b[i] - L_b[i-1]) + 0.30\,\max(0,\,L_b[i] - L_b[i-2])$$
   $$O_{\text{raw}}[i] = 1.25\,d_0 + 1.15\,d_1 + 1.15\,d_2 + 1.10\,d_3 + 0.95\,d_4$$
   Los frames por debajo del piso de silencio fijan $O_{\text{raw}}[i] = 0$.
3. **Normalización híbrida global + AGC local acotada ($\pm 2.0\text{ s}$, $O(N)$ con *deque* monótona):**
   $$O[i] = \text{lerp}\!\left(\frac{O_{\text{raw}}[i]}{O_{\max,\text{global}}},\;\frac{O_{\text{raw}}[i]}{\max(0.22\,O_{\max,\text{global}},\;O_{\max,\text{local}}[i])},\;0.55\right)$$
   Esto rescata pasajes suaves prolongados (p. ej. intros de 1 minuto) sin amplificar silencios ni desbalancear Drops fuertes.

---

### 1.4 Estimación del Tempo (BPM) en dos fases
Un error de apenas `2 BPM` acumula varios segundos de deriva en una canción de 3 minutos. Para evitarlo, `AudioAnalyzer` estima el BPM en dos etapas complementarias:

#### Fase A: Autocorrelación con suma armónica y *prior* perceptual
1. **Suavizado 3-tap:** se filtra `onset_frames` con el kernel `[0.25, 0.50, 0.25]` para impedir que ataques muy estrechos caigan entre bins enteros de `20 ms`.
2. **Autocorrelación:** se evalúa la autosimilitud de la curva de ataques para todos los desfases (*lags*) $\tau$ correspondientes al rango `72–185 BPM`:
   $$R[\tau] = \frac{1}{N-\tau}\sum_{i=0}^{N-\tau-1} \tilde{O}[i]\cdot \tilde{O}[i+\tau]$$
3. **Refuerzo armónico y *prior* gaussiano:** para prevenir errores de octava rítmica (elegir la mitad o el doble del tempo real), cada BPM candidato combina su desfase fundamental con sus múltiplos $2\times$ y $3\times$ (muestreados con interpolación lineal) y se pondera con una campana perceptual centrada en `126 BPM` ($\sigma = 42$):
   $$S(\text{bpm}) = \Big(R(\tau_1) + 0.40\,R(2\tau_1) + 0.20\,R(3\tau_1)\Big) \cdot \left(0.86 + 0.14\,\exp\!\left(-\frac{(\text{bpm} - 126)^2}{2 \cdot 42^2}\right)\right)$$

#### Fase B: Refinamiento de alta precisión por Estadística Circular (Test de Rayleigh en ventanas)
Para romper la granularidad gruesa de la autocorrelación, se extraen los tiempos continuos de los picos de ataque $t_k$ (con interpolación parabólica) y se refina el BPM en $\pm 3\text{ BPM}$ alrededor del ancla (primero en pasos de `0.2 BPM` y luego de `0.05 BPM`):

- Cada pico $t_k$ se proyecta sobre la circunferencia unitaria con ángulo $\theta_k = \omega t_k = \frac{2\pi}{T} t_k$ (siendo $T = 60/\text{bpm}$).
- Se calcula el módulo de la suma vectorial ponderada para el pulso fundamental ($m=1$, peso `1.0`), corcheas ($m=2$, peso `0.85`) y semicorcheas ($m=4$, peso `0.35`):
  $$M_m = \sqrt{\left(\sum_k w_k \cos(m\theta_k)\right)^2 + \left(\sum_k w_k \sin(m\theta_k)\right)^2}$$
- **Intuición física:** si el periodo candidato $T$ coincide exactamente con el pulso real, todos los picos apuntan en la misma dirección en el círculo y sus vectores se **suman constructivamente**; si hay desfase de tempo, los ángulos giran y los vectores se **cancelan entre sí**.
- La evaluación se realiza en bloques de `20 s` (`RAYLEIGH_CHUNK_SEC`) sumando las magnitudes parciales para tolerar ligeras variaciones humanas de tempo a lo largo de la pista.

---

### 1.5 Detección de la Fase del Beat (`beat_phase_sec`)
El BPM determina la separación entre pulsos ($T_{\text{beat}} = 60/\text{BPM}$), pero no cuándo ocurre el primer pulso (que suele desplazarse por silencios iniciales o *padding* de codificadores `.mp3`/`.ogg`).

`estimate_beat_phase_sec()` recorre fases candidatas $\phi \in [0, T_{\text{beat}})$ (barrido grueso cada `5 ms` y fino cada `1 ms`) puntuando qué tan cerca caen los picos reales de los beats ($\phi + k T_{\text{beat}}$, peso `1.0`, tolerancia `75 ms`) y de los contratiempos ($\phi + (k+0.5)T_{\text{beat}}$, peso `0.30`, tolerancia `55 ms`) mediante un **kernel gaussiano** ($\sigma = 22\text{ ms}$):

$$\text{Score}(\phi) = \sum_k w_k \exp\!\left(-\frac{d(t_k, \phi)^2}{2\sigma^2}\right)$$

---

## Parte 2: Teoría del `AutoChartGenerator` (De rasgos musicales a notas)

Con el diccionario de análisis generado, [`AutoChartGenerator`](../core/chart/auto_chart_generator.gd) construye un [`ChartData`](../core/chart/chart_data.gd) válido siguiendo cinco etapas.

### 2.1 Segmentación musical por Intensidad (`IntensityBlock`)
Antes de elegir notas, la canción se divide en bloques de **8 beats** (mínimo `1.5 s`) y se calcula el RMS promedio de cada bloque.

Para adaptarse tanto a canciones muy comprimidas como a canciones con gran rango dinámico, la energía de clasificación mezcla la energía absoluta con la **energía relativa** de la pista (`lerp` al `72 %` entre `min_e` y `max_e`), asignando a cada bloque un nivel (`tier`):

- **Tier 0 (`< 0.26`):** Calma / intro / puente suave.
- **Tier 1 (`0.26 – 0.52`):** Verso / pulso estable.
- **Tier 2 (`0.52 – 0.76`):** Coro / clímax.
- **Tier 3 (`>= 0.76`):** Drop / máxima energía.

---

### 2.2 Detección de picos (*Peak Picking*), interpolación sub-frame y cuantización elástica
En `_pick_quantized_peaks()` cada candidato atraviesa cuatro filtros:

1. **Umbral adaptativo local:** un frame `i` solo entra si es máximo local ($o_i \ge o_{i-1}$ y $o_i \ge o_{i+1}$) y supera el promedio móvil de su vecindario ($\pm 12$ frames = $\pm 240\text{ ms}$):
   $$o_i \ge \bar{o}_{\text{local}} \cdot W_{\text{tier}} + \text{sesgo}(\text{dificultad}, \text{tier})$$
   En `EASY` y secciones calmadas el umbral es exigente; en `HARD` y Drops se vuelve más sensible.

2. **Interpolación parabólica sub-frame:** ajusta una parábola a los 3 puntos $(o_{i-1}, o_i, o_{i+1})$ para encontrar el vértice continuo con precisión mejor que el *hop* de `20 ms`, aplicando además una compensación fija de adelanto (`2 ms`):
   $$\delta = \text{clamp}\!\left(\frac{0.5\,(o_{i-1} - o_{i+1})}{o_{i-1} - 2o_i + o_{i+1}},\ -0.5,\ 0.5\right)$$
   $$t_{\text{raw}} = \max\!\big(0.0,\ (i + \delta)\cdot\text{hop} - 0.002\big)$$

3. **Cuantización elástica en fase:** se proyecta $t_{\text{raw}}$ sobre la rejilla alineada a la fase $\phi$:
   $$t_{\text{grid}} = \phi + \text{round}\!\left(\frac{t_{\text{raw}} - \phi}{g}\right)\cdot g$$
   donde el paso de rejilla $g$ depende de dificultad y tier (`1.0 beat` en `EASY`, `0.5 beat` en `NORMAL`, `0.25 beat` en Drops de `HARD`).
   - Si $|t_{\text{raw}} - t_{\text{grid}}| \le \min(0.42g,\ 45\text{ ms})$, se ajusta limpiamente a $t_{\text{grid}}$.
   - Si excede esa tolerancia (tresillos reales, síncopas o *rubato*), **se conserva $t_{\text{raw}}$** para no desfasar jamás la nota respecto al sonido real.

4. **Supresión de pre-transientes (pico dominante):** si aparece un pico dentro del `min_gap` respecto al último aceptado pero su fuerza supera al anterior en más de un `8 %` (`strength > prev_strength * 1.08`), **reemplaza** al candidato débil anterior en lugar de descartarse. Esto impide que un pre-golpe suave bloquee al bombo principal que llega milisegundos después.

---

### 2.3 Mapeo espectral a carriles y Ergonomía a 2 Pulgares
Los 4 carriles se agrupan en dos zonas físicas:
- **Pulgar Izquierdo (`THUMB_LEFT = 0`):** carriles `0` y `1`.
- **Pulgar Derecho (`THUMB_RIGHT = 1`):** carriles `2` y `3`.

#### Selección musical de carril
- **Graves dominantes** ($\text{bass} \ge 1.12 \times \text{mid/high}$) → prefieren **pulgar izquierdo** (carril `0` si el bajo domina sobre medios).
- **Agudos dominantes** ($\text{high} \ge 1.12 \times \text{mid/bass}$) → prefieren **pulgar derecho** (carril `3` si los agudos dominan).
- **Medios equilibrados** → prefieren carriles interiores (`1` y `2`) y alternan de pulgar para mantener fluidez natural.

#### Separación mínima por dificultad (regla anti-trinos)

| Parámetro ergonómico | `EASY` | `NORMAL` | `HARD` |
| :--- | :---: | :---: | :---: |
| Rejilla rítmica (`grid_step`) | `1.0 × beat` | `0.5 × beat` | `0.25 × beat` (Drops) / `0.5 × beat` (calma) |
| Gap mínimo del mismo pulgar | `0.32 s` | `0.21 s` | `0.15 s` |
| Penalización por cambio de carril vecino (`0↔1`, `2↔3`) | `+0.04 s` | `+0.03 s` | `+0.025 s` |
| Margen de liberación tras `Hold` ($M_{\text{rel}}$) | `0.16 s` | `0.14 s` | `0.12 s` |
| Duración de `Hold` (mín / máx) | `0.45 s / 1.45 s` | `0.45 s / 1.75 s` | `0.45 s / 1.50 s` |

Cuando dos eventos musicales llegan más rápido que el límite del mismo pulgar, el generador **fuerza la alternancia Izquierda ↔ Derecha**.

---

### 2.4 Generación de `Double Tap`, `Hold` y Modo Combinado
- **Acordes (`Double Tap`):** en lugar de un umbral fijo, se calcula un **percentil adaptativo** sobre la distribución de fuerzas de la canción (`78 %` en `EASY`, `60 %` en `NORMAL`, `42 %` en `HARD`). Si un golpe supera el umbral y el *cooldown*, se emiten estrictamente **1 nota en pulgar izquierdo + 1 nota en pulgar derecho** (nunca `0+1` ni `2+3`).
- **Notas sostenidas (`Hold`):** desde el frame del ataque, se escanea hacia adelante mientras el RMS se mantenga por encima de un umbral de sostén (`sustain_threshold`). Si alcanza al menos `0.45 s` (`MIN_HOLD_DURATION_SEC`), la duración se cuantiza a la rejilla y se limita por el máximo ergonómico y por la siguiente nota del mismo pulgar menos $M_{\text{rel}}$.
- **Modo combinado (`HOLD_AND_DOUBLE_TAP`):** usa un balanceador por déficit que regula las proporciones objetivo (~`30 %` Holds, ~`29 %` Double Taps y `>= 35 %` Single Taps), tolera microcaídas de RMS de hasta 2 frames durante un sostén (`COMBINED_HOLD_DIP_TOLERANCE_FRAMES`), y permite `Single Taps` ergonómicos con el pulgar libre mientras el otro sostiene un `Hold`.

---

### 2.5 Sanitización determinista y validación de invariantes
Como paso final, `_sanitize_two_thumb_ergonomics()` y `ChartData.validate()` ([`core/chart/chart_data.gd`](../core/chart/chart_data.gd)) auditan cronológicamente todo el chart para garantizar:

1. **Cero colisiones intra-pulgar durante un `Hold`:** mientras un pulgar sostiene un `Hold` (más su margen $M_{\text{rel}}$), ninguna otra nota puede caer en ese pulgar (si ocurre, se reubica al pulgar libre, se recorta el `Hold` o se descarta el conflicto).
2. **Máximo 2 dedos simultáneos** en cualquier instante (sumando `Hold` activos + margen de liberación + nuevas pulsaciones).
3. **Orden cronológico estricto** y cero solapamientos en un mismo carril.
