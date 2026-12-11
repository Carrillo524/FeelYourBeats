class_name TouchEffectRenderer
extends RefCounted

const WAVE_DURATION_SEC: float = 0.36
const WAVE_START_RADIUS_PX: float = 18.0
const WAVE_END_RADIUS_PX: float = 148.0
const WAVE_INNER_DELAY_T: float = 0.14
const WAVE_INNER_START_RADIUS_PX: float = 16.0
const WAVE_INNER_END_RADIUS_PX: float = 114.0

const DIAMOND_DURATION_SEC: float = 0.40
const DIAMOND_FRONT_SPIN_RAD: float = 1.95
const DIAMOND_BACK_SPIN_RAD: float = -1.55
const DIAMOND_BACK_START_RADIUS_PX: float = 22.0
const DIAMOND_BACK_END_RADIUS_PX: float = 112.0
const DIAMOND_FRONT_START_RADIUS_PX: float = 14.0
const DIAMOND_FRONT_END_RADIUS_PX: float = 64.0

const NOTE_DURATION_SEC: float = 0.50
const NOTE_VARIANT_COUNT: int = 4
const NOTE_FLOAT_RISE_PX: float = 108.0
const OVAL_SEGMENTS: int = 14

const COLOR_LIGHT_CYAN_WHITE: Color = Color(0.84, 0.99, 1.0, 1.0)
const COLOR_NEON_CYAN_HALO: Color = Color(0.24, 0.90, 1.0, 1.0)
const WAVE_OUTER_BLUE_NEON: Color = Color(0.22, 0.62, 1.0, 1.0)
const WAVE_INNER_BLUE_NEON: Color = Color(0.46, 0.82, 1.0, 1.0)
const WAVE_CORE_BLUE_BRIGHT: Color = Color(0.86, 0.96, 1.0, 1.0)

var _poly4_buf: PackedVector2Array = PackedVector2Array()
var _line5_buf: PackedVector2Array = PackedVector2Array()
var _oval_poly_buf: PackedVector2Array = PackedVector2Array()
var _oval_line_buf: PackedVector2Array = PackedVector2Array()
var _oval_unit_cos: PackedFloat32Array = PackedFloat32Array()
var _oval_unit_sin: PackedFloat32Array = PackedFloat32Array()
var _flag_pts_buf: PackedVector2Array = PackedVector2Array()


func _init() -> void:
	_poly4_buf.resize(4)
	_line5_buf.resize(5)
	_oval_poly_buf.resize(OVAL_SEGMENTS)
	_oval_line_buf.resize(OVAL_SEGMENTS + 1)
	_oval_unit_cos.resize(OVAL_SEGMENTS)
	_oval_unit_sin.resize(OVAL_SEGMENTS)
	for i: int in range(OVAL_SEGMENTS):
		var a: float = (float(i) / float(OVAL_SEGMENTS)) * TAU
		_oval_unit_cos[i] = cos(a)
		_oval_unit_sin[i] = sin(a)
	_flag_pts_buf.resize(5)


static func get_duration_for_style(p_style: String) -> float:
	match GameplayEffectsConfig.sanitize_touch_effect(p_style):
		GameplayEffectsConfig.TOUCH_DOUBLE_DIAMOND:
			return DIAMOND_DURATION_SEC
		GameplayEffectsConfig.TOUCH_MUSICAL_NOTE:
			return NOTE_DURATION_SEC
		_:
			return WAVE_DURATION_SEC


static func compute_diamond_angles(p_t: float) -> Vector2:
	var t: float = clampf(p_t, 0.0, 1.0)
	var base_angle: float = PI * 0.25
	return Vector2(
		base_angle + (t * DIAMOND_FRONT_SPIN_RAD),
		base_angle + (t * DIAMOND_BACK_SPIN_RAD)
	)


func draw_touch_effect(
	p_canvas: CanvasItem,
	p_pos: Vector2,
	p_progress: float,
	p_style: String,
	p_color: Color,
	p_variant: int = 0
) -> void:
	if p_canvas == null:
		return
	var t: float = clampf(p_progress, 0.0, 1.0)
	if t >= 1.0:
		return

	# Fast-path already-sanitized style IDs without allocating temporary trimmed/lowered strings
	var resolved_style: String = p_style
	if (
		resolved_style != GameplayEffectsConfig.TOUCH_WAVE
		and resolved_style != GameplayEffectsConfig.TOUCH_DOUBLE_DIAMOND
		and resolved_style != GameplayEffectsConfig.TOUCH_MUSICAL_NOTE
	):
		resolved_style = GameplayEffectsConfig.sanitize_touch_effect(p_style)

	match resolved_style:
		GameplayEffectsConfig.TOUCH_DOUBLE_DIAMOND:
			_draw_double_diamond(p_canvas, p_pos, t, p_color)
		GameplayEffectsConfig.TOUCH_MUSICAL_NOTE:
			_draw_musical_note(p_canvas, p_pos, t, p_color, p_variant)
		_:
			_draw_wave(p_canvas, p_pos, t, p_color)


static func get_wave_halo_color() -> Color:
	return WAVE_INNER_BLUE_NEON


static func get_wave_core_color() -> Color:
	return WAVE_CORE_BLUE_BRIGHT


static func compute_wave_outer_radius(p_t: float) -> float:
	var t: float = clampf(p_t, 0.0, 1.0)
	var eased_t: float = 1.0 - pow(1.0 - t, 2.5)
	return lerpf(WAVE_START_RADIUS_PX, WAVE_END_RADIUS_PX, eased_t)


static func compute_wave_inner_radius(p_t: float) -> float:
	var t: float = clampf(p_t, 0.0, 1.0)
	if t <= WAVE_INNER_DELAY_T:
		return 0.0
	var local_t: float = clampf((t - WAVE_INNER_DELAY_T) / (1.0 - WAVE_INNER_DELAY_T), 0.0, 1.0)
	var eased_t: float = 1.0 - pow(1.0 - local_t, 2.2)
	return lerpf(WAVE_INNER_START_RADIUS_PX, WAVE_INNER_END_RADIUS_PX, eased_t)


func _draw_wave(p_canvas: CanvasItem, p_pos: Vector2, p_t: float, p_color: Color) -> void:
	var radius: float = compute_wave_outer_radius(p_t)
	var fade: float = (1.0 - p_t) * (1.0 - (p_t * 0.14))
	var alpha: float = clampf(fade * maxf(0.94, p_color.a), 0.0, 1.0)
	var stroke_w: float = lerpf(4.4, 1.6, p_t)

	# 1. Primary fast expanding outer ring (crisp ice-white / electric-blue edge escaping thumb radius)
	var ring_tint: Color = WAVE_INNER_BLUE_NEON.lerp(Color(p_color.r, p_color.g, maxf(p_color.b, 0.96), 1.0), 0.35)
	var outer_halo_col: Color = Color(
		WAVE_OUTER_BLUE_NEON.r,
		WAVE_OUTER_BLUE_NEON.g,
		WAVE_OUTER_BLUE_NEON.b,
		alpha * 0.26
	)
	var inner_halo_col: Color = Color(
		ring_tint.r,
		ring_tint.g,
		ring_tint.b,
		alpha * 0.62
	)
	var core_col: Color = Color(
		WAVE_CORE_BLUE_BRIGHT.r,
		WAVE_CORE_BLUE_BRIGHT.g,
		WAVE_CORE_BLUE_BRIGHT.b,
		minf(1.0, alpha * 1.15)
	)
	p_canvas.draw_arc(p_pos, radius, 0.0, TAU, 40, outer_halo_col, stroke_w * 2.9, true)
	p_canvas.draw_arc(p_pos, radius, 0.0, TAU, 40, inner_halo_col, stroke_w * 1.65, true)
	p_canvas.draw_arc(p_pos, radius, 0.0, TAU, 40, core_col, stroke_w * 0.95, true)

	# 2. Secondary staggered concentric ring trailing behind the primary ring
	if p_t > WAVE_INNER_DELAY_T:
		var t2: float = clampf((p_t - WAVE_INNER_DELAY_T) / (1.0 - WAVE_INNER_DELAY_T), 0.0, 1.0)
		var r2: float = compute_wave_inner_radius(p_t)
		var alpha2: float = clampf((1.0 - t2) * (1.0 - (t2 * 0.20)) * 0.78, 0.0, 0.85)
		if r2 > 2.0 and alpha2 > 0.01:
			var stroke2: float = lerpf(2.8, 1.0, t2)
			var halo2_col: Color = Color(
				ring_tint.r,
				ring_tint.g,
				ring_tint.b,
				alpha2 * 0.42
			)
			var core2_col: Color = Color(
				WAVE_CORE_BLUE_BRIGHT.r,
				WAVE_CORE_BLUE_BRIGHT.g,
				WAVE_CORE_BLUE_BRIGHT.b,
				alpha2
			)
			p_canvas.draw_arc(p_pos, r2, 0.0, TAU, 36, halo2_col, stroke2 * 2.1, true)
			p_canvas.draw_arc(p_pos, r2, 0.0, TAU, 36, core2_col, stroke2, true)


func _draw_double_diamond(p_canvas: CanvasItem, p_pos: Vector2, p_t: float, p_color: Color) -> void:
	var eased_t: float = 1.0 - pow(1.0 - p_t, 2.35)
	var fade: float = (1.0 - p_t) * (1.0 - (p_t * 0.22)) * maxf(0.92, p_color.a)
	if fade <= 0.004:
		return

	var angles: Vector2 = compute_diamond_angles(p_t)
	var front_angle_cw: float = angles.x
	var back_angle_ccw: float = angles.y

	# 1. Back diamond: wide crisp outline escaping thumb radius, spinning counter-clockwise
	var back_r: float = lerpf(DIAMOND_BACK_START_RADIUS_PX, DIAMOND_BACK_END_RADIUS_PX, eased_t)
	_fill_rotated_diamond_line(_line5_buf, p_pos, back_r, back_angle_ccw)
	var back_stroke: float = lerpf(4.4, 1.6, p_t)
	var back_halo_col: Color = Color(p_color.r, p_color.g, p_color.b, fade * 0.36)
	var back_core_col: Color = Color(
		lerpf(p_color.r, 0.88, 0.45),
		lerpf(p_color.g, 1.0, 0.45),
		1.0,
		minf(1.0, fade * 1.05)
	)
	p_canvas.draw_polyline(_line5_buf, back_halo_col, back_stroke * 3.0, true)
	p_canvas.draw_polyline(_line5_buf, back_core_col, back_stroke, true)

	# 2. Front diamond: luminous bright inner diamond spinning clockwise with crisp outer outline
	var front_r: float = lerpf(DIAMOND_FRONT_START_RADIUS_PX, DIAMOND_FRONT_END_RADIUS_PX, eased_t)
	var solid_fade: float = fade * (1.0 - (p_t * 0.48))
	_fill_rotated_diamond_poly(_poly4_buf, p_pos, front_r * 1.18, front_angle_cw)
	var front_glow_col: Color = Color(
		COLOR_NEON_CYAN_HALO.r,
		COLOR_NEON_CYAN_HALO.g,
		COLOR_NEON_CYAN_HALO.b,
		solid_fade * 0.26
	)
	p_canvas.draw_colored_polygon(_poly4_buf, front_glow_col)

	_fill_rotated_diamond_poly(_poly4_buf, p_pos, front_r, front_angle_cw)
	var front_solid_col: Color = Color(
		COLOR_LIGHT_CYAN_WHITE.r,
		COLOR_LIGHT_CYAN_WHITE.g,
		COLOR_LIGHT_CYAN_WHITE.b,
		solid_fade * 0.72
	)
	p_canvas.draw_colored_polygon(_poly4_buf, front_solid_col)

	_fill_rotated_diamond_line(_line5_buf, p_pos, front_r, front_angle_cw)
	p_canvas.draw_polyline(_line5_buf, Color(0.92, 1.0, 1.0, fade * 0.95), lerpf(3.2, 1.2, p_t), true)


func _fill_rotated_diamond_poly(
	p_buf: PackedVector2Array,
	p_center: Vector2,
	p_radius: float,
	p_angle: float
) -> void:
	for i: int in range(4):
		var a: float = p_angle + (float(i) * (PI * 0.5))
		p_buf[i] = p_center + Vector2(cos(a) * p_radius, sin(a) * p_radius)


func _fill_rotated_diamond_line(
	p_buf: PackedVector2Array,
	p_center: Vector2,
	p_radius: float,
	p_angle: float
) -> void:
	_fill_rotated_diamond_poly(p_buf, p_center, p_radius, p_angle)
	p_buf[4] = p_buf[0]


func _draw_musical_note(
	p_canvas: CanvasItem,
	p_pos: Vector2,
	p_t: float,
	p_color: Color,
	p_variant: int
) -> void:
	var eased_t: float = 1.0 - pow(1.0 - p_t, 2.0)
	var pop_in: float = smoothstep(0.0, 0.14, p_t)
	var fade_out: float = 1.0 - smoothstep(0.28, 1.0, p_t)
	var alpha: float = pop_in * fade_out * p_color.a
	if alpha <= 0.004:
		return

	var scale_f: float = lerpf(0.80, 1.14, eased_t)
	var sway_dir: float = 1.0 if (p_variant % 2) == 0 else -1.0
	var center: Vector2 = Vector2(
		p_pos.x + (sin(p_t * PI) * 8.0 * sway_dir),
		p_pos.y - (eased_t * NOTE_FLOAT_RISE_PX)
	)

	var variant: int = posmod(p_variant, NOTE_VARIANT_COUNT)
	var variant_accent: Color = COLOR_NEON_CYAN_HALO
	match variant:
		1:
			variant_accent = Color(0.24, 1.0, 0.84, 1.0)
		2:
			variant_accent = Color(0.32, 0.72, 1.0, 1.0)
		3:
			variant_accent = Color(0.64, 0.56, 1.0, 1.0)
		_:
			variant_accent = COLOR_NEON_CYAN_HALO

	var halo_col: Color = Color(
		lerpf(p_color.r, variant_accent.r, 0.58),
		lerpf(p_color.g, variant_accent.g, 0.58),
		lerpf(p_color.b, variant_accent.b, 0.58),
		alpha * 0.34
	)
	var core_col: Color = Color(
		lerpf(COLOR_LIGHT_CYAN_WHITE.r, variant_accent.r, 0.16),
		lerpf(COLOR_LIGHT_CYAN_WHITE.g, variant_accent.g, 0.16),
		lerpf(COLOR_LIGHT_CYAN_WHITE.b, variant_accent.b, 0.16),
		alpha * 0.98
	)

	# Crisp initial spring pop halo at spawn (t < 0.26)
	if p_t < 0.26:
		var pop_t: float = clampf(p_t / 0.26, 0.0, 1.0)
		var pop_r: float = lerpf(16.0, 56.0, 1.0 - pow(1.0 - pop_t, 2.0))
		var pop_a: float = (1.0 - pop_t) * 0.45 * p_color.a
		p_canvas.draw_arc(p_pos, pop_r, 0.0, TAU, 24, Color(variant_accent.r, variant_accent.g, variant_accent.b, pop_a), 2.4, true)

	# Soft ambient halo behind note glyph
	p_canvas.draw_circle(center + Vector2(0.0, -8.0 * scale_f), 30.0 * scale_f, Color(halo_col.r, halo_col.g, halo_col.b, alpha * 0.18))

	match variant:
		0:
			# Corchea (eighth note: solid head + stem + curved flag)
			var head_pos: Vector2 = center + Vector2(-4.0 * scale_f, 10.0 * scale_f)
			_draw_note_head(p_canvas, head_pos, 9.8 * scale_f, 7.2 * scale_f, true, halo_col, core_col, scale_f)
			var stem_bot: Vector2 = head_pos + Vector2(8.2 * scale_f, -2.0 * scale_f)
			var stem_top: Vector2 = stem_bot + Vector2(0.0, -34.0 * scale_f)
			_draw_glow_line(p_canvas, stem_bot, stem_top, 3.0 * scale_f, halo_col, core_col)
			_flag_pts_buf[0] = stem_top
			_flag_pts_buf[1] = stem_top + Vector2(10.0 * scale_f, 6.0 * scale_f)
			_flag_pts_buf[2] = stem_top + Vector2(15.0 * scale_f, 14.0 * scale_f)
			_flag_pts_buf[3] = stem_top + Vector2(13.0 * scale_f, 22.0 * scale_f)
			_flag_pts_buf[4] = stem_top + Vector2(6.5 * scale_f, 26.0 * scale_f)
			p_canvas.draw_polyline(_flag_pts_buf, halo_col, 7.2 * scale_f, true)
			p_canvas.draw_polyline(_flag_pts_buf, core_col, 3.2 * scale_f, true)
		1:
			# Doble corchea (beamed eighth notes pair)
			var left_head: Vector2 = center + Vector2(-13.0 * scale_f, 12.0 * scale_f)
			var right_head: Vector2 = center + Vector2(9.0 * scale_f, 8.0 * scale_f)
			_draw_note_head(p_canvas, left_head, 8.6 * scale_f, 6.4 * scale_f, true, halo_col, core_col, scale_f)
			_draw_note_head(p_canvas, right_head, 8.6 * scale_f, 6.4 * scale_f, true, halo_col, core_col, scale_f)
			var l_bot: Vector2 = left_head + Vector2(7.0 * scale_f, -1.5 * scale_f)
			var l_top: Vector2 = l_bot + Vector2(0.0, -31.0 * scale_f)
			var r_bot: Vector2 = right_head + Vector2(7.0 * scale_f, -1.5 * scale_f)
			var r_top: Vector2 = r_bot + Vector2(0.0, -32.0 * scale_f)
			_draw_glow_line(p_canvas, l_bot, l_top, 2.8 * scale_f, halo_col, core_col)
			_draw_glow_line(p_canvas, r_bot, r_top, 2.8 * scale_f, halo_col, core_col)
			_draw_glow_line(p_canvas, l_top, r_top, 5.2 * scale_f, halo_col, core_col)
		2:
			# Negra (quarter note: solid head + stem)
			var head_pos: Vector2 = center + Vector2(-2.0 * scale_f, 10.0 * scale_f)
			_draw_note_head(p_canvas, head_pos, 10.2 * scale_f, 7.5 * scale_f, true, halo_col, core_col, scale_f)
			var stem_bot: Vector2 = head_pos + Vector2(8.6 * scale_f, -2.0 * scale_f)
			var stem_top: Vector2 = stem_bot + Vector2(0.0, -35.0 * scale_f)
			_draw_glow_line(p_canvas, stem_bot, stem_top, 3.2 * scale_f, halo_col, core_col)
		_:
			# Blanca (half note: hollow oval head + stem)
			var head_pos: Vector2 = center + Vector2(-2.0 * scale_f, 10.0 * scale_f)
			_draw_note_head(p_canvas, head_pos, 10.4 * scale_f, 7.6 * scale_f, false, halo_col, core_col, scale_f)
			var stem_bot: Vector2 = head_pos + Vector2(8.8 * scale_f, -2.0 * scale_f)
			var stem_top: Vector2 = stem_bot + Vector2(0.0, -35.0 * scale_f)
			_draw_glow_line(p_canvas, stem_bot, stem_top, 3.0 * scale_f, halo_col, core_col)


func _draw_note_head(
	p_canvas: CanvasItem,
	p_center: Vector2,
	p_rx: float,
	p_ry: float,
	p_filled: bool,
	p_halo_col: Color,
	p_core_col: Color,
	p_scale: float
) -> void:
	const COS_TILT: float = 0.921061 # cos(-0.40)
	const SIN_TILT: float = -0.389418 # sin(-0.40)

	if p_filled:
		var halo_rx: float = p_rx * 1.24
		var halo_ry: float = p_ry * 1.24
		for i: int in range(OVAL_SEGMENTS):
			var lx: float = _oval_unit_cos[i] * halo_rx
			var ly: float = _oval_unit_sin[i] * halo_ry
			_oval_poly_buf[i] = p_center + Vector2((lx * COS_TILT) - (ly * SIN_TILT), (lx * SIN_TILT) + (ly * COS_TILT))
		p_canvas.draw_colored_polygon(_oval_poly_buf, p_halo_col)

		for i: int in range(OVAL_SEGMENTS):
			var lx: float = _oval_unit_cos[i] * p_rx
			var ly: float = _oval_unit_sin[i] * p_ry
			_oval_poly_buf[i] = p_center + Vector2((lx * COS_TILT) - (ly * SIN_TILT), (lx * SIN_TILT) + (ly * COS_TILT))
		p_canvas.draw_colored_polygon(_oval_poly_buf, p_core_col)
	else:
		for i: int in range(OVAL_SEGMENTS):
			var lx: float = _oval_unit_cos[i] * p_rx
			var ly: float = _oval_unit_sin[i] * p_ry
			_oval_line_buf[i] = p_center + Vector2((lx * COS_TILT) - (ly * SIN_TILT), (lx * SIN_TILT) + (ly * COS_TILT))
		_oval_line_buf[OVAL_SEGMENTS] = _oval_line_buf[0]
		p_canvas.draw_polyline(_oval_line_buf, p_halo_col, 6.4 * p_scale, true)
		p_canvas.draw_polyline(_oval_line_buf, p_core_col, 2.8 * p_scale, true)


func _draw_glow_line(
	p_canvas: CanvasItem,
	p_from: Vector2,
	p_to: Vector2,
	p_width: float,
	p_halo_col: Color,
	p_core_col: Color
) -> void:
	p_canvas.draw_line(p_from, p_to, p_halo_col, p_width * 2.6, true)
	p_canvas.draw_line(p_from, p_to, p_core_col, p_width, true)
