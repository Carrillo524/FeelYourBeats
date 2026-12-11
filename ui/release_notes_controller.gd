class_name ReleaseNotesController
extends RefCounted

const GITHUB_REPO_SLUG: String = "Carrillo524/FeelYourBeats"
const GITHUB_LATEST_RELEASE_URL_FMT: String = "https://api.github.com/repos/%s/releases/latest"
const GITHUB_LATEST_RELEASE_PAGE_URL: String = "https://github.com/Carrillo524/FeelYourBeats/releases/latest"
const GITHUB_HTTP_USER_AGENT: String = "User-Agent: FeelYourBeats-Client"
const GITHUB_HTTP_ACCEPT: String = "Accept: application/vnd.github+json"
const RELEASE_STATE_SETTINGS_PATH: String = "user://user_settings.cfg"
const RELEASE_STATE_SECTION: String = "release_notes"
const RELEASE_STATE_KEY_LAST_READ: String = "last_read_release_tag"
const RELEASE_WELCOME_TITLE_FMT: String = "¡Bienvenido a FeelYourBeats v%s!"
const RELEASE_WELCOME_GUIDE_TEXT: String = "• Importa tu propia música desde el selector de canciones.\n• Cambia entre los 4 modos de juego.\n• Personaliza velocidad, fondo reactivo y efectos en Ajustes.\n• Si juegas en PC, los controles de los 4 carriles son las teclas D, F, J, K."
const DEFAULT_RELEASE_NOTES_SUMMARY: String = "Resumen de novedades de v1.2.0:\n• Nuevo fondo reactivo «Espectro»: espectro simétrico neón de 16 bandas con realce adaptativo (sin meseta en EDM denso) y brillo potenciado en Drops.\n• Compuerta de silencio real: adiós a los beats fantasma en pausas o partes mudas de la canción.\n• Entrada bloqueada en pausa: se desactivan toques y teclado durante la pausa, el conteo 3-2-1 y los resultados.\n• Detección de notas mejorada: mayor sensibilidad en intros suaves y canciones de solo piano (caché v7).\n• VFX de gameplay unificados: 6 estilos de impacto sin solapamiento táctil, «Estrella» con destello difuminado y física mejorada en «Fractura».\n• Almacenamiento limpio: ya no duplica tus canciones importadas (con migración automática que conserva todos tus récords).\n• Soporte nativo en Android para audio M4A/AAC, OPUS y FLAC mediante decodificador nativo integrado."

static var _cached_local_app_version: String = ""

var settings_path: String = RELEASE_STATE_SETTINGS_PATH
var last_read_release_tag: String = "":
	set(p_value):
		last_read_release_tag = p_value
		_unread_cache_dirty = true

var _has_remote_update: bool = false
var _remote_release_tag: String = ""
var _remote_release_body: String = ""
var _remote_release_page_url: String = GITHUB_LATEST_RELEASE_PAGE_URL
var _cached_active_release_tag: String = ""
var _cached_has_unread_release: bool = false
var _unread_cache_dirty: bool = true


static func get_local_app_version() -> String:
	if _cached_local_app_version.is_empty():
		var raw_ver: String = str(ProjectSettings.get_setting("application/config/version", "1.2.0")).strip_edges()
		if raw_ver.begins_with("v") or raw_ver.begins_with("V"):
			raw_ver = raw_ver.substr(1)
		_cached_local_app_version = raw_ver if not raw_ver.is_empty() else "1.2.0"
	return _cached_local_app_version


static func parse_semver_tuple(p_version_text: String) -> PackedInt32Array:
	var cleaned: String = p_version_text.strip_edges()
	if cleaned.begins_with("v") or cleaned.begins_with("V"):
		cleaned = cleaned.substr(1)
	var dash_idx: int = cleaned.find("-")
	if dash_idx >= 0:
		cleaned = cleaned.substr(0, dash_idx)
	var plus_idx: int = cleaned.find("+")
	if plus_idx >= 0:
		cleaned = cleaned.substr(0, plus_idx)

	var parts: PackedStringArray = cleaned.split(".", false)
	var result: PackedInt32Array = PackedInt32Array([0, 0, 0])
	for i: int in range(mini(3, parts.size())):
		var seg: String = parts[i].strip_edges()
		if seg.is_valid_int():
			result[i] = maxi(0, seg.to_int())
	return result


static func compare_semver(p_version_a: String, p_version_b: String) -> int:
	var a: PackedInt32Array = parse_semver_tuple(p_version_a)
	var b: PackedInt32Array = parse_semver_tuple(p_version_b)
	for i: int in range(3):
		if a[i] > b[i]:
			return 1
		if a[i] < b[i]:
			return -1
	return 0


static func is_remote_version_newer(p_remote_tag: String, p_local_version: String) -> bool:
	return compare_semver(p_remote_tag, p_local_version) > 0


static func normalize_release_tag(p_tag_or_version: String) -> String:
	var cleaned: String = p_tag_or_version.strip_edges()
	if cleaned.is_empty():
		return ""
	if cleaned.begins_with("v") or cleaned.begins_with("V"):
		return "v" + cleaned.substr(1)
	return "v" + cleaned


static func resolve_release_page_url(p_raw_html_url: String) -> String:
	var candidate: String = p_raw_html_url.strip_edges()
	if (
		not candidate.is_empty()
		and (candidate.begins_with("https://") or candidate.begins_with("http://"))
		and not candidate.contains("/releases/download/")
	):
		return candidate
	return GITHUB_LATEST_RELEASE_PAGE_URL


func load_read_state() -> void:
	last_read_release_tag = ""
	if settings_path.is_empty():
		return
	var cfg: ConfigFile = ConfigFile.new()
	var err: Error = cfg.load(settings_path)
	if err == OK:
		last_read_release_tag = str(
			cfg.get_value(RELEASE_STATE_SECTION, RELEASE_STATE_KEY_LAST_READ, "")
		).strip_edges()


func save_read_state() -> void:
	if settings_path.is_empty():
		return
	var cfg: ConfigFile = ConfigFile.new()
	cfg.load(settings_path)
	cfg.set_value(RELEASE_STATE_SECTION, RELEASE_STATE_KEY_LAST_READ, last_read_release_tag)
	cfg.save(settings_path)


func _refresh_unread_cache() -> void:
	var local_ver: String = get_local_app_version()
	var active_tag: String = normalize_release_tag(local_ver)
	if not _remote_release_tag.is_empty() and compare_semver(_remote_release_tag, local_ver) >= 0:
		active_tag = normalize_release_tag(_remote_release_tag)
	_cached_active_release_tag = active_tag
	_cached_has_unread_release = (not active_tag.is_empty()) and (last_read_release_tag != active_tag)
	_unread_cache_dirty = false


func get_active_release_tag() -> String:
	if _unread_cache_dirty or _cached_active_release_tag.is_empty():
		_refresh_unread_cache()
	return _cached_active_release_tag


func has_unread_release_notes() -> bool:
	if _unread_cache_dirty:
		_refresh_unread_cache()
	return _cached_has_unread_release


func mark_current_as_read() -> void:
	last_read_release_tag = get_active_release_tag()
	save_read_state()


func has_remote_update_available() -> bool:
	return _has_remote_update


func get_remote_release_page_url() -> String:
	return resolve_release_page_url(_remote_release_page_url)


func get_remote_release_tag() -> String:
	return _remote_release_tag


func get_remote_release_body() -> String:
	return _remote_release_body


func apply_payload_dict(p_payload: Dictionary) -> void:
	var remote_tag: String = str(p_payload.get("tag_name", "")).strip_edges()
	var remote_body: String = str(p_payload.get("body", "")).strip_edges()
	var raw_html_url: String = str(p_payload.get("html_url", "")).strip_edges()

	var local_ver: String = get_local_app_version()
	_remote_release_tag = remote_tag
	_remote_release_body = remote_body
	_remote_release_page_url = resolve_release_page_url(raw_html_url)
	_has_remote_update = (not remote_tag.is_empty()) and is_remote_version_newer(remote_tag, local_ver)
	_unread_cache_dirty = true


func build_modal_view_model() -> Dictionary:
	var local_ver: String = get_local_app_version()
	var display_tag: String = _remote_release_tag
	if not display_tag.is_empty() and not display_tag.begins_with("v") and not display_tag.begins_with("V"):
		display_tag = "v" + display_tag

	var is_update_heading: bool = _has_remote_update and not display_tag.is_empty()
	var heading_text: String = ""
	if is_update_heading:
		heading_text = "NUEVA ACTUALIZACIÓN DISPONIBLE (%s)" % display_tag
	else:
		var label_tag: String = display_tag if not display_tag.is_empty() else ("v" + local_ver)
		heading_text = "NOTAS DE LA VERSIÓN (%s)" % label_tag

	var raw_notes: String = _remote_release_body if not _remote_release_body.is_empty() else DEFAULT_RELEASE_NOTES_SUMMARY
	var can_download: bool = _has_remote_update and not get_remote_release_page_url().is_empty()
	return {
		"welcome_title": RELEASE_WELCOME_TITLE_FMT % local_ver,
		"welcome_body": RELEASE_WELCOME_GUIDE_TEXT,
		"heading_text": heading_text,
		"is_update_heading": is_update_heading,
		"notes_bbcode": markdown_to_bbcode(raw_notes),
		"can_download": can_download,
	}


static func markdown_to_bbcode(p_markdown: String) -> String:
	if p_markdown.is_empty():
		return ""
	var normalized: String = p_markdown.replace("\r\n", "\n").replace("\r", "\n")
	normalized = normalized.replace("[", "[lb]")

	var raw_lines: PackedStringArray = normalized.split("\n", true)
	var out_lines: PackedStringArray = PackedStringArray()
	out_lines.resize(raw_lines.size())

	for i: int in range(raw_lines.size()):
		var raw_line: String = raw_lines[i].strip_edges(false, true)
		var trimmed: String = raw_line.strip_edges(true, true)
		if trimmed.is_empty():
			out_lines[i] = ""
			continue

		if trimmed.begins_with("### "):
			out_lines[i] = "[b][color=#7ce8ff]%s[/color][/b]" % convert_inline_markdown(trimmed.substr(4).strip_edges())
		elif trimmed.begins_with("## "):
			out_lines[i] = "[b][color=#7ce8ff]%s[/color][/b]" % convert_inline_markdown(trimmed.substr(3).strip_edges())
		elif trimmed.begins_with("# "):
			out_lines[i] = "[b][color=#7ce8ff]%s[/color][/b]" % convert_inline_markdown(trimmed.substr(2).strip_edges())
		elif trimmed.begins_with("- ") or trimmed.begins_with("* "):
			var lead_len: int = raw_line.length() - raw_line.lstrip(" \t").length()
			var indent_prefix: String = raw_line.substr(0, lead_len)
			var item_text: String = trimmed.substr(2)
			out_lines[i] = "%s• %s" % [indent_prefix, convert_inline_markdown(item_text)]
		else:
			out_lines[i] = convert_inline_markdown(raw_line)

	var result: String = "\n".join(out_lines)
	while result.contains("\n\n\n"):
		result = result.replace("\n\n\n", "\n\n")
	return result.strip_edges()


static func convert_inline_markdown(p_line: String) -> String:
	if p_line.is_empty():
		return ""
	var out: String = ""
	var cursor: int = 0
	var length: int = p_line.length()

	while cursor < length:
		var tick_open: int = p_line.find("`", cursor)
		if tick_open < 0:
			out += convert_markdown_emphasis(p_line.substr(cursor))
			break
		var tick_close: int = p_line.find("`", tick_open + 1)
		if tick_close < 0:
			out += convert_markdown_emphasis(p_line.substr(cursor))
			break
		if tick_open > cursor:
			out += convert_markdown_emphasis(p_line.substr(cursor, tick_open - cursor))
		var code_inner: String = p_line.substr(tick_open + 1, tick_close - tick_open - 1)
		if code_inner.is_empty():
			out += "``"
		else:
			out += "[color=#ffd166]%s[/color]" % code_inner
		cursor = tick_close + 1

	return out


static func convert_markdown_emphasis(p_text: String) -> String:
	var with_bold: String = replace_markdown_delim(p_text, "**", "[b]", "[/b]", false)
	return replace_markdown_delim(with_bold, "*", "[i]", "[/i]", true)


static func replace_markdown_delim(
	p_text: String,
	p_delim: String,
	p_open_tag: String,
	p_close_tag: String,
	p_reject_edge_spaces: bool
) -> String:
	if not p_text.contains(p_delim):
		return p_text
	var dlen: int = p_delim.length()
	var out: String = ""
	var cursor: int = 0
	var length: int = p_text.length()

	while cursor < length:
		var open_idx: int = p_text.find(p_delim, cursor)
		if open_idx < 0:
			out += p_text.substr(cursor)
			break
		var close_idx: int = p_text.find(p_delim, open_idx + dlen)
		if close_idx < 0:
			out += p_text.substr(cursor)
			break
		var inner: String = p_text.substr(open_idx + dlen, close_idx - open_idx - dlen)
		var valid_inner: bool = not inner.is_empty()
		if valid_inner and p_reject_edge_spaces:
			if inner.begins_with(" ") or inner.ends_with(" ") or inner.begins_with("\t") or inner.ends_with("\t"):
				valid_inner = false
		if valid_inner:
			out += p_text.substr(cursor, open_idx - cursor)
			out += p_open_tag + inner + p_close_tag
			cursor = close_idx + dlen
		else:
			out += p_text.substr(cursor, (open_idx + dlen) - cursor)
			cursor = open_idx + dlen

	return out
