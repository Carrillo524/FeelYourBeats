# Spec 28 — Plugin Android Nativo `FybAudioDecoder` (`M4A / AAC / OPUS / FLAC`)

## 1. Objetivo
Añadir soporte nativo en **Android** para importar, analizar y reproducir pistas en formatos **`M4A` / `AAC` / `MP4` (audio)**, **`OPUS` (Ogg Opus)** y **`FLAC`** utilizando las APIs integradas del sistema operativo Android (`MediaExtractor`, `MediaCodec`, `MediaMetadataRetriever` y `ContentResolver`) mediante un **Godot Android Plugin v2** ligero (`addons/fyb_audio_decoder/`), sin añadir librerías nativas de terceros ni engordar el APK, y preservando la arquitectura de almacenamiento limpio de la Fase 4.

---

## 2. Arquitectura por Capas (`AGENTS.md`)

1. **Capa Plugin Android Nativo (`addons/fyb_audio_decoder/`):**
   - `FybAudioDecoderPlugin.java` (`org.godotengine.plugin.v2.FybAudioDecoder`):
     - `isSupported() -> boolean`
     - `getSupportedExtensions() -> String` (`"m4a,aac,mp4,opus,flac"`)
     - `takePersistableReadPermission(uriString: String) -> boolean`
     - `extractMetadataTitle(sourcePathOrUri: String) -> String`
     - `decodeToWavFile(sourcePathOrUri: String, destWavPath: String) -> String` (`"OK"` o `"ERROR: ..."`)
   - Soporta tanto rutas locales (`/storage/emulated/0/...`) como URIs SAF (`content://...`).
   - Convierte salida `PCM_16BIT`, `PCM_FLOAT` (Android 12+ Opus/AAC) y `PCM_8BIT` a **WAV PCM 16-bit little-endian** estéreo/mono compatible al 100 % con `AudioStreamWAV`, `DSPClock`, `AudioAnalyzer` y `AutoChartGenerator`.
   - Escritura atómica (`.tmp` → destino final) y guardia de duración máxima (`20 min`) para seguridad de almacenamiento.
2. **Capa Plataforma GDScript (`platform/android_audio_decoder.gd`):**
   - `class_name AndroidAudioDecoder` (capa `platform/`, cero dependencias hacia `ui/` o `gameplay/`).
   - Detecta automáticamente el singleton `Engine.get_singleton("FybAudioDecoder")` en Android (y permite inyección/mock para pruebas headless en PC).
   - Gestiona un **caché LRU temporal acotado** (`user://decoded_audio_cache/`, máximo **2 pistas decodificadas simultáneas**) con expulsión automática de archivos temporales antiguos para respetar el principio de almacenamiento limpio de la Fase 4.
3. **Capa Audio (`core/audio/audio_analyzer.gd`):**
   - Extiende `detect_audio_extension_from_bytes()` / `requires_android_native_decode()` para reconocer `m4a`, `aac`, `mp4`, `opus` (`OggS` + `OpusHead`) y `flac` cuando el decodificador nativo está disponible.
   - En `load_audio_stream()` y `load_external_audio_stream_data()` (ejecutado en `WorkerThreadPool`), decodifica bajo demanda mediante `AndroidAudioDecoder.decode_to_cached_wav()` y carga el `AudioStreamWAV` resultante.
   - En `extract_audio_metadata_title_from_file()`, delega en `AndroidAudioDecoder.extract_metadata_title()` para leer etiquetas iTunes/MP4/Opus/FLAC en Android.
4. **Capa UI (`ui/main_menu.gd`):**
   - Cuando `AndroidAudioDecoder.is_available()` es `true`, amplía el filtro del `FileDialog` para incluir `*.m4a, *.aac, *.opus, *.flac` y solicita `take_persistable_read_permission()` para URIs `content://`.
   - En PC (donde el plugin Android no existe), mantiene rechazo limpio y descriptivo para esos códecs.
5. **Configuración de Exportación (`export_presets.cfg` + `project.godot`):**
   - Habilita el plugin `res://addons/fyb_audio_decoder/plugin.cfg` en `[editor_plugins]`.
   - Habilita `gradle_build/use_gradle_build=true` en el preset Android para empaquetar automáticamente el `.aar` v2.

---

## 3. Criterios de Aceptación Verificables
1. El código Java compila limpio con JDK 17 contra `android.jar` y `godot-lib.template_release.aar` generando `fyb_audio_decoder-release.aar` y `fyb_audio_decoder-debug.aar` válidos (con `AndroidManifest.xml`, `classes.jar` y `R.txt`).
2. `AndroidAudioDecoder` mantiene un caché LRU acotado de máximo `2` WAVs temporales en `user://decoded_audio_cache/` (al decodificar una 3.ª pista, la más antigua se elimina automáticamente).
3. Con el bridge activo (Android o mock en prueba headless), `MainMenu.import_external_track_to_storage()` acepta `.m4a`, `.opus` y `.flac` sin copiar el archivo original, resuelve su título de metadatos y `AudioAnalyzer.load_external_audio_stream_data()` devuelve un `AudioStreamWAV` válido listo para `DSPClock` y `AutoChartGenerator`.
4. Sin el bridge (Windows PC), `.m4a`, `.opus` y `.flac` siguen rechazándose limpiamente con el mensaje exacto del códec.
5. El proyecto exporta/parsea sin errores en Godot 4.7.2 headless.
