class_name StartupSequenceOverlay
extends RefCounted

const STARTUP_INTRO_Z_INDEX: int = 95
const STARTUP_INTRO_VEIL_SEC: float = 0.80
const STARTUP_INTRO_TITLE_DELAY_SEC: float = 0.36
const STARTUP_INTRO_TITLE_DURATION_SEC: float = 1.20
const STARTUP_INTRO_WAVE_DELAY_SEC: float = 0.56
const STARTUP_INTRO_WAVE_SEC: float = 1.44
const STARTUP_INTRO_PRIMARY_DELAY_SEC: float = 1.08
const STARTUP_INTRO_PRIMARY_DURATION_SEC: float = 1.08
const STARTUP_INTRO_SECONDARY_DELAY_SEC: float = 1.64
const STARTUP_INTRO_TOTAL_SEC: float = 3.00
const STARTUP_INTRO_TITLE_OFFSET_Y_PX: float = 22.0

const PHOTOSENSITIVITY_Z_INDEX: int = 110
const PHOTOSENSITIVITY_ICON_DELAY_SEC: float = 0.15
const PHOTOSENSITIVITY_ICON_DURATION_SEC: float = 0.85
const PHOTOSENSITIVITY_TITLE_DELAY_SEC: float = 0.55
const PHOTOSENSITIVITY_TITLE_DURATION_SEC: float = 0.80
const PHOTOSENSITIVITY_BODY_DELAY_SEC: float = 1.25
const PHOTOSENSITIVITY_BODY_DURATION_SEC: float = 1.00
const PHOTOSENSITIVITY_HINT_DELAY_SEC: float = 2.35
const PHOTOSENSITIVITY_HINT_DURATION_SEC: float = 0.65
const PHOTOSENSITIVITY_ENTRANCE_TOTAL_SEC: float = 3.00
const PHOTOSENSITIVITY_FADE_OUT_SEC: float = 0.35
const PHOTOSENSITIVITY_HINT_BREATH_SPEED: float = 1.6
const PHOTOSENSITIVITY_HINT_MIN_ALPHA: float = 0.45
const PHOTOSENSITIVITY_HINT_MAX_ALPHA: float = 0.95
const PHOTOSENSITIVITY_SIDE_MARGIN_PX: float = 48.0
const PHOTOSENSITIVITY_TITLE_FONT_SIZE: int = 50
const PHOTOSENSITIVITY_BODY_FONT_SIZE: int = 34
const PHOTOSENSITIVITY_HINT_FONT_SIZE: int = 28
const PHOTOSENSITIVITY_ICON_HEIGHT_PX: float = 176.0
const PHOTOSENSITIVITY_TITLE_TEXT: String = "AVISO DE FOTOSENSIBILIDAD"
const PHOTOSENSITIVITY_BODY_TEXT: String = "Este juego contiene destellos luminosos, patrones de alto contraste y efectos visuales rítmicos que pueden provocar molestias o crisis en personas con epilepsia fotosensible. Si experimentas mareos, alteraciones visuales o malestar, detén el juego de inmediato."
const PHOTOSENSITIVITY_HINT_TEXT: String = "TOCA PARA CONTINUAR"
const COLOR_PHOTOSENSITIVITY_AMBER: Color = Color(1.0, 0.78, 0.32, 1.0)
const COLOR_PHOTOSENSITIVITY_CYAN_GLOW: Color = Color(0.38, 0.92, 1.0, 0.22)
const COLOR_PHOTOSENSITIVITY_BODY: Color = Color(0.88, 0.92, 0.98, 1.0)
const COLOR_PHOTOSENSITIVITY_HINT: Color = Color(0.58, 0.62, 0.68, 1.0)
const MAX_CONTENT_WIDTH_BASE_PX: float = 960.0

static var _has_played_startup_intro: bool = false
static var _has_shown_photosensitivity_warning: bool = false

var _host: Control = null
var _font_registry: UiFontRegistry = null
var _intro_targets_cb: Callable = Callable()
var _intro_finished_cb: Callable = Callable()
var _click_sfx_cb: Callable = Callable()

var _is_playing_startup_intro: bool = false
var _intro_overlay: Control = null
var _intro_veil_rect: ColorRect = null
var _intro_wave_fx: Control = null
var _intro_tween: Tween = null
var _intro_wave_progress: float = 0.0
var _intro_wave_center: Vector2 = Vector2.ZERO

var _is_showing_photosensitivity_warning: bool = false
var _is_dismissing_photosensitivity_warning: bool = false
var _photosensitivity_input_ready: bool = false
var _photosensitivity_elapsed_sec: float = 0.0
var _photosensitivity_hint_phase: float = 0.0
var _photosensitivity_overlay: Control = null
var _photosensitivity_content: VBoxContainer = null
var _photosensitivity_icon: Control = null
var _photosensitivity_title_label: Label = null
var _photosensitivity_body_label: Label = null
var _photosensitivity_hint_label: Label = null
var _photosensitivity_tween: Tween = null


static func reset_for_tests() -> void:
	_has_played_startup_intro = false
	_has_shown_photosensitivity_warning = false


static func has_shown_photosensitivity_warning() -> bool:
	return _has_shown_photosensitivity_warning


static func has_played_startup_intro() -> bool:
	return _has_played_startup_intro


static func mark_completed() -> void:
	_has_played_startup_intro = true
	_has_shown_photosensitivity_warning = true


func setup(
	p_host: Control,
	p_font_registry: UiFontRegistry,
	p_intro_targets_cb: Callable,
	p_intro_finished_cb: Callable,
	p_click_sfx_cb: Callable
) -> void:
	_host = p_host
	_font_registry = p_font_registry
	_intro_targets_cb = p_intro_targets_cb
	_intro_finished_cb = p_intro_finished_cb
	_click_sfx_cb = p_click_sfx_cb


func set_font_registry(p_font_registry: UiFontRegistry) -> void:
	_font_registry = p_font_registry


func is_showing_photosensitivity_warning() -> bool:
	return _is_showing_photosensitivity_warning


func is_playing_startup_intro() -> bool:
	return _is_playing_startup_intro


func get_intro_wave_progress() -> float:
	return _intro_wave_progress


func get_photosensitivity_elapsed_sec() -> float:
	return _photosensitivity_elapsed_sec


func get_photosensitivity_overlay() -> Control:
	return _photosensitivity_overlay


func can_continue_from_photosensitivity_warning() -> bool:
	return (
		_is_showing_photosensitivity_warning
		and _photosensitivity_input_ready
		and not _is_dismissing_photosensitivity_warning
	)


func start_sequence_if_needed(p_returning_to_selector: bool, p_viewport_size: Vector2) -> void:
	if p_returning_to_selector:
		mark_completed()
	elif not _has_played_startup_intro:
		if not _has_shown_photosensitivity_warning:
			start_photosensitivity_warning(p_viewport_size)
		else:
			start_startup_intro()


func start_photosensitivity_warning(p_viewport_size: Vector2) -> void:
	if _host == null:
		return
	_has_shown_photosensitivity_warning = true
	_is_showing_photosensitivity_warning = true
	_is_dismissing_photosensitivity_warning = false
	_photosensitivity_input_ready = false
	_photosensitivity_elapsed_sec = 0.0
	_photosensitivity_hint_phase = 0.0
	_kill_photosensitivity_tweens()
	if _photosensitivity_overlay != null:
		_photosensitivity_overlay.queue_free()
		_photosensitivity_overlay = null

	_photosensitivity_overlay = Control.new()
	_photosensitivity_overlay.name = "PhotosensitivityWarningOverlay"
	_photosensitivity_overlay.z_index = PHOTOSENSITIVITY_Z_INDEX
	_photosensitivity_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_host.add_child(_photosensitivity_overlay)
	_photosensitivity_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var black_rect: ColorRect = ColorRect.new()
	black_rect.name = "PhotosensitivityBlackBackground"
	black_rect.color = Color(0.0, 0.0, 0.0, 1.0)
	black_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_photosensitivity_overlay.add_child(black_rect)
	black_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_photosensitivity_content = VBoxContainer.new()
	_photosensitivity_content.name = "PhotosensitivityContent"
	_photosensitivity_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_photosensitivity_content.alignment = BoxContainer.ALIGNMENT_CENTER
	_photosensitivity_content.add_theme_constant_override("separation", 40)
	_photosensitivity_content.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_photosensitivity_overlay.add_child(_photosensitivity_content)
	_photosensitivity_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_photosensitivity_content.offset_left = PHOTOSENSITIVITY_SIDE_MARGIN_PX
	_photosensitivity_content.offset_right = -PHOTOSENSITIVITY_SIDE_MARGIN_PX

	_photosensitivity_icon = Control.new()
	_photosensitivity_icon.name = "PhotosensitivityWarningIcon"
	_photosensitivity_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_photosensitivity_icon.custom_minimum_size = Vector2(0.0, PHOTOSENSITIVITY_ICON_HEIGHT_PX)
	_photosensitivity_icon.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_photosensitivity_icon.scale = Vector2(0.88, 0.88)
	_photosensitivity_icon.draw.connect(_draw_photosensitivity_icon)
	_photosensitivity_content.add_child(_photosensitivity_icon)

	_photosensitivity_title_label = Label.new()
	_photosensitivity_title_label.name = "PhotosensitivityTitle"
	_photosensitivity_title_label.text = PHOTOSENSITIVITY_TITLE_TEXT
	_photosensitivity_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_photosensitivity_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_photosensitivity_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_photosensitivity_title_label.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_photosensitivity_content.add_child(_photosensitivity_title_label)

	_photosensitivity_body_label = Label.new()
	_photosensitivity_body_label.name = "PhotosensitivityBody"
	_photosensitivity_body_label.text = PHOTOSENSITIVITY_BODY_TEXT
	_photosensitivity_body_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_photosensitivity_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_photosensitivity_body_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_photosensitivity_body_label.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_photosensitivity_content.add_child(_photosensitivity_body_label)

	_photosensitivity_hint_label = Label.new()
	_photosensitivity_hint_label.name = "PhotosensitivityHint"
	_photosensitivity_hint_label.text = PHOTOSENSITIVITY_HINT_TEXT
	_photosensitivity_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_photosensitivity_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_photosensitivity_hint_label.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_photosensitivity_content.add_child(_photosensitivity_hint_label)

	if _font_registry != null:
		_font_registry.apply_global_font_override(_photosensitivity_title_label, 0)
		_font_registry.apply_global_font_override(_photosensitivity_body_label, 0)
		_font_registry.apply_global_font_override(_photosensitivity_hint_label, 0)
	_photosensitivity_title_label.add_theme_font_size_override("font_size", PHOTOSENSITIVITY_TITLE_FONT_SIZE)
	_photosensitivity_title_label.add_theme_color_override("font_color", COLOR_PHOTOSENSITIVITY_AMBER)
	_photosensitivity_title_label.add_theme_constant_override("outline_size", 3)
	_photosensitivity_title_label.add_theme_color_override("font_outline_color", COLOR_PHOTOSENSITIVITY_AMBER)
	_photosensitivity_body_label.add_theme_font_size_override("font_size", PHOTOSENSITIVITY_BODY_FONT_SIZE)
	_photosensitivity_body_label.add_theme_color_override("font_color", COLOR_PHOTOSENSITIVITY_BODY)
	_photosensitivity_body_label.add_theme_constant_override("line_spacing", 10)
	_photosensitivity_hint_label.add_theme_font_size_override("font_size", PHOTOSENSITIVITY_HINT_FONT_SIZE)
	_photosensitivity_hint_label.add_theme_color_override("font_color", COLOR_PHOTOSENSITIVITY_HINT)

	_photosensitivity_overlay.move_to_front()
	sync_photosensitivity_content_margins(p_viewport_size)
	_launch_photosensitivity_entrance_tween.call_deferred()


func _launch_photosensitivity_entrance_tween() -> void:
	if (
		_host == null
		or not _is_showing_photosensitivity_warning
		or _is_dismissing_photosensitivity_warning
		or not _host.is_inside_tree()
	):
		return

	if _photosensitivity_icon != null:
		_photosensitivity_icon.pivot_offset = _photosensitivity_icon.size * 0.5

	_photosensitivity_tween = _host.create_tween()
	_photosensitivity_tween.set_parallel(true)

	if _photosensitivity_icon != null:
		_photosensitivity_tween.tween_property(
			_photosensitivity_icon,
			"modulate:a",
			1.0,
			PHOTOSENSITIVITY_ICON_DURATION_SEC
		).set_delay(PHOTOSENSITIVITY_ICON_DELAY_SEC).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_photosensitivity_tween.tween_property(
			_photosensitivity_icon,
			"scale",
			Vector2.ONE,
			PHOTOSENSITIVITY_ICON_DURATION_SEC
		).set_delay(PHOTOSENSITIVITY_ICON_DELAY_SEC).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)

	if _photosensitivity_title_label != null:
		_photosensitivity_tween.tween_property(
			_photosensitivity_title_label,
			"modulate:a",
			1.0,
			PHOTOSENSITIVITY_TITLE_DURATION_SEC
		).set_delay(PHOTOSENSITIVITY_TITLE_DELAY_SEC).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	if _photosensitivity_body_label != null:
		_photosensitivity_tween.tween_property(
			_photosensitivity_body_label,
			"modulate:a",
			1.0,
			PHOTOSENSITIVITY_BODY_DURATION_SEC
		).set_delay(PHOTOSENSITIVITY_BODY_DELAY_SEC).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	if _photosensitivity_hint_label != null:
		_photosensitivity_tween.tween_property(
			_photosensitivity_hint_label,
			"modulate:a",
			PHOTOSENSITIVITY_HINT_MAX_ALPHA,
			PHOTOSENSITIVITY_HINT_DURATION_SEC
		).set_delay(PHOTOSENSITIVITY_HINT_DELAY_SEC).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	_photosensitivity_tween.tween_interval(PHOTOSENSITIVITY_ENTRANCE_TOTAL_SEC)
	_photosensitivity_tween.chain().tween_callback(_on_photosensitivity_entrance_finished)


func _on_photosensitivity_entrance_finished() -> void:
	_photosensitivity_tween = null
	if _is_showing_photosensitivity_warning and not _is_dismissing_photosensitivity_warning:
		if _photosensitivity_icon != null:
			_photosensitivity_icon.modulate = Color(1.0, 1.0, 1.0, 1.0)
			_photosensitivity_icon.scale = Vector2.ONE
		if _photosensitivity_title_label != null:
			_photosensitivity_title_label.modulate = Color(1.0, 1.0, 1.0, 1.0)
		if _photosensitivity_body_label != null:
			_photosensitivity_body_label.modulate = Color(1.0, 1.0, 1.0, 1.0)
		if _photosensitivity_hint_label != null:
			_photosensitivity_hint_label.modulate = Color(1.0, 1.0, 1.0, PHOTOSENSITIVITY_HINT_MAX_ALPHA)
		_photosensitivity_hint_phase = 0.0
		_photosensitivity_input_ready = true


func step(p_delta: float) -> void:
	if not _is_showing_photosensitivity_warning:
		return
	_photosensitivity_elapsed_sec += p_delta
	if (
		not _photosensitivity_input_ready
		and not _is_dismissing_photosensitivity_warning
		and _photosensitivity_elapsed_sec >= (PHOTOSENSITIVITY_ENTRANCE_TOTAL_SEC + 0.25)
	):
		_on_photosensitivity_entrance_finished()

	if (
		_photosensitivity_input_ready
		and not _is_dismissing_photosensitivity_warning
		and _photosensitivity_hint_label != null
	):
		_photosensitivity_hint_phase += p_delta * PHOTOSENSITIVITY_HINT_BREATH_SPEED
		var breath_wave: float = 0.5 + (0.5 * cos(_photosensitivity_hint_phase))
		var hint_alpha: float = lerpf(
			PHOTOSENSITIVITY_HINT_MIN_ALPHA,
			PHOTOSENSITIVITY_HINT_MAX_ALPHA,
			breath_wave
		)
		_photosensitivity_hint_label.modulate = Color(1.0, 1.0, 1.0, hint_alpha)


func handle_input(p_event: InputEvent, p_viewport: Viewport) -> bool:
	if not _is_showing_photosensitivity_warning:
		return false
	if p_event == null:
		return true
	var is_continue: bool = false
	if p_event is InputEventScreenTouch:
		is_continue = (p_event as InputEventScreenTouch).pressed
	elif p_event is InputEventMouseButton:
		var mb: InputEventMouseButton = p_event as InputEventMouseButton
		is_continue = mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT
	elif p_event.is_action_pressed(&"ui_accept") and not p_event.is_echo():
		is_continue = true

	if p_viewport != null:
		p_viewport.set_input_as_handled()

	if is_continue:
		request_continue_from_photosensitivity_warning()
	return true


func request_continue_from_photosensitivity_warning() -> bool:
	if not can_continue_from_photosensitivity_warning() or _host == null:
		return false
	_is_dismissing_photosensitivity_warning = true
	_kill_photosensitivity_tweens()

	if _click_sfx_cb.is_valid():
		_click_sfx_cb.call()

	_photosensitivity_tween = _host.create_tween()
	if _photosensitivity_content != null:
		_photosensitivity_tween.tween_property(
			_photosensitivity_content,
			"modulate:a",
			0.0,
			PHOTOSENSITIVITY_FADE_OUT_SEC
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		_photosensitivity_tween.tween_interval(PHOTOSENSITIVITY_FADE_OUT_SEC)
	_photosensitivity_tween.tween_callback(_finish_photosensitivity_warning)
	return true


func _finish_photosensitivity_warning() -> void:
	if not _is_showing_photosensitivity_warning:
		return
	_is_showing_photosensitivity_warning = false
	_is_dismissing_photosensitivity_warning = false
	_photosensitivity_input_ready = false
	_photosensitivity_tween = null

	if not _has_played_startup_intro:
		start_startup_intro()

	if _photosensitivity_overlay != null:
		var overlay_to_free: Control = _photosensitivity_overlay
		_photosensitivity_overlay = null
		_photosensitivity_content = null
		_photosensitivity_icon = null
		_photosensitivity_title_label = null
		_photosensitivity_body_label = null
		_photosensitivity_hint_label = null
		overlay_to_free.queue_free()


func _kill_photosensitivity_tweens() -> void:
	if _photosensitivity_tween != null:
		_photosensitivity_tween.kill()
		_photosensitivity_tween = null


func _draw_photosensitivity_icon() -> void:
	if _photosensitivity_icon == null:
		return
	var icon_size: Vector2 = _photosensitivity_icon.size
	var tri_h: float = minf(icon_size.y, PHOTOSENSITIVITY_ICON_HEIGHT_PX) * 0.92
	var tri_w: float = tri_h * 1.12
	var center_x: float = icon_size.x * 0.5
	var top_y: float = (icon_size.y - tri_h) * 0.5
	var p_top: Vector2 = Vector2(center_x, top_y)
	var p_right: Vector2 = Vector2(center_x + (tri_w * 0.5), top_y + tri_h)
	var p_left: Vector2 = Vector2(center_x - (tri_w * 0.5), top_y + tri_h)

	var fill_pts: PackedVector2Array = PackedVector2Array([p_top, p_right, p_left])
	_photosensitivity_icon.draw_colored_polygon(
		fill_pts,
		Color(COLOR_PHOTOSENSITIVITY_AMBER.r, COLOR_PHOTOSENSITIVITY_AMBER.g, COLOR_PHOTOSENSITIVITY_AMBER.b, 0.10)
	)

	var outline_pts: PackedVector2Array = PackedVector2Array([p_top, p_right, p_left, p_top])
	_photosensitivity_icon.draw_polyline(outline_pts, COLOR_PHOTOSENSITIVITY_CYAN_GLOW, 14.0, true)
	_photosensitivity_icon.draw_polyline(outline_pts, COLOR_PHOTOSENSITIVITY_AMBER, 6.0, true)

	var bar_top: Vector2 = Vector2(center_x, top_y + (tri_h * 0.36))
	var bar_bottom: Vector2 = Vector2(center_x, top_y + (tri_h * 0.68))
	_photosensitivity_icon.draw_line(bar_top, bar_bottom, COLOR_PHOTOSENSITIVITY_AMBER, tri_h * 0.085, true)
	_photosensitivity_icon.draw_circle(bar_top, tri_h * 0.0425, COLOR_PHOTOSENSITIVITY_AMBER)
	_photosensitivity_icon.draw_circle(bar_bottom, tri_h * 0.0425, COLOR_PHOTOSENSITIVITY_AMBER)
	_photosensitivity_icon.draw_circle(
		Vector2(center_x, top_y + (tri_h * 0.82)),
		tri_h * 0.055,
		COLOR_PHOTOSENSITIVITY_AMBER
	)


func start_startup_intro() -> void:
	if _host == null:
		return
	_has_played_startup_intro = true
	_is_playing_startup_intro = true
	_intro_wave_progress = 0.0

	if _intro_tween != null:
		_intro_tween.kill()
		_intro_tween = null
	if _intro_overlay != null:
		_intro_overlay.queue_free()
		_intro_overlay = null
		_intro_veil_rect = null
		_intro_wave_fx = null

	_intro_overlay = Control.new()
	_intro_overlay.name = "StartupIntroOverlay"
	_intro_overlay.z_index = STARTUP_INTRO_Z_INDEX
	_intro_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_host.add_child(_intro_overlay)
	_intro_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_intro_veil_rect = ColorRect.new()
	_intro_veil_rect.name = "StartupIntroVeil"
	_intro_veil_rect.color = Color(0.01, 0.02, 0.06, 1.0)
	_intro_veil_rect.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_intro_veil_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro_overlay.add_child(_intro_veil_rect)
	_intro_veil_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_intro_wave_fx = Control.new()
	_intro_wave_fx.name = "StartupIntroWaveFx"
	_intro_wave_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro_wave_fx.draw.connect(_draw_intro_wave)
	_intro_overlay.add_child(_intro_wave_fx)
	_intro_wave_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var targets: Dictionary = {}
	if _intro_targets_cb.is_valid():
		var raw_targets: Variant = _intro_targets_cb.call()
		if raw_targets is Dictionary:
			targets = raw_targets as Dictionary

	var title_node: Control = targets.get("title", null) as Control
	var primary_node: Control = targets.get("primary", null) as Control
	var secondary_node: Control = targets.get("secondary", null) as Control

	var title_base_y: float = 0.0
	if title_node != null:
		title_base_y = title_node.position.y
		title_node.pivot_offset = title_node.size * 0.5
		title_node.modulate = Color(1.0, 1.0, 1.0, 0.0)
		title_node.scale = Vector2(0.94, 0.94)
		title_node.position.y = title_base_y + STARTUP_INTRO_TITLE_OFFSET_Y_PX
		var title_rect: Rect2 = title_node.get_global_rect()
		_intro_wave_center = (title_rect.position + (title_rect.size * 0.5)) - _host.global_position
	else:
		_intro_wave_center = Vector2(_host.size.x * 0.5, _host.size.y * 0.30)

	if primary_node != null:
		primary_node.pivot_offset = primary_node.size * 0.5
		primary_node.modulate = Color(1.0, 1.0, 1.0, 0.0)
		primary_node.scale = Vector2(0.94, 0.94)

	if secondary_node != null:
		secondary_node.modulate = Color(1.0, 1.0, 1.0, 0.0)

	_launch_startup_intro_tween.call_deferred(title_node, title_base_y, primary_node, secondary_node)


func _launch_startup_intro_tween(
	p_title_node: Control,
	p_title_base_y: float,
	p_primary_node: Control,
	p_secondary_node: Control
) -> void:
	if _host == null or not _is_playing_startup_intro or not _host.is_inside_tree():
		return

	var tree: SceneTree = _host.get_tree()
	if tree != null:
		await tree.process_frame
	if _host == null or not _is_playing_startup_intro or not _host.is_inside_tree():
		return

	_intro_tween = _host.create_tween()
	_intro_tween.set_parallel(true)

	if _intro_veil_rect != null:
		_intro_tween.tween_property(
			_intro_veil_rect,
			"modulate:a",
			0.0,
			STARTUP_INTRO_VEIL_SEC
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	if p_title_node != null:
		_intro_tween.tween_property(
			p_title_node,
			"modulate:a",
			1.0,
			STARTUP_INTRO_TITLE_DURATION_SEC
		).set_delay(STARTUP_INTRO_TITLE_DELAY_SEC).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
		_intro_tween.tween_property(
			p_title_node,
			"scale",
			Vector2.ONE,
			STARTUP_INTRO_TITLE_DURATION_SEC
		).set_delay(STARTUP_INTRO_TITLE_DELAY_SEC).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
		_intro_tween.tween_property(
			p_title_node,
			"position:y",
			p_title_base_y,
			STARTUP_INTRO_TITLE_DURATION_SEC
		).set_delay(STARTUP_INTRO_TITLE_DELAY_SEC).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)

	_intro_tween.tween_method(
		_set_intro_wave_progress,
		0.0,
		1.0,
		STARTUP_INTRO_WAVE_SEC
	).set_delay(STARTUP_INTRO_WAVE_DELAY_SEC).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	if p_primary_node != null:
		_intro_tween.tween_property(
			p_primary_node,
			"modulate:a",
			1.0,
			STARTUP_INTRO_PRIMARY_DURATION_SEC
		).set_delay(STARTUP_INTRO_PRIMARY_DELAY_SEC).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_intro_tween.tween_property(
			p_primary_node,
			"scale",
			Vector2.ONE,
			STARTUP_INTRO_PRIMARY_DURATION_SEC
		).set_delay(STARTUP_INTRO_PRIMARY_DELAY_SEC).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	if p_secondary_node != null:
		_intro_tween.tween_property(
			p_secondary_node,
			"modulate:a",
			1.0,
			STARTUP_INTRO_TOTAL_SEC - STARTUP_INTRO_SECONDARY_DELAY_SEC
		).set_delay(STARTUP_INTRO_SECONDARY_DELAY_SEC).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	_intro_tween.tween_interval(STARTUP_INTRO_TOTAL_SEC)
	_intro_tween.chain().tween_callback(_finish_startup_intro)


func _set_intro_wave_progress(p_progress: float) -> void:
	_intro_wave_progress = clampf(p_progress, 0.0, 1.0)
	if _intro_wave_fx != null:
		_intro_wave_fx.queue_redraw()


func _draw_intro_wave() -> void:
	if _intro_wave_fx == null:
		return
	if _intro_wave_progress <= 0.001 or _intro_wave_progress >= 0.999:
		return

	var t: float = _intro_wave_progress
	var fade: float = pow(1.0 - t, 1.65)
	var base_radius: float = lerpf(24.0, 340.0, t)
	var inner_radius: float = lerpf(12.0, 235.0, t)

	var core_alpha: float = fade * 0.14
	if core_alpha > 0.005:
		_intro_wave_fx.draw_circle(
			_intro_wave_center,
			lerpf(42.0, 165.0, t),
			Color(0.32, 0.92, 1.0, core_alpha)
		)

	_intro_wave_fx.draw_arc(
		_intro_wave_center,
		base_radius,
		0.0,
		TAU,
		56,
		Color(0.24, 0.88, 1.0, fade * 0.24),
		lerpf(22.0, 6.0, t),
		true
	)
	_intro_wave_fx.draw_arc(
		_intro_wave_center,
		base_radius,
		0.0,
		TAU,
		56,
		Color(0.68, 0.99, 1.0, fade * 0.62),
		lerpf(4.2, 1.4, t),
		true
	)

	_intro_wave_fx.draw_arc(
		_intro_wave_center,
		inner_radius,
		0.0,
		TAU,
		48,
		Color(0.78, 0.42, 1.0, fade * 0.30),
		lerpf(6.0, 1.8, t),
		true
	)


func _finish_startup_intro() -> void:
	_is_playing_startup_intro = false
	_intro_wave_progress = 1.0
	_intro_tween = null

	if _intro_finished_cb.is_valid():
		_intro_finished_cb.call()

	if _intro_overlay != null:
		var overlay_to_free: Control = _intro_overlay
		_intro_overlay = null
		_intro_veil_rect = null
		_intro_wave_fx = null
		overlay_to_free.queue_free()


func sync_photosensitivity_content_margins(p_vp_size: Vector2) -> void:
	if _photosensitivity_content == null:
		return
	var max_text_w: float = minf(p_vp_size.x - (PHOTOSENSITIVITY_SIDE_MARGIN_PX * 2.0), MAX_CONTENT_WIDTH_BASE_PX)
	var side_margin: float = maxf(PHOTOSENSITIVITY_SIDE_MARGIN_PX, (p_vp_size.x - max_text_w) * 0.5)
	_photosensitivity_content.offset_left = side_margin
	_photosensitivity_content.offset_right = -side_margin


func sync_viewport_bounds(p_explicit_size: Vector2, p_vp_size: Vector2) -> void:
	_apply_full_bleed(_photosensitivity_overlay, p_explicit_size)
	if _photosensitivity_overlay != null:
		sync_photosensitivity_content_margins(p_vp_size)
	_apply_full_bleed(_intro_overlay, p_explicit_size)


static func _apply_full_bleed(p_ctrl: Control, p_explicit_size: Vector2) -> void:
	if p_ctrl == null:
		return
	if p_explicit_size.x > 1.0 and p_explicit_size.y > 1.0:
		p_ctrl.set_anchors_preset(Control.PRESET_TOP_LEFT)
		p_ctrl.position = Vector2.ZERO
		p_ctrl.size = p_explicit_size
	else:
		p_ctrl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func cleanup() -> void:
	_kill_photosensitivity_tweens()
	if _intro_tween != null:
		_intro_tween.kill()
		_intro_tween = null
