class_name AndroidAudioDecoder
extends RefCounted

const PLUGIN_SINGLETON_NAME: String = "FybAudioDecoder"
const DECODED_CACHE_DIR: String = "user://decoded_audio_cache"
const MAX_CACHED_DECODED_FILES: int = 2
const MIN_VALID_WAV_BYTES: int = 48
const ANDROID_DECODABLE_EXTENSIONS: PackedStringArray = [
	"m4a",
	"aac",
	"mp4",
	"opus",
	"oga",
	"flac",
]

static var _override_singleton: Object = null
static var _override_cache_dir: String = ""
static var _last_decode_error: String = ""


static func set_test_overrides(p_singleton: Object, p_cache_dir: String = "") -> void:
	_override_singleton = p_singleton
	_override_cache_dir = p_cache_dir
	_last_decode_error = ""


static func clear_test_overrides() -> void:
	_override_singleton = null
	_override_cache_dir = ""
	_last_decode_error = ""


static func get_last_decode_error() -> String:
	return _last_decode_error


static func _plugin_has_method(p_plugin: Object, p_method: String) -> bool:
	if p_plugin == null:
		return false
	if p_plugin.has_method(p_method):
		return true
	if p_plugin.has_method("has_java_method"):
		return bool(p_plugin.call("has_java_method", p_method))
	return false


static func request_cancel() -> void:
	var plugin: Object = _get_plugin_singleton()
	if _plugin_has_method(plugin, "requestCancel"):
		plugin.call("requestCancel")


static func _get_plugin_singleton() -> Object:
	if _override_singleton != null:
		if is_instance_valid(_override_singleton):
			return _override_singleton
		_override_singleton = null
	if Engine.has_singleton(PLUGIN_SINGLETON_NAME):
		return Engine.get_singleton(PLUGIN_SINGLETON_NAME)
	return null


static func is_available() -> bool:
	var plugin: Object = _get_plugin_singleton()
	if plugin == null:
		return false
	if _plugin_has_method(plugin, "isSupported"):
		return bool(plugin.call("isSupported"))
	return true


static func is_decodable_extension(p_ext: String) -> bool:
	var low: String = p_ext.strip_edges().to_lower()
	return ANDROID_DECODABLE_EXTENSIONS.has(low)


static func get_cache_dir() -> String:
	return _override_cache_dir if not _override_cache_dir.is_empty() else DECODED_CACHE_DIR


static func take_persistable_read_permission(p_uri: String) -> bool:
	var cleaned: String = p_uri.strip_edges()
	if not cleaned.begins_with("content://"):
		return false
	var plugin: Object = _get_plugin_singleton()
	if not _plugin_has_method(plugin, "takePersistableReadPermission"):
		return false
	return bool(plugin.call("takePersistableReadPermission", cleaned))


static func extract_metadata_title(p_source_path: String) -> String:
	var cleaned: String = p_source_path.strip_edges()
	if cleaned.is_empty():
		return ""
	var plugin: Object = _get_plugin_singleton()
	if not _plugin_has_method(plugin, "extractMetadataTitle"):
		return ""
	var resolved_source: String = _to_native_source_path(cleaned)
	var raw_title: Variant = plugin.call("extractMetadataTitle", resolved_source)
	return str(raw_title).strip_edges()


static func decode_to_cached_wav(p_source_path: String) -> Dictionary:
	_last_decode_error = ""
	var cleaned: String = p_source_path.strip_edges()
	if cleaned.is_empty():
		_last_decode_error = "Ruta de audio vacía."
		return {"ok": false, "wav_path": "", "error": _last_decode_error}

	var plugin: Object = _get_plugin_singleton()
	if not _plugin_has_method(plugin, "decodeToWavFile"):
		_last_decode_error = "Decodificador nativo de Android no disponible."
		return {"ok": false, "wav_path": "", "error": _last_decode_error}

	var cache_dir: String = get_cache_dir().trim_suffix("/")
	var dir_err: Error = DirAccess.make_dir_recursive_absolute(cache_dir)
	if dir_err != OK and dir_err != ERR_ALREADY_EXISTS:
		_last_decode_error = "No se pudo crear el directorio temporal de audio."
		return {"ok": false, "wav_path": "", "error": _last_decode_error}

	var cache_key: String = _build_decoded_cache_key(cleaned)
	var dest_file_name: String = "%s.wav" % cache_key
	var dest_user_path: String = "%s/%s" % [cache_dir, dest_file_name]

	if _is_valid_cached_wav(dest_user_path):
		return {"ok": true, "wav_path": dest_user_path, "error": ""}

	var source_for_android: String = _to_native_source_path(cleaned)
	var dest_global_path: String = ProjectSettings.globalize_path(dest_user_path)
	_last_decode_error = ""
	var result_str: String = str(plugin.call("decodeToWavFile", source_for_android, dest_global_path))
	if result_str != "OK" or not _is_valid_cached_wav(dest_user_path):
		if FileAccess.file_exists(dest_user_path):
			DirAccess.remove_absolute(dest_user_path)
		var err_msg: String = result_str if not result_str.is_empty() else "Error al decodificar el archivo de audio."
		_last_decode_error = err_msg
		return {
			"ok": false,
			"wav_path": "",
			"error": err_msg,
		}

	_evict_old_decoded_wavs(cache_dir, dest_file_name)
	return {"ok": true, "wav_path": dest_user_path, "error": ""}


static func _to_native_source_path(p_path: String) -> String:
	if p_path.begins_with("content://"):
		return p_path
	if p_path.begins_with("user://") or p_path.begins_with("res://"):
		return ProjectSettings.globalize_path(p_path)
	return p_path


static func _build_decoded_cache_key(p_source_path: String) -> String:
	var file_size: int = 0
	var mod_time: int = 0
	if FileAccess.file_exists(p_source_path):
		mod_time = FileAccess.get_modified_time(p_source_path)
		var f: FileAccess = FileAccess.open(p_source_path, FileAccess.READ)
		if f != null:
			file_size = f.get_length()
			f.close()
	var sig: String = "%s|%d|%d" % [p_source_path.to_lower(), file_size, mod_time]
	return sig.sha256_text().substr(0, 16)


static func _is_valid_cached_wav(p_wav_path: String) -> bool:
	if not FileAccess.file_exists(p_wav_path):
		return false
	var f: FileAccess = FileAccess.open(p_wav_path, FileAccess.READ)
	if f == null:
		return false
	var length: int = f.get_length()
	if length < MIN_VALID_WAV_BYTES:
		f.close()
		return false
	var hdr: PackedByteArray = f.get_buffer(12)
	f.close()
	return (
		hdr.size() >= 12
		and hdr[0] == 0x52 and hdr[1] == 0x49 and hdr[2] == 0x46 and hdr[3] == 0x46
		and hdr[8] == 0x57 and hdr[9] == 0x41 and hdr[10] == 0x56 and hdr[11] == 0x45
	)


static func _evict_old_decoded_wavs(p_cache_dir: String, p_keep_file_name: String) -> void:
	var dir: DirAccess = DirAccess.open(p_cache_dir)
	if dir == null:
		return

	var entries: Array[Dictionary] = []
	dir.list_dir_begin()
	var name_item: String = dir.get_next()
	while not name_item.is_empty():
		if not dir.current_is_dir() and name_item.ends_with(".wav"):
			var full_path: String = "%s/%s" % [p_cache_dir, name_item]
			var mtime: int = FileAccess.get_modified_time(full_path)
			entries.append({
				"name": name_item,
				"mtime": mtime,
			})
		name_item = dir.get_next()
	dir.list_dir_end()

	if entries.size() <= MAX_CACHED_DECODED_FILES:
		return

	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var a_keep: bool = str(a.get("name", "")) == p_keep_file_name
		var b_keep: bool = str(b.get("name", "")) == p_keep_file_name
		if a_keep != b_keep:
			return a_keep
		return int(a.get("mtime", 0)) > int(b.get("mtime", 0))
	)

	for i: int in range(MAX_CACHED_DECODED_FILES, entries.size()):
		var victim: String = str(entries[i].get("name", ""))
		if not victim.is_empty() and victim != p_keep_file_name:
			dir.remove(victim)
