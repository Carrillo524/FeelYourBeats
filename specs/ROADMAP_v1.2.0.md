# Roadmap `v1.2.0` — FeelYourBeats (FyB)

Rama de desarrollo: `feat/v1.2.0` (objetivo de exportación Android `version/code = 11`, `config/version = "1.2.0"`).

---

## Estado de Fases

| Fase | Nombre | Spec | Estado | Commit / Checkpoint |
| :--- | :--- | :--- | :--- | :--- |
| **Fase 1** | Quitar beats fantasmas en silencios (compuerta de silencio con histéresis) | `specs/23_silence_gate_no_ghost_beats.md` | Completada | `bda2991` |
| **Fase 2** | Nuevo fondo `"Espectro"` (espectro simétrico neón 16 bandas, `9:16` ↔ `16:9`, sin contornos) | `specs/24_polygon_spectrum_background.md` | Completada | `aab964b`, `2e5f133`, `5e86d73` |
| **Intermedia** | Bloqueo táctil/teclado en pausa + detección mejorada (intros suaves + solo piano, caché `v7`) | `specs/25_pause_input_lock_and_note_detection.md` | Completada | `19ef9fc`, `74ad8f9` (tag `pre-fase-3`) |
| **Fase 3** | Separación visual de VFX de gameplay (`Onda`, `Figura Musical`, `Clásico`, `Estrella`, `Zoom+Fade`) + mejora física de `Fractura` | `specs/26_vfx_gameplay_separation_and_fracture.md` | Completada | `feat/v1.2.0` |
| **Fase 4** | Almacenamiento limpio (cero copias en `user://imported_songs/`, ruta original + `.tres` ligeros + récords intactos + migración `one-shot` `storage_migration_version = 1`) | `specs/27_clean_local_storage_and_migration.md` | Completada | `e7f918e` |
| **Extra Android** | Plugin Android nativo `FybAudioDecoder` (`MediaExtractor`/`MediaCodec`) para `M4A/AAC`, `OPUS` y `FLAC` + caché LRU temporal acotado | `specs/28_android_native_audio_decoder_plugin.md` | Completada | `86396f7` |

---

## Notas para Fase 4 (Almacenamiento Limpio)
- Dejar de copiar MP3/OGG/WAV a `user://imported_songs/`.
- Guardar únicamente la ruta original en `user://recent_tracks.cfg`, conservar los charts `.tres` ligeros (~80 KB) y nunca tocar `user://song_records.cfg`.
- Migración única (`storage_migration_version = 1` en `user://user_settings.cfg`) que borra copias antiguas en `user://imported_songs/` una sola vez al actualizar.
- En Android, verificar y diseñar la resolución confiable de rutas reales con `READ_MEDIA_AUDIO` / `READ_EXTERNAL_STORAGE` en la spec antes de tocar código.
