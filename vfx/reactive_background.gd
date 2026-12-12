class_name ReactiveBackground
extends ColorRect

enum BackdropMode {
	MENU = 0,
	GAMEPLAY = 1,
}

signal screen_shake_updated(p_offset: Vector2)
signal bass_kick_pulsed(p_strength: float)

const SHADER_PATH: String = "res://vfx/reactive_backdrop.gdshader"
const HIT_EFFECT_CLASSIC: String = GameplayEffectsConfig.HIT_CLASSIC
const HIT_EFFECT_STAR: String = GameplayEffectsConfig.HIT_STAR
const HIT_EFFECT_CROWN: String = GameplayEffectsConfig.HIT_CROWN
const STAR_ARM_ANGLE_RAD: float = PI * 0.25
const CROWN_MAX_ALPHA: float = 0.62
const CROWN_LANE_INSET_PX: float = 0.0
const AURORA_X_ANCHORS: PackedFloat32Array = [0.08, 0.22, 0.37, 0.51, 0.65, 0.79, 0.92]
const AURORA_HALF_WIDTHS: PackedFloat32Array = [0.15, 0.18, 0.16, 0.20, 0.17, 0.18, 0.15]
const AURORA_Y_STARTS: PackedFloat32Array = [0.03, 0.06, 0.02, 0.05, 0.03, 0.07, 0.04]
const AURORA_Y_SPANS: PackedFloat32Array = [0.48, 0.54, 0.50, 0.56, 0.52, 0.49, 0.46]
const AURORA_PHASE_OFFSETS: PackedFloat32Array = [0.0, 0.95, 1.90, 2.85, 3.80, 4.75, 5.70]
const AURORA_PASS_ALPHAS: PackedFloat32Array = [0.52, 1.00]

static var _cached_star_arm_directions: PackedVector2Array = PackedVector2Array()
const CROWN_BASE_CYAN_TURQUOISE: Color = Color(0.22, 0.94, 0.96, 1.0)
const CROWN_TOP_VIOLET_NEON: Color = Color(0.56, 0.38, 1.0, 1.0)
const CROWN_CORE_BRIGHT: Color = Color(0.46, 0.98, 0.98, 1.0)
const CLASSIC_GRADE_PERFECT_COLOR: Color = Color(0.68, 1.0, 0.96, 1.0)
const CLASSIC_GRADE_GREAT_COLOR: Color = Color(0.24, 0.90, 1.0, 1.0)
const CLASSIC_GRADE_GOOD_COLOR: Color = Color(0.26, 0.62, 0.98, 1.0)
const STAR_UPPER_ARM_LEN_RATIO: float = 2.28
const STAR_LOWER_ARM_LEN_RATIO: float = 1.28
const STAR_OUTER_HW_BASE_RATIO: float = 0.38
const STAR_OUTER_HW_DROP_RATIO: float = 0.48
const STAR_CORE_HW_BASE_RATIO: float = 0.19
const STAR_CORE_HW_DROP_RATIO: float = 0.24
const DEFAULT_HIT_LINE_NORMALIZED_Y: float = 0.75
const LANE_FLASH_DECAY_PER_SEC: float = 4.6
const ENERGY_LERP_SPEED: float = 6.0
const SPECTRUM_ATTACK_SPEED: float = 14.0
const SPECTRUM_DECAY_SPEED: float = 6.5
const ZOOM_DECAY_SPEED: float = 7.0
const MAX_ZOOM_BOUNCE: float = 0.25
const AMBIENT_BREATH_SPEED: float = 1.6
const AMBIENT_ZOOM_AMPLITUDE: float = 0.018
const SHAKE_DECAY_SPEED: float = 8.5
const SHAKE_OSCILLATION_SPEED: float = 42.0
const MAX_SHAKE_PX: float = 6.5
const EDGE_DROP_INTENSITY_DECAY_RATE: float = 6.5
const EDGE_DROP_DECAY_SPEED: float = 5.0
const EDGE_WIDTH_RELAX_SPEED: float = 6.0
const EDGE_BASE_WIDTH: float = 0.008
const EDGE_MAX_REACH_VERTICAL: float = 0.028
const EDGE_MAX_REACH_LATERAL: float = 0.044
const EDGE_LATERAL_WAVE_BOOST: float = 1.60
const EDGE_MAX_OPACITY: float = 0.52
const EDGE_EPSILON: float = 0.004
const AUDIO_ACTIVITY_ATTACK_RATE: float = 14.0
const AUDIO_ACTIVITY_RELEASE_RATE: float = 6.5

# Smooth temporal envelope for Clásico style (dynamic horizon contrast + drop-only halo + reactivity-tamed motion)
const CLASSIC_PULSE_FLOOR: float = 0.14
const CLASSIC_PULSE_PEAK_CAP: float = 1.00
const CLASSIC_PULSE_ATTACK_RATE: float = 16.0
const CLASSIC_PULSE_RELEASE_RATE: float = 4.5
const CLASSIC_BASS_FLOOR: float = 0.12
const CLASSIC_BASS_ATTACK_RATE: float = 12.0
const CLASSIC_BASS_RELEASE_RATE: float = 3.8
const CLASSIC_ENERGY_FLOOR: float = 0.20
const CLASSIC_ENERGY_ATTACK_RATE: float = 11.0
const CLASSIC_ENERGY_RELEASE_RATE: float = 3.4
const CLASSIC_SPECTRUM_ATTACK_RATE: float = 9.0
const CLASSIC_SPECTRUM_RELEASE_RATE: float = 3.6
const CLASSIC_MAX_ZOOM_BOUNCE: float = 0.075
const CLASSIC_ZOOM_ATTACK_RATE: float = 4.2
const CLASSIC_ZOOM_RELEASE_RATE: float = 2.4
const CLASSIC_MAX_SHAKE_PX: float = 1.5
const CLASSIC_SHAKE_OSCILLATION_SPEED: float = 26.0
const CLASSIC_SHAKE_TARGET_DECAY_RATE: float = 5.5
const CLASSIC_SHAKE_ATTACK_RATE: float = 8.0
const CLASSIC_SHAKE_RELEASE_RATE: float = 4.8
const CLASSIC_DROP_SUSTAIN_REQUIRED_SEC: float = 0.28
const CLASSIC_DROP_HALO_ATTACK_RATE: float = 2.8
const CLASSIC_DROP_HALO_RELEASE_RATE: float = 2.2
const CLASSIC_DROP_BASS_THRESHOLD: float = 0.64
const CLASSIC_DROP_ENERGY_THRESHOLD: float = 0.64
const CLASSIC_EDGE_GLOW_DROP_FLOOR: float = 0.18
const CLASSIC_EDGE_DROP_FLOOR: float = 0.22
const CLASSIC_EDGE_DROP_BASE_WIDTH: float = 0.015
const CLASSIC_EDGE_ATTACK_RATE: float = 6.2
const CLASSIC_EDGE_RELEASE_RATE: float = 3.2
const CLASSIC_EDGE_DROP_ATTACK_RATE: float = 5.2
const CLASSIC_EDGE_DROP_RELEASE_RATE: float = 2.6
const CLASSIC_EDGE_WIDTH_ATTACK_RATE: float = 5.8
const CLASSIC_EDGE_WIDTH_RELEASE_RATE: float = 3.0
const CLASSIC_EDGE_BLUR_RELEASE_RATE: float = 3.6

const NEBULA_CLOUD_COUNT: int = 6
const NEBULA_BEAT_DECAY_RATE: float = 3.8
const NEBULA_DROP_DECAY_RATE: float = 2.0
const NEBULA_MIN_ALPHA: float = 0.18
const NEBULA_MAX_ALPHA: float = 0.34
const NEBULA_MAX_RGB_CHANNEL: float = 0.92
const NEBULA_BASE_TOP_COLOR: Color = Color(0.026, 0.022, 0.088, 1.0)
const NEBULA_BASE_BOTTOM_COLOR: Color = Color(0.068, 0.022, 0.128, 1.0)
const NEBULA_COLOR_TURQUOISE: Color = Color(0.10, 0.90, 0.78, 1.0)
const NEBULA_COLOR_CYAN: Color = Color(0.10, 0.86, 0.92, 1.0)
const NEBULA_COLOR_BLUE: Color = Color(0.22, 0.48, 0.92, 1.0)
const NEBULA_COLOR_VIOLET: Color = Color(0.56, 0.22, 0.92, 1.0)
const NEBULA_COLOR_MAGENTA: Color = Color(0.90, 0.20, 0.76, 1.0)
const NEBULA_CLOUD_ANCHORS_X: PackedFloat32Array = [0.22, 0.78, 0.48, 0.26, 0.74, 0.50]
const NEBULA_CLOUD_ANCHORS_Y: PackedFloat32Array = [0.22, 0.28, 0.46, 0.62, 0.66, 0.36]
const NEBULA_CLOUD_RADII_X: PackedFloat32Array = [0.70, 0.74, 0.84, 0.68, 0.72, 0.66]
const NEBULA_CLOUD_RADII_Y: PackedFloat32Array = [0.40, 0.44, 0.48, 0.38, 0.42, 0.36]
const NEBULA_CLOUD_PHASES: PackedFloat32Array = [0.0, 1.15, 2.30, 3.45, 4.60, 5.45]

const ECLIPSE_BEAT_DECAY_RATE: float = 4.6
const ECLIPSE_DROP_DECAY_RATE: float = 2.0
const ECLIPSE_SCALE_IDLE: float = 0.64
const ECLIPSE_SCALE_MIN: float = 0.58
const ECLIPSE_SCALE_MAX: float = 1.50
const ECLIPSE_SCALE_ATTACK_RATE: float = 18.0
const ECLIPSE_SCALE_RELEASE_RATE: float = 4.8
const ECLIPSE_MAX_ALPHA: float = 0.34
const ECLIPSE_CORE_GLOW_MAX_ALPHA: float = 0.34
const ECLIPSE_MAX_RGB_CHANNEL: float = 0.92
const ECLIPSE_BASE_TOP_COLOR: Color = Color(0.020, 0.026, 0.072, 1.0)
const ECLIPSE_BASE_BOTTOM_COLOR: Color = Color(0.044, 0.022, 0.098, 1.0)
const ECLIPSE_COLOR_TURQUOISE: Color = Color(0.14, 0.90, 0.80, 1.0)
const ECLIPSE_COLOR_CYAN: Color = Color(0.14, 0.86, 0.92, 1.0)
const ECLIPSE_COLOR_BLUE: Color = Color(0.24, 0.54, 0.92, 1.0)
const ECLIPSE_COLOR_VIOLET: Color = Color(0.76, 0.24, 0.92, 1.0)

const AURORA_CURTAIN_COUNT: int = 7
const AURORA_RIBBON_SEGMENTS: int = 16
const AURORA_BEAT_DECAY_RATE: float = 4.2
const AURORA_MAX_ALPHA: float = 0.26
const AURORA_MAX_RGB_CHANNEL: float = 0.91
const AURORA_BASE_TOP_COLOR: Color = Color(0.022, 0.034, 0.088, 1.0)
const AURORA_BASE_BOTTOM_COLOR: Color = Color(0.048, 0.022, 0.105, 1.0)
const AURORA_COLOR_TURQUOISE: Color = Color(0.06, 0.84, 0.78, 1.0)
const AURORA_COLOR_CYAN: Color = Color(0.08, 0.76, 0.91, 1.0)
const AURORA_COLOR_VIOLET: Color = Color(0.48, 0.24, 0.90, 1.0)

const POLYGON_HALF_BAND_COUNT: int = AudioAnalyzer.MULTI_BAND_COUNT
const POLYGON_CTRL_COUNT: int = (POLYGON_HALF_BAND_COUNT * 2) - 1
const POLYGON_SPLINE_SUBDIVS: int = 4
const POLYGON_CURVE_POINT_COUNT: int = ((POLYGON_CTRL_COUNT - 1) * POLYGON_SPLINE_SUBDIVS) + 1
const POLYGON_BAND_ATTACK_RATE: float = 13.5
const POLYGON_BAND_RELEASE_RATE: float = 4.4
const POLYGON_BAND_SILENCE_RELEASE_RATE: float = 7.8
const POLYGON_ENV_INITIAL_LEVEL: float = 0.35
const POLYGON_ENV_MIN_FLOOR: float = 0.18
const POLYGON_ENV_ATTACK_RATE: float = 1.65
const POLYGON_ENV_DECAY_RATE: float = 0.28
const POLYGON_ENV_SILENCE_RESET_RATE: float = 1.2
const POLYGON_AGC_BLEND: float = 0.62
const POLYGON_BEAT_DECAY_RATE: float = 4.2
const POLYGON_DROP_DECAY_RATE: float = 2.0
const POLYGON_MAX_RGB_CHANNEL: float = 0.92
const POLYGON_MAX_FILL_ALPHA: float = 0.46
const POLYGON_BASE_TOP_COLOR: Color = Color(0.018, 0.022, 0.068, 1.0)
const POLYGON_BASE_BOTTOM_COLOR: Color = Color(0.044, 0.020, 0.096, 1.0)
const POLYGON_COLOR_CENTER_CYAN: Color = Color(0.14, 0.88, 0.92, 1.0)
const POLYGON_COLOR_MID_BLUE: Color = Color(0.24, 0.54, 0.92, 1.0)
const POLYGON_COLOR_EDGE_VIOLET: Color = Color(0.60, 0.24, 0.92, 1.0)
const POLYGON_COLOR_DROP_MAGENTA: Color = Color(0.90, 0.24, 0.78, 1.0)

@export var dsp_clock: DSPClock = null
@export var hit_judge: HitJudge = null
@export var audio_analyzer: AudioAnalyzer = null
@export var perimeter_wave_enabled: bool = false
@export var edge_primary_color: Color = Color(0.28, 0.86, 1.0, 1.0)
@export var edge_drop_color: Color = Color(0.46, 0.92, 1.0, 1.0)

var edge_glow_intensity: float = 0.0
var edge_glow_width: float = EDGE_BASE_WIDTH
var edge_drop_boost: float = 0.0
var wave_amplitude: float = 0.65
var wave_blur_intensity: float = 0.0

var _shader_material: ShaderMaterial = null
var _bg_config: ReactiveBackgroundConfig = ReactiveBackgroundConfig.new()
var _backdrop_mode: int = BackdropMode.GAMEPLAY
var _menu_bgm_active: bool = true
var _aspect_ratio: float = 1080.0 / 1920.0
var _beat_pulse: float = 0.0
var _beat_pulse_target: float = 0.0
var _classic_bass: float = 0.0
var _classic_bass_target: float = 0.0
var _classic_mid: float = 0.0
var _classic_high: float = 0.0
var _classic_energy: float = 0.0
var _edge_glow_target: float = 0.0
var _edge_drop_target: float = 0.0
var _edge_width_target: float = EDGE_BASE_WIDTH
var _drop_sustain_timer_sec: float = 0.0
var _drop_halo_amount: float = 0.0
var _current_energy: float = 0.0
var _target_energy: float = 0.0
var _current_tier: int = 0
var _lane_flashes: Vector4 = Vector4.ZERO
var _lane_flash_grades: PackedInt32Array = PackedInt32Array([0, 0, 0, 0])
var _target_bass: float = 0.0
var _target_mid: float = 0.0
var _target_high: float = 0.0
var _smoothed_bass: float = 0.0
var _smoothed_mid: float = 0.0
var _smoothed_high: float = 0.0
var _prev_bass_sample: float = 0.0
var _audio_audible: bool = false
var _audio_activity_weight: float = 0.0
var _silence_hold_timer_sec: float = 0.0
var _live_bass_sample: float = 0.0
var _live_total_sample: float = 0.0
var _zoom_bounce: float = 0.0
var _ambient_phase: float = 0.0
var _shake_intensity: float = 0.0
var _shake_target: float = 0.0
var _shake_phase: float = 0.0
var _shake_offset_px: Vector2 = Vector2.ZERO
var _last_emitted_shake_offset_px: Vector2 = Vector2.ZERO
var _shake_offset_uv: Vector2 = Vector2.ZERO
var _hit_overlay_was_active: bool = false
var _procedural_idle_settled: bool = false
var _lane_global_rects_scratch: Array[Rect2] = []
var _aurora_sin_lut: PackedFloat32Array = PackedFloat32Array()
var _aurora_vert_env_lut: PackedFloat32Array = PackedFloat32Array()
var _aurora_sway_buf: PackedFloat32Array = PackedFloat32Array()
var _beat_pulse_count: int = 0
var _intensity_change_count: int = 0
var _spectrum_update_count: int = 0

# Diffused nebula, aurora & eclipse procedural state (0 heap allocations per frame)
var _nebula_time: float = 0.0
var _nebula_color_phase: float = 0.0
var _nebula_beat_boost: float = 0.0
var _nebula_drop_boost: float = 0.0
var _nebula_pulse_count: int = 0
var _nebula_cloud_texture: GradientTexture2D = null

var _eclipse_time: float = 0.0
var _eclipse_color_phase: float = 0.0
var _eclipse_beat_boost: float = 0.0
var _eclipse_drop_boost: float = 0.0
var _eclipse_pulse_scale: float = ECLIPSE_SCALE_IDLE
var _eclipse_pulse_count: int = 0
var _eclipse_halo_texture: GradientTexture2D = null
var _eclipse_core_shadow_texture: GradientTexture2D = null
var _eclipse_core_glow_texture: GradientTexture2D = null

var _aurora_time: float = 0.0
var _aurora_color_phase: float = 0.0
var _aurora_beat_boost: float = 0.0
var _aurora_drop_boost: float = 0.0
var _aurora_pulse_count: int = 0
var _aurora_vertical_texture: GradientTexture2D = null
var _aurora_horizontal_texture: GradientTexture2D = null

var _polygon_time: float = 0.0
var _polygon_color_phase: float = 0.0
var _polygon_beat_boost: float = 0.0
var _polygon_drop_boost: float = 0.0
var _polygon_pulse_count: int = 0
var _polygon_has_live_bands: bool = false
var _polygon_target_bands: PackedFloat32Array = PackedFloat32Array()
var _polygon_smoothed_bands: PackedFloat32Array = PackedFloat32Array()
var _polygon_band_env: PackedFloat32Array = PackedFloat32Array()
var _polygon_spatial_bands: PackedFloat32Array = PackedFloat32Array()
var _polygon_ctrl_heights: PackedFloat32Array = PackedFloat32Array()
var _polygon_ctrl_smooth_buf: PackedFloat32Array = PackedFloat32Array()
var _polygon_curve_pts: PackedVector2Array = PackedVector2Array()
var _polygon_body_cols: PackedColorArray = PackedColorArray()
var _polygon_strip_pts: PackedVector2Array = PackedVector2Array()
var _polygon_strip_cols: PackedColorArray = PackedColorArray()
var _polygon_strip_uvs: PackedVector2Array = PackedVector2Array()
var _polygon_strip_indices: PackedInt32Array = PackedInt32Array()
var _polygon_empty_bones: PackedInt32Array = PackedInt32Array()
var _polygon_empty_weights: PackedFloat32Array = PackedFloat32Array()
var _polygon_blur_up_texture: GradientTexture2D = null
var _polygon_body_texture: GradientTexture2D = null
var _hit_effect_style: String = HIT_EFFECT_CLASSIC
var _vfx_relief_scale: float = 1.0
var _hit_line_normalized_y: float = DEFAULT_HIT_LINE_NORMALIZED_Y
var _lane_local_rects: Array[Rect2] = []
var _has_synced_lane_geometry: bool = false
var _judgment_line_local_y: float = -1.0
var _hit_effect_overlay: Control = null
var _hit_beam_texture: GradientTexture2D = null
var _hit_beam_vertical_texture: GradientTexture2D = null
var _hit_radial_texture: GradientTexture2D = null
var _hit_crown_fan_texture: GradientTexture2D = null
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
	color = Color(0.05, 0.05, 0.12, 1.0)
	_quad_pts_buf.resize(4)
	_quad_cols_buf.resize(4)
	_init_polygon_buffers()
	_nebula_cloud_texture = _create_nebula_cloud_texture()
	_eclipse_halo_texture = _create_eclipse_halo_texture()
	_eclipse_core_shadow_texture = _create_eclipse_core_shadow_texture()
	_eclipse_core_glow_texture = _create_eclipse_core_glow_texture()
	_aurora_vertical_texture = _create_aurora_vertical_texture()
	_aurora_horizontal_texture = _create_aurora_horizontal_texture()
	_init_aurora_luts()
	_lane_global_rects_scratch.resize(4)
	_polygon_blur_up_texture = _create_polygon_blur_up_texture()
	_polygon_body_texture = _create_polygon_body_texture()
	_hit_beam_texture = _create_hit_beam_texture()
	_hit_beam_vertical_texture = _create_hit_beam_vertical_texture()
	_hit_radial_texture = _create_hit_radial_texture()
	_hit_crown_fan_texture = _create_hit_crown_fan_texture()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ensure_hit_effect_overlay()
	_setup_shader_material()
	_apply_active_style_mode()
	connect_dependencies()
	_connect_viewport_resize()
	sync_full_viewport_bounds()


func _exit_tree() -> void:
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.disconnect(_on_viewport_size_changed)
	var tree: SceneTree = get_tree()
	if tree != null and tree.root != null and tree.root.size_changed.is_connected(_on_viewport_size_changed):
		tree.root.size_changed.disconnect(_on_viewport_size_changed)


func _connect_viewport_resize() -> void:
	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.connect(_on_viewport_size_changed)
	var tree: SceneTree = get_tree()
	if tree != null and tree.root != null and tree.root != vp:
		if not tree.root.size_changed.is_connected(_on_viewport_size_changed):
			tree.root.size_changed.connect(_on_viewport_size_changed)


func _on_viewport_size_changed() -> void:
	sync_full_viewport_bounds()


func sync_full_viewport_bounds(p_explicit_size: Vector2 = Vector2.ZERO) -> void:
	var target_size: Vector2 = p_explicit_size
	if target_size.x > 1.0 and target_size.y > 1.0:
		set_anchors_preset(Control.PRESET_TOP_LEFT)
		position = Vector2.ZERO
		size = target_size
		if _hit_effect_overlay != null:
			_hit_effect_overlay.set_anchors_preset(Control.PRESET_TOP_LEFT)
			_hit_effect_overlay.position = Vector2.ZERO
			_hit_effect_overlay.size = target_size
	else:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if _hit_effect_overlay != null:
			_hit_effect_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var vp_rect: Rect2 = get_viewport_rect()
		if vp_rect.size.x > 1.0 and vp_rect.size.y > 1.0:
			target_size = vp_rect.size
		elif size.x > 1.0 and size.y > 1.0:
			target_size = size
		else:
			target_size = Vector2(1080.0, 1920.0)
	_aspect_ratio = clampf(target_size.x / maxf(1.0, target_size.y), 0.25, 4.0)
	_sync_shader_parameters()
	queue_redraw()
	if _hit_effect_overlay != null:
		_hit_effect_overlay.queue_redraw()


func connect_dependencies() -> void:
	if dsp_clock != null:
		if not dsp_clock.beat_pulsed.is_connected(_on_beat_pulsed):
			dsp_clock.beat_pulsed.connect(_on_beat_pulsed)
		if not dsp_clock.intensity_changed.is_connected(_on_intensity_changed):
			dsp_clock.intensity_changed.connect(_on_intensity_changed)

	if hit_judge != null:
		if not hit_judge.note_judged.is_connected(_on_note_judged):
			hit_judge.note_judged.connect(_on_note_judged)

	if audio_analyzer != null:
		if not audio_analyzer.spectrum_updated.is_connected(_on_spectrum_updated):
			audio_analyzer.spectrum_updated.connect(_on_spectrum_updated)
		if not audio_analyzer.spectrum_bands_updated.is_connected(_on_spectrum_bands_updated):
			audio_analyzer.spectrum_bands_updated.connect(_on_spectrum_bands_updated)
		if not audio_analyzer.audio_presence_changed.is_connected(_on_audio_presence_changed):
			audio_analyzer.audio_presence_changed.connect(_on_audio_presence_changed)
		if audio_analyzer.live_monitoring_enabled:
			_audio_audible = audio_analyzer.is_audio_present()
		_sync_analyzer_multi_band_mode()


func _sync_analyzer_multi_band_mode() -> void:
	if audio_analyzer != null:
		audio_analyzer.set_multi_band_enabled(is_polygon_style_active())


func _init_polygon_buffers() -> void:
	_polygon_target_bands.resize(POLYGON_HALF_BAND_COUNT)
	_polygon_smoothed_bands.resize(POLYGON_HALF_BAND_COUNT)
	_polygon_band_env.resize(POLYGON_HALF_BAND_COUNT)
	_polygon_spatial_bands.resize(POLYGON_HALF_BAND_COUNT)
	for i: int in range(POLYGON_HALF_BAND_COUNT):
		_polygon_target_bands[i] = 0.0
		_polygon_smoothed_bands[i] = 0.0
		_polygon_band_env[i] = POLYGON_ENV_INITIAL_LEVEL
		_polygon_spatial_bands[i] = 0.0
	_polygon_ctrl_heights.resize(POLYGON_CTRL_COUNT)
	_polygon_ctrl_smooth_buf.resize(POLYGON_CTRL_COUNT)
	for j: int in range(POLYGON_CTRL_COUNT):
		_polygon_ctrl_heights[j] = 0.0
		_polygon_ctrl_smooth_buf[j] = 0.0
	_polygon_curve_pts.resize(POLYGON_CURVE_POINT_COUNT)
	_polygon_body_cols.resize(POLYGON_CURVE_POINT_COUNT)
	var strip_vert_count: int = POLYGON_CURVE_POINT_COUNT * 2
	var strip_seg_count: int = POLYGON_CURVE_POINT_COUNT - 1
	_polygon_strip_pts.resize(strip_vert_count)
	_polygon_strip_cols.resize(strip_vert_count)
	_polygon_strip_uvs.resize(strip_vert_count)
	_polygon_strip_indices.resize(strip_seg_count * 6)
	var denom_u: float = float(maxi(1, strip_seg_count))
	for v_i: int in range(POLYGON_CURVE_POINT_COUNT):
		var u: float = float(v_i) / denom_u
		_polygon_strip_uvs[v_i * 2] = Vector2(u, 0.0)
		_polygon_strip_uvs[(v_i * 2) + 1] = Vector2(u, 1.0)
	for s_i: int in range(strip_seg_count):
		var t0: int = s_i * 2
		var b0: int = t0 + 1
		var t1: int = t0 + 2
		var b1: int = t0 + 3
		var idx_base: int = s_i * 6
		_polygon_strip_indices[idx_base] = t0
		_polygon_strip_indices[idx_base + 1] = t1
		_polygon_strip_indices[idx_base + 2] = b1
		_polygon_strip_indices[idx_base + 3] = t0
		_polygon_strip_indices[idx_base + 4] = b1
		_polygon_strip_indices[idx_base + 5] = b0


func _on_audio_presence_changed(p_is_audible: bool) -> void:
	_audio_audible = p_is_audible
	if not _audio_audible:
		_silence_hold_timer_sec = 0.0


func is_audio_audible() -> bool:
	return _is_audio_audible_for_beats()


func get_audio_activity_weight() -> float:
	return _audio_activity_weight


func _is_audio_audible_for_beats() -> bool:
	if _backdrop_mode == BackdropMode.MENU and not _menu_bgm_active:
		return false
	if audio_analyzer != null and audio_analyzer.live_monitoring_enabled:
		return audio_analyzer.is_audio_present()
	return _audio_audible


func _step_silence_gate(p_dt: float) -> void:
	if _backdrop_mode == BackdropMode.MENU and not _menu_bgm_active:
		_audio_audible = false
		_silence_hold_timer_sec = 0.0
	elif audio_analyzer != null and audio_analyzer.live_monitoring_enabled:
		_audio_audible = audio_analyzer.is_audio_present()
		_live_bass_sample = audio_analyzer.get_live_bass_energy()
		_live_total_sample = audio_analyzer.get_live_total_energy()
	else:
		if (
			_live_total_sample >= AudioAnalyzer.SILENCE_OPEN_TOTAL_THRESHOLD
			or _live_bass_sample >= AudioAnalyzer.SILENCE_OPEN_BASS_THRESHOLD
		):
			_audio_audible = true
			_silence_hold_timer_sec = 0.0
		elif _audio_audible:
			if (
				_live_total_sample < AudioAnalyzer.SILENCE_CLOSE_TOTAL_THRESHOLD
				and _live_bass_sample < AudioAnalyzer.SILENCE_CLOSE_BASS_THRESHOLD
			):
				_silence_hold_timer_sec += p_dt
				var is_digital_silence: bool = (
					_live_total_sample <= AudioAnalyzer.SILENCE_FAST_ZERO_EPSILON
					and _live_bass_sample <= AudioAnalyzer.SILENCE_FAST_ZERO_EPSILON
				)
				var required_hold: float = (
					AudioAnalyzer.SILENCE_FAST_CLOSE_HOLD_SEC
					if is_digital_silence
					else AudioAnalyzer.SILENCE_CLOSE_HOLD_SEC
				)
				if _silence_hold_timer_sec >= required_hold:
					_audio_audible = false
			else:
				_silence_hold_timer_sec = 0.0

	var target_activity: float = 1.0 if _audio_audible else 0.0
	_audio_activity_weight = _exp_smooth(
		_audio_activity_weight,
		target_activity,
		AUDIO_ACTIVITY_ATTACK_RATE,
		AUDIO_ACTIVITY_RELEASE_RATE,
		p_dt
	)
	if target_activity <= 0.0 and _audio_activity_weight < 0.002:
		_audio_activity_weight = 0.0
	if not _audio_audible:
		_target_energy = maxf(0.0, _target_energy - (SPECTRUM_DECAY_SPEED * p_dt))


func _process(p_delta: float) -> void:
	var dt: float = maxf(0.0, p_delta)
	var is_classic: bool = is_classic_style_active()
	_step_silence_gate(dt)
	_ambient_phase += dt * AMBIENT_BREATH_SPEED * _audio_activity_weight
	_shake_phase += dt * (CLASSIC_SHAKE_OSCILLATION_SPEED if is_classic else SHAKE_OSCILLATION_SPEED)

	_current_energy = lerpf(_current_energy, _target_energy, clampf(ENERGY_LERP_SPEED * dt, 0.0, 1.0))
	if not _audio_audible and _target_energy <= 0.0 and _current_energy < 0.002:
		_current_energy = 0.0

	var bass_rate: float = SPECTRUM_ATTACK_SPEED if _target_bass > _smoothed_bass else SPECTRUM_DECAY_SPEED
	var mid_rate: float = SPECTRUM_ATTACK_SPEED if _target_mid > _smoothed_mid else SPECTRUM_DECAY_SPEED
	var high_rate: float = SPECTRUM_ATTACK_SPEED if _target_high > _smoothed_high else SPECTRUM_DECAY_SPEED

	_smoothed_bass = lerpf(_smoothed_bass, _target_bass, clampf(bass_rate * dt, 0.0, 1.0))
	_smoothed_mid = lerpf(_smoothed_mid, _target_mid, clampf(mid_rate * dt, 0.0, 1.0))
	_smoothed_high = lerpf(_smoothed_high, _target_high, clampf(high_rate * dt, 0.0, 1.0))
	if not _audio_audible:
		if _smoothed_bass < 0.002:
			_smoothed_bass = 0.0
		if _smoothed_mid < 0.002:
			_smoothed_mid = 0.0
		if _smoothed_high < 0.002:
			_smoothed_high = 0.0

	_target_bass = maxf(0.0, _target_bass - (SPECTRUM_DECAY_SPEED * dt))
	_target_mid = maxf(0.0, _target_mid - (SPECTRUM_DECAY_SPEED * dt))
	_target_high = maxf(0.0, _target_high - (SPECTRUM_DECAY_SPEED * dt))

	_step_classic_envelope(dt)

	if is_classic:
		var react_mult: float = _bg_config.get_reactivity_multiplier()
		var react_norm: float = clampf((react_mult - 0.55) / 0.90, 0.0, 1.0)
		var max_zoom_for_react: float = lerpf(0.028, CLASSIC_MAX_ZOOM_BOUNCE, react_norm)
		var classic_ambient: float = (sin(_ambient_phase) * 0.5 + 0.5) * lerpf(0.004, 0.010, react_norm) * _audio_activity_weight
		var zoom_drive: float = ((_classic_bass * 0.036) + (_beat_pulse * 0.020) + (_drop_halo_amount * 0.012)) * lerpf(0.42, 1.05, react_norm)
		var target_classic_zoom: float = clampf(
			zoom_drive + classic_ambient,
			0.0,
			max_zoom_for_react
		)
		var zoom_release_rate: float = CLASSIC_ZOOM_RELEASE_RATE if _audio_audible else maxf(CLASSIC_ZOOM_RELEASE_RATE, 5.5)
		_zoom_bounce = _exp_smooth(
			_zoom_bounce,
			target_classic_zoom,
			CLASSIC_ZOOM_ATTACK_RATE,
			zoom_release_rate,
			dt
		)
		if not _audio_audible and _zoom_bounce < 0.001:
			_zoom_bounce = 0.0

		_shake_target *= exp(-CLASSIC_SHAKE_TARGET_DECAY_RATE * dt)
		if _shake_target < 0.001:
			_shake_target = 0.0
		_shake_intensity = _exp_smooth(
			_shake_intensity,
			_shake_target,
			CLASSIC_SHAKE_ATTACK_RATE,
			CLASSIC_SHAKE_RELEASE_RATE,
			dt
		)
		if _shake_intensity > 0.001:
			var shake_scale: float = lerpf(0.28, 1.00, react_norm)
			var classic_tier_mult: float = lerpf(0.55, 1.00, _drop_halo_amount)
			var classic_amp_px: float = clampf(
				_shake_intensity * CLASSIC_MAX_SHAKE_PX * classic_tier_mult * shake_scale,
				0.0,
				CLASSIC_MAX_SHAKE_PX * shake_scale
			)
			_shake_offset_px = Vector2(
				sin(_shake_phase * 1.73) * classic_amp_px,
				cos(_shake_phase * 2.29) * classic_amp_px * 0.85
			)
			_shake_offset_uv = Vector2(
				_shake_offset_px.x / 1080.0,
				_shake_offset_px.y / 1920.0
			)
		else:
			_shake_intensity = 0.0
			_shake_offset_px = Vector2.ZERO
			_shake_offset_uv = Vector2.ZERO
	else:
		var ambient_breath: float = (sin(_ambient_phase) * 0.5 + 0.5) * AMBIENT_ZOOM_AMPLITUDE * _audio_activity_weight
		var target_zoom: float = clampf(
			(_smoothed_bass * 0.16) + (_beat_pulse * 0.07) + ambient_breath,
			0.0,
			MAX_ZOOM_BOUNCE
		)
		_zoom_bounce = lerpf(_zoom_bounce, target_zoom, clampf(ZOOM_DECAY_SPEED * dt, 0.0, 1.0))
		if not _audio_audible and _zoom_bounce < 0.001:
			_zoom_bounce = 0.0

		_shake_intensity = maxf(0.0, _shake_intensity - (SHAKE_DECAY_SPEED * dt))
		if _shake_intensity > 0.001:
			var tier_mult: float = 1.35 if _current_tier >= 2 else 0.75
			var amp_px: float = _shake_intensity * MAX_SHAKE_PX * tier_mult
			_shake_offset_px = Vector2(
				sin(_shake_phase * 1.73) * amp_px,
				cos(_shake_phase * 2.29) * amp_px * 0.85
			)
			_shake_offset_uv = Vector2(
				_shake_offset_px.x / 1080.0,
				_shake_offset_px.y / 1920.0
			)
		else:
			_shake_offset_px = Vector2.ZERO
			_shake_offset_uv = Vector2.ZERO

	if _shake_offset_px != _last_emitted_shake_offset_px:
		_last_emitted_shake_offset_px = _shake_offset_px
		screen_shake_updated.emit(_shake_offset_px)

	var lane_decay: float = LANE_FLASH_DECAY_PER_SEC * dt
	_lane_flashes.x = maxf(0.0, _lane_flashes.x - lane_decay)
	_lane_flashes.y = maxf(0.0, _lane_flashes.y - lane_decay)
	_lane_flashes.z = maxf(0.0, _lane_flashes.z - lane_decay)
	_lane_flashes.w = maxf(0.0, _lane_flashes.w - lane_decay)

	_update_edge_halo(dt)
	if is_nebula_style_active():
		step_nebula(dt)
	elif is_aurora_style_active():
		step_aurora(dt)
	elif is_eclipse_style_active():
		step_eclipse(dt)
	elif is_polygon_style_active():
		step_polygon(dt)
	else:
		_sync_shader_parameters()
		if _hit_effect_overlay != null:
			var flash_active: bool = get_global_hit_flash_energy() > 0.004
			if flash_active or _hit_overlay_was_active:
				_hit_overlay_was_active = flash_active
				_hit_effect_overlay.queue_redraw()


func _draw() -> void:
	if is_nebula_style_active():
		_draw_nebula_backdrop()
	elif is_aurora_style_active():
		_draw_aurora_backdrop()
	elif is_eclipse_style_active():
		_draw_eclipse_backdrop()
	elif is_polygon_style_active():
		_draw_polygon_backdrop()


func apply_background_config(p_config: ReactiveBackgroundConfig) -> void:
	if p_config == null:
		_bg_config.reset_to_defaults()
	else:
		_bg_config.copy_from(p_config)
	_apply_active_style_mode()


func get_background_config_snapshot() -> ReactiveBackgroundConfig:
	return _bg_config.duplicate_config()


func get_active_style() -> String:
	return _bg_config.style


func is_nebula_style_active() -> bool:
	return _bg_config.style == ReactiveBackgroundConfig.STYLE_NEBULA


func is_waves_style_active() -> bool:
	return is_nebula_style_active()


func is_aurora_style_active() -> bool:
	return _bg_config.style == ReactiveBackgroundConfig.STYLE_AURORA


func is_eclipse_style_active() -> bool:
	return _bg_config.style == ReactiveBackgroundConfig.STYLE_ECLIPSE


func is_polygon_style_active() -> bool:
	return _bg_config.style == ReactiveBackgroundConfig.STYLE_POLYGON


func get_nebula_cloud_count() -> int:
	return NEBULA_CLOUD_COUNT if is_nebula_style_active() else 0


func get_nebula_cloud_texture() -> GradientTexture2D:
	return _nebula_cloud_texture


func _compute_nebula_musical_drive() -> float:
	var react_mult: float = _bg_config.get_reactivity_multiplier()
	var tier_drop: float = (0.72 if _current_tier >= 3 else (0.46 if _current_tier >= 2 else 0.0)) * _audio_activity_weight
	return clampf(
		((_nebula_beat_boost * 0.85) + maxf(_nebula_drop_boost * 0.80, tier_drop) + (_smoothed_bass * 0.62) + (_smoothed_mid * 0.18)) * react_mult,
		0.0,
		2.10
	)


func get_nebula_brightness_multiplier() -> float:
	var drive: float = _compute_nebula_musical_drive()
	return 1.0 + (drive * 0.95)


func get_nebula_breath_scale() -> float:
	var react_mult: float = _bg_config.get_reactivity_multiplier()
	var bass_breath: float = clampf(((_smoothed_bass * 0.16) + (_nebula_beat_boost * 0.10)) * react_mult, 0.0, 0.30)
	return 1.0 + bass_breath


func get_nebula_core_boost() -> float:
	var react_mult: float = _bg_config.get_reactivity_multiplier()
	var tier_drop: float = (0.82 if _current_tier >= 3 else (0.55 if _current_tier >= 2 else 0.0)) * _audio_activity_weight
	return clampf(
		(maxf(_nebula_drop_boost, tier_drop) + (_nebula_beat_boost * 0.45) + (_smoothed_bass * 0.32)) * react_mult,
		0.0,
		1.60
	)


func get_nebula_pulse_count() -> int:
	return _nebula_pulse_count


func get_nebula_color_phase() -> float:
	return _nebula_color_phase


func _sample_nebula_neon_color(p_phase: float) -> Color:
	var norm: float = fposmod(p_phase / TAU, 1.0)
	var col: Color = NEBULA_COLOR_TURQUOISE
	if norm < 0.20:
		col = NEBULA_COLOR_TURQUOISE.lerp(NEBULA_COLOR_CYAN, smoothstep(0.0, 0.20, norm))
	elif norm < 0.40:
		col = NEBULA_COLOR_CYAN.lerp(NEBULA_COLOR_BLUE, smoothstep(0.20, 0.40, norm))
	elif norm < 0.60:
		col = NEBULA_COLOR_BLUE.lerp(NEBULA_COLOR_VIOLET, smoothstep(0.40, 0.60, norm))
	elif norm < 0.80:
		col = NEBULA_COLOR_VIOLET.lerp(NEBULA_COLOR_MAGENTA, smoothstep(0.60, 0.80, norm))
	else:
		col = NEBULA_COLOR_MAGENTA.lerp(NEBULA_COLOR_TURQUOISE, smoothstep(0.80, 1.0, norm))
	return Color(
		minf(col.r, NEBULA_MAX_RGB_CHANNEL),
		minf(col.g, NEBULA_MAX_RGB_CHANNEL),
		minf(col.b, NEBULA_MAX_RGB_CHANNEL),
		1.0
	)


func get_nebula_cloud_color(p_cloud_idx: int = 0) -> Color:
	var idx: int = posmod(p_cloud_idx, NEBULA_CLOUD_COUNT)
	return _sample_nebula_neon_color(_nebula_color_phase + NEBULA_CLOUD_PHASES[idx])


func get_nebula_cloud_alpha(p_cloud_idx: int = 0) -> float:
	var react_mult: float = _bg_config.get_reactivity_multiplier()
	var tier_drop: float = (0.72 if _current_tier >= 3 else (0.46 if _current_tier >= 2 else 0.0)) * _audio_activity_weight
	var energy_drive: float = clampf(
		((_smoothed_bass * 0.42) + (_nebula_beat_boost * 0.50) + maxf(_nebula_drop_boost * 0.58, tier_drop)) * react_mult,
		0.0,
		1.25
	)
	var cloud_var: float = 0.018 * float(posmod(p_cloud_idx, 2))
	return clampf(NEBULA_MIN_ALPHA + cloud_var + (energy_drive * 0.13), NEBULA_MIN_ALPHA, NEBULA_MAX_ALPHA)


func get_eclipse_halo_texture() -> GradientTexture2D:
	return _eclipse_halo_texture


func get_eclipse_core_shadow_texture() -> GradientTexture2D:
	return _eclipse_core_shadow_texture


func get_eclipse_core_glow_texture() -> GradientTexture2D:
	return _eclipse_core_glow_texture


func _compute_eclipse_musical_drive() -> float:
	var react_mult: float = _bg_config.get_reactivity_multiplier()
	var tier_drop: float = (0.85 if _current_tier >= 3 else (0.55 if _current_tier >= 2 else 0.0)) * _audio_activity_weight
	return clampf(
		((_eclipse_beat_boost * 1.05) + maxf(_eclipse_drop_boost * 0.90, tier_drop) + (_smoothed_bass * 0.65)) * react_mult,
		0.0,
		2.30
	)


func _compute_eclipse_target_scale() -> float:
	var drive: float = _compute_eclipse_musical_drive()
	var ambient_swell: float = sin(_eclipse_time * 1.05) * 0.035 * _audio_activity_weight
	return clampf(ECLIPSE_SCALE_IDLE + ambient_swell + (drive * 0.42), ECLIPSE_SCALE_MIN, ECLIPSE_SCALE_MAX)


func get_eclipse_breath_scale() -> float:
	return clampf(_eclipse_pulse_scale, ECLIPSE_SCALE_MIN, ECLIPSE_SCALE_MAX)


func get_eclipse_color_mix() -> float:
	var slow_wave: float = (sin(_eclipse_color_phase) * 0.5) + 0.5
	var beat_push: float = clampf((_eclipse_beat_boost * 0.38) + (_eclipse_drop_boost * 0.48), 0.0, 0.65)
	return clampf(lerpf(slow_wave, 1.0 - slow_wave, beat_push), 0.0, 1.0)


func _sample_eclipse_neon_color(p_phase: float) -> Color:
	var norm: float = fposmod(p_phase / TAU, 1.0)
	var col: Color = ECLIPSE_COLOR_TURQUOISE
	if norm < 0.25:
		col = ECLIPSE_COLOR_TURQUOISE.lerp(ECLIPSE_COLOR_CYAN, smoothstep(0.0, 0.25, norm))
	elif norm < 0.50:
		col = ECLIPSE_COLOR_CYAN.lerp(ECLIPSE_COLOR_BLUE, smoothstep(0.25, 0.50, norm))
	elif norm < 0.75:
		col = ECLIPSE_COLOR_BLUE.lerp(ECLIPSE_COLOR_VIOLET, smoothstep(0.50, 0.75, norm))
	else:
		col = ECLIPSE_COLOR_VIOLET.lerp(ECLIPSE_COLOR_TURQUOISE, smoothstep(0.75, 1.0, norm))
	return Color(
		minf(col.r, ECLIPSE_MAX_RGB_CHANNEL),
		minf(col.g, ECLIPSE_MAX_RGB_CHANNEL),
		minf(col.b, ECLIPSE_MAX_RGB_CHANNEL),
		1.0
	)


func get_eclipse_current_color() -> Color:
	return _sample_eclipse_neon_color(_eclipse_color_phase)


func get_eclipse_core_neon_color() -> Color:
	var drive: float = clampf(_compute_eclipse_musical_drive() * 0.45, 0.0, 1.0)
	var base: Color = _sample_eclipse_neon_color(_eclipse_color_phase + 0.55 + (drive * 0.40))
	var lifted: Color = base.lerp(Color(0.86, 0.91, 0.92, 1.0), 0.26 + (drive * 0.14))
	return Color(
		minf(lifted.r, ECLIPSE_MAX_RGB_CHANNEL),
		minf(lifted.g, ECLIPSE_MAX_RGB_CHANNEL),
		minf(lifted.b, ECLIPSE_MAX_RGB_CHANNEL),
		1.0
	)


func get_eclipse_pulse_count() -> int:
	return _eclipse_pulse_count


func get_global_hit_flash_energy() -> float:
	return maxf(maxf(_lane_flashes.x, _lane_flashes.y), maxf(_lane_flashes.z, _lane_flashes.w))


func is_custom_hit_flash_rendering() -> bool:
	if get_global_hit_flash_energy() <= 0.004:
		return false
	return (
		is_nebula_style_active()
		or is_aurora_style_active()
		or is_eclipse_style_active()
		or is_polygon_style_active()
		or _hit_effect_style == HIT_EFFECT_STAR
		or _hit_effect_style == HIT_EFFECT_CROWN
	)


func apply_gameplay_effects_config(p_config: GameplayEffectsConfig) -> void:
	if p_config == null:
		set_hit_effect_style(HIT_EFFECT_CLASSIC)
	else:
		set_hit_effect_style(p_config.hit_effect)


func set_hit_effect_style(p_style: String) -> void:
	_hit_effect_style = GameplayEffectsConfig.sanitize_hit_effect(p_style)
	_sync_shader_parameters()
	queue_redraw()
	if _hit_effect_overlay != null:
		_hit_effect_overlay.queue_redraw()


func set_hit_line_normalized_y(p_norm_y: float) -> void:
	_hit_line_normalized_y = clampf(p_norm_y, 0.25, 0.94)
	queue_redraw()
	if _hit_effect_overlay != null:
		_hit_effect_overlay.queue_redraw()


func sync_lane_geometry_from_lane_field(p_lane_field: LaneField) -> void:
	if p_lane_field == null:
		return
	if _lane_global_rects_scratch.size() != 4:
		_lane_global_rects_scratch.resize(4)
	for lane_idx: int in range(4):
		_lane_global_rects_scratch[lane_idx] = p_lane_field.get_lane_global_rect(lane_idx)
	sync_lane_geometry_from_global(_lane_global_rects_scratch, p_lane_field.get_judgment_line_global_y())


func sync_lane_geometry_from_global(
	p_lane_global_rects: Array[Rect2],
	p_judgment_global_y: float
) -> void:
	var bg_global_pos: Vector2 = global_position if is_inside_tree() else position
	_lane_local_rects.clear()
	for i: int in range(p_lane_global_rects.size()):
		var g_rect: Rect2 = p_lane_global_rects[i]
		_lane_local_rects.append(Rect2(g_rect.position - bg_global_pos, g_rect.size))
	_judgment_line_local_y = p_judgment_global_y - bg_global_pos.y
	_has_synced_lane_geometry = _lane_local_rects.size() >= 4
	var bounds_h: float = maxf(1.0, _resolve_draw_bounds().y)
	if _judgment_line_local_y >= 0.0:
		_hit_line_normalized_y = clampf(_judgment_line_local_y / bounds_h, 0.25, 0.94)
	_sync_shader_parameters()
	queue_redraw()
	if _hit_effect_overlay != null:
		_hit_effect_overlay.queue_redraw()


func has_synced_lane_geometry() -> bool:
	return _has_synced_lane_geometry


func get_synced_lane_local_rect(p_lane: int) -> Rect2:
	if p_lane < 0 or p_lane >= _lane_local_rects.size():
		return Rect2()
	return _lane_local_rects[p_lane]


func get_hit_effect_lane_global_rect(p_lane: int) -> Rect2:
	var local_rect: Rect2 = _resolve_hit_lane_rect(p_lane, _resolve_draw_bounds())
	var bg_global_pos: Vector2 = global_position if is_inside_tree() else position
	return Rect2(bg_global_pos + local_rect.position, local_rect.size)


func get_hit_effect_lane_center_global_x(p_lane: int) -> float:
	var r: Rect2 = get_hit_effect_lane_global_rect(p_lane)
	return r.position.x + (r.size.x * 0.5)


func _resolve_hit_lane_rect(p_lane: int, p_bounds: Vector2) -> Rect2:
	var clamped_lane: int = clampi(p_lane, 0, 3)
	if _has_synced_lane_geometry and clamped_lane < _lane_local_rects.size():
		return _lane_local_rects[clamped_lane]
	var fallback_w: float = maxf(1.0, p_bounds.x * 0.25)
	return Rect2(float(clamped_lane) * fallback_w, 0.0, fallback_w, maxf(1.0, p_bounds.y))


func get_synced_judgment_line_local_y() -> float:
	if _has_synced_lane_geometry and _judgment_line_local_y >= 0.0:
		return _judgment_line_local_y
	return _resolve_draw_bounds().y * _hit_line_normalized_y


func get_hit_effect_style() -> String:
	return _hit_effect_style


func set_vfx_relief_scale(p_scale: float) -> void:
	_vfx_relief_scale = clampf(p_scale, 0.5, 1.0)
	queue_redraw()
	if _hit_effect_overlay != null:
		_hit_effect_overlay.queue_redraw()


func get_vfx_relief_scale() -> float:
	return _vfx_relief_scale


func get_hit_effect_drop_factor() -> float:
	var tier_drop: float = 1.0 if _current_tier >= 3 else (0.72 if _current_tier >= 2 else 0.0)
	var live_drop: float = 0.85 if _is_gameplay_drop_active() else 0.0
	return clampf(maxf(maxf(tier_drop, live_drop), edge_drop_boost), 0.0, 1.0)


func get_hit_effect_reach_multiplier() -> float:
	return 1.0 + (get_hit_effect_drop_factor() * 0.45)


func get_hit_beam_texture() -> GradientTexture2D:
	return _hit_beam_texture


func get_hit_beam_vertical_texture() -> GradientTexture2D:
	return _hit_beam_vertical_texture


func get_hit_radial_texture() -> GradientTexture2D:
	return _hit_radial_texture


func get_hit_crown_fan_texture() -> GradientTexture2D:
	return _hit_crown_fan_texture


func get_crown_max_alpha() -> float:
	return CROWN_MAX_ALPHA


func get_crown_fan_spread_multiplier() -> float:
	return 1.0 + (get_hit_effect_drop_factor() * 0.12)


func compute_crown_draw_width(p_lane_width: float) -> float:
	var safe_lane_w: float = maxf(2.0, p_lane_width)
	return maxf(0.0, safe_lane_w - (CROWN_LANE_INSET_PX * 2.0))


func compute_crown_lane_rect(p_lane_idx: int, p_bounds: Vector2) -> Rect2:
	var clamped_lane: int = clampi(p_lane_idx, 0, 3)
	var reach_mult: float = get_hit_effect_reach_multiplier()
	var crown_height: float = p_bounds.y * 0.42 * reach_mult

	if _has_synced_lane_geometry and clamped_lane < _lane_local_rects.size():
		var lane_rect: Rect2 = _lane_local_rects[clamped_lane]
		var judgment_y: float = _judgment_line_local_y if _judgment_line_local_y >= 0.0 else (p_bounds.y * _hit_line_normalized_y)
		var top_y: float = maxf(0.0, judgment_y - crown_height)
		var bottom_y: float = maxf(judgment_y, lane_rect.end.y)
		var x_left: float = lane_rect.position.x
		var x_right: float = maxf(x_left + 1.0, lane_rect.end.x)
		return Rect2(x_left, top_y, x_right - x_left, maxf(0.0, bottom_y - top_y))

	var lane_w: float = maxf(4.0, p_bounds.x * 0.25)
	var lane_left: float = float(clamped_lane) * lane_w
	var lane_right: float = lane_left + lane_w
	var draw_left: float = lane_left + CROWN_LANE_INSET_PX
	var draw_right: float = maxf(draw_left + 1.0, lane_right - CROWN_LANE_INSET_PX)
	var hit_zone_y: float = p_bounds.y * _hit_line_normalized_y
	var fallback_top_y: float = maxf(0.0, hit_zone_y - crown_height)
	var fallback_bottom_y: float = maxf(hit_zone_y, p_bounds.y)
	return Rect2(draw_left, fallback_top_y, draw_right - draw_left, maxf(0.0, fallback_bottom_y - fallback_top_y))


static func get_star_arm_directions() -> PackedVector2Array:
	if _cached_star_arm_directions.size() != 4:
		var dirs: PackedVector2Array = PackedVector2Array()
		dirs.resize(4)
		for i: int in range(4):
			var angle_rad: float = STAR_ARM_ANGLE_RAD + (float(i) * (PI * 0.5))
			dirs[i] = Vector2(cos(angle_rad), sin(angle_rad))
		_cached_star_arm_directions = dirs
	return _cached_star_arm_directions


func get_aurora_curtain_count() -> int:
	return AURORA_CURTAIN_COUNT if is_aurora_style_active() else 0


func get_aurora_brightness_multiplier() -> float:
	var drive: float = _compute_aurora_musical_drive()
	return 1.0 + (drive * 1.10)


func get_aurora_blur_scale() -> float:
	var drive: float = _compute_aurora_musical_drive()
	return 1.0 + (drive * 0.58)


func get_aurora_vertical_stretch() -> float:
	var drive: float = _compute_aurora_musical_drive()
	return clampf(1.0 + (drive * 0.20), 1.0, 1.38)


func get_aurora_peak_alpha() -> float:
	var bright_mult: float = get_aurora_brightness_multiplier()
	return clampf(0.125 * bright_mult, 0.0, AURORA_MAX_ALPHA)


func get_aurora_vertical_texture() -> GradientTexture2D:
	return _aurora_vertical_texture


func get_aurora_horizontal_texture() -> GradientTexture2D:
	return _aurora_horizontal_texture


func get_aurora_undulation_multiplier() -> float:
	var react_mult: float = _bg_config.get_reactivity_multiplier()
	var tier_drop: float = (0.65 if _current_tier >= 3 else (0.42 if _current_tier >= 2 else 0.0)) * _audio_activity_weight
	var drive: float = clampf(
		((_aurora_beat_boost * 0.90) + maxf(_aurora_drop_boost * 0.72, tier_drop) + (_smoothed_mid * 0.42) + (_smoothed_bass * 0.28)) * react_mult,
		0.0,
		2.00
	)
	return 1.0 + (drive * 1.44)


func _compute_aurora_musical_drive() -> float:
	var react_mult: float = _bg_config.get_reactivity_multiplier()
	var tier_drop: float = (0.72 if _current_tier >= 3 else (0.48 if _current_tier >= 2 else 0.0)) * _audio_activity_weight
	return clampf(
		((_aurora_beat_boost * 0.95) + maxf(_aurora_drop_boost * 0.80, tier_drop) + (_smoothed_bass * 0.52) + (_smoothed_high * 0.18)) * react_mult,
		0.0,
		2.15
	)


func get_aurora_primary_color() -> Color:
	return _sample_aurora_color(_aurora_color_phase)


func get_aurora_pulse_count() -> int:
	return _aurora_pulse_count


func trigger_wave_pulse(p_strength: float = 0.85, p_is_drop: bool = false, _p_bypass_cooldown: bool = false) -> void:
	var s: float = clampf(p_strength, 0.20, 1.0)
	if is_nebula_style_active():
		_nebula_beat_boost = maxf(_nebula_beat_boost, s)
		if p_is_drop:
			_nebula_drop_boost = maxf(_nebula_drop_boost, s)
		_nebula_color_phase = wrapf(_nebula_color_phase + (0.68 if p_is_drop else 0.32), 0.0, TAU)
		_nebula_pulse_count += 1
		queue_redraw()
	elif is_aurora_style_active():
		_aurora_beat_boost = maxf(_aurora_beat_boost, s)
		if p_is_drop:
			_aurora_drop_boost = maxf(_aurora_drop_boost, s)
		_aurora_pulse_count += 1
		queue_redraw()
	elif is_eclipse_style_active():
		_eclipse_beat_boost = maxf(_eclipse_beat_boost, s)
		if p_is_drop:
			_eclipse_drop_boost = maxf(_eclipse_drop_boost, s)
		_eclipse_color_phase = wrapf(_eclipse_color_phase + (0.92 if p_is_drop else 0.52), 0.0, TAU)
		var target_scale: float = _compute_eclipse_target_scale()
		_eclipse_pulse_scale = lerpf(_eclipse_pulse_scale, target_scale, 0.55)
		_eclipse_pulse_count += 1
		queue_redraw()
	elif is_polygon_style_active():
		_polygon_beat_boost = maxf(_polygon_beat_boost, s)
		if p_is_drop:
			_polygon_drop_boost = maxf(_polygon_drop_boost, s)
		_polygon_color_phase = wrapf(_polygon_color_phase + (0.52 if p_is_drop else 0.22), 0.0, TAU)
		_polygon_pulse_count += 1
		queue_redraw()


func step_nebula(p_delta: float) -> void:
	if not is_nebula_style_active():
		return
	var dt: float = clampf(p_delta, 0.0, 0.1)
	_nebula_beat_boost *= exp(-NEBULA_BEAT_DECAY_RATE * dt)
	if _nebula_beat_boost < 0.002:
		_nebula_beat_boost = 0.0
	_nebula_drop_boost *= exp(-NEBULA_DROP_DECAY_RATE * dt)
	if _nebula_drop_boost < 0.002:
		_nebula_drop_boost = 0.0

	var drift_speed: float = (0.48 + (_compute_nebula_musical_drive() * 0.22)) * _audio_activity_weight
	_nebula_time += dt * drift_speed
	var color_speed: float = (0.42 + (_nebula_beat_boost * 0.65) + (_nebula_drop_boost * 0.95) + (_smoothed_bass * 0.35)) * _audio_activity_weight
	_nebula_color_phase = wrapf(_nebula_color_phase + (dt * color_speed), 0.0, TAU)
	var active_visual: bool = (
		_audio_activity_weight > 0.002
		or _nebula_beat_boost > 0.0
		or _nebula_drop_boost > 0.0
		or get_global_hit_flash_energy() > 0.004
	)
	if active_visual or not _procedural_idle_settled:
		_procedural_idle_settled = not active_visual
		queue_redraw()


func step_eclipse(p_delta: float) -> void:
	if not is_eclipse_style_active():
		return
	var dt: float = clampf(p_delta, 0.0, 0.1)
	_eclipse_beat_boost *= exp(-ECLIPSE_BEAT_DECAY_RATE * dt)
	if _eclipse_beat_boost < 0.002:
		_eclipse_beat_boost = 0.0
	_eclipse_drop_boost *= exp(-ECLIPSE_DROP_DECAY_RATE * dt)
	if _eclipse_drop_boost < 0.002:
		_eclipse_drop_boost = 0.0

	var target_scale: float = _compute_eclipse_target_scale()
	var scale_rate: float = ECLIPSE_SCALE_ATTACK_RATE if target_scale > _eclipse_pulse_scale else ECLIPSE_SCALE_RELEASE_RATE
	_eclipse_pulse_scale = lerpf(_eclipse_pulse_scale, target_scale, clampf(scale_rate * dt, 0.0, 1.0))
	if not _audio_audible and absf(_eclipse_pulse_scale - ECLIPSE_SCALE_IDLE) < 0.001:
		_eclipse_pulse_scale = ECLIPSE_SCALE_IDLE

	_eclipse_time += dt * (0.78 + (_eclipse_drop_boost * 0.45)) * _audio_activity_weight
	_eclipse_color_phase = wrapf(
		_eclipse_color_phase + (dt * (0.48 + (_eclipse_drop_boost * 0.85) + (_eclipse_beat_boost * 0.50)) * _audio_activity_weight),
		0.0,
		TAU
	)
	var active_visual: bool = (
		_audio_activity_weight > 0.002
		or _eclipse_beat_boost > 0.0
		or _eclipse_drop_boost > 0.0
		or absf(_eclipse_pulse_scale - ECLIPSE_SCALE_IDLE) >= 0.001
		or get_global_hit_flash_energy() > 0.004
	)
	if active_visual or not _procedural_idle_settled:
		_procedural_idle_settled = not active_visual
		queue_redraw()


func step_aurora(p_delta: float) -> void:
	if not is_aurora_style_active():
		return
	var dt: float = clampf(p_delta, 0.0, 0.1)
	_aurora_beat_boost *= exp(-AURORA_BEAT_DECAY_RATE * dt)
	if _aurora_beat_boost < 0.002:
		_aurora_beat_boost = 0.0
	_aurora_drop_boost *= exp(-3.0 * dt)
	if _aurora_drop_boost < 0.002:
		_aurora_drop_boost = 0.0

	var undul_mult: float = get_aurora_undulation_multiplier()
	_aurora_time += dt * (0.65 + (0.35 * undul_mult)) * _audio_activity_weight
	_aurora_color_phase = wrapf(_aurora_color_phase + (dt * 0.28 * (1.0 + (_aurora_drop_boost * 0.5)) * _audio_activity_weight), 0.0, TAU)
	var active_visual: bool = (
		_audio_activity_weight > 0.002
		or _aurora_beat_boost > 0.0
		or _aurora_drop_boost > 0.0
		or get_global_hit_flash_energy() > 0.004
	)
	if active_visual or not _procedural_idle_settled:
		_procedural_idle_settled = not active_visual
		queue_redraw()


func inject_spectrum_bands(p_bands: PackedFloat32Array) -> void:
	_on_spectrum_bands_updated(p_bands)


func _on_spectrum_bands_updated(p_bands: PackedFloat32Array) -> void:
	if p_bands.is_empty():
		return
	_polygon_has_live_bands = true
	var src_count: int = p_bands.size()
	var audible: bool = _is_audio_audible_for_beats()
	for i: int in range(POLYGON_HALF_BAND_COUNT):
		if not audible:
			_polygon_target_bands[i] = 0.0
		else:
			var src_idx: int = clampi(int(floor((float(i) / float(POLYGON_HALF_BAND_COUNT)) * float(src_count))), 0, src_count - 1)
			_polygon_target_bands[i] = clampf(p_bands[src_idx], 0.0, 1.0)


func _synthesize_polygon_bands_from_macro(p_bass: float, p_mid: float, p_high: float) -> void:
	for i: int in range(POLYGON_HALF_BAND_COUNT):
		var frac: float = float(i) / float(maxi(1, POLYGON_HALF_BAND_COUNT - 1))
		var val: float = 0.0
		if frac < 0.35:
			val = lerpf(p_bass, p_mid, smoothstep(0.0, 0.35, frac))
		elif frac < 0.72:
			val = lerpf(p_mid, p_high, smoothstep(0.35, 0.72, frac))
		else:
			val = p_high * lerpf(1.0, 0.65, smoothstep(0.72, 1.0, frac))
		_polygon_target_bands[i] = clampf(val, 0.0, 1.0)


func _compute_polygon_drop_factor() -> float:
	var tier_drop: float = (0.85 if _current_tier >= 3 else (0.55 if _current_tier >= 2 else 0.0)) * _audio_activity_weight
	var sustained: float = _drop_halo_amount * _audio_activity_weight
	return clampf(maxf(maxf(_polygon_drop_boost, tier_drop), sustained), 0.0, 1.0)


func get_polygon_pulse_count() -> int:
	return _polygon_pulse_count


func get_polygon_drop_boost() -> float:
	return _polygon_drop_boost


func get_polygon_smoothed_bands() -> PackedFloat32Array:
	return _polygon_smoothed_bands.duplicate()


func get_polygon_max_height_ratio(p_bounds: Vector2 = Vector2.ZERO) -> float:
	var bounds: Vector2 = p_bounds if (p_bounds.x > 1.0 and p_bounds.y > 1.0) else _resolve_draw_bounds()
	var aspect: float = clampf(bounds.x / maxf(1.0, bounds.y), 0.25, 4.0)
	var aspect_t: float = clampf((aspect - 0.5625) / (1.7778 - 0.5625), 0.0, 1.0)
	return lerpf(0.48, 0.54, aspect_t)


func get_polygon_glow_intensity() -> float:
	var drop_factor: float = _compute_polygon_drop_factor()
	return clampf((0.45 + (_polygon_beat_boost * 0.25) + (drop_factor * 0.70)) * _audio_activity_weight, 0.0, 1.25)


func get_polygon_blur_multiplier() -> float:
	var drop_factor: float = _compute_polygon_drop_factor()
	return 1.0 + ((_polygon_beat_boost * 0.28) + (drop_factor * 1.18)) * _audio_activity_weight


func get_polygon_fill_alpha() -> float:
	var drop_factor: float = _compute_polygon_drop_factor()
	var beat_drive: float = clampf((_polygon_beat_boost * 0.65) + (_smoothed_bass * 0.35), 0.0, 1.0)
	return clampf((0.16 + (beat_drive * 0.10) + (drop_factor * 0.20)) * _audio_activity_weight, 0.0, POLYGON_MAX_FILL_ALPHA)


func get_polygon_curve_points_for_bounds(p_bounds: Vector2 = Vector2.ZERO) -> PackedVector2Array:
	var bounds: Vector2 = p_bounds if (p_bounds.x > 1.0 and p_bounds.y > 1.0) else _resolve_draw_bounds()
	_rebuild_polygon_curve_geometry(bounds)
	return _polygon_curve_pts.duplicate()


func step_polygon(p_delta: float) -> void:
	if not is_polygon_style_active():
		return
	var dt: float = clampf(p_delta, 0.0, 0.1)
	var audible: bool = _is_audio_audible_for_beats()
	var beat_decay: float = POLYGON_BEAT_DECAY_RATE if audible else maxf(POLYGON_BEAT_DECAY_RATE, 7.5)
	var drop_decay: float = POLYGON_DROP_DECAY_RATE if audible else maxf(POLYGON_DROP_DECAY_RATE, 6.0)
	_polygon_beat_boost *= exp(-beat_decay * dt)
	if _polygon_beat_boost < 0.002:
		_polygon_beat_boost = 0.0
	_polygon_drop_boost *= exp(-drop_decay * dt)
	if _polygon_drop_boost < 0.002:
		_polygon_drop_boost = 0.0

	var release_rate: float = POLYGON_BAND_RELEASE_RATE if audible else POLYGON_BAND_SILENCE_RELEASE_RATE

	var any_band_active: bool = false
	for i: int in range(POLYGON_HALF_BAND_COUNT):
		var target_val: float = clampf(_polygon_target_bands[i], 0.0, 1.0) if audible else 0.0
		var smoothed: float = _exp_smooth(
			_polygon_smoothed_bands[i],
			target_val,
			POLYGON_BAND_ATTACK_RATE,
			release_rate,
			dt
		)
		if not audible and smoothed < 0.002:
			smoothed = 0.0
		_polygon_smoothed_bands[i] = smoothed
		if smoothed > 0.0:
			any_band_active = true
		if audible:
			var cur_env: float = _polygon_band_env[i]
			var env_rate: float = POLYGON_ENV_ATTACK_RATE if smoothed >= cur_env else POLYGON_ENV_DECAY_RATE
			var next_env: float = lerpf(cur_env, smoothed, 1.0 - exp(-env_rate * dt))
			_polygon_band_env[i] = clampf(next_env, POLYGON_ENV_MIN_FLOOR, 1.0)
		else:
			_polygon_target_bands[i] = 0.0
			_polygon_band_env[i] = lerpf(
				_polygon_band_env[i],
				POLYGON_ENV_INITIAL_LEVEL,
				1.0 - exp(-POLYGON_ENV_SILENCE_RESET_RATE * dt)
			)

	var drop_factor: float = _compute_polygon_drop_factor()
	_polygon_time += dt * (0.55 + (drop_factor * 0.55)) * _audio_activity_weight
	_polygon_color_phase = wrapf(
		_polygon_color_phase + (dt * (0.28 + (_polygon_beat_boost * 0.35) + (drop_factor * 0.65)) * _audio_activity_weight),
		0.0,
		TAU
	)
	var active_visual: bool = (
		any_band_active
		or _audio_activity_weight > 0.002
		or _polygon_beat_boost > 0.0
		or _polygon_drop_boost > 0.0
		or get_global_hit_flash_energy() > 0.004
	)
	if active_visual or not _procedural_idle_settled:
		_procedural_idle_settled = not active_visual
		queue_redraw()


func is_classic_style_active() -> bool:
	return (
		not is_nebula_style_active()
		and not is_aurora_style_active()
		and not is_eclipse_style_active()
		and not is_polygon_style_active()
	)


func get_classic_energy_level() -> float:
	return _classic_energy


func get_classic_bass_energy() -> float:
	return _classic_bass


func get_drop_halo_amount() -> float:
	return _drop_halo_amount


func _get_classic_motion_scale() -> float:
	var react_mult: float = _bg_config.get_reactivity_multiplier()
	return clampf(pow(react_mult, 1.35), 0.30, 1.65)


func _get_classic_glow_scale() -> float:
	var react_mult: float = _bg_config.get_reactivity_multiplier()
	return clampf(lerpf(0.76, 1.18, (react_mult - 0.55) / 0.90), 0.72, 1.20)


func _get_classic_drop_halo_scale() -> float:
	var react_mult: float = _bg_config.get_reactivity_multiplier()
	return clampf(lerpf(0.65, 1.12, (react_mult - 0.55) / 0.90), 0.60, 1.15)


func set_perimeter_wave_enabled(p_enabled: bool) -> void:
	perimeter_wave_enabled = p_enabled
	if not perimeter_wave_enabled:
		_edge_glow_target = 0.0
		_edge_drop_target = 0.0
		_edge_width_target = EDGE_BASE_WIDTH
		edge_glow_intensity = 0.0
		edge_drop_boost = 0.0
		edge_glow_width = EDGE_BASE_WIDTH
		wave_blur_intensity = 0.0
	_sync_shader_parameters()


func is_perimeter_wave_enabled() -> bool:
	return perimeter_wave_enabled


func set_backdrop_mode(p_mode: int) -> void:
	_backdrop_mode = clampi(p_mode, BackdropMode.MENU, BackdropMode.GAMEPLAY)
	if _backdrop_mode == BackdropMode.MENU:
		_drop_sustain_timer_sec = 0.0
		_drop_halo_amount = 0.0
		_edge_glow_target = 0.0
		_edge_drop_target = 0.0
		_edge_width_target = EDGE_BASE_WIDTH
		edge_glow_intensity = 0.0
		edge_drop_boost = 0.0
		edge_glow_width = EDGE_BASE_WIDTH
		wave_blur_intensity = 0.0
	_sync_shader_parameters()


func set_menu_bgm_active(p_active: bool) -> void:
	_menu_bgm_active = p_active
	if not _menu_bgm_active and _backdrop_mode == BackdropMode.MENU:
		_audio_audible = false
		_audio_activity_weight = 0.0
		_silence_hold_timer_sec = 0.0
		_live_bass_sample = 0.0
		_live_total_sample = 0.0
		_target_bass = 0.0
		_target_mid = 0.0
		_target_high = 0.0
		_beat_pulse_target = 0.0
		_beat_pulse = 0.0
	_sync_shader_parameters()


func inject_audio_metrics(
	p_bass_energy: float,
	p_mid_energy: float,
	p_high_energy: float,
	p_total_energy: float,
	p_beat_pulsed: bool = false
) -> void:
	_on_spectrum_updated(p_bass_energy, p_mid_energy, p_high_energy, p_total_energy)
	if p_beat_pulsed:
		_on_beat_pulsed(_beat_pulse_count + 1, 0.0)


func get_edge_glow_intensity() -> float:
	return edge_glow_intensity


func get_edge_glow_width() -> float:
	return edge_glow_width


func get_edge_drop_boost() -> float:
	return edge_drop_boost


func get_aspect_ratio() -> float:
	return _aspect_ratio


func get_wave_amplitude() -> float:
	return wave_amplitude


func get_wave_blur_intensity() -> float:
	return wave_blur_intensity


func get_effective_wave_reach() -> float:
	return get_effective_lateral_wave_reach()


func get_effective_lateral_wave_reach() -> float:
	if not perimeter_wave_enabled:
		return 0.0
	var spectral_max: float = ((_smoothed_bass * 0.0075) + (_smoothed_mid * 0.0055) + (_smoothed_high * 0.0035)) * wave_amplitude
	var beat_max: float = (edge_glow_intensity * 0.013) + (edge_drop_boost * 0.015)
	return clampf(0.015 + ((spectral_max + beat_max) * EDGE_LATERAL_WAVE_BOOST), 0.005, EDGE_MAX_REACH_LATERAL)


func get_effective_vertical_wave_reach() -> float:
	if not perimeter_wave_enabled:
		return 0.0
	var spectral_max: float = ((_smoothed_bass * 0.0075) + (_smoothed_mid * 0.0055) + (_smoothed_high * 0.0035)) * wave_amplitude
	var beat_max: float = (edge_glow_intensity * 0.013) + (edge_drop_boost * 0.015)
	return clampf(0.010 + spectral_max + beat_max, 0.006, EDGE_MAX_REACH_VERTICAL)


func get_effective_wave_opacity() -> float:
	if not perimeter_wave_enabled:
		return 0.0
	return clampf(
		wave_blur_intensity + (edge_glow_intensity * 0.16) + (edge_drop_boost * 0.22),
		0.0,
		EDGE_MAX_OPACITY
	)


func get_smoothed_mid_energy() -> float:
	return _smoothed_mid


func get_smoothed_high_energy() -> float:
	return _smoothed_high


func reset_shake() -> void:
	_shake_intensity = 0.0
	_shake_offset_px = Vector2.ZERO
	_shake_offset_uv = Vector2.ZERO
	_last_emitted_shake_offset_px = Vector2.ZERO
	_sync_shader_parameters()
	screen_shake_updated.emit(Vector2.ZERO)


func get_shake_offset() -> Vector2:
	return _shake_offset_px


func get_current_tier() -> int:
	return _current_tier


func get_target_energy() -> float:
	return _target_energy


func get_beat_pulse_value() -> float:
	return _beat_pulse


func get_lane_flashes() -> Vector4:
	return _lane_flashes


func get_zoom_bounce_value() -> float:
	return _zoom_bounce


func get_smoothed_bass_energy() -> float:
	return _smoothed_bass


func get_beat_pulse_count() -> int:
	return _beat_pulse_count


func get_intensity_change_count() -> int:
	return _intensity_change_count


func get_spectrum_update_count() -> int:
	return _spectrum_update_count


func _compute_classic_beat_target(p_strength: float) -> float:
	var react_norm: float = clampf((_bg_config.get_reactivity_multiplier() - 0.55) / 0.90, 0.0, 1.0)
	var peak_base: float = lerpf(0.42, 0.94, react_norm)
	var peak_ceiling: float = lerpf(0.49, CLASSIC_PULSE_PEAK_CAP, react_norm)
	return clampf(lerpf(peak_base, peak_ceiling, clampf(p_strength, 0.0, 1.0)), CLASSIC_PULSE_FLOOR, CLASSIC_PULSE_PEAK_CAP)


func _compute_classic_bass_impulse_target(p_strength: float) -> float:
	var react_norm: float = clampf((_bg_config.get_reactivity_multiplier() - 0.55) / 0.90, 0.0, 1.0)
	var peak_base: float = lerpf(0.40, 0.92, react_norm)
	var peak_ceiling: float = lerpf(0.48, 1.00, react_norm)
	return clampf(lerpf(peak_base, peak_ceiling, clampf(p_strength, 0.0, 1.0)), CLASSIC_BASS_FLOOR, 1.00)


func _on_beat_pulsed(_p_beat_index: int, _p_beat_time_sec: float) -> void:
	if not _is_audio_audible_for_beats():
		return
	var live_bass: float = maxf(maxf(_smoothed_bass, _target_bass), _live_bass_sample)
	var live_total: float = maxf(_live_total_sample, _current_energy)
	var live_drive: float = maxf(live_bass, live_total * 0.70)
	if live_drive < AudioAnalyzer.BEAT_MIN_LIVE_ENERGY:
		return

	var tier_norm: float = float(_current_tier) / 3.0
	var kick_strength: float = clampf(
		(live_bass * 0.72) + (live_total * 0.24) + (tier_norm * 0.14 * _audio_activity_weight),
		0.0,
		1.0
	)
	if kick_strength < AudioAnalyzer.BEAT_MIN_LIVE_ENERGY:
		return

	_beat_pulse_target = maxf(_beat_pulse_target, _compute_classic_beat_target(kick_strength))
	_classic_bass_target = maxf(_classic_bass_target, _compute_classic_bass_impulse_target(kick_strength))
	_beat_pulse_count += 1

	if is_classic_style_active():
		var motion_scale: float = _get_classic_motion_scale()
		var classic_shake: float = clampf(kick_strength * (0.22 + (0.38 * tier_norm)) * motion_scale, 0.0, 1.0)
		_shake_target = maxf(_shake_target, classic_shake)
	else:
		_zoom_bounce = clampf(_zoom_bounce + (0.05 * kick_strength), 0.0, MAX_ZOOM_BOUNCE)
		_shake_intensity = clampf(maxf(_shake_intensity, kick_strength * (0.45 + 0.55 * tier_norm)), 0.0, 1.0)

	_trigger_edge_beat_impulse(kick_strength)
	trigger_wave_pulse(kick_strength, false)
	bass_kick_pulsed.emit(kick_strength)
	_sync_shader_parameters()


func _on_intensity_changed(p_block: IntensityBlock) -> void:
	if p_block == null:
		return
	var prev_tier: int = _current_tier
	_current_tier = clampi(p_block.tier, IntensityBlock.MIN_TIER, IntensityBlock.MAX_TIER)
	_intensity_change_count += 1
	if not _is_audio_audible_for_beats():
		_sync_shader_parameters()
		return

	_target_energy = clampf(p_block.energy, 0.0, 1.0)
	if _current_tier >= 2 and _current_tier > prev_tier:
		if is_classic_style_active():
			if _is_sustained_classic_drop_active():
				_shake_target = clampf(maxf(_shake_target, 0.55 * _get_classic_motion_scale()), 0.0, 1.0)
				_trigger_edge_drop_impulse(0.85)
		else:
			_shake_intensity = clampf(maxf(_shake_intensity, 0.85), 0.0, 1.0)
			_trigger_edge_beat_impulse(0.95)
		trigger_wave_pulse(0.95, true)
		bass_kick_pulsed.emit(0.95)
	elif is_aurora_style_active() and _current_tier >= 2:
		_aurora_drop_boost = maxf(_aurora_drop_boost, 0.82 if _current_tier >= 3 else 0.62)
		queue_redraw()
	elif is_nebula_style_active() and _current_tier >= 2:
		_nebula_drop_boost = maxf(_nebula_drop_boost, 0.84 if _current_tier >= 3 else 0.62)
		queue_redraw()
	elif is_eclipse_style_active() and _current_tier >= 2:
		_eclipse_drop_boost = maxf(_eclipse_drop_boost, 0.85 if _current_tier >= 3 else 0.64)
		queue_redraw()
	elif is_polygon_style_active() and _current_tier >= 2:
		_polygon_drop_boost = maxf(_polygon_drop_boost, 0.86 if _current_tier >= 3 else 0.64)
		queue_redraw()
	_sync_shader_parameters()


func _on_spectrum_updated(
	p_bass_energy: float,
	p_mid_energy: float,
	p_high_energy: float,
	p_total_energy: float
) -> void:
	var clamped_bass: float = clampf(p_bass_energy, 0.0, 1.0)
	var clamped_total: float = clampf(p_total_energy, 0.0, 1.0)
	var bass_jump: float = clamped_bass - _prev_bass_sample
	_prev_bass_sample = clamped_bass
	_live_bass_sample = clamped_bass
	_live_total_sample = clamped_total

	if (
		clamped_total >= AudioAnalyzer.SILENCE_OPEN_TOTAL_THRESHOLD
		or clamped_bass >= AudioAnalyzer.SILENCE_OPEN_BASS_THRESHOLD
	):
		if _backdrop_mode != BackdropMode.MENU or _menu_bgm_active:
			_audio_audible = true
			_silence_hold_timer_sec = 0.0
	elif audio_analyzer != null and audio_analyzer.live_monitoring_enabled:
		_audio_audible = audio_analyzer.is_audio_present()

	_target_bass = clamped_bass
	_target_mid = clampf(p_mid_energy, 0.0, 1.0)
	_target_high = clampf(p_high_energy, 0.0, 1.0)
	if _is_audio_audible_for_beats():
		_target_energy = clampf(maxf(_target_energy * 0.75, clamped_total), 0.0, 1.0)
	else:
		_target_energy = clampf(_target_energy * 0.75, 0.0, 1.0)
	_spectrum_update_count += 1

	if not _is_audio_audible_for_beats():
		_sync_shader_parameters()
		return

	var is_bass_transient: bool = bass_jump >= 0.14 or (clamped_bass >= 0.58 and bass_jump >= 0.06)
	var is_gameplay_drop: bool = (
		_backdrop_mode == BackdropMode.GAMEPLAY
		and clamped_bass >= 0.78
		and clamped_total >= 0.78
	)

	if is_bass_transient:
		var tier_norm: float = float(_current_tier) / 3.0
		var kick_strength: float = clampf(clamped_bass * 0.72 + bass_jump * 0.65, 0.25, 1.0)
		if is_classic_style_active():
			var transient_pulse: float = _compute_classic_beat_target(kick_strength)
			_beat_pulse_target = maxf(_beat_pulse_target, transient_pulse)
			_classic_bass_target = maxf(_classic_bass_target, _compute_classic_bass_impulse_target(kick_strength))
			var motion_scale: float = _get_classic_motion_scale()
			var classic_shake: float = clampf(kick_strength * (0.20 + (0.35 * tier_norm)) * motion_scale, 0.0, 1.0)
			_shake_target = maxf(_shake_target, classic_shake)
		else:
			_shake_intensity = clampf(maxf(_shake_intensity, kick_strength * (0.45 + 0.55 * tier_norm)), 0.0, 1.0)
		_trigger_edge_beat_impulse(kick_strength)
		trigger_wave_pulse(kick_strength, is_gameplay_drop)
		bass_kick_pulsed.emit(kick_strength)
	elif is_gameplay_drop:
		var drop_strength: float = clampf((clamped_bass * 0.55) + (clamped_total * 0.45), 0.75, 1.0)
		_trigger_edge_drop_impulse(drop_strength)
		trigger_wave_pulse(drop_strength, true)
	elif is_aurora_style_active() and (bass_jump >= 0.075 or clamped_bass >= 0.36):
		var aurora_swell: float = clampf((clamped_bass * 0.78) + (maxf(0.0, bass_jump) * 1.15), 0.22, 0.92)
		_aurora_beat_boost = maxf(_aurora_beat_boost, aurora_swell)
		if clamped_bass >= 0.64 and clamped_total >= 0.62:
			_aurora_drop_boost = maxf(_aurora_drop_boost, clampf(clamped_total, 0.55, 1.0))
		queue_redraw()
	elif is_nebula_style_active() and (bass_jump >= 0.08 or clamped_bass >= 0.38):
		var nebula_swell: float = clampf((clamped_bass * 0.75) + (maxf(0.0, bass_jump) * 1.05), 0.20, 0.90)
		_nebula_beat_boost = maxf(_nebula_beat_boost, nebula_swell)
		if clamped_bass >= 0.66 and clamped_total >= 0.62:
			_nebula_drop_boost = maxf(_nebula_drop_boost, clampf(clamped_total, 0.55, 1.0))
		queue_redraw()
	elif is_eclipse_style_active() and (bass_jump >= 0.08 or clamped_bass >= 0.38):
		var eclipse_swell: float = clampf((clamped_bass * 0.76) + (maxf(0.0, bass_jump) * 1.08), 0.20, 0.92)
		_eclipse_beat_boost = maxf(_eclipse_beat_boost, eclipse_swell)
		if clamped_bass >= 0.65 and clamped_total >= 0.62:
			_eclipse_drop_boost = maxf(_eclipse_drop_boost, clampf(clamped_total, 0.55, 1.0))
		queue_redraw()
	elif is_polygon_style_active():
		if not _polygon_has_live_bands:
			_synthesize_polygon_bands_from_macro(clamped_bass, _target_mid, _target_high)
		if bass_jump >= 0.08 or clamped_bass >= 0.38:
			var poly_swell: float = clampf((clamped_bass * 0.72) + (maxf(0.0, bass_jump) * 1.05), 0.18, 0.92)
			_polygon_beat_boost = maxf(_polygon_beat_boost, poly_swell)
		if clamped_bass >= 0.65 and clamped_total >= 0.62:
			_polygon_drop_boost = maxf(_polygon_drop_boost, clampf(clamped_total, 0.55, 1.0))
		queue_redraw()

	_sync_shader_parameters()


func _on_note_judged(p_lane: int, p_grade: int, _p_error_ms: float, _p_combo: int) -> void:
	var flash_strength: float = 0.0
	match p_grade:
		HitJudge.JudgmentGrade.PERFECT:
			flash_strength = 1.0
		HitJudge.JudgmentGrade.GREAT:
			flash_strength = 0.72
		HitJudge.JudgmentGrade.GOOD:
			flash_strength = 0.45
		_:
			flash_strength = 0.0

	if flash_strength <= 0.0:
		return

	match p_lane:
		0:
			_lane_flashes.x = maxf(_lane_flashes.x, flash_strength)
			_lane_flash_grades[0] = p_grade
		1:
			_lane_flashes.y = maxf(_lane_flashes.y, flash_strength)
			_lane_flash_grades[1] = p_grade
		2:
			_lane_flashes.z = maxf(_lane_flashes.z, flash_strength)
			_lane_flash_grades[2] = p_grade
		3:
			_lane_flashes.w = maxf(_lane_flashes.w, flash_strength)
			_lane_flash_grades[3] = p_grade
		_:
			pass

	if is_nebula_style_active() or is_aurora_style_active() or is_eclipse_style_active() or is_polygon_style_active():
		queue_redraw()
	else:
		_sync_shader_parameters()
		if _hit_effect_overlay != null:
			_hit_effect_overlay.queue_redraw()


func _setup_shader_material() -> void:
	if _shader_material != null:
		return

	_shader_material = ShaderMaterial.new()
	if ResourceLoader.exists(SHADER_PATH):
		var loaded_shader: Resource = ResourceLoader.load(SHADER_PATH)
		if loaded_shader is Shader:
			_shader_material.shader = loaded_shader as Shader
	material = _shader_material


func _is_gameplay_drop_active() -> bool:
	if _backdrop_mode != BackdropMode.GAMEPLAY or not _audio_audible:
		return false
	var peak_bass: float = maxf(_smoothed_bass, _target_bass)
	var peak_energy: float = maxf(_current_energy, _target_energy)
	if peak_bass >= 0.72 and peak_energy >= 0.72:
		return true
	if _current_tier >= 2 and peak_bass >= 0.55:
		return true
	return false


static func _exp_smooth(
	p_current: float,
	p_target: float,
	p_attack_rate: float,
	p_release_rate: float,
	p_dt: float
) -> float:
	var rate: float = p_attack_rate if p_target > p_current else p_release_rate
	var weight: float = 1.0 - exp(-rate * p_dt)
	return lerpf(p_current, p_target, weight)


func _is_sustained_classic_drop_active() -> bool:
	return _backdrop_mode == BackdropMode.GAMEPLAY and _drop_sustain_timer_sec >= CLASSIC_DROP_SUSTAIN_REQUIRED_SEC


func _step_classic_envelope(p_delta: float) -> void:
	var active_floor_enabled: bool = _backdrop_mode == BackdropMode.GAMEPLAY or _menu_bgm_active
	var react_mult: float = _bg_config.get_reactivity_multiplier()
	var react_norm: float = clampf((react_mult - 0.55) / 0.90, 0.0, 1.0)
	var glow_scale: float = _get_classic_glow_scale()
	var floor_weight: float = _audio_activity_weight if active_floor_enabled else 0.0

	var pulse_floor: float = CLASSIC_PULSE_FLOOR * floor_weight
	var bass_floor: float = CLASSIC_BASS_FLOOR * floor_weight
	var energy_floor: float = CLASSIC_ENERGY_FLOOR * floor_weight

	# Peak-and-Release AR envelope for beat pulse: attacks smoothly to exact peak, then releases exponentially to floor
	if _beat_pulse_target > pulse_floor:
		_beat_pulse = _exp_smooth(_beat_pulse, _beat_pulse_target, CLASSIC_PULSE_ATTACK_RATE, CLASSIC_PULSE_RELEASE_RATE, p_delta)
		if _beat_pulse >= _beat_pulse_target - 0.02:
			_beat_pulse_target = pulse_floor
	else:
		_beat_pulse_target = pulse_floor
		_beat_pulse = _exp_smooth(_beat_pulse, pulse_floor, CLASSIC_PULSE_ATTACK_RATE, CLASSIC_PULSE_RELEASE_RATE, p_delta)
	if not _audio_audible and _beat_pulse < 0.002:
		_beat_pulse = 0.0

	var bass_scale: float = lerpf(0.52, 1.15, react_norm)
	var bass_cap: float = lerpf(0.49, 1.00, react_norm)
	var live_bass_target: float = clampf(maxf(bass_floor, _smoothed_bass * bass_scale), bass_floor, bass_cap)
	var bass_release_rate: float = CLASSIC_BASS_RELEASE_RATE if _audio_audible else maxf(CLASSIC_BASS_RELEASE_RATE, 6.0)
	if _classic_bass_target > live_bass_target:
		_classic_bass = _exp_smooth(_classic_bass, _classic_bass_target, CLASSIC_BASS_ATTACK_RATE, bass_release_rate, p_delta)
		if _classic_bass >= _classic_bass_target - 0.02:
			_classic_bass_target = bass_floor
	else:
		_classic_bass_target = bass_floor
		_classic_bass = _exp_smooth(_classic_bass, live_bass_target, CLASSIC_BASS_ATTACK_RATE, bass_release_rate, p_delta)
	if not _audio_audible and _classic_bass < 0.002:
		_classic_bass = 0.0

	_classic_mid = _exp_smooth(
		_classic_mid,
		clampf(_smoothed_mid * glow_scale, 0.0, 1.0),
		CLASSIC_SPECTRUM_ATTACK_RATE,
		CLASSIC_SPECTRUM_RELEASE_RATE,
		p_delta
	)
	_classic_high = _exp_smooth(
		_classic_high,
		clampf(_smoothed_high * glow_scale, 0.0, 1.0),
		CLASSIC_SPECTRUM_ATTACK_RATE,
		CLASSIC_SPECTRUM_RELEASE_RATE,
		p_delta
	)
	if not _audio_audible:
		if _classic_mid < 0.002:
			_classic_mid = 0.0
		if _classic_high < 0.002:
			_classic_high = 0.0
	var beat_above_floor: float = maxf(0.0, _beat_pulse - pulse_floor)
	var energy_lift: float = energy_floor + (beat_above_floor * lerpf(0.28, 0.58, react_norm))
	var target_classic_energy: float = clampf(
		maxf(energy_floor, maxf(_current_energy * lerpf(0.68, 1.05, react_norm), energy_lift)),
		0.0,
		lerpf(0.62, 0.95, react_norm)
	)
	_classic_energy = _exp_smooth(
		_classic_energy,
		target_classic_energy,
		CLASSIC_ENERGY_ATTACK_RATE,
		CLASSIC_ENERGY_RELEASE_RATE,
		p_delta
	)
	if not _audio_audible and _classic_energy < 0.002:
		_classic_energy = 0.0

	# Sustained Gameplay Drop/Clímax detector (prevents song intro, silence breaks or isolated spikes from triggering ring/edge halo)
	var raw_drop_condition: bool = false
	if _backdrop_mode == BackdropMode.GAMEPLAY and _audio_audible:
		if _current_tier >= 3 and maxf(_smoothed_bass, _live_total_sample) >= 0.25:
			raw_drop_condition = true
		elif (
			_current_tier >= 2
			and _smoothed_bass >= CLASSIC_DROP_BASS_THRESHOLD
			and _current_energy >= CLASSIC_DROP_ENERGY_THRESHOLD
		):
			raw_drop_condition = true

	if raw_drop_condition:
		_drop_sustain_timer_sec = minf(_drop_sustain_timer_sec + p_delta, 2.0)
	else:
		_drop_sustain_timer_sec = 0.0

	var drop_halo_target: float = 1.0 if _is_sustained_classic_drop_active() else 0.0
	_drop_halo_amount = _exp_smooth(
		_drop_halo_amount,
		drop_halo_target,
		CLASSIC_DROP_HALO_ATTACK_RATE,
		CLASSIC_DROP_HALO_RELEASE_RATE,
		p_delta
	)
	if drop_halo_target <= 0.0 and _drop_halo_amount <= EDGE_EPSILON:
		_drop_halo_amount = 0.0


func _trigger_edge_beat_impulse(p_strength: float) -> void:
	if not perimeter_wave_enabled or _backdrop_mode == BackdropMode.MENU:
		return
	if not _is_sustained_classic_drop_active():
		return
	_trigger_edge_drop_impulse(clampf(p_strength, 0.0, 1.0))


func _trigger_edge_drop_impulse(p_strength: float) -> void:
	if not perimeter_wave_enabled or _backdrop_mode == BackdropMode.MENU:
		return
	if not _is_sustained_classic_drop_active():
		return
	var s: float = clampf(p_strength, 0.0, 1.0)
	var drop_scale: float = _get_classic_drop_halo_scale()
	var drop_peak: float = clampf(lerpf(0.62, 0.88, s) * drop_scale, 0.0, 0.95)
	var drop_width: float = clampf(lerpf(0.020, EDGE_MAX_REACH_LATERAL, s * clampf(drop_scale, 0.65, 0.95)), EDGE_BASE_WIDTH, EDGE_MAX_REACH_LATERAL)
	var drop_mix: float = clampf(lerpf(0.62, 0.88, s) * drop_scale, 0.0, 0.95)
	_edge_glow_target = maxf(_edge_glow_target, drop_peak)
	_edge_width_target = maxf(_edge_width_target, drop_width)
	_edge_drop_target = maxf(_edge_drop_target, drop_mix)


func _update_edge_halo(p_delta: float) -> void:
	var ref_size: Vector2 = size
	if ref_size.x <= 1.0 or ref_size.y <= 1.0:
		var vp_rect: Rect2 = get_viewport_rect()
		if vp_rect.size.x > 1.0 and vp_rect.size.y > 1.0:
			ref_size = vp_rect.size
		else:
			ref_size = Vector2(1080.0, 1920.0)
	_aspect_ratio = clampf(ref_size.x / maxf(1.0, ref_size.y), 0.25, 4.0)

	var in_drop: bool = _is_sustained_classic_drop_active()
	if not perimeter_wave_enabled or (not in_drop and _drop_halo_amount <= EDGE_EPSILON):
		_edge_glow_target = 0.0
		_edge_drop_target = 0.0
		_edge_width_target = EDGE_BASE_WIDTH
		edge_glow_intensity = 0.0
		edge_drop_boost = 0.0
		edge_glow_width = EDGE_BASE_WIDTH
		wave_blur_intensity = 0.0
		return

	var drop_scale: float = _get_classic_drop_halo_scale() * _drop_halo_amount
	var glow_floor: float = (CLASSIC_EDGE_GLOW_DROP_FLOOR * drop_scale) if in_drop else 0.0
	var drop_floor: float = (CLASSIC_EDGE_DROP_FLOOR * drop_scale) if in_drop else 0.0
	var width_floor: float = lerpf(EDGE_BASE_WIDTH, CLASSIC_EDGE_DROP_BASE_WIDTH, clampf(drop_scale, 0.0, 1.0)) if in_drop else EDGE_BASE_WIDTH

	var target_glow_decay: float = (
		EDGE_DROP_INTENSITY_DECAY_RATE * 0.55
		if in_drop
		else CLASSIC_EDGE_RELEASE_RATE
	)
	_edge_glow_target = lerpf(glow_floor, _edge_glow_target, exp(-target_glow_decay * p_delta))
	_edge_drop_target = lerpf(drop_floor, _edge_drop_target, exp(-(EDGE_DROP_DECAY_SPEED * 0.55) * p_delta))
	_edge_width_target = lerpf(width_floor, _edge_width_target, exp(-(EDGE_WIDTH_RELAX_SPEED * 0.65) * p_delta))
	if not in_drop:
		if _edge_glow_target < EDGE_EPSILON:
			_edge_glow_target = 0.0
		if _edge_drop_target < EDGE_EPSILON:
			_edge_drop_target = 0.0

	edge_glow_intensity = _exp_smooth(
		edge_glow_intensity,
		maxf(glow_floor, _edge_glow_target * _drop_halo_amount),
		CLASSIC_EDGE_ATTACK_RATE,
		CLASSIC_EDGE_RELEASE_RATE,
		p_delta
	)
	if not in_drop and edge_glow_intensity < EDGE_EPSILON:
		edge_glow_intensity = 0.0

	edge_drop_boost = _exp_smooth(
		edge_drop_boost,
		maxf(drop_floor, _edge_drop_target * _drop_halo_amount),
		CLASSIC_EDGE_DROP_ATTACK_RATE,
		CLASSIC_EDGE_DROP_RELEASE_RATE,
		p_delta
	)
	if not in_drop and edge_drop_boost < EDGE_EPSILON:
		edge_drop_boost = 0.0

	edge_glow_width = _exp_smooth(
		edge_glow_width,
		maxf(width_floor, _edge_width_target),
		CLASSIC_EDGE_WIDTH_ATTACK_RATE,
		CLASSIC_EDGE_WIDTH_RELEASE_RATE,
		p_delta
	)

	var spectral_activity: float = clampf(
		(_classic_bass * 0.45) + (_classic_mid * 0.35) + (_classic_high * 0.25),
		0.0,
		1.0
	)
	var target_wave_amp: float = clampf(
		(0.42 + (spectral_activity * 0.32) + (edge_glow_intensity * 0.18) + (edge_drop_boost * 0.24)) * clampf(_get_classic_drop_halo_scale(), 0.65, 1.08),
		0.35,
		1.10
	)
	var target_blur_intensity: float = 0.0
	if in_drop:
		target_blur_intensity = clampf(
			(0.08 + (spectral_activity * 0.04) + (edge_drop_boost * 0.02)) * clampf(drop_scale, 0.0, 1.05),
			0.0,
			0.14
		)

	var wave_lerp: float = 1.0 - exp(-5.0 * p_delta)
	wave_amplitude = lerpf(wave_amplitude, target_wave_amp, wave_lerp)
	var blur_rate: float = 5.0 if target_blur_intensity > wave_blur_intensity else CLASSIC_EDGE_BLUR_RELEASE_RATE
	wave_blur_intensity = lerpf(wave_blur_intensity, target_blur_intensity, 1.0 - exp(-blur_rate * p_delta))
	if not in_drop and wave_blur_intensity < EDGE_EPSILON:
		wave_blur_intensity = 0.0


func _sync_shader_parameters() -> void:
	if _shader_material == null or material != _shader_material:
		return

	_shader_material.set_shader_parameter("beat_pulse", _beat_pulse)
	_shader_material.set_shader_parameter("energy_level", _classic_energy)
	_shader_material.set_shader_parameter("intensity_tier", _current_tier)
	_shader_material.set_shader_parameter("drop_halo_amount", _drop_halo_amount)
	var uses_custom_overlay_hit: bool = (
		_hit_effect_style == HIT_EFFECT_STAR
		or _hit_effect_style == HIT_EFFECT_CROWN
		or _has_synced_lane_geometry
	)
	var shader_lane_flashes: Vector4 = Vector4.ZERO if uses_custom_overlay_hit else _lane_flashes
	_shader_material.set_shader_parameter("lane_hit_energies", shader_lane_flashes)
	_shader_material.set_shader_parameter("bass_energy", _classic_bass)
	_shader_material.set_shader_parameter("mid_energy", _classic_mid)
	_shader_material.set_shader_parameter("high_energy", _classic_high)
	_shader_material.set_shader_parameter("zoom_bounce", _zoom_bounce)
	_shader_material.set_shader_parameter("shake_offset", _shake_offset_uv)
	_shader_material.set_shader_parameter("aspect_ratio", _aspect_ratio)
	_shader_material.set_shader_parameter("perimeter_wave_enabled", 1.0 if perimeter_wave_enabled else 0.0)
	_shader_material.set_shader_parameter("edge_glow_intensity", edge_glow_intensity)
	_shader_material.set_shader_parameter("edge_glow_width", edge_glow_width)
	_shader_material.set_shader_parameter("edge_drop_boost", edge_drop_boost)
	_shader_material.set_shader_parameter("wave_amplitude", wave_amplitude)
	_shader_material.set_shader_parameter("lateral_wave_boost", EDGE_LATERAL_WAVE_BOOST)
	_shader_material.set_shader_parameter("wave_blur_intensity", wave_blur_intensity)
	_shader_material.set_shader_parameter("edge_primary_color", edge_primary_color)
	_shader_material.set_shader_parameter("edge_drop_color", edge_drop_color)


func _apply_active_style_mode() -> void:
	_procedural_idle_settled = false
	if is_nebula_style_active():
		material = null
		color = NEBULA_BASE_TOP_COLOR
		queue_redraw()
	elif is_aurora_style_active():
		material = null
		color = AURORA_BASE_TOP_COLOR
		queue_redraw()
	elif is_eclipse_style_active():
		material = null
		color = ECLIPSE_BASE_TOP_COLOR
		queue_redraw()
	elif is_polygon_style_active():
		material = null
		color = POLYGON_BASE_TOP_COLOR
		queue_redraw()
	else:
		_setup_shader_material()
		material = _shader_material
		_nebula_beat_boost = 0.0
		_nebula_drop_boost = 0.0
		_aurora_beat_boost = 0.0
		_aurora_drop_boost = 0.0
		_eclipse_beat_boost = 0.0
		_eclipse_drop_boost = 0.0
		_polygon_beat_boost = 0.0
		_polygon_drop_boost = 0.0
		_sync_shader_parameters()
		queue_redraw()
	_sync_analyzer_multi_band_mode()


func _draw_vertical_dark_gradient(p_w: float, p_h: float, p_top: Color, p_bottom: Color) -> void:
	_quad_pts_buf[0] = Vector2(0.0, 0.0)
	_quad_pts_buf[1] = Vector2(p_w, 0.0)
	_quad_pts_buf[2] = Vector2(p_w, p_h)
	_quad_pts_buf[3] = Vector2(0.0, p_h)
	_quad_cols_buf[0] = p_top
	_quad_cols_buf[1] = p_top
	_quad_cols_buf[2] = p_bottom
	_quad_cols_buf[3] = p_bottom
	draw_polygon(_quad_pts_buf, _quad_cols_buf)


func _draw_nebula_backdrop() -> void:
	var bounds: Vector2 = _resolve_draw_bounds()
	var w: float = bounds.x
	var h: float = bounds.y
	_draw_vertical_dark_gradient(w, h, NEBULA_BASE_TOP_COLOR, NEBULA_BASE_BOTTOM_COLOR)

	if _nebula_cloud_texture == null:
		_draw_global_note_hit_flashes(bounds)
		return

	var breath_scale: float = get_nebula_breath_scale()
	var core_boost: float = get_nebula_core_boost()

	# Wide overlapping elliptical radial clouds (reduced count under low-FPS relief)
	var cloud_limit: int = maxi(2, int(ceil(float(NEBULA_CLOUD_COUNT) * _vfx_relief_scale)))
	for i: int in range(cloud_limit):
		var phase: float = NEBULA_CLOUD_PHASES[i]
		var drift_x: float = sin((_nebula_time * 0.42) + phase) * (w * 0.065)
		var drift_y: float = cos((_nebula_time * 0.34) + (phase * 1.18)) * (h * 0.042)
		var cx: float = (w * NEBULA_CLOUD_ANCHORS_X[i]) + drift_x
		var cy: float = (h * NEBULA_CLOUD_ANCHORS_Y[i]) + drift_y

		var local_swell: float = 1.0 + (0.065 * sin((_nebula_time * 0.65) + phase))
		var rx: float = w * NEBULA_CLOUD_RADII_X[i] * breath_scale * local_swell
		var ry: float = h * NEBULA_CLOUD_RADII_Y[i] * breath_scale * local_swell

		var base_col: Color = get_nebula_cloud_color(i)
		var cloud_alpha: float = get_nebula_cloud_alpha(i)
		var cloud_tint: Color = Color(
			minf(base_col.r, NEBULA_MAX_RGB_CHANNEL),
			minf(base_col.g, NEBULA_MAX_RGB_CHANNEL),
			minf(base_col.b, NEBULA_MAX_RGB_CHANNEL),
			cloud_alpha
		)
		var cloud_rect: Rect2 = Rect2(cx - rx, cy - ry, rx * 2.0, ry * 2.0)
		draw_texture_rect(_nebula_cloud_texture, cloud_rect, false, cloud_tint)

	# Centered cosmic neon core glow that intensifies and shifts chroma during beats & Drops
	var core_center: Vector2 = Vector2(
		(w * 0.5) + (sin(_nebula_time * 0.30) * w * 0.025),
		(h * 0.46) + (cos(_nebula_time * 0.26) * h * 0.02)
	)
	var core_rx: float = w * lerpf(0.46, 0.72, clampf(core_boost * 0.65, 0.0, 1.0)) * breath_scale
	var core_ry: float = h * lerpf(0.26, 0.42, clampf(core_boost * 0.65, 0.0, 1.0)) * breath_scale
	var core_col: Color = _sample_nebula_neon_color(_nebula_color_phase + 2.20 + (core_boost * 0.55))
	var core_alpha: float = clampf(NEBULA_MIN_ALPHA + (core_boost * 0.12), NEBULA_MIN_ALPHA, NEBULA_MAX_ALPHA)
	var core_tint: Color = Color(
		minf(core_col.r, NEBULA_MAX_RGB_CHANNEL),
		minf(core_col.g, NEBULA_MAX_RGB_CHANNEL),
		minf(core_col.b, NEBULA_MAX_RGB_CHANNEL),
		core_alpha
	)
	var core_rect: Rect2 = Rect2(
		core_center.x - core_rx,
		core_center.y - core_ry,
		core_rx * 2.0,
		core_ry * 2.0
	)
	draw_texture_rect(_nebula_cloud_texture, core_rect, false, core_tint)

	_draw_global_note_hit_flashes(bounds)


func _draw_eclipse_backdrop() -> void:
	var bounds: Vector2 = _resolve_draw_bounds()
	var w: float = bounds.x
	var h: float = bounds.y
	_draw_vertical_dark_gradient(w, h, ECLIPSE_BASE_TOP_COLOR, ECLIPSE_BASE_BOTTOM_COLOR)

	if _eclipse_halo_texture == null:
		_draw_global_note_hit_flashes(bounds)
		return

	var drive: float = _compute_eclipse_musical_drive()
	var breath_scale: float = get_eclipse_breath_scale()
	var primary_col: Color = get_eclipse_current_color()
	var secondary_col: Color = _sample_eclipse_neon_color(_eclipse_color_phase + 1.55)
	var core_glow_col: Color = get_eclipse_core_neon_color()
	var center: Vector2 = Vector2(w * 0.5, h * 0.47)
	var min_dim: float = minf(w, h)

	var skip_secondary_halos: bool = _vfx_relief_scale < 0.75

	# 1. Wide outer atmospheric nebula veil behind the eclipse (skipped under VFX relief)
	if not skip_secondary_halos and _nebula_cloud_texture != null:
		var outer_r: float = min_dim * 0.68 * breath_scale
		var outer_alpha: float = clampf(0.10 + (drive * 0.095), 0.0, 0.25)
		var outer_tint: Color = Color(
			minf(secondary_col.r, ECLIPSE_MAX_RGB_CHANNEL),
			minf(secondary_col.g, ECLIPSE_MAX_RGB_CHANNEL),
			minf(secondary_col.b, ECLIPSE_MAX_RGB_CHANNEL),
			outer_alpha
		)
		var outer_rect: Rect2 = Rect2(center.x - outer_r, center.y - outer_r, outer_r * 2.0, outer_r * 2.0)
		draw_texture_rect(_nebula_cloud_texture, outer_rect, false, outer_tint)

	# 2. Secondary counter-hue diffused halo slightly shifted (skipped under VFX relief)
	if not skip_secondary_halos:
		var shift_vec: Vector2 = Vector2(
			cos(_eclipse_time * 0.55) * (min_dim * 0.018),
			sin(_eclipse_time * 0.48) * (min_dim * 0.018)
		)
		var sec_r: float = min_dim * 0.52 * breath_scale
		var sec_alpha: float = clampf(0.10 + (drive * 0.09), 0.0, 0.25)
		var sec_tint: Color = Color(
			minf(secondary_col.r, ECLIPSE_MAX_RGB_CHANNEL),
			minf(secondary_col.g, ECLIPSE_MAX_RGB_CHANNEL),
			minf(secondary_col.b, ECLIPSE_MAX_RGB_CHANNEL),
			sec_alpha
		)
		var sec_rect: Rect2 = Rect2(
			center.x + shift_vec.x - sec_r,
			center.y + shift_vec.y - sec_r,
			sec_r * 2.0,
			sec_r * 2.0
		)
		draw_texture_rect(_eclipse_halo_texture, sec_rect, false, sec_tint)

	# 3. Main centered wide diffused circular halo pulsing small -> large with beat & Drop
	var main_r: float = min_dim * 0.46 * breath_scale
	var main_alpha: float = clampf(0.16 + (drive * 0.12), 0.0, ECLIPSE_MAX_ALPHA)
	var main_tint: Color = Color(
		minf(primary_col.r, ECLIPSE_MAX_RGB_CHANNEL),
		minf(primary_col.g, ECLIPSE_MAX_RGB_CHANNEL),
		minf(primary_col.b, ECLIPSE_MAX_RGB_CHANNEL),
		main_alpha
	)
	var main_rect: Rect2 = Rect2(center.x - main_r, center.y - main_r, main_r * 2.0, main_r * 2.0)
	draw_texture_rect(_eclipse_halo_texture, main_rect, false, main_tint)

	# 4. Soft dark center umbra giving depth without any hard circle contour
	if _eclipse_core_shadow_texture != null:
		var umbra_r: float = min_dim * 0.22 * breath_scale
		var umbra_tint: Color = Color(0.025, 0.022, 0.070, 0.58)
		var umbra_rect: Rect2 = Rect2(center.x - umbra_r, center.y - umbra_r, umbra_r * 2.0, umbra_r * 2.0)
		draw_texture_rect(_eclipse_core_shadow_texture, umbra_rect, false, umbra_tint)

	# 5. Luminous lighter-neon radial core blur cycling neon palette (alpha <= 0.34, RGB <= 0.92)
	if _eclipse_core_glow_texture != null:
		var core_r: float = min_dim * 0.27 * breath_scale
		var core_alpha: float = clampf(0.14 + (drive * 0.12), 0.0, ECLIPSE_CORE_GLOW_MAX_ALPHA)
		var core_tint: Color = Color(
			minf(core_glow_col.r, ECLIPSE_MAX_RGB_CHANNEL),
			minf(core_glow_col.g, ECLIPSE_MAX_RGB_CHANNEL),
			minf(core_glow_col.b, ECLIPSE_MAX_RGB_CHANNEL),
			core_alpha
		)
		var core_rect: Rect2 = Rect2(center.x - core_r, center.y - core_r, core_r * 2.0, core_r * 2.0)
		draw_texture_rect(_eclipse_core_glow_texture, core_rect, false, core_tint)

	_draw_global_note_hit_flashes(bounds)


static func _build_alpha_gradient_texture(
	p_offsets: PackedFloat32Array,
	p_alphas: PackedFloat32Array,
	p_fill: GradientTexture2D.Fill,
	p_from: Vector2,
	p_to: Vector2,
	p_width: int,
	p_height: int
) -> GradientTexture2D:
	var colors: PackedColorArray = PackedColorArray()
	var count: int = p_alphas.size()
	colors.resize(count)
	for i: int in range(count):
		colors[i] = Color(1.0, 1.0, 1.0, p_alphas[i])
	var grad: Gradient = Gradient.new()
	grad.offsets = p_offsets
	grad.colors = colors
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = p_fill
	tex.fill_from = p_from
	tex.fill_to = p_to
	tex.width = p_width
	tex.height = p_height
	tex.use_hdr = false
	return tex


func _create_nebula_cloud_texture() -> GradientTexture2D:
	return _build_alpha_gradient_texture(
		PackedFloat32Array([0.0, 0.26, 0.54, 0.78, 1.0]),
		PackedFloat32Array([1.0, 0.56, 0.20, 0.05, 0.0]),
		GradientTexture2D.FILL_RADIAL,
		Vector2(0.5, 0.5),
		Vector2(0.5, 0.0),
		64,
		64
	)


func _create_eclipse_halo_texture() -> GradientTexture2D:
	return _build_alpha_gradient_texture(
		PackedFloat32Array([0.0, 0.14, 0.34, 0.46, 0.64, 0.82, 1.0]),
		PackedFloat32Array([0.0, 0.14, 0.88, 1.0, 0.52, 0.16, 0.0]),
		GradientTexture2D.FILL_RADIAL,
		Vector2(0.5, 0.5),
		Vector2(0.5, 0.0),
		64,
		64
	)


func _create_eclipse_core_shadow_texture() -> GradientTexture2D:
	return _build_alpha_gradient_texture(
		PackedFloat32Array([0.0, 0.32, 0.62, 1.0]),
		PackedFloat32Array([0.82, 0.44, 0.0, 0.0]),
		GradientTexture2D.FILL_RADIAL,
		Vector2(0.5, 0.5),
		Vector2(0.5, 0.0),
		64,
		64
	)


func _create_eclipse_core_glow_texture() -> GradientTexture2D:
	return _build_alpha_gradient_texture(
		PackedFloat32Array([0.0, 0.28, 0.58, 0.84, 1.0]),
		PackedFloat32Array([1.0, 0.68, 0.28, 0.06, 0.0]),
		GradientTexture2D.FILL_RADIAL,
		Vector2(0.5, 0.5),
		Vector2(0.5, 0.0),
		64,
		64
	)


func _sample_aurora_color(p_phase: float) -> Color:
	var norm: float = fposmod(p_phase / TAU, 1.0)
	var col: Color = AURORA_COLOR_TURQUOISE
	if norm < 0.3333:
		col = AURORA_COLOR_TURQUOISE.lerp(AURORA_COLOR_CYAN, smoothstep(0.0, 0.3333, norm))
	elif norm < 0.6666:
		col = AURORA_COLOR_CYAN.lerp(AURORA_COLOR_VIOLET, smoothstep(0.3333, 0.6666, norm))
	else:
		col = AURORA_COLOR_VIOLET.lerp(AURORA_COLOR_TURQUOISE, smoothstep(0.6666, 1.0, norm))
	return Color(
		minf(col.r, AURORA_MAX_RGB_CHANNEL),
		minf(col.g, AURORA_MAX_RGB_CHANNEL),
		minf(col.b, AURORA_MAX_RGB_CHANNEL),
		1.0
	)


func _draw_aurora_backdrop() -> void:
	var bounds: Vector2 = _resolve_draw_bounds()
	var w: float = bounds.x
	var h: float = bounds.y
	_draw_vertical_dark_gradient(w, h, AURORA_BASE_TOP_COLOR, AURORA_BASE_BOTTOM_COLOR)

	if _aurora_vertical_texture == null or _aurora_horizontal_texture == null:
		_draw_global_note_hit_flashes(bounds)
		return

	var vert_grad: Gradient = _aurora_vertical_texture.gradient
	var bright_mult: float = get_aurora_brightness_multiplier()
	var blur_scale: float = get_aurora_blur_scale()
	var stretch_v: float = get_aurora_vertical_stretch()
	var undul_mult: float = get_aurora_undulation_multiplier()

	# Subtle colored upper-sky ambient glow (kept strictly colored, never white, leaving lower hit zone clean)
	var wash_col: Color = _sample_aurora_color(_aurora_color_phase)
	var wash_alpha: float = clampf(0.045 * bright_mult, 0.0, 0.09)
	_quad_pts_buf[0] = Vector2(0.0, 0.0)
	_quad_pts_buf[1] = Vector2(w, 0.0)
	_quad_pts_buf[2] = Vector2(w, h * 0.66)
	_quad_pts_buf[3] = Vector2(0.0, h * 0.66)
	_quad_cols_buf[0] = Color(wash_col.r, wash_col.g, wash_col.b, wash_alpha)
	_quad_cols_buf[1] = Color(wash_col.r, wash_col.g, wash_col.b, wash_alpha)
	_quad_cols_buf[2] = Color(wash_col.r, wash_col.g, wash_col.b, 0.0)
	_quad_cols_buf[3] = Color(wash_col.r, wash_col.g, wash_col.b, 0.0)
	draw_polygon(_quad_pts_buf, _quad_cols_buf)

	# 7 ethereal vertical curtains in mid-upper region (hit-line area below ~74% stays clean)
	var relief_active: bool = _vfx_relief_scale < 0.75
	for c_idx: int in range(AURORA_CURTAIN_COUNT):
		var col_top: Color = _sample_aurora_color(_aurora_color_phase + (float(c_idx) * 0.92))
		var col_bot: Color = _sample_aurora_color(_aurora_color_phase + (float(c_idx) * 0.92) + 1.85)
		var base_alpha: float = clampf((0.10 + (0.025 * float(c_idx % 2))) * bright_mult, 0.0, AURORA_MAX_ALPHA)
		var phase_offset: float = AURORA_PHASE_OFFSETS[c_idx]

		var breath: float = 1.0 + (0.06 * sin((_aurora_time * 0.85) + phase_offset))
		var y_top_px: float = h * AURORA_Y_STARTS[c_idx]
		var span_ratio: float = minf(0.68, AURORA_Y_SPANS[c_idx] * breath * stretch_v)
		var span_y: float = maxf(1.0, h * span_ratio)
		var base_hw: float = w * AURORA_HALF_WIDTHS[c_idx]
		var sway_amp: float = w * 0.042 * undul_mult

		# Precompute sway offsets once per curtain (shared across both passes)
		var base_anchor_x: float = w * AURORA_X_ANCHORS[c_idx]
		var time_phase: float = (_aurora_time * 0.72) + phase_offset
		for s_k: int in range(AURORA_RIBBON_SEGMENTS + 1):
			var tk: float = float(s_k) / float(AURORA_RIBBON_SEGMENTS)
			_aurora_sway_buf[s_k] = base_anchor_x + (sin(time_phase + (tk * 2.8)) * sway_amp)

		# Double-layer soft textured curtains (wide diffused neon veil + smooth vertical core, zero hard edges)
		# Under adaptive VFX relief, skip secondary outer halo pass (pass_idx == 0) to halve GPU overdraw.
		for pass_idx: int in range(2):
			if relief_active and pass_idx == 0:
				continue
			var width_scale: float = (2.15 if pass_idx == 0 else 0.96) * blur_scale
			var pass_alpha_scale: float = AURORA_PASS_ALPHAS[pass_idx]
			var pass_top: float = maxf(0.0, y_top_px - (h * 0.03 if pass_idx == 0 else 0.0))
			var pass_span: float = minf(h * 0.74 - pass_top, span_y * (1.10 if pass_idx == 0 else 1.0))
			if pass_span <= 4.0:
				continue

			for s_idx: int in range(AURORA_RIBBON_SEGMENTS):
				var t0: float = float(s_idx) / float(AURORA_RIBBON_SEGMENTS)
				var t1: float = float(s_idx + 1) / float(AURORA_RIBBON_SEGMENTS)

				var y0: float = pass_top + (t0 * pass_span)
				var y1: float = pass_top + (t1 * pass_span)

				var cx0: float = _aurora_sway_buf[s_idx]
				var cx1: float = _aurora_sway_buf[s_idx + 1]

				var hw0: float = base_hw * width_scale * (0.82 + (0.24 * _aurora_sin_lut[s_idx]))
				var hw1: float = base_hw * width_scale * (0.82 + (0.24 * _aurora_sin_lut[s_idx + 1]))

				var v_env0: float = _aurora_vert_env_lut[s_idx]
				var v_env1: float = _aurora_vert_env_lut[s_idx + 1]

				var c0_rgb: Color = col_top.lerp(col_bot, t0)
				var c1_rgb: Color = col_top.lerp(col_bot, t1)
				var a0: float = clampf(base_alpha * pass_alpha_scale * v_env0, 0.0, AURORA_MAX_ALPHA)
				var a1: float = clampf(base_alpha * pass_alpha_scale * v_env1, 0.0, AURORA_MAX_ALPHA)

				_quad_pts_buf[0] = Vector2(cx0 - hw0, y0)
				_quad_pts_buf[1] = Vector2(cx0 + hw0, y0)
				_quad_pts_buf[2] = Vector2(cx1 + hw1, y1)
				_quad_pts_buf[3] = Vector2(cx1 - hw1, y1)
				_quad_cols_buf[0] = Color(minf(c0_rgb.r, AURORA_MAX_RGB_CHANNEL), minf(c0_rgb.g, AURORA_MAX_RGB_CHANNEL), minf(c0_rgb.b, AURORA_MAX_RGB_CHANNEL), a0)
				_quad_cols_buf[1] = _quad_cols_buf[0]
				_quad_cols_buf[2] = Color(minf(c1_rgb.r, AURORA_MAX_RGB_CHANNEL), minf(c1_rgb.g, AURORA_MAX_RGB_CHANNEL), minf(c1_rgb.b, AURORA_MAX_RGB_CHANNEL), a1)
				_quad_cols_buf[3] = _quad_cols_buf[2]
				draw_polygon(_quad_pts_buf, _quad_cols_buf, _quad_uvs_buf, _aurora_horizontal_texture)

	_draw_global_note_hit_flashes(bounds)


static func _catmull_rom_1d(p0: float, p1: float, p2: float, p3: float, p_t: float) -> float:
	var t2: float = p_t * p_t
	var t3: float = t2 * p_t
	return 0.5 * (
		(2.0 * p1)
		+ ((-p0 + p2) * p_t)
		+ (((2.0 * p0) - (5.0 * p1) + (4.0 * p2) - p3) * t2)
		+ ((-p0 + (3.0 * p1) - (3.0 * p2) + p3) * t3)
	)


func _sample_polygon_neon_color(p_dist_from_center_norm: float, p_drop_factor: float) -> Color:
	var d: float = clampf(p_dist_from_center_norm, 0.0, 1.0)
	var col: Color = POLYGON_COLOR_CENTER_CYAN
	if d < 0.50:
		col = POLYGON_COLOR_CENTER_CYAN.lerp(POLYGON_COLOR_MID_BLUE, smoothstep(0.0, 0.50, d))
	else:
		col = POLYGON_COLOR_MID_BLUE.lerp(POLYGON_COLOR_EDGE_VIOLET, smoothstep(0.50, 1.0, d))

	var phase_shift: float = (sin(_polygon_color_phase + (d * 2.2)) * 0.5 + 0.5) * 0.14
	col = col.lerp(POLYGON_COLOR_CENTER_CYAN if d > 0.5 else POLYGON_COLOR_EDGE_VIOLET, phase_shift)

	if p_drop_factor > 0.005:
		var drop_accent: Color = POLYGON_COLOR_CENTER_CYAN.lerp(POLYGON_COLOR_DROP_MAGENTA, clampf(0.32 + (d * 0.55), 0.0, 1.0))
		col = col.lerp(drop_accent, clampf(p_drop_factor * 0.42, 0.0, 0.48))

	return Color(
		minf(col.r, POLYGON_MAX_RGB_CHANNEL),
		minf(col.g, POLYGON_MAX_RGB_CHANNEL),
		minf(col.b, POLYGON_MAX_RGB_CHANNEL),
		1.0
	)


func _rebuild_polygon_curve_geometry(p_bounds: Vector2) -> float:
	var w: float = maxf(1.0, p_bounds.x)
	var h: float = maxf(1.0, p_bounds.y)
	var max_height_ratio: float = get_polygon_max_height_ratio(p_bounds)
	var max_height_px: float = h * max_height_ratio
	var drop_factor: float = _compute_polygon_drop_factor()
	var beat_lift: float = 1.0 + (_polygon_beat_boost * 0.14) + (drop_factor * 0.12)

	# 1. Per-band soft AGC + adaptive musical body lift + anti-plateau contrast.
	# Balances sub-bass-heavy genres (e.g. Phonk) and airy/acoustic tracks alongside dense EDM.
	var react_mult: float = _bg_config.get_reactivity_multiplier()
	var height_gain: float = lerpf(0.84, 1.24, clampf((react_mult - 0.55) / 0.90, 0.0, 1.0))
	var band_sum: float = 0.0
	for s_i: int in range(POLYGON_HALF_BAND_COUNT):
		var raw_s: float = clampf(_polygon_smoothed_bands[s_i], 0.0, 1.0)
		var env_s: float = maxf(POLYGON_ENV_MIN_FLOOR, _polygon_band_env[s_i])
		var agc_s: float = clampf(raw_s / env_s, 0.0, 1.0)
		var bal_s: float = lerpf(raw_s, agc_s, POLYGON_AGC_BLEND)
		_polygon_spatial_bands[s_i] = bal_s
		band_sum += bal_s
	var mean_band: float = band_sum / float(maxi(1, POLYGON_HALF_BAND_COUNT))
	var density_factor: float = smoothstep(0.46, 0.80, mean_band)
	var base_lift: float = clampf(mean_band * lerpf(0.20, 0.04, density_factor) * _audio_activity_weight, 0.0, 0.20)
	var curve_exp: float = lerpf(0.86, 1.08, density_factor)
	var body_weight: float = lerpf(0.86, 0.64, density_factor)
	var pos_contrast_gain: float = lerpf(0.26, 2.05, density_factor)
	var neg_contrast_gain: float = lerpf(0.10, 1.85, density_factor)

	# Gentle center sub-bass tamer (bands 0..2) and outer edge taper (last 3 bands)
	for i: int in range(POLYGON_HALF_BAND_COUNT):
		var edge_taper: float = 1.0
		var dist_from_end: int = (POLYGON_HALF_BAND_COUNT - 1) - i
		if dist_from_end < 3:
			edge_taper = lerpf(0.64, 1.0, smoothstep(0.0, 3.0, float(dist_from_end)))
		var center_tame: float = lerpf(0.86, 1.0, smoothstep(0.0, 3.0, float(i))) if i < 3 else 1.0
		var balanced: float = _polygon_spatial_bands[i]
		var curved: float = pow(balanced, curve_exp)
		var rel_delta: float = balanced - mean_band
		var rel_contrast: float = (
			rel_delta * pos_contrast_gain
			if rel_delta >= 0.0
			else rel_delta * neg_contrast_gain
		)
		var shaped: float = clampf((curved * body_weight) + base_lift + rel_contrast, 0.0, 1.20)
		var boosted: float = shaped * height_gain * beat_lift * edge_taper * center_tame
		# Soft-knee ceiling above 0.76 prevents dense tracks from flattening into a static plateau
		var final_val: float = boosted
		if final_val > 0.76:
			final_val = 0.76 + (0.24 * tanh((final_val - 0.76) / 0.34))
		_polygon_spatial_bands[i] = clampf(final_val, 0.0, 1.0)

	# 2. Mirror symmetrically around center index (15): band 0 at center, bands 1..15 to left & right
	var center_idx: int = POLYGON_HALF_BAND_COUNT - 1
	for ctrl_idx: int in range(POLYGON_CTRL_COUNT):
		var band_idx: int = absi(ctrl_idx - center_idx)
		_polygon_ctrl_heights[ctrl_idx] = _polygon_spatial_bands[band_idx] * max_height_px

	# 3. Two-pass 5-tap symmetric Gaussian smoothing on mirrored profile (eliminates sawtooth peaks)
	for _pass_idx: int in range(2):
		for c_i: int in range(POLYGON_CTRL_COUNT):
			var vm2: float = _polygon_ctrl_heights[maxi(0, c_i - 2)]
			var vm1: float = _polygon_ctrl_heights[maxi(0, c_i - 1)]
			var v0: float = _polygon_ctrl_heights[c_i]
			var vp1: float = _polygon_ctrl_heights[mini(POLYGON_CTRL_COUNT - 1, c_i + 1)]
			var vp2: float = _polygon_ctrl_heights[mini(POLYGON_CTRL_COUNT - 1, c_i + 2)]
			_polygon_ctrl_smooth_buf[c_i] = (vm2 * 0.10) + (vm1 * 0.22) + (v0 * 0.36) + (vp1 * 0.22) + (vp2 * 0.10)
		for copy_i: int in range(POLYGON_CTRL_COUNT):
			_polygon_ctrl_heights[copy_i] = _polygon_ctrl_smooth_buf[copy_i]

	# 4. Subdivide symmetrically with Catmull-Rom spline into preallocated curve points
	var seg_count: int = POLYGON_CTRL_COUNT - 1
	var peak_height_px: float = 0.0
	var out_idx: int = 0
	for seg: int in range(seg_count):
		var h0: float = _polygon_ctrl_heights[maxi(0, seg - 1)]
		var h1: float = _polygon_ctrl_heights[seg]
		var h2: float = _polygon_ctrl_heights[seg + 1]
		var h3: float = _polygon_ctrl_heights[mini(POLYGON_CTRL_COUNT - 1, seg + 2)]
		var step_limit: int = POLYGON_SPLINE_SUBDIVS if seg < seg_count - 1 else POLYGON_SPLINE_SUBDIVS + 1
		for sub: int in range(step_limit):
			var local_t: float = float(sub) / float(POLYGON_SPLINE_SUBDIVS)
			var global_u: float = (float(seg) + local_t) / float(seg_count)
			var interp_h: float = clampf(_catmull_rom_1d(h0, h1, h2, h3, local_t), 0.0, max_height_px)
			if interp_h > peak_height_px:
				peak_height_px = interp_h
			var x_pos: float = global_u * w
			_polygon_curve_pts[out_idx] = Vector2(x_pos, h - interp_h)
			out_idx += 1

	return peak_height_px


func _draw_polygon_backdrop() -> void:
	var bounds: Vector2 = _resolve_draw_bounds()
	var w: float = bounds.x
	var h: float = bounds.y
	_draw_vertical_dark_gradient(w, h, POLYGON_BASE_TOP_COLOR, POLYGON_BASE_BOTTOM_COLOR)

	var peak_height_px: float = _rebuild_polygon_curve_geometry(bounds)
	if peak_height_px <= 0.75 or _audio_activity_weight <= 0.004:
		_draw_global_note_hit_flashes(bounds)
		return

	var min_dim: float = minf(w, h)
	var scale_unit: float = clampf(min_dim / 1080.0, 0.55, 1.35)
	var drop_factor: float = _compute_polygon_drop_factor()
	var glow_intensity: float = get_polygon_glow_intensity()
	var blur_mult: float = get_polygon_blur_multiplier()
	var body_alpha: float = get_polygon_fill_alpha()

	# 1. Full-body ambient atmospheric bloom behind the spectrum (intensifies +25% on Drops)
	var veil_strength: float = clampf((_polygon_beat_boost * 0.30) + (drop_factor * 0.70), 0.0, 1.0)
	if veil_strength > 0.02:
		var veil_h: float = minf(h, (peak_height_px + (160.0 * blur_mult * scale_unit)))
		var veil_top_y: float = maxf(0.0, h - veil_h)
		var veil_col: Color = _sample_polygon_neon_color(0.32, drop_factor)
		var veil_alpha: float = clampf(veil_strength * (0.16 + (drop_factor * 0.05)) * _audio_activity_weight, 0.0, 0.225)
		_quad_pts_buf[0] = Vector2(0.0, veil_top_y)
		_quad_pts_buf[1] = Vector2(w, veil_top_y)
		_quad_pts_buf[2] = Vector2(w, h)
		_quad_pts_buf[3] = Vector2(0.0, h)
		_quad_cols_buf[0] = Color(veil_col.r, veil_col.g, veil_col.b, 0.0)
		_quad_cols_buf[1] = _quad_cols_buf[0]
		_quad_cols_buf[2] = Color(veil_col.r, veil_col.g, veil_col.b, veil_alpha)
		_quad_cols_buf[3] = _quad_cols_buf[2]
		draw_polygon(_quad_pts_buf, _quad_cols_buf)

	# 2. Precompute symmetric, beat- and drop-reactive neon body colors (RGB strictly <= 0.92; compute half & mirror)
	var point_count: int = _polygon_curve_pts.size()
	var half_count: int = (point_count + 1) / 2
	var body_luma_lift: float = clampf((_polygon_beat_boost * 0.10) + (drop_factor * 0.24), 0.0, 0.32)
	for i: int in range(half_count):
		var u: float = float(i) / float(maxi(1, point_count - 1))
		var dist_center: float = absf((u * 2.0) - 1.0)
		var base_col: Color = _sample_polygon_neon_color(dist_center, drop_factor)
		var lit_col: Color = base_col.lerp(Color(0.84, 0.92, 0.92, 1.0), body_luma_lift)
		var final_col: Color = Color(
			minf(lit_col.r, POLYGON_MAX_RGB_CHANNEL),
			minf(lit_col.g, POLYGON_MAX_RGB_CHANNEL),
			minf(lit_col.b, POLYGON_MAX_RGB_CHANNEL),
			1.0
		)
		_polygon_body_cols[i] = final_col
		_polygon_body_cols[point_count - 1 - i] = final_col

	# 3. Seamless full-body luminous silhouette + smooth diffused upward blur (ZERO outline strokes).
	# Batched into 1 single triangle-strip draw call per pass (2-3 GPU draw calls total instead of ~240).
	var blur_reach_px: float = (42.0 * blur_mult) * scale_unit
	var outer_blur_reach_px: float = blur_reach_px * 2.15
	var blur_alpha: float = clampf(body_alpha * lerpf(0.72, 1.05, clampf(glow_intensity / 1.25, 0.0, 1.0)), 0.0, 0.425)
	var outer_blur_alpha: float = clampf(
		((_polygon_beat_boost * 0.06) + (drop_factor * 0.19)) * _audio_activity_weight,
		0.0,
		0.225
	)
	var draw_outer_blur: bool = _vfx_relief_scale >= 0.75 and outer_blur_alpha > 0.004
	var canvas_rid: RID = get_canvas_item()
	var flat_y_limit: float = h - 0.5

	# 3a. Wide atmospheric Drop/beat blur radiating upward from the entire silhouette
	if draw_outer_blur and _polygon_blur_up_texture != null:
		for i: int in range(point_count):
			var p: Vector2 = _polygon_curve_pts[i]
			var c: Color = _polygon_body_cols[i]
			var v_top: int = i * 2
			if p.y >= flat_y_limit:
				_polygon_strip_pts[v_top] = p
				_polygon_strip_pts[v_top + 1] = p
				var zero_col: Color = Color(c.r, c.g, c.b, 0.0)
				_polygon_strip_cols[v_top] = zero_col
				_polygon_strip_cols[v_top + 1] = zero_col
			else:
				_polygon_strip_pts[v_top] = Vector2(p.x, maxf(0.0, p.y - outer_blur_reach_px))
				_polygon_strip_pts[v_top + 1] = p
				var col_a: Color = Color(c.r, c.g, c.b, outer_blur_alpha)
				_polygon_strip_cols[v_top] = col_a
				_polygon_strip_cols[v_top + 1] = col_a
		RenderingServer.canvas_item_add_triangle_array(
			canvas_rid,
			_polygon_strip_indices,
			_polygon_strip_pts,
			_polygon_strip_cols,
			_polygon_strip_uvs,
			_polygon_empty_bones,
			_polygon_empty_weights,
			_polygon_blur_up_texture.get_rid()
		)

	# 3b. Soft feathered transition halo seamlessly continuing the body edge upward (no outline!)
	if _polygon_blur_up_texture != null and blur_alpha > 0.003:
		for i: int in range(point_count):
			var p: Vector2 = _polygon_curve_pts[i]
			var c: Color = _polygon_body_cols[i]
			var v_top: int = i * 2
			if p.y >= flat_y_limit:
				_polygon_strip_pts[v_top] = p
				_polygon_strip_pts[v_top + 1] = p
				var zero_col: Color = Color(c.r, c.g, c.b, 0.0)
				_polygon_strip_cols[v_top] = zero_col
				_polygon_strip_cols[v_top + 1] = zero_col
			else:
				_polygon_strip_pts[v_top] = Vector2(p.x, maxf(0.0, p.y - blur_reach_px))
				_polygon_strip_pts[v_top + 1] = p
				var col_b: Color = Color(c.r, c.g, c.b, blur_alpha)
				_polygon_strip_cols[v_top] = col_b
				_polygon_strip_cols[v_top + 1] = col_b
		RenderingServer.canvas_item_add_triangle_array(
			canvas_rid,
			_polygon_strip_indices,
			_polygon_strip_pts,
			_polygon_strip_cols,
			_polygon_strip_uvs,
			_polygon_empty_bones,
			_polygon_empty_weights,
			_polygon_blur_up_texture.get_rid()
		)

	# 3c. Uniform glowing neon body from curve down to bottom edge
	if _polygon_body_texture != null and body_alpha > 0.003:
		for i: int in range(point_count):
			var p: Vector2 = _polygon_curve_pts[i]
			var c: Color = _polygon_body_cols[i]
			var v_top: int = i * 2
			_polygon_strip_pts[v_top] = p
			_polygon_strip_pts[v_top + 1] = Vector2(p.x, h)
			var col_c: Color = Color(c.r, c.g, c.b, body_alpha)
			_polygon_strip_cols[v_top] = col_c
			_polygon_strip_cols[v_top + 1] = col_c
		RenderingServer.canvas_item_add_triangle_array(
			canvas_rid,
			_polygon_strip_indices,
			_polygon_strip_pts,
			_polygon_strip_cols,
			_polygon_strip_uvs,
			_polygon_empty_bones,
			_polygon_empty_weights,
			_polygon_body_texture.get_rid()
		)

	_draw_global_note_hit_flashes(bounds)


func _create_polygon_blur_up_texture() -> GradientTexture2D:
	return _build_alpha_gradient_texture(
		PackedFloat32Array([0.0, 0.30, 0.62, 0.86, 1.0]),
		PackedFloat32Array([0.0, 0.10, 0.36, 0.74, 1.0]),
		GradientTexture2D.FILL_LINEAR,
		Vector2(0.5, 0.0),
		Vector2(0.5, 1.0),
		8,
		64
	)


func _create_polygon_body_texture() -> GradientTexture2D:
	return _build_alpha_gradient_texture(
		PackedFloat32Array([0.0, 0.25, 0.62, 1.0]),
		PackedFloat32Array([1.0, 0.88, 0.58, 0.24]),
		GradientTexture2D.FILL_LINEAR,
		Vector2(0.5, 0.0),
		Vector2(0.5, 1.0),
		8,
		64
	)


func _init_aurora_luts() -> void:
	var lut_len: int = AURORA_RIBBON_SEGMENTS + 1
	_aurora_sin_lut.resize(lut_len)
	_aurora_vert_env_lut.resize(lut_len)
	_aurora_sway_buf.resize(lut_len)
	var vert_grad: Gradient = _aurora_vertical_texture.gradient if _aurora_vertical_texture != null else null
	for i: int in range(lut_len):
		var t: float = float(i) / float(AURORA_RIBBON_SEGMENTS)
		var s: float = sin(t * PI)
		_aurora_sin_lut[i] = s
		_aurora_vert_env_lut[i] = vert_grad.sample(t).a if vert_grad != null else s
		_aurora_sway_buf[i] = 0.0


func _create_aurora_vertical_texture() -> GradientTexture2D:
	return _build_alpha_gradient_texture(
		PackedFloat32Array([0.0, 0.28, 0.68, 0.86, 1.0]),
		PackedFloat32Array([0.0, 0.35, 1.0, 0.45, 0.0]),
		GradientTexture2D.FILL_LINEAR,
		Vector2(0.5, 0.0),
		Vector2(0.5, 1.0),
		8,
		64
	)


func _create_aurora_horizontal_texture() -> GradientTexture2D:
	return _build_alpha_gradient_texture(
		PackedFloat32Array([0.0, 0.24, 0.50, 0.76, 1.0]),
		PackedFloat32Array([0.0, 0.26, 1.0, 0.26, 0.0]),
		GradientTexture2D.FILL_LINEAR,
		Vector2(0.0, 0.5),
		Vector2(1.0, 0.5),
		64,
		8
	)


func _ensure_hit_effect_overlay() -> void:
	if _hit_effect_overlay != null:
		return
	_hit_effect_overlay = Control.new()
	_hit_effect_overlay.name = "HitEffectOverlay"
	_hit_effect_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hit_effect_overlay.material = null
	_hit_effect_overlay.draw.connect(_on_hit_effect_overlay_draw)
	add_child(_hit_effect_overlay)
	_hit_effect_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _on_hit_effect_overlay_draw() -> void:
	if _hit_effect_overlay == null:
		return
	if is_nebula_style_active() or is_aurora_style_active() or is_eclipse_style_active() or is_polygon_style_active():
		return
	if get_global_hit_flash_energy() <= 0.004:
		return
	var bounds: Vector2 = _resolve_draw_bounds()
	match _hit_effect_style:
		HIT_EFFECT_STAR:
			_draw_star_diffused_hit_flashes(_hit_effect_overlay, bounds)
		HIT_EFFECT_CROWN:
			_draw_crown_diffused_hit_flashes(_hit_effect_overlay, bounds)
		_:
			if _has_synced_lane_geometry:
				_draw_classic_diffused_hit_flashes(_hit_effect_overlay, bounds)
			var drop_factor: float = get_hit_effect_drop_factor()
			if drop_factor > 0.05:
				_draw_classic_drop_bidirectional_boost(_hit_effect_overlay, bounds, drop_factor)


func _draw_global_note_hit_flashes(p_bounds: Vector2) -> void:
	if get_global_hit_flash_energy() <= 0.004:
		return

	match _hit_effect_style:
		HIT_EFFECT_STAR:
			_draw_star_diffused_hit_flashes(self, p_bounds)
		HIT_EFFECT_CROWN:
			_draw_crown_diffused_hit_flashes(self, p_bounds)
		HIT_EFFECT_CLASSIC, _:
			_draw_classic_diffused_hit_flashes(self, p_bounds)


static func get_classic_hit_color_for_grade(p_grade: int) -> Color:
	match p_grade:
		HitJudge.JudgmentGrade.PERFECT:
			return CLASSIC_GRADE_PERFECT_COLOR
		HitJudge.JudgmentGrade.GREAT:
			return CLASSIC_GRADE_GREAT_COLOR
		_:
			return CLASSIC_GRADE_GOOD_COLOR


func get_lane_flash_grade(p_lane_idx: int) -> int:
	if p_lane_idx >= 0 and p_lane_idx < _lane_flash_grades.size():
		return _lane_flash_grades[p_lane_idx]
	return HitJudge.JudgmentGrade.GREAT


func _draw_classic_diffused_hit_flashes(p_canvas: CanvasItem, p_bounds: Vector2) -> void:
	if p_canvas == null or _hit_beam_texture == null:
		return

	var h: float = p_bounds.y
	var hit_zone_y: float = get_synced_judgment_line_local_y()
	var drop_factor: float = get_hit_effect_drop_factor()
	var up_reach: float = h * lerpf(0.62, 0.80, drop_factor)
	var down_reach: float = h * lerpf(0.20, 0.30, drop_factor)
	var top_y: float = maxf(0.0, hit_zone_y - up_reach)
	var bottom_y: float = minf(h, hit_zone_y + down_reach)
	var drop_bright: float = 1.0 + (drop_factor * 0.28)

	for lane_idx: int in range(4):
		var e: float = clampf(_get_lane_flash_energy(lane_idx), 0.0, 1.0)
		if e <= 0.004:
			continue

		var lane_rect: Rect2 = _resolve_hit_lane_rect(lane_idx, p_bounds)
		var lane_w: float = lane_rect.size.x
		var cx: float = lane_rect.position.x + (lane_w * 0.5)
		var grade: int = get_lane_flash_grade(lane_idx)
		var perfect_boost: float = 1.0 if grade == HitJudge.JudgmentGrade.PERFECT else smoothstep(0.75, 1.0, e)
		var grade_col: Color = get_classic_hit_color_for_grade(grade)
		var beam_col: Color = grade_col.lerp(
			Color(0.88, 1.0, 0.98, 1.0),
			clampf((perfect_boost * 0.28 * e) + (drop_factor * 0.20), 0.0, 0.52)
		)

		# 1. Bidirectional contrasted vertical column (living upward toward combo sightline)
		var wide_hw: float = lane_w * lerpf(0.76, 0.92, drop_factor)
		var wide_alpha: float = clampf(e * 0.44 * drop_bright, 0.0, 0.54)
		_draw_vertical_tapered_beam(p_canvas, cx, wide_hw, top_y, hit_zone_y, beam_col, 0.0, wide_alpha)
		_draw_vertical_tapered_beam(p_canvas, cx, wide_hw, hit_zone_y, bottom_y, beam_col, wide_alpha * 0.78, 0.0)

		# 2. Defined inner ascending core (contrasted per grade so hits read clearly in upper vision)
		var core_hw: float = lane_w * lerpf(0.38, 0.48, drop_factor)
		var core_alpha: float = clampf(((e * 0.40) + (perfect_boost * e * 0.16)) * drop_bright, 0.0, 0.56)
		var core_top_y: float = maxf(top_y, hit_zone_y - (up_reach * 0.84))
		var core_bot_y: float = minf(bottom_y, hit_zone_y + (down_reach * 0.72))
		_draw_vertical_tapered_beam(p_canvas, cx, core_hw, core_top_y, hit_zone_y, beam_col, 0.0, core_alpha)
		_draw_vertical_tapered_beam(p_canvas, cx, core_hw, hit_zone_y, core_bot_y, beam_col, core_alpha * 0.72, 0.0)

		# 3. Crisp horizontal receptor bar flare directly lighting the lane segment at hit_zone_y (0 line primitives)
		if _hit_beam_vertical_texture != null:
			var bar_outer_hh: float = lerpf(22.0, 30.0, drop_factor)
			var bar_outer_alpha: float = clampf(e * 0.52 * drop_bright, 0.0, 0.64)
			_draw_horizontal_receptor_flare(
				p_canvas,
				lane_rect.position.x,
				lane_rect.end.x,
				hit_zone_y,
				bar_outer_hh,
				beam_col,
				bar_outer_alpha
			)
			var bar_core_hh: float = lerpf(8.5, 11.5, drop_factor)
			var bar_core_col: Color = beam_col.lerp(Color(0.95, 1.0, 1.0, 1.0), 0.55)
			var bar_core_alpha: float = clampf((e * 0.68 + (perfect_boost * e * 0.18)) * drop_bright, 0.0, 0.86)
			_draw_horizontal_receptor_flare(
				p_canvas,
				lane_rect.position.x,
				lane_rect.end.x,
				hit_zone_y,
				bar_core_hh,
				bar_core_col,
				bar_core_alpha
			)

		# 4. Focused radial halo glow centered on the hit line
		if _hit_radial_texture != null:
			var halo_rx: float = lane_w * (0.60 + (perfect_boost * 0.14) + (drop_factor * 0.18))
			var halo_ry: float = halo_rx * 0.62
			var halo_alpha: float = clampf(((e * 0.30) + (perfect_boost * e * 0.14)) * drop_bright, 0.0, 0.50)
			var halo_rect: Rect2 = Rect2(cx - halo_rx, hit_zone_y - halo_ry, halo_rx * 2.0, halo_ry * 2.0)
			var halo_tint: Color = Color(beam_col.r, beam_col.g, beam_col.b, halo_alpha)
			p_canvas.draw_texture_rect(_hit_radial_texture, halo_rect, false, halo_tint)


func _draw_classic_drop_bidirectional_boost(
	p_canvas: CanvasItem,
	p_bounds: Vector2,
	p_drop_factor: float
) -> void:
	if p_canvas == null or _hit_beam_texture == null:
		return

	var h: float = p_bounds.y
	var hit_zone_y: float = get_synced_judgment_line_local_y()
	var top_y: float = maxf(0.0, hit_zone_y - (h * lerpf(0.55, 0.80, p_drop_factor)))
	var bottom_y: float = minf(h, hit_zone_y + (h * lerpf(0.22, 0.34, p_drop_factor)))

	for lane_idx: int in range(4):
		var e: float = clampf(_get_lane_flash_energy(lane_idx), 0.0, 1.0)
		if e <= 0.004:
			continue
		var lane_rect: Rect2 = _resolve_hit_lane_rect(lane_idx, p_bounds)
		var lane_w: float = lane_rect.size.x
		var cx: float = lane_rect.position.x + (lane_w * 0.5)
		var boost_col: Color = Color(0.32, 0.94, 1.0, 1.0)
		var boost_alpha: float = clampf(e * p_drop_factor * 0.24, 0.0, 0.28)
		var hw: float = lane_w * 0.92
		_draw_vertical_tapered_beam(p_canvas, cx, hw, top_y, hit_zone_y, boost_col, 0.0, boost_alpha)
		_draw_vertical_tapered_beam(p_canvas, cx, hw, hit_zone_y, bottom_y, boost_col, boost_alpha, 0.0)


func _draw_star_diffused_hit_flashes(p_canvas: CanvasItem, p_bounds: Vector2) -> void:
	if p_canvas == null or _hit_beam_texture == null:
		return

	var hit_zone_y: float = get_synced_judgment_line_local_y()
	var drop_factor: float = get_hit_effect_drop_factor()
	var reach_mult: float = get_hit_effect_reach_multiplier()
	var drop_bright: float = 1.0 + (drop_factor * 0.28)

	# 4 diagonal directions rotated 45 deg forming an X centered on hit_zone_y
	var diag_dirs: PackedVector2Array = get_star_arm_directions()

	for lane_idx: int in range(4):
		var e: float = clampf(_get_lane_flash_energy(lane_idx), 0.0, 1.0)
		if e <= 0.004:
			continue

		var lane_rect: Rect2 = _resolve_hit_lane_rect(lane_idx, p_bounds)
		var lane_w: float = lane_rect.size.x
		var grade: int = get_lane_flash_grade(lane_idx)
		var arm_len_upper: float = lane_w * STAR_UPPER_ARM_LEN_RATIO * reach_mult
		var arm_len_lower: float = lane_w * STAR_LOWER_ARM_LEN_RATIO * reach_mult
		var perfect_boost: float = 1.0 if grade == HitJudge.JudgmentGrade.PERFECT else smoothstep(0.75, 1.0, e)
		var grade_col: Color = get_classic_hit_color_for_grade(grade)
		# Unified luminous flare color matching Clásico's soft destello composition
		var beam_col: Color = grade_col.lerp(
			Color(0.88, 1.0, 0.98, 1.0),
			clampf((perfect_boost * 0.28 * e) + (drop_factor * 0.20), 0.0, 0.52)
		)
		var origin: Vector2 = Vector2(lane_rect.position.x + (lane_w * 0.5), hit_zone_y)
		var outer_hw: float = lane_w * lerpf(STAR_OUTER_HW_BASE_RATIO, STAR_OUTER_HW_DROP_RATIO, drop_factor)
		var outer_alpha: float = clampf(e * 0.36 * drop_bright, 0.0, 0.46)
		var core_hw: float = lane_w * lerpf(STAR_CORE_HW_BASE_RATIO, STAR_CORE_HW_DROP_RATIO, drop_factor)
		var core_alpha: float = clampf(((e * 0.32) + (perfect_boost * e * 0.14)) * drop_bright, 0.0, 0.46)

		for dir_idx: int in range(4):
			var dir: Vector2 = diag_dirs[dir_idx]
			var arm_len: float = arm_len_upper if dir.y < 0.0 else arm_len_lower
			# Parallel diffused beams (same bell-curve glow composition as Clásico, zero solid wedge distortion)
			_draw_oriented_tapered_beam(p_canvas, origin, dir, arm_len, outer_hw, beam_col, outer_alpha, 0.0, 1.0)
			_draw_oriented_tapered_beam(p_canvas, origin, dir, arm_len * 0.78, core_hw, beam_col, core_alpha, 0.0, 1.0)

		# Soft radial halo glow centered on the hit line (same unified tint & diffusion as Clásico)
		if _hit_radial_texture != null:
			var core_r: float = lane_w * (0.48 + (perfect_boost * 0.11) + (drop_factor * 0.14))
			var core_alpha_rad: float = clampf(((e * 0.28) + (perfect_boost * e * 0.14)) * drop_bright, 0.0, 0.46)
			var core_rect: Rect2 = Rect2(origin.x - core_r, origin.y - core_r, core_r * 2.0, core_r * 2.0)
			p_canvas.draw_texture_rect(
				_hit_radial_texture,
				core_rect,
				false,
				Color(beam_col.r, beam_col.g, beam_col.b, core_alpha_rad)
			)


func _draw_crown_diffused_hit_flashes(p_canvas: CanvasItem, p_bounds: Vector2) -> void:
	if p_canvas == null or _hit_crown_fan_texture == null:
		return

	var drop_factor: float = get_hit_effect_drop_factor()
	var drop_bright: float = 1.0 + (drop_factor * 0.34)

	for lane_idx: int in range(4):
		var e: float = clampf(_get_lane_flash_energy(lane_idx), 0.0, 1.0)
		if e <= 0.004:
			continue

		var grade: int = get_lane_flash_grade(lane_idx)
		var grade_intensity: float = 1.0 if grade == HitJudge.JudgmentGrade.PERFECT else (0.88 if grade == HitJudge.JudgmentGrade.GREAT else 0.74)
		var perfect_boost: float = 1.0 if grade == HitJudge.JudgmentGrade.PERFECT else smoothstep(0.75, 1.0, e)
		var crown_base_tint: Color = CROWN_BASE_CYAN_TURQUOISE.lerp(get_classic_hit_color_for_grade(grade), 0.32)
		var base_col: Color = crown_base_tint.lerp(
			CROWN_CORE_BRIGHT,
			clampf((perfect_boost * 0.36 * e) + (drop_factor * 0.24), 0.0, 0.72)
		)
		var upper_col: Color = crown_base_tint.lerp(
			CROWN_TOP_VIOLET_NEON,
			clampf(0.58 + (drop_factor * 0.30), 0.0, 0.90)
		)

		# Exact lane bounds [lane_rect.position.x, lane_rect.end.x] and [top_y .. lane_rect.end.y]
		var crown_rect: Rect2 = compute_crown_lane_rect(lane_idx, p_bounds)
		var x_left: float = crown_rect.position.x
		var x_right: float = crown_rect.end.x
		var y_top: float = crown_rect.position.y
		var y_bottom: float = crown_rect.end.y
		var y_judgment: float = clampf(get_synced_judgment_line_local_y(), y_top, y_bottom)
		var upper_h: float = maxf(0.0, y_judgment - y_top)
		var lower_h: float = maxf(0.0, y_bottom - y_judgment)
		if (upper_h + lower_h) <= 0.5 or x_right <= x_left + 0.5:
			continue

		# 1. Full ascending dual-pillar glow above judgment_y (alpha 0.0 at top -> peak at judgment_y)
		var main_alpha: float = clampf(e * 0.52 * grade_intensity * drop_bright, 0.0, CROWN_MAX_ALPHA)
		if upper_h > 0.5:
			_draw_crown_m_pillar_rect(
				p_canvas,
				x_left,
				x_right,
				y_top,
				y_judgment,
				upper_col,
				base_col,
				0.0,
				main_alpha
			)

			# 2. Mid-height turquoise-cyan neon boost along both inner lane edges
			var mid_top_y: float = maxf(y_top, y_judgment - (upper_h * 0.62))
			var mid_alpha: float = clampf(((e * 0.42) + (perfect_boost * 0.16)) * drop_bright, 0.0, CROWN_MAX_ALPHA)
			_draw_crown_m_pillar_rect(
				p_canvas,
				x_left,
				x_right,
				mid_top_y,
				y_judgment,
				upper_col,
				CROWN_CORE_BRIGHT,
				0.0,
				mid_alpha
			)

			# 3. Luminous base crest anchored cleanly on the judgment band
			var base_top_y: float = maxf(y_top, y_judgment - (upper_h * 0.22))
			var base_alpha: float = clampf(((e * 0.44) + (perfect_boost * 0.18)) * drop_bright, 0.0, CROWN_MAX_ALPHA)
			_draw_crown_m_pillar_rect(
				p_canvas,
				x_left,
				x_right,
				base_top_y,
				y_judgment,
				base_col,
				CROWN_CORE_BRIGHT,
				0.0,
				base_alpha
			)

		# 4. Full lower-lane coverage from judgment_y down to exact lane_rect.end.y (peak at judgment_y -> alpha 0.0 at lane_rect.end.y)
		if lower_h > 0.5:
			_draw_crown_m_pillar_rect(
				p_canvas,
				x_left,
				x_right,
				y_judgment,
				y_bottom,
				base_col,
				upper_col,
				main_alpha,
				0.0
			)
			var lower_mid_y: float = minf(y_bottom, y_judgment + (lower_h * 0.65))
			var lower_core_alpha: float = clampf(((e * 0.40) + (perfect_boost * 0.16)) * drop_bright, 0.0, CROWN_MAX_ALPHA)
			_draw_crown_m_pillar_rect(
				p_canvas,
				x_left,
				x_right,
				y_judgment,
				lower_mid_y,
				CROWN_CORE_BRIGHT,
				base_col,
				lower_core_alpha,
				0.0
			)


func _draw_oriented_tapered_beam(
	p_canvas: CanvasItem,
	p_origin: Vector2,
	p_dir: Vector2,
	p_length: float,
	p_half_width: float,
	p_color: Color,
	p_alpha_origin: float,
	p_alpha_tip: float,
	p_tip_width_ratio: float = 1.0
) -> void:
	if p_length <= 0.5 or p_half_width <= 0.5:
		return
	var perp: Vector2 = Vector2(-p_dir.y, p_dir.x) * p_half_width
	var tip_perp: Vector2 = perp * clampf(p_tip_width_ratio, 0.02, 1.0)
	var tip: Vector2 = p_origin + (p_dir * p_length)
	_quad_pts_buf[0] = p_origin - perp
	_quad_pts_buf[1] = p_origin + perp
	_quad_pts_buf[2] = tip + tip_perp
	_quad_pts_buf[3] = tip - tip_perp
	_quad_cols_buf[0] = Color(p_color.r, p_color.g, p_color.b, p_alpha_origin)
	_quad_cols_buf[1] = _quad_cols_buf[0]
	_quad_cols_buf[2] = Color(p_color.r, p_color.g, p_color.b, p_alpha_tip)
	_quad_cols_buf[3] = _quad_cols_buf[2]
	p_canvas.draw_polygon(_quad_pts_buf, _quad_cols_buf, _quad_uvs_buf, _hit_beam_texture)


func _draw_horizontal_receptor_flare(
	p_canvas: CanvasItem,
	p_x_left: float,
	p_x_right: float,
	p_center_y: float,
	p_half_height: float,
	p_color: Color,
	p_alpha: float
) -> void:
	if p_x_right <= p_x_left + 1.0 or p_half_height <= 0.5 or p_alpha <= 0.004:
		return
	var y_top: float = p_center_y - p_half_height
	var y_bot: float = p_center_y + p_half_height
	_quad_pts_buf[0] = Vector2(p_x_left, y_top)
	_quad_pts_buf[1] = Vector2(p_x_right, y_top)
	_quad_pts_buf[2] = Vector2(p_x_right, y_bot)
	_quad_pts_buf[3] = Vector2(p_x_left, y_bot)
	var col: Color = Color(p_color.r, p_color.g, p_color.b, p_alpha)
	_quad_cols_buf[0] = col
	_quad_cols_buf[1] = col
	_quad_cols_buf[2] = col
	_quad_cols_buf[3] = col
	p_canvas.draw_polygon(_quad_pts_buf, _quad_cols_buf, _quad_uvs_buf, _hit_beam_vertical_texture)


func _draw_crown_m_pillar_rect(
	p_canvas: CanvasItem,
	p_x_left: float,
	p_x_right: float,
	p_y_top: float,
	p_y_bottom: float,
	p_top_color: Color,
	p_bottom_color: Color,
	p_alpha_top: float,
	p_alpha_bottom: float
) -> void:
	if p_y_bottom <= p_y_top + 0.5 or p_x_right <= p_x_left + 0.5:
		return
	_quad_pts_buf[0] = Vector2(p_x_left, p_y_top)
	_quad_pts_buf[1] = Vector2(p_x_right, p_y_top)
	_quad_pts_buf[2] = Vector2(p_x_right, p_y_bottom)
	_quad_pts_buf[3] = Vector2(p_x_left, p_y_bottom)
	_quad_cols_buf[0] = Color(p_top_color.r, p_top_color.g, p_top_color.b, minf(p_alpha_top, CROWN_MAX_ALPHA))
	_quad_cols_buf[1] = _quad_cols_buf[0]
	_quad_cols_buf[2] = Color(p_bottom_color.r, p_bottom_color.g, p_bottom_color.b, minf(p_alpha_bottom, CROWN_MAX_ALPHA))
	_quad_cols_buf[3] = _quad_cols_buf[2]
	p_canvas.draw_polygon(_quad_pts_buf, _quad_cols_buf, _quad_uvs_buf, _hit_crown_fan_texture)


func _draw_vertical_tapered_beam(
	p_canvas: CanvasItem,
	p_cx: float,
	p_hw: float,
	p_y_top: float,
	p_y_bottom: float,
	p_color: Color,
	p_alpha_top: float,
	p_alpha_bottom: float
) -> void:
	if p_y_bottom <= p_y_top + 0.5:
		return
	_quad_pts_buf[0] = Vector2(p_cx - p_hw, p_y_top)
	_quad_pts_buf[1] = Vector2(p_cx + p_hw, p_y_top)
	_quad_pts_buf[2] = Vector2(p_cx + p_hw, p_y_bottom)
	_quad_pts_buf[3] = Vector2(p_cx - p_hw, p_y_bottom)
	_quad_cols_buf[0] = Color(p_color.r, p_color.g, p_color.b, p_alpha_top)
	_quad_cols_buf[1] = _quad_cols_buf[0]
	_quad_cols_buf[2] = Color(p_color.r, p_color.g, p_color.b, p_alpha_bottom)
	_quad_cols_buf[3] = _quad_cols_buf[2]
	p_canvas.draw_polygon(_quad_pts_buf, _quad_cols_buf, _quad_uvs_buf, _hit_beam_texture)


func _get_lane_flash_energy(p_lane_idx: int) -> float:
	match p_lane_idx:
		0:
			return _lane_flashes.x
		1:
			return _lane_flashes.y
		2:
			return _lane_flashes.z
		_:
			return _lane_flashes.w


func _create_hit_beam_texture() -> GradientTexture2D:
	return _build_alpha_gradient_texture(
		PackedFloat32Array([0.0, 0.25, 0.50, 0.75, 1.0]),
		PackedFloat32Array([0.0, 0.28, 1.0, 0.28, 0.0]),
		GradientTexture2D.FILL_LINEAR,
		Vector2(0.0, 0.5),
		Vector2(1.0, 0.5),
		64,
		8
	)


func _create_hit_beam_vertical_texture() -> GradientTexture2D:
	return _build_alpha_gradient_texture(
		PackedFloat32Array([0.0, 0.25, 0.50, 0.75, 1.0]),
		PackedFloat32Array([0.0, 0.28, 1.0, 0.28, 0.0]),
		GradientTexture2D.FILL_LINEAR,
		Vector2(0.5, 0.0),
		Vector2(0.5, 1.0),
		8,
		64
	)


func _create_hit_radial_texture() -> GradientTexture2D:
	return _build_alpha_gradient_texture(
		PackedFloat32Array([0.0, 0.30, 0.65, 1.0]),
		PackedFloat32Array([1.0, 0.58, 0.16, 0.0]),
		GradientTexture2D.FILL_RADIAL,
		Vector2(0.5, 0.5),
		Vector2(0.5, 0.0),
		64,
		64
	)


func _create_hit_crown_fan_texture() -> GradientTexture2D:
	# Horizontal U-shaped inner-wall profile:
	# max intensity (alpha 1.0) directly on both lane border lines (0.00, 1.00),
	# decaying smoothly inward toward a dim center valley (0.18 -> 0.55, 0.50 -> 0.14, 0.82 -> 0.55)
	return _build_alpha_gradient_texture(
		PackedFloat32Array([0.0, 0.18, 0.50, 0.82, 1.0]),
		PackedFloat32Array([1.0, 0.55, 0.14, 0.55, 1.0]),
		GradientTexture2D.FILL_LINEAR,
		Vector2(0.0, 0.5),
		Vector2(1.0, 0.5),
		64,
		8
	)


func _resolve_draw_bounds() -> Vector2:
	if size.x > 1.0 and size.y > 1.0:
		return size
	var vp_rect: Rect2 = get_viewport_rect()
	if vp_rect.size.x > 1.0 and vp_rect.size.y > 1.0:
		return vp_rect.size
	return Vector2(1080.0, 1920.0)
