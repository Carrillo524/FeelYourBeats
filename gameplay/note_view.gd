class_name NoteView
extends Control

const DEFAULT_HEAD_HEIGHT_PX: float = 36.0
const HORIZONTAL_PADDING_PX: float = 8.0
const HOLD_INNER_BEAM_IDLE_RATIO: float = 0.74
const HOLD_TOP_FADE_PX: float = 22.0
const HOLD_TOP_SOFT_TAPER: float = 0.88
const HOLD_ELASTIC_PULSE_HZ: float = 2.5
const HOLD_ACTIVE_WIDTH_MIN_RATIO: float = 0.82
const HOLD_ACTIVE_WIDTH_RANGE_RATIO: float = 0.13

const MOTION_FEATHER_MIN_MULTIPLIER: int = 3
const MOTION_FEATHER_INNER_COLOR: Color = Color(0.45, 0.96, 1.0, 0.16)
const MOTION_FEATHER_OUTER_COLOR: Color = Color(0.32, 0.88, 1.0, 0.07)

const HEAD_IDLE_COLOR: Color = Color(0.35, 0.95, 1.0, 1.0)
const HEAD_HOLD_ACTIVE_COLOR: Color = Color(0.45, 1.0, 0.94, 1.0)

static var _shared_hold_idle_texture: GradientTexture2D = null
static var _shared_hold_active_texture: GradientTexture2D = null
static var _shared_hold_beam_texture: GradientTexture2D = null
static var _shared_hold_tail_cap_texture: GradientTexture2D = null

var note_data: NoteData = null
var lane_width: float = 200.0
var scroll_speed_px_per_sec: float = 550.0
var speed_multiplier: int = 1

var _motion_feather_outer_rect: ColorRect = null
var _motion_feather_inner_rect: ColorRect = null
var _head_rect: ColorRect = null
var _is_hold_visible: bool = false
var _is_hold_active: bool = false
var _hold_pulse_phase: float = 0.0
var _current_tail_height_px: float = 0.0
var _current_inner_beam_width_px: float = 0.0
var _current_outer_glow_width_px: float = 0.0
var _current_motion_feather_height_px: float = 0.0
var _motion_feather_cached_width: float = -1.0
var _motion_feather_cached_speed: float = -1.0
var _motion_feather_cached_visible: bool = false

var _quad_pts_buf: PackedVector2Array = PackedVector2Array()
var _quad_cols_buf: PackedColorArray = PackedColorArray()
var _quad_uvs_buf: PackedVector2Array = PackedVector2Array([
	Vector2(0.0, 0.0),
	Vector2(1.0, 0.0),
	Vector2(1.0, 1.0),
	Vector2(0.0, 1.0),
])


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_quad_pts_buf.resize(4)
	_quad_cols_buf.resize(4)
	_ensure_shared_textures()
	_ensure_visual_nodes()


func _ready() -> void:
	_ensure_shared_textures()
	_ensure_visual_nodes()


func _draw() -> void:
	if not _is_hold_visible or _current_tail_height_px <= 0.5:
		return
	var active_tex: GradientTexture2D = _shared_hold_active_texture if _is_hold_active else _shared_hold_idle_texture
	if active_tex == null:
		return

	var cx: float = lane_width * 0.5
	var tail_h: float = _current_tail_height_px
	var top_fade_h: float = minf(HOLD_TOP_FADE_PX, tail_h * 0.45)
	var fade_end_y: float = minf(0.0, -(tail_h - top_fade_h))
	var tail_top_y: float = -tail_h

	# Idle: narrower (~74% of lane_width, centered) with softer 3-tier glow.
	# Holding: smooth elastic breathing oscillating 82%..95% of lane_width at ~2.5 Hz
	# centered on lane_center_x, preserving soft translucent 3-tier glow.
	var ribbon_w: float = _compute_current_hold_ribbon_width()
	var ribbon_hw: float = ribbon_w * 0.5
	var alpha_mod: float = get_active_hold_alpha_mod()

	_draw_diffused_beam_body(cx, ribbon_hw, fade_end_y, tail_top_y, active_tex, alpha_mod)


func _draw_diffused_beam_body(
	p_cx: float,
	p_hw: float,
	p_fade_end_y: float,
	p_tail_top_y: float,
	p_texture: GradientTexture2D,
	p_alpha_mod: float
) -> void:
	var c_bottom: Color = Color(1.0, 1.0, 1.0, p_alpha_mod)
	var c_upper_body: Color = Color(1.0, 1.0, 1.0, p_alpha_mod * 0.96)
	var c_zero: Color = Color(1.0, 1.0, 1.0, 0.0)

	# Main continuous 3-tier diffused ribbon body (y = 0 up to p_fade_end_y, zero hard steps)
	if p_fade_end_y < -0.25:
		_quad_pts_buf[0] = Vector2(p_cx - p_hw, p_fade_end_y)
		_quad_pts_buf[1] = Vector2(p_cx + p_hw, p_fade_end_y)
		_quad_pts_buf[2] = Vector2(p_cx + p_hw, 0.0)
		_quad_pts_buf[3] = Vector2(p_cx - p_hw, 0.0)
		_quad_cols_buf[0] = c_upper_body
		_quad_cols_buf[1] = c_upper_body
		_quad_cols_buf[2] = c_bottom
		_quad_cols_buf[3] = c_bottom
		draw_polygon(_quad_pts_buf, _quad_cols_buf, _quad_uvs_buf, p_texture)

	# Gradual softened top fade (~22 px) with subtle organic taper
	if p_tail_top_y < p_fade_end_y - 0.15:
		var top_hw: float = p_hw * HOLD_TOP_SOFT_TAPER
		_quad_pts_buf[0] = Vector2(p_cx - top_hw, p_tail_top_y)
		_quad_pts_buf[1] = Vector2(p_cx + top_hw, p_tail_top_y)
		_quad_pts_buf[2] = Vector2(p_cx + p_hw, p_fade_end_y)
		_quad_pts_buf[3] = Vector2(p_cx - p_hw, p_fade_end_y)
		_quad_cols_buf[0] = c_zero
		_quad_cols_buf[1] = c_zero
		_quad_cols_buf[2] = c_upper_body
		_quad_cols_buf[3] = c_upper_body
		draw_polygon(_quad_pts_buf, _quad_cols_buf, _quad_uvs_buf, p_texture)


func setup(
	p_note: NoteData,
	p_lane_width: float,
	p_scroll_speed_px_per_sec: float,
	p_speed_multiplier: int = 1
) -> void:
	_ensure_shared_textures()
	_ensure_visual_nodes()
	note_data = p_note
	lane_width = maxf(1.0, p_lane_width)
	scroll_speed_px_per_sec = maxf(1.0, p_scroll_speed_px_per_sec)
	speed_multiplier = maxi(1, p_speed_multiplier)

	if note_data == null:
		reset_for_pool()
		return

	var visual_width: float = maxf(4.0, lane_width - (HORIZONTAL_PADDING_PX * 2.0))
	size = Vector2(lane_width, DEFAULT_HEAD_HEIGHT_PX)

	_head_rect.position = Vector2(HORIZONTAL_PADDING_PX, -DEFAULT_HEAD_HEIGHT_PX * 0.5)
	_head_rect.size = Vector2(visual_width, DEFAULT_HEAD_HEIGHT_PX)
	_head_rect.color = HEAD_IDLE_COLOR

	if note_data.is_hold():
		var full_tail_height_px: float = maxf(0.0, note_data.duration_sec) * scroll_speed_px_per_sec
		_is_hold_visible = true
		_update_hold_body_geometry(full_tail_height_px, false, 0.0)
	else:
		_hide_and_clear_hold_layers()

	_update_motion_feather(visual_width, false)
	visible = true


func set_speed_multiplier(p_multiplier: int) -> void:
	speed_multiplier = maxi(1, p_multiplier)
	if note_data != null:
		var visual_width: float = maxf(4.0, lane_width - (HORIZONTAL_PADDING_PX * 2.0))
		_update_motion_feather(visual_width, _is_hold_active)


func update_position(p_dsp_time_sec: float, p_hit_line_y: float, p_is_holding: bool = false) -> void:
	if note_data == null:
		return

	position.x = float(note_data.lane) * lane_width
	var hold_elapsed_sec: float = maxf(0.0, p_dsp_time_sec - note_data.time_sec)
	var elastic_wave: float = (0.5 - (0.5 * cos(hold_elapsed_sec * TAU * HOLD_ELASTIC_PULSE_HZ))) if p_is_holding else 0.0
	var visual_width: float = maxf(4.0, lane_width - (HORIZONTAL_PADDING_PX * 2.0))

	if p_is_holding and note_data.is_hold():
		position.y = p_hit_line_y
		var end_time_sec: float = note_data.time_sec + maxf(0.0, note_data.duration_sec)
		var remaining_sec: float = maxf(0.0, end_time_sec - p_dsp_time_sec)
		var remaining_tail_height_px: float = remaining_sec * scroll_speed_px_per_sec
		if _head_rect.color != HEAD_HOLD_ACTIVE_COLOR:
			_head_rect.color = HEAD_HOLD_ACTIVE_COLOR
		_update_hold_body_geometry(remaining_tail_height_px, true, elastic_wave)
		_update_motion_feather(visual_width, true)
	else:
		position.y = p_hit_line_y - (note_data.time_sec - p_dsp_time_sec) * scroll_speed_px_per_sec
		if _head_rect.color != HEAD_IDLE_COLOR:
			_head_rect.color = HEAD_IDLE_COLOR
		if note_data.is_hold():
			var full_tail_height_px: float = maxf(0.0, note_data.duration_sec) * scroll_speed_px_per_sec
			_update_hold_body_geometry(full_tail_height_px, false, 0.0)
		_update_motion_feather(visual_width, false)


func reset_for_pool() -> void:
	note_data = null
	speed_multiplier = 1
	visible = false
	position = Vector2.ZERO
	_hide_and_clear_hold_layers()
	_hide_and_clear_motion_feather()


func get_tail_height_px() -> float:
	return _current_tail_height_px


func get_hold_glow_width_px() -> float:
	return _current_outer_glow_width_px


func get_hold_inner_beam_width_px() -> float:
	return _current_inner_beam_width_px


func get_active_hold_alpha_mod() -> float:
	return 1.0


func _compute_current_hold_ribbon_width() -> float:
	if not _is_hold_active:
		return lane_width * HOLD_INNER_BEAM_IDLE_RATIO
	var wave: float = clampf(_hold_pulse_phase, 0.0, 1.0)
	var active_ratio: float = clampf(
		HOLD_ACTIVE_WIDTH_MIN_RATIO + (HOLD_ACTIVE_WIDTH_RANGE_RATIO * wave),
		HOLD_ACTIVE_WIDTH_MIN_RATIO,
		0.95
	)
	return lane_width * active_ratio


func get_note_head_width_px() -> float:
	if _head_rect != null and _head_rect.size.x > 0.0:
		return _head_rect.size.x
	return _compute_note_head_width()


static func uses_flat_top_hold_ribbon() -> bool:
	return true


func _compute_note_head_width() -> float:
	return maxf(4.0, lane_width - (HORIZONTAL_PADDING_PX * 2.0))


func is_hold_glow_visible() -> bool:
	return _is_hold_visible and _current_tail_height_px > 0.5


func is_hold_actively_consuming() -> bool:
	return _is_hold_visible and _is_hold_active


func get_hold_beam_texture() -> GradientTexture2D:
	return _shared_hold_active_texture if _is_hold_active else _shared_hold_idle_texture


func get_hold_idle_texture() -> GradientTexture2D:
	return _shared_hold_idle_texture


func get_hold_active_texture() -> GradientTexture2D:
	return _shared_hold_active_texture


func get_hold_tail_cap_texture() -> GradientTexture2D:
	return _shared_hold_tail_cap_texture


func is_motion_feather_visible() -> bool:
	return (
		_motion_feather_outer_rect != null
		and _motion_feather_outer_rect.visible
		and _motion_feather_inner_rect != null
		and _motion_feather_inner_rect.visible
	)


func get_motion_feather_height_px() -> float:
	return _current_motion_feather_height_px


static func _ensure_shared_textures() -> void:
	if _shared_hold_idle_texture == null:
		# 3-tier smooth horizontal gradient (idle: softer translucent cyan halo -> dim neon cyan -> soft white-cyan core)
		var idle_tex: GradientTexture2D = _create_gradient_texture(
			PackedFloat32Array([0.0, 0.16, 0.36, 0.50, 0.64, 0.84, 1.0]),
			PackedColorArray([
				Color(0.16, 0.82, 0.96, 0.0),
				Color(0.16, 0.82, 0.96, 0.28),
				Color(0.26, 0.92, 0.98, 0.50),
				Color(0.80, 0.98, 1.0, 0.72),
				Color(0.26, 0.92, 0.98, 0.50),
				Color(0.16, 0.82, 0.96, 0.28),
				Color(0.16, 0.82, 0.96, 0.0),
			]),
			GradientTexture2D.FILL_LINEAR,
			Vector2(0.0, 0.5),
			Vector2(1.0, 0.5),
			64,
			8
		)
		_shared_hold_idle_texture = idle_tex
		_shared_hold_beam_texture = idle_tex

	if _shared_hold_active_texture == null:
		# 3-tier smooth horizontal gradient (holding: soft translucent sides -> neon cyan -> soft white-cyan core)
		_shared_hold_active_texture = _create_gradient_texture(
			PackedFloat32Array([0.0, 0.15, 0.34, 0.50, 0.66, 0.85, 1.0]),
			PackedColorArray([
				Color(0.18, 0.88, 0.98, 0.0),
				Color(0.18, 0.88, 0.98, 0.34),
				Color(0.28, 0.94, 1.0, 0.58),
				Color(0.88, 0.99, 1.0, 0.86),
				Color(0.28, 0.94, 1.0, 0.58),
				Color(0.18, 0.88, 0.98, 0.34),
				Color(0.18, 0.88, 0.98, 0.0),
			]),
			GradientTexture2D.FILL_LINEAR,
			Vector2(0.0, 0.5),
			Vector2(1.0, 0.5),
			64,
			8
		)

	if _shared_hold_tail_cap_texture == null:
		_shared_hold_tail_cap_texture = _create_gradient_texture(
			PackedFloat32Array([0.0, 0.35, 0.70, 1.0]),
			PackedColorArray([
				Color(1.0, 1.0, 1.0, 1.0),
				Color(1.0, 1.0, 1.0, 0.58),
				Color(1.0, 1.0, 1.0, 0.16),
				Color(1.0, 1.0, 1.0, 0.0),
			]),
			GradientTexture2D.FILL_RADIAL,
			Vector2(0.5, 0.5),
			Vector2(0.5, 0.0),
			64,
			64
		)


static func _create_gradient_texture(
	p_offsets: PackedFloat32Array,
	p_colors: PackedColorArray,
	p_fill: GradientTexture2D.Fill,
	p_from: Vector2,
	p_to: Vector2,
	p_width: int,
	p_height: int
) -> GradientTexture2D:
	var grad: Gradient = Gradient.new()
	grad.offsets = p_offsets
	grad.colors = p_colors
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = p_fill
	tex.fill_from = p_from
	tex.fill_to = p_to
	tex.width = p_width
	tex.height = p_height
	tex.use_hdr = false
	return tex


func _create_visual_rect(p_name: String, p_color: Color, p_visible: bool) -> ColorRect:
	var rect: ColorRect = ColorRect.new()
	rect.name = p_name
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.color = p_color
	rect.visible = p_visible
	add_child(rect)
	return rect


func _ensure_visual_nodes() -> void:
	if _motion_feather_outer_rect == null:
		_motion_feather_outer_rect = _create_visual_rect("MotionFeatherOuterRect", MOTION_FEATHER_OUTER_COLOR, false)

	if _motion_feather_inner_rect == null:
		_motion_feather_inner_rect = _create_visual_rect("MotionFeatherInnerRect", MOTION_FEATHER_INNER_COLOR, false)

	if _head_rect == null:
		_head_rect = _create_visual_rect("HeadRect", HEAD_IDLE_COLOR, true)


func _hide_and_clear_hold_layers() -> void:
	_is_hold_visible = false
	_is_hold_active = false
	_hold_pulse_phase = 0.0
	_current_tail_height_px = 0.0
	_current_inner_beam_width_px = 0.0
	_current_outer_glow_width_px = 0.0
	queue_redraw()


func _hide_and_clear_motion_feather() -> void:
	if not _motion_feather_cached_visible and _current_motion_feather_height_px == 0.0:
		return
	_motion_feather_cached_visible = false
	_motion_feather_cached_width = -1.0
	_motion_feather_cached_speed = -1.0
	_current_motion_feather_height_px = 0.0
	if _motion_feather_outer_rect != null:
		_motion_feather_outer_rect.visible = false
		_motion_feather_outer_rect.size = Vector2.ZERO
	if _motion_feather_inner_rect != null:
		_motion_feather_inner_rect.visible = false
		_motion_feather_inner_rect.size = Vector2.ZERO


func _update_motion_feather(p_visual_width: float, p_is_holding: bool) -> void:
	if p_is_holding or speed_multiplier < MOTION_FEATHER_MIN_MULTIPLIER:
		_hide_and_clear_motion_feather()
		return

	if (
		_motion_feather_cached_visible
		and is_equal_approx(_motion_feather_cached_width, p_visual_width)
		and is_equal_approx(_motion_feather_cached_speed, scroll_speed_px_per_sec)
	):
		return

	_motion_feather_cached_visible = true
	_motion_feather_cached_width = p_visual_width
	_motion_feather_cached_speed = scroll_speed_px_per_sec

	var head_top_y: float = -DEFAULT_HEAD_HEIGHT_PX * 0.5
	var inner_h: float = clampf(scroll_speed_px_per_sec * 0.014, 16.0, 38.0)
	var outer_h: float = inner_h * 1.95
	_current_motion_feather_height_px = outer_h

	_motion_feather_inner_rect.position = Vector2(HORIZONTAL_PADDING_PX, head_top_y - inner_h)
	_motion_feather_inner_rect.size = Vector2(p_visual_width, inner_h)
	_motion_feather_inner_rect.visible = true

	var outer_width: float = maxf(4.0, p_visual_width * 0.92)
	var outer_x: float = (lane_width - outer_width) * 0.5
	_motion_feather_outer_rect.position = Vector2(outer_x, head_top_y - outer_h)
	_motion_feather_outer_rect.size = Vector2(outer_width, outer_h)
	_motion_feather_outer_rect.visible = true


func _update_hold_body_geometry(
	p_tail_height_px: float,
	p_is_holding: bool = false,
	p_pulse_phase: float = 0.0
) -> void:
	var next_tail_h: float = maxf(0.0, p_tail_height_px)
	var next_visible: bool = next_tail_h > 0.5
	var next_active: bool = p_is_holding and next_visible
	var next_pulse: float = clampf(p_pulse_phase, 0.0, 1.0)
	if (
		next_visible == _is_hold_visible
		and next_active == _is_hold_active
		and absf(next_tail_h - _current_tail_height_px) < 0.25
		and absf(next_pulse - _hold_pulse_phase) < 0.002
	):
		return

	_current_tail_height_px = next_tail_h
	_is_hold_visible = next_visible
	_is_hold_active = next_active
	_hold_pulse_phase = next_pulse

	var ribbon_w: float = _compute_current_hold_ribbon_width()
	_current_inner_beam_width_px = ribbon_w
	_current_outer_glow_width_px = ribbon_w
	queue_redraw()
