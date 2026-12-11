# Spec 27 — Fase 4: Almacenamiento Limpio Sin Duplicación y Migración Única (`storage_migration_version = 1`)

## 1. Objetivo
Eliminar por completo la duplicación de archivos de audio (`.mp3`, `.ogg`, `.wav`) dentro de `user://imported_songs/` para reducir drásticamente el consumo de almacenamiento interno en Android y escritorio, conservando:
- Únicamente la **ruta original** de cada pista importada en `user://recent_tracks.cfg`.
- Los charts cacheados ligeros `.tres` (~80 KB) en `user://charts_cache/`.
- Todos los récords del jugador en `user://song_records.cfg` **100 % intactos**.
- Una **migración única (`one-shot`)** controlada por `storage_migration_version = 1` en `user://user_settings.cfg` que limpie las copias heredadas de versiones anteriores al actualizar.

---

## 2. Alcance y Exclusiones

### Archivos Modificados
| Archivo | Cambio |
| :--- | :--- |
| `core/chart/chart_cache_repository.gd` | Preservar correctamente prefijos `content://` en `normalize_song_key()` sin colapsar la doble barra del esquema URI. |
| `core/audio/audio_analyzer.gd` | Exponer `read_audio_header_bytes(p_path, p_max_bytes = 96)` para validar encabezados de audio leyendo únicamente `96 B` en lugar de cargar archivos completos en memoria al importar. |
| `ui/main_menu.gd` | Implementar `run_storage_migration_if_needed()` (`storage_migration_version = 1`), actualizar `import_external_track_to_storage()` para guardar solo la ruta original sin copiar a `user://imported_songs/`, dejar de escanear `user://imported_songs/` en `_reload_all_track_lists()`, y mostrar error claro si un archivo externo fue movido o borrado. |
| `specs/ROADMAP_v1.2.0.md` | Marcar Fase 4 como completada. |

### Exclusiones
- **NO** se modifican archivos `.tscn`.
- **NO** se borra ni altera `user://song_records.cfg`.
- **NO** se borra ni altera `user://charts_cache/`.

---

## 3. Contrato de Diseño

### 3.1 Importación sin Duplicación (`MainMenu.import_external_track_to_storage`)
1. Valida que la ruta no esté vacía y sea legible mediante `AudioAnalyzer.read_audio_header_bytes(cleaned, 96)`.
2. Verifica que el formato sea soportado (`mp3`, `ogg` Vorbis, `wav`); si detecta un códec no soportado (`OPUS`, `M4A / AAC`, `FLAC`), retorna error descriptivo.
3. Resuelve el título leyendo solo cabeceras de metadatos (`_resolve_imported_song_title(cleaned, PackedByteArray(), cleaned)`).
4. **Prohibición:** Nunca crea `user://imported_songs/` ni escribe copias binarias del audio.
5. Retorna `{"ok": true, "audio_path": cleaned, "title": display_title, "song_key": ChartCacheRepository.normalize_song_key(cleaned), "error": ""}`.

### 3.2 Migración `one-shot` (`storage_migration_version = 1`)
Ejecutada automáticamente al inicio de `MainMenu._ready()` antes de `_reload_all_track_lists()`:
1. Lee `[storage] storage_migration_version` en `user://user_settings.cfg` (por defecto `0`).
2. Si `version >= 1`, no realiza ninguna operación (`migrated = false`).
3. Si `version < 1`:
   - Elimina todos los archivos heredados dentro de `user://imported_songs/` e intenta remover la carpeta vacía.
   - Limpia de `user://recent_tracks.cfg` únicamente las entradas que apuntaban dentro de `user://imported_songs/`, preservando intactas las entradas que ya apunten a rutas externas reales.
   - Nunca toca `user://song_records.cfg` ni `user://charts_cache/`.
   - Guarda `[storage] storage_migration_version = 1` en `user://user_settings.cfg`.

### 3.3 Resolución de Rutas en Android (`READ_MEDIA_AUDIO` / `READ_EXTERNAL_STORAGE` + SAF)
- El proyecto ya solicita `READ_MEDIA_AUDIO` (Android 13+) y `READ_EXTERNAL_STORAGE` (Android <= 12) antes de abrir `FileDialog.use_native_dialog = true`.
- Tanto rutas reales (`/storage/emulated/0/...`) como URIs SAF (`content://...`) se validan y abren mediante `FileAccess` sin copiar el archivo.
- Cuando un archivo externo fue movido o borrado por el usuario:
  - `_reload_all_track_lists()` lo omite de forma segura sin crashear.
  - Al intentar iniciar sesión sobre una pista faltante, se muestra el mensaje `"No se encontró el archivo original de la canción (puede haberse movido o eliminado)."` en vez de fallar en silencio.

---

## 4. Criterios de Aceptación Verificables
1. Importar una pista externa válida registra la **ruta original** en `recent_tracks.cfg`, crea **0 archivos** dentro de `imported_songs/` y permite generar/cargar charts `.tres` normalmente.
2. En el primer arranque con `storage_migration_version == 0` y archivos heredados en `imported_songs/`, `run_storage_migration_if_needed()` elimina dichas copias, depura sus referencias en `recent_tracks.cfg`, mantiene intactos los enlaces externos reales, mantiene intacto `song_records.cfg`, mantiene intacto `charts_cache/` y guarda `storage_migration_version = 1`.
3. En arranques posteriores (`storage_migration_version == 1`), `run_storage_migration_if_needed()` es estrictamente idempotente (`migrated == false`, `0` archivos tocados).
4. `ChartCacheRepository.normalize_song_key("content://com.android.providers.media.documents/document/audio%3A123")` preserva el esquema `content://`.
