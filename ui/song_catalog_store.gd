class_name SongCatalogStore
extends RefCounted

const SONGS_DIR_PATH: String = "res://assets/songs"
const IMPORTED_SONGS_DIR_PATH: String = "user://imported_songs"
const RECENT_TRACKS_CONFIG_PATH: String = "user://recent_tracks.cfg"
const MAX_RECENT_TRACKS: int = 32
const SUPPORTED_AUDIO_EXTENSIONS: PackedStringArray = ["mp3", "ogg", "wav"]
const STORAGE_MIGRATION_SECTION: String = "storage"
const STORAGE_MIGRATION_KEY: String = "storage_migration_version"
const STORAGE_MIGRATION_TARGET_VERSION: int = 1

var recent_tracks_path: String = RECENT_TRACKS_CONFIG_PATH
var imported_songs_dir: String = IMPORTED_SONGS_DIR_PATH
var storage_settings_path: String = "user://user_settings.cfg"


func run_storage_migration_if_needed() -> Dictionary:
	var cfg: ConfigFile = ConfigFile.new()
	if FileAccess.file_exists(storage_settings_path):
		cfg.load(storage_settings_path)
	var current_version: int = int(cfg.get_value(STORAGE_MIGRATION_SECTION, STORAGE_MIGRATION_KEY, 0))
	if current_version >= STORAGE_MIGRATION_TARGET_VERSION:
		return {
			"migrated": false,
			"deleted_files": 0,
			"pruned_recent_entries": 0,
			"version": current_version,
		}

	var normalized_dir: String = imported_songs_dir.trim_suffix("/")
	var legacy_prefix: String = normalized_dir + "/"
	var deleted_files: int = 0
	var dir: DirAccess = DirAccess.open(normalized_dir)
	if dir != null:
		var files_to_delete: Array[String] = []
		dir.list_dir_begin()
		var entry_name: String = dir.get_next()
		while not entry_name.is_empty():
			if not dir.current_is_dir() and entry_name != "." and entry_name != "..":
				files_to_delete.append(entry_name)
			entry_name = dir.get_next()
		dir.list_dir_end()
		for i: int in range(files_to_delete.size()):
			var del_err: Error = dir.remove(files_to_delete[i])
			if del_err == OK:
				deleted_files += 1
		DirAccess.remove_absolute(normalized_dir)

	var pruned_recent_entries: int = prune_legacy_imported_recent_tracks(legacy_prefix)

	var settings_parent: String = storage_settings_path.get_base_dir()
	if not settings_parent.is_empty() and settings_parent != "user://":
		DirAccess.make_dir_recursive_absolute(settings_parent)
	cfg.set_value(STORAGE_MIGRATION_SECTION, STORAGE_MIGRATION_KEY, STORAGE_MIGRATION_TARGET_VERSION)
	cfg.save(storage_settings_path)

	return {
		"migrated": true,
		"deleted_files": deleted_files,
		"pruned_recent_entries": pruned_recent_entries,
		"version": STORAGE_MIGRATION_TARGET_VERSION,
	}


func prune_legacy_imported_recent_tracks(p_legacy_prefix: String) -> int:
	if not FileAccess.file_exists(recent_tracks_path):
		return 0
	var existing_entries: Array[Dictionary] = load_imported_catalog_entries()
	if existing_entries.is_empty():
		return 0

	var legacy_prefix_lower: String = p_legacy_prefix.replace("\\", "/").to_lower()
	var kept_paths: Array[String] = []
	var kept_titles: Dictionary[String, String] = {}
	var kept_keys: Dictionary[String, String] = {}
	var pruned_count: int = 0

	for i: int in range(existing_entries.size()):
		var entry: Dictionary = existing_entries[i]
		var item_path: String = str(entry.get("audio_path", "")).strip_edges()
		var normalized_item_lower: String = item_path.replace("\\", "/").to_lower()
		if item_path.is_empty() or normalized_item_lower.begins_with(legacy_prefix_lower):
			pruned_count += 1
			continue
		var item_norm: String = ChartCacheRepository.normalize_song_key(item_path)
		var item_key: String = str(entry.get("song_key", item_norm)).strip_edges()
		if item_key.is_empty():
			item_key = item_norm
		kept_paths.append(item_path)
		kept_keys[item_norm] = item_key
		var item_title: String = str(entry.get("title", "")).strip_edges()
		if not item_title.is_empty():
			kept_titles[item_key] = item_title

	if pruned_count > 0:
		var recent_cfg: ConfigFile = ConfigFile.new()
		recent_cfg.set_value("recent", "paths", PackedStringArray(kept_paths))
		recent_cfg.set_value("recent_meta", "titles", kept_titles)
		recent_cfg.set_value("recent_meta", "song_keys", kept_keys)
		recent_cfg.save(recent_tracks_path)

	return pruned_count


static func get_active_supported_audio_extensions() -> PackedStringArray:
	if not AndroidAudioDecoder.is_available():
		return SUPPORTED_AUDIO_EXTENSIONS
	var combined: PackedStringArray = SUPPORTED_AUDIO_EXTENSIONS.duplicate()
	for i: int in range(AndroidAudioDecoder.ANDROID_DECODABLE_EXTENSIONS.size()):
		var extra_ext: String = AndroidAudioDecoder.ANDROID_DECODABLE_EXTENSIONS[i]
		if not combined.has(extra_ext):
			combined.append(extra_ext)
	return combined


static func build_audio_file_dialog_filters() -> PackedStringArray:
	if AndroidAudioDecoder.is_available():
		return PackedStringArray([
			"*.mp3, *.ogg, *.oga, *.wav, *.m4a, *.aac, *.opus, *.flac ; Pistas de Audio ; audio/*",
		])
	return PackedStringArray([
		"*.mp3, *.ogg, *.wav ; Pistas de Audio ; audio/mpeg, audio/ogg, audio/wav, audio/x-wav",
	])


func import_external_track(p_source_path: String) -> Dictionary:
	var cleaned: String = p_source_path.strip_edges()
	if cleaned.is_empty():
		return {"ok": false, "error": "Ruta de archivo vacía."}

	if cleaned.begins_with("content://") and AndroidAudioDecoder.is_available():
		AndroidAudioDecoder.take_persistable_read_permission(cleaned)

	if not FileAccess.file_exists(cleaned):
		return {"ok": false, "error": "No se encontró el archivo de audio seleccionado."}

	var header_bytes: PackedByteArray = AudioAnalyzer.read_audio_header_bytes(cleaned, 512)
	if header_bytes.is_empty():
		return {"ok": false, "error": "No se pudo leer el archivo de audio seleccionado."}

	var allowed_exts: PackedStringArray = get_active_supported_audio_extensions()
	var detected_ext: String = AudioAnalyzer.detect_audio_extension_from_bytes(header_bytes, cleaned)
	if detected_ext.is_empty() or not allowed_exts.has(detected_ext):
		var formats_hint: String = (
			"MP3, OGG, WAV, M4A, AAC, OPUS o FLAC"
			if AndroidAudioDecoder.is_available()
			else "MP3, OGG Vorbis o WAV"
		)
		var unsupported_codec: String = AudioAnalyzer.detect_unsupported_codec_label(header_bytes, cleaned)
		if not unsupported_codec.is_empty():
			return {
				"ok": false,
				"error": "Formato %s no soportado por el motor (usa %s)." % [unsupported_codec, formats_hint],
			}
		return {"ok": false, "error": "Formato de audio no soportado (usa %s)." % formats_hint}

	var display_title: String = resolve_imported_song_title(cleaned, PackedByteArray(), cleaned)
	var song_key: String = ChartCacheRepository.normalize_song_key(cleaned)
	return {
		"ok": true,
		"audio_path": cleaned,
		"title": display_title,
		"song_key": song_key,
		"error": "",
	}


static func format_song_display_title(p_raw_path: String) -> String:
	var normalized: String = p_raw_path.strip_edges().replace("\\", "/")
	var decoded_full: String = normalized.uri_decode().uri_decode()
	var lower_full: String = decoded_full.to_lower()
	var doc_marker_idx: int = lower_full.rfind("/document/")
	var segment: String = decoded_full.substr(doc_marker_idx + 10) if doc_marker_idx >= 0 else decoded_full

	var saf_prefixes: PackedStringArray = PackedStringArray([
		"document:",
		"primary:music/",
		"primary:download/",
		"primary:downloads/",
		"primary:",
		"audio:",
	])
	var stripped_prefix: bool = true
	while stripped_prefix:
		stripped_prefix = false
		var trimmed: String = segment.strip_edges()
		var low: String = trimmed.to_lower()
		for i: int in range(saf_prefixes.size()):
			var prefix: String = saf_prefixes[i]
			if low.begins_with(prefix):
				segment = trimmed.substr(prefix.length())
				stripped_prefix = true
				break

	var file_part: String = segment.get_file()
	if file_part.is_empty():
		file_part = segment
	var colon_idx: int = file_part.rfind(":")
	if colon_idx >= 0 and colon_idx < file_part.length() - 1:
		file_part = file_part.substr(colon_idx + 1)

	var ext_lower: String = file_part.get_extension().to_lower()
	var known_audio_ext: bool = (
		SUPPORTED_AUDIO_EXTENSIONS.has(ext_lower)
		or AndroidAudioDecoder.is_decodable_extension(ext_lower)
	)
	var base_name: String = file_part.get_basename() if known_audio_ext else file_part
	var cleaned: String = " ".join(base_name.replace("\t", " ").split(" ", false)).strip_edges()
	return cleaned if not cleaned.is_empty() else "Pista"


static func strip_trailing_content_hash(p_stem: String) -> String:
	var trimmed: String = p_stem.strip_edges()
	var underscore_idx: int = trimmed.rfind("_")
	if underscore_idx <= 0:
		return trimmed
	var suffix: String = trimmed.substr(underscore_idx + 1)
	if suffix.length() != 12:
		return trimmed
	for i: int in range(12):
		var code: int = suffix.unicode_at(i)
		var is_hex: bool = (
			(code >= 48 and code <= 57)
			or (code >= 97 and code <= 102)
			or (code >= 65 and code <= 70)
		)
		if not is_hex:
			return trimmed
	return trimmed.substr(0, underscore_idx)


static func resolve_imported_song_title(
	p_raw_source_path: String,
	p_audio_bytes: PackedByteArray = PackedByteArray(),
	p_persisted_file_path: String = ""
) -> String:
	var meta_title: String = ""
	if not p_audio_bytes.is_empty():
		meta_title = AudioAnalyzer.extract_audio_metadata_title(p_audio_bytes)
	elif not p_persisted_file_path.is_empty():
		meta_title = AudioAnalyzer.extract_audio_metadata_title_from_file(p_persisted_file_path)
	if not meta_title.is_empty():
		return meta_title

	var uri_title: String = format_song_display_title(p_raw_source_path)
	var stem_candidate: String = strip_trailing_content_hash(uri_title)
	if not stem_candidate.is_empty() and stem_candidate != "Pista" and not stem_candidate.is_valid_int():
		return uri_title

	if stem_candidate.is_valid_int():
		return "Pista Importada #%s" % stem_candidate

	return "Pista Importada"


func build_catalog_snapshot() -> Dictionary:
	var song_entries: Array[Dictionary] = []
	var imported_entries: Array[Dictionary] = []

	var seen_songs: Dictionary[String, bool] = {}
	song_entries.append({
		"is_demo": true,
		"song_key": ChartCacheRepository.BUILTIN_DEMO_SONG_KEY,
		"audio_path": "",
		"title": "Demo Integrada (128 BPM)",
		"title_resolved": true,
		"source_tag": "DEMO",
	})
	seen_songs[ChartCacheRepository.BUILTIN_DEMO_SONG_KEY] = true

	var bundled_paths: PackedStringArray = scan_bundled_songs()
	for i: int in range(bundled_paths.size()):
		var song_path: String = bundled_paths[i]
		var song_key: String = ChartCacheRepository.normalize_song_key(song_path)
		if not seen_songs.has(song_key):
			seen_songs[song_key] = true
			song_entries.append({
				"is_demo": false,
				"song_key": song_key,
				"audio_path": song_path,
				"title": format_song_display_title(song_path),
				"title_resolved": true,
				"source_tag": "LOCAL",
			})

	var seen_imported: Dictionary[String, bool] = {}
	var persisted_entries: Array[Dictionary] = load_imported_catalog_entries()
	var titles_upgraded: Dictionary[String, String] = {}
	for j: int in range(persisted_entries.size()):
		var item: Dictionary = persisted_entries[j]
		var item_path: String = str(item.get("audio_path", "")).strip_edges()
		if item_path.is_empty() or not FileAccess.file_exists(item_path):
			continue
		var item_key: String = str(item.get("song_key", "")).strip_edges()
		if item_key.is_empty():
			item_key = ChartCacheRepository.normalize_song_key(item_path)
		if not seen_imported.has(item_key):
			seen_imported[item_key] = true
			var stored_title: String = str(item.get("title", "")).strip_edges()
			var title_source: String = stored_title if not stored_title.is_empty() else item_path
			var final_title: String = resolve_imported_song_title(title_source, PackedByteArray(), item_path)
			if final_title != stored_title:
				titles_upgraded[item_key] = final_title
			imported_entries.append({
				"is_demo": false,
				"song_key": item_key,
				"audio_path": item_path,
				"title": final_title,
				"title_resolved": true,
				"source_tag": "IMPORTADA",
			})

	if not titles_upgraded.is_empty():
		update_persisted_imported_titles(titles_upgraded)

	return {
		"song_entries": song_entries,
		"imported_entries": imported_entries,
	}


func update_persisted_imported_titles(p_upgraded_titles: Dictionary) -> void:
	if p_upgraded_titles.is_empty() or not FileAccess.file_exists(recent_tracks_path):
		return
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(recent_tracks_path) != OK:
		return
	var titles_map: Dictionary = {}
	var raw_titles: Variant = cfg.get_value("recent_meta", "titles", {})
	if raw_titles is Dictionary:
		titles_map = (raw_titles as Dictionary).duplicate()
	for raw_key: Variant in p_upgraded_titles:
		var k: String = str(raw_key)
		titles_map[k] = str(p_upgraded_titles[raw_key])
	cfg.set_value("recent_meta", "titles", titles_map)
	cfg.save(recent_tracks_path)


static func scan_bundled_songs() -> PackedStringArray:
	var found: Array[String] = []
	var seen: Dictionary[String, bool] = {}
	var dir: DirAccess = DirAccess.open(SONGS_DIR_PATH)
	if dir != null:
		dir.list_dir_begin()
		var entry: String = dir.get_next()
		while not entry.is_empty():
			if not dir.current_is_dir() and not entry.begins_with("."):
				var cleaned: String = entry
				if cleaned.ends_with(".import"):
					cleaned = cleaned.trim_suffix(".import")
				elif cleaned.ends_with(".remap"):
					cleaned = cleaned.trim_suffix(".remap")
				var ext: String = cleaned.get_extension().to_lower()
				if SUPPORTED_AUDIO_EXTENSIONS.has(ext):
					var full_path: String = "%s/%s" % [SONGS_DIR_PATH, cleaned]
					if not seen.has(full_path):
						seen[full_path] = true
						found.append(full_path)
			entry = dir.get_next()
		dir.list_dir_end()

	found.sort()
	return PackedStringArray(found)


func load_imported_catalog_entries() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	if not FileAccess.file_exists(recent_tracks_path):
		return entries

	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(recent_tracks_path) != OK:
		return entries

	var raw_paths: Variant = cfg.get_value("recent", "paths", PackedStringArray())
	var titles_map: Dictionary = {}
	var raw_titles: Variant = cfg.get_value("recent_meta", "titles", {})
	if raw_titles is Dictionary:
		titles_map = raw_titles as Dictionary

	var keys_map: Dictionary = {}
	var raw_keys: Variant = cfg.get_value("recent_meta", "song_keys", {})
	if raw_keys is Dictionary:
		keys_map = raw_keys as Dictionary

	var path_list: Array[String] = []
	if raw_paths is PackedStringArray:
		var packed: PackedStringArray = raw_paths as PackedStringArray
		for i: int in range(packed.size()):
			var p: String = packed[i].strip_edges()
			if not p.is_empty():
				path_list.append(p)
	elif raw_paths is Array:
		var arr: Array = raw_paths as Array
		for i: int in range(arr.size()):
			var p: String = str(arr[i]).strip_edges()
			if not p.is_empty():
				path_list.append(p)

	for idx: int in range(path_list.size()):
		var audio_path: String = path_list[idx]
		var norm_path: String = ChartCacheRepository.normalize_song_key(audio_path)
		var song_key: String = str(keys_map.get(norm_path, norm_path)).strip_edges()
		if song_key.is_empty():
			song_key = norm_path
		var title: String = str(titles_map.get(song_key, titles_map.get(norm_path, ""))).strip_edges()
		entries.append({
			"audio_path": audio_path,
			"song_key": song_key,
			"title": title,
		})

	return entries


func save_recent_track(
	p_audio_path: String,
	p_display_title: String = "",
	p_song_key: String = ""
) -> void:
	var existing_entries: Array[Dictionary] = load_imported_catalog_entries()
	var target_norm: String = ChartCacheRepository.normalize_song_key(p_audio_path)
	var target_key: String = p_song_key.strip_edges() if not p_song_key.strip_edges().is_empty() else target_norm
	var target_title: String = p_display_title.strip_edges() if not p_display_title.strip_edges().is_empty() else format_song_display_title(p_audio_path)

	var updated_paths: Array[String] = [p_audio_path]
	var updated_titles: Dictionary[String, String] = {}
	var updated_keys: Dictionary[String, String] = {}
	updated_titles[target_key] = target_title
	updated_keys[target_norm] = target_key

	for i: int in range(existing_entries.size()):
		var entry: Dictionary = existing_entries[i]
		var item_path: String = str(entry.get("audio_path", "")).strip_edges()
		if item_path.is_empty():
			continue
		var item_norm: String = ChartCacheRepository.normalize_song_key(item_path)
		var item_key: String = str(entry.get("song_key", item_norm)).strip_edges()
		if item_key.is_empty():
			item_key = item_norm
		if item_norm != target_norm and item_key != target_key and updated_paths.size() < MAX_RECENT_TRACKS:
			updated_paths.append(item_path)
			updated_keys[item_norm] = item_key
			var existing_title: String = str(entry.get("title", "")).strip_edges()
			if not existing_title.is_empty():
				updated_titles[item_key] = existing_title

	var parent_dir: String = recent_tracks_path.get_base_dir()
	if not parent_dir.is_empty() and parent_dir != "user://":
		DirAccess.make_dir_recursive_absolute(parent_dir)

	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("recent", "paths", PackedStringArray(updated_paths))
	cfg.set_value("recent_meta", "titles", updated_titles)
	cfg.set_value("recent_meta", "song_keys", updated_keys)
	cfg.save(recent_tracks_path)
