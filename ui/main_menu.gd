class_name MainMenu
extends Control

enum MenuTab {
	SONGS = 0,
	IMPORT = 1,
	SETTINGS = 2,
}

const GAME_SESSION_SCENE_PATH: String = "res://ui/game_session.tscn"
const SONGS_DIR_PATH: String = SongCatalogStore.SONGS_DIR_PATH
const IMPORTED_SONGS_DIR_PATH: String = SongCatalogStore.IMPORTED_SONGS_DIR_PATH
const ANDROID_SHARED_STORAGE_DIR: String = "/storage/emulated/0"
const RECENT_TRACKS_CONFIG_PATH: String = SongCatalogStore.RECENT_TRACKS_CONFIG_PATH
const MAX_RECENT_TRACKS: int = SongCatalogStore.MAX_RECENT_TRACKS
const SUPPORTED_AUDIO_EXTENSIONS: PackedStringArray = SongCatalogStore.SUPPORTED_AUDIO_EXTENSIONS
const ANDROID_PERM_READ_MEDIA_AUDIO: String = "android.permission.READ_MEDIA_AUDIO"
const ANDROID_PERM_READ_EXTERNAL_STORAGE: String = "android.permission.READ_EXTERNAL_STORAGE"
const ANDROID_PERMISSION_DENIED_MESSAGE: String = "Permiso de audio denegado. Habilita el acceso a música y audio en los Ajustes de Android para importar canciones."

const SONG_ROW_HEIGHT_PX: float = 252.0
const DIVIDER_HEIGHT_PX: float = 2.0
const ROW_BOTTOM_BORDER_PX: int = 3
const ROW_INNER_MARGIN_X: int = 28
const ROW_TITLE_RANK_GAP_PX: int = 24
const MODAL_OPTION_HEIGHT_PX: float = 80.0
const PLAY_BUTTON_HEIGHT_PX: float = 94.0
const TRANSITION_FADE_DURATION_SEC: float = 2.5
const TRANSITION_FADE_Z_INDEX: int = 100
const LOADING_OVERLAY_Z_INDEX: int = 90
const TOUCH_PREVIEW_Z_INDEX: int = 85
const MAX_MENU_TOUCH_PREVIEWS: int = 12
const BGM_FADEOUT_DURATION_SEC: float = 0.35
const USEC_TO_SEC: float = 0.000001
const BACK_DEBOUNCE_MSEC: int = 300
const TOUCH_SCROLL_DEADZONE_PX: int = TouchScrollManager.TOUCH_SCROLL_DEADZONE_PX
const TOUCH_SCROLL_DRAG_THRESHOLD_PX: float = TouchScrollManager.TOUCH_SCROLL_DRAG_THRESHOLD_PX
const TAB_SLIDE_MAIN_DURATION_SEC: float = 0.17
const TAB_SLIDE_SETTLE_DURATION_SEC: float = 0.05
const TAB_SLIDE_OVERSHOOT_PX: float = 10.0
const TAB_INDICATOR_HEIGHT_PX: float = 5.0
const MENU_LANDSCAPE_MAX_WIDTH_RATIO: float = 0.50
const MENU_MAX_CONTENT_WIDTH_BASE_PX: float = 960.0
const GITHUB_REPO_SLUG: String = ReleaseNotesController.GITHUB_REPO_SLUG
const GITHUB_LATEST_RELEASE_URL_FMT: String = ReleaseNotesController.GITHUB_LATEST_RELEASE_URL_FMT
const GITHUB_LATEST_RELEASE_PAGE_URL: String = ReleaseNotesController.GITHUB_LATEST_RELEASE_PAGE_URL
const GITHUB_HTTP_USER_AGENT: String = ReleaseNotesController.GITHUB_HTTP_USER_AGENT
const GITHUB_HTTP_ACCEPT: String = ReleaseNotesController.GITHUB_HTTP_ACCEPT
const RELEASE_BELL_SIZE_PX: float = 72.0
const RELEASE_MODAL_Z_INDEX: int = 80
const RELEASE_STATE_SETTINGS_PATH: String = ReleaseNotesController.RELEASE_STATE_SETTINGS_PATH
const RELEASE_STATE_SECTION: String = ReleaseNotesController.RELEASE_STATE_SECTION
const RELEASE_STATE_KEY_LAST_READ: String = ReleaseNotesController.RELEASE_STATE_KEY_LAST_READ
const STORAGE_MIGRATION_SECTION: String = SongCatalogStore.STORAGE_MIGRATION_SECTION
const STORAGE_MIGRATION_KEY: String = SongCatalogStore.STORAGE_MIGRATION_KEY
const STORAGE_MIGRATION_TARGET_VERSION: int = SongCatalogStore.STORAGE_MIGRATION_TARGET_VERSION
const RELEASE_WELCOME_TITLE_FMT: String = ReleaseNotesController.RELEASE_WELCOME_TITLE_FMT
const RELEASE_WELCOME_GUIDE_TEXT: String = ReleaseNotesController.RELEASE_WELCOME_GUIDE_TEXT
const DEFAULT_RELEASE_NOTES_SUMMARY: String = ReleaseNotesController.DEFAULT_RELEASE_NOTES_SUMMARY
const COLOR_UPDATE_BADGE: Color = Color(1.0, 0.23, 0.36, 1.0)
const COLOR_UPDATE_BADGE_GLOW: Color = Color(1.0, 0.23, 0.36, 0.42)

const TITLE_HERO_FONT_SIZE: int = 104
const TITLE_SUBTITLE_FONT_SIZE: int = 32
const TITLE_PLAY_FONT_SIZE: int = 82
const HEADER_TITLE_FONT_SIZE: int = 48
const TAB_FONT_SIZE: int = 34
const SECTION_FONT_SIZE: int = 34
const SETTINGS_LABEL_FONT_SIZE: int = 36
const SONG_ROW_FONT_SIZE: int = 38
const SONG_BADGE_FONT_SIZE: int = 36
const SONG_RANK_FONT_SIZE: int = 58
const SONG_DIFF_FONT_SIZE: int = 30
const MODAL_TITLE_FONT_SIZE: int = 42
const MODAL_RECORD_FONT_SIZE: int = 30
const MODAL_RANK_FONT_SIZE: int = 46
const MODAL_OPTION_FONT_SIZE: int = 36
const PRIMARY_BUTTON_FONT_SIZE: int = 42
const STATUS_FONT_SIZE: int = 32
const MARQUEE_SPEED_PX_PER_SEC: float = 60.0
const MARQUEE_EDGE_PAD_PX: float = 16.0
const MARQUEE_INITIAL_PAUSE_SEC: float = 1.2

static var open_directly_to_selector: bool = false


static func reset_startup_intro_for_tests() -> void:
	StartupSequenceOverlay.reset_for_tests()


static func has_shown_photosensitivity_warning() -> bool:
	return StartupSequenceOverlay.has_shown_photosensitivity_warning()


static func has_played_startup_intro() -> bool:
	return StartupSequenceOverlay.has_played_startup_intro()

const COLOR_TEXT_ACTIVE: Color = Color(0.98, 1.0, 1.0, 1.0)
const COLOR_TEXT_INACTIVE: Color = Color(0.76, 0.84, 0.94, 0.90)
const COLOR_TEXT_ACCENT: Color = Color(0.38, 0.96, 1.0, 1.0)
const COLOR_TEXT_GOLD: Color = Color(1.0, 0.88, 0.34, 1.0)
const COLOR_SHEET_BG: Color = Color(0.84, 0.92, 1.0, 0.12)
const COLOR_SHEET_BORDER: Color = Color(1.0, 1.0, 1.0, 0.26)
const COLOR_ROW_REST_BG: Color = Color(1.0, 1.0, 1.0, 0.0)
const COLOR_ROW_HOVER_BG: Color = Color(1.0, 1.0, 1.0, 0.14)
const COLOR_ROW_BOTTOM_BORDER: Color = Color(1.0, 1.0, 1.0, 0.28)
const COLOR_WHITE_DIVIDER: Color = Color(1.0, 1.0, 1.0, 0.24)

@export var screen_safe_adapter: ScreenSafeAdapter = null
@export var reactive_background: ReactiveBackground = null
@export var reactive_particles_layer: ReactiveParticlesLayer = null
@export var menu_bgm_player: MenuBgmPlayer = null
@export var ui_sfx_player: UiSfxPlayer = null
@export var audio_analyzer: AudioAnalyzer = null
@export var particles_settings_path: String = ReactiveParticlesConfig.DEFAULT_SETTINGS_PATH
@export var background_settings_path: String = ReactiveBackgroundConfig.DEFAULT_SETTINGS_PATH
@export var effects_settings_path: String = GameplayEffectsConfig.DEFAULT_SETTINGS_PATH
@export var release_state_settings_path: String = RELEASE_STATE_SETTINGS_PATH:
	set(p_value):
		release_state_settings_path = p_value
		if _release_notes_ctrl != null:
			_release_notes_ctrl.settings_path = p_value
@export var storage_settings_path: String = RELEASE_STATE_SETTINGS_PATH:
	set(p_value):
		storage_settings_path = p_value
		if _catalog_store != null:
			_catalog_store.storage_settings_path = p_value
@export var enable_remote_release_check: bool = true
@export var allow_scene_change: bool = true

var _chart_cache_repo: ChartCacheRepository = ChartCacheRepository.new()
var _particles_config: ReactiveParticlesConfig = ReactiveParticlesConfig.new()
var _bg_config: ReactiveBackgroundConfig = ReactiveBackgroundConfig.new()
var _effects_config: GameplayEffectsConfig = GameplayEffectsConfig.new()
var _catalog_store: SongCatalogStore = SongCatalogStore.new()
var _touch_scroll_manager: TouchScrollManager = TouchScrollManager.new()
var _release_notes_ctrl: ReleaseNotesController = ReleaseNotesController.new()
var _startup_overlay: StartupSequenceOverlay = StartupSequenceOverlay.new()
var _font_registry: UiFontRegistry = null
var _recent_tracks_path: String = RECENT_TRACKS_CONFIG_PATH:
	set(p_value):
		_recent_tracks_path = p_value
		if _catalog_store != null:
			_catalog_store.recent_tracks_path = p_value
var _imported_songs_dir: String = IMPORTED_SONGS_DIR_PATH:
	set(p_value):
		_imported_songs_dir = p_value
		if _catalog_store != null:
			_catalog_store.imported_songs_dir = p_value

var _safe_container: Control = null

# Screen 1: Title Screen
var _title_screen_container: Control = null
var _hero_title_label: Label = null
var _hero_subtitle_label: Label = null
var _hero_play_button: Button = null

# Screen 2: Tabbed Browser
var _browser_screen_container: VBoxContainer = null
var _browser_header_label: Label = null
var _tabs_bar_wrapper: Control = null
var _tabs_row: HBoxContainer = null
var _tab_indicator_bar: Panel = null
var _tab_songs_button: Button = null
var _tab_import_button: Button = null
var _tab_settings_button: Button = null
var _content_sheet_panel: PanelContainer = null
var _tab_content_viewport: Control = null

var _songs_tab_container: Control = null
var _songs_scroll: ScrollContainer = null
var _songs_list_vbox: VBoxContainer = null

var _import_tab_container: Control = null
var _import_scroll: ScrollContainer = null
var _browse_button: Button = null
var _import_status_label: Label = null
var _import_list_vbox: VBoxContainer = null

var _settings_tab_container: Control = null
var _settings_scroll: ScrollContainer = null
var _desktop_display_section: VBoxContainer = null
var _fullscreen_toggle_button: Button = null
var _bgm_toggle_button: Button = null
var _bgm_track_label: Label = null
var _bgm_prev_button: Button = null
var _bgm_next_button: Button = null
var _bgm_mode_button: Button = null
var _particles_type_buttons: Dictionary[String, Button] = {}
var _particles_density_label: Label = null
var _particles_density_row: HBoxContainer = null
var _particles_density_buttons: Dictionary[String, Button] = {}
var _particles_reactivity_label: Label = null
var _particles_reactivity_row: HBoxContainer = null
var _particles_reactivity_buttons: Dictionary[String, Button] = {}
var _bg_style_buttons: Dictionary[String, Button] = {}
var _bg_reactivity_buttons: Dictionary[String, Button] = {}
var _hit_effect_buttons: Dictionary[String, Button] = {}
var _touch_effect_buttons: Dictionary[String, Button] = {}
var _vanish_effect_buttons: Dictionary[String, Button] = {}

# Immediate touch effect preview overlay (fixed pool, 0 allocs/frame)
var _touch_preview_layer: Control = null
var _touch_preview_renderer: TouchEffectRenderer = TouchEffectRenderer.new()
var _tp_active: PackedByteArray = PackedByteArray()
var _tp_age: PackedFloat32Array = PackedFloat32Array()
var _tp_duration: PackedFloat32Array = PackedFloat32Array()
var _tp_pos: PackedVector2Array = PackedVector2Array()
var _tp_variant: PackedInt32Array = PackedInt32Array()
var _tp_cursor: int = 0
var _tp_seed: int = 1
var _last_touch_preview_msec: int = -100
var _is_app_backgrounded: bool = false
var _master_was_muted_before_bg: bool = false
var _background_paused_players: Array[AudioStreamPlayer] = []

# Floating Song Setup Modal
var _song_modal_backdrop: ColorRect = null
var _song_modal_panel: Panel = null
var _modal_scroll: ScrollContainer = null
var _modal_vbox: VBoxContainer = null
var _modal_song_title_label: Label = null
var _modal_close_button: Button = null
var _modal_record_row: HBoxContainer = null
var _modal_record_label: Label = null
var _modal_record_rank_label: Label = null
var _modal_record_detail_label: Label = null
var _diff_easy_button: Button = null
var _diff_normal_button: Button = null
var _diff_hard_button: Button = null
var _mode_tap_hold_button: Button = null
var _mode_tap_only_button: Button = null
var _mode_double_tap_button: Button = null
var _mode_hold_double_tap_button: Button = null
var _speed_1x_button: Button = null
var _speed_2x_button: Button = null
var _speed_3x_button: Button = null
var _speed_4x_button: Button = null
var _status_label: Label = null
var _play_button: Button = null

# Floating Exit Confirmation Modal
var _exit_confirm_backdrop: ColorRect = null
var _exit_confirm_panel: PanelContainer = null
var _exit_confirm_title: Label = null
var _exit_cancel_button: Button = null
var _exit_confirm_button: Button = null

# Release Notes & Notification Bell UI
var _browser_header_row: HBoxContainer = null
var _browser_header_spacer: Control = null
var _release_bell_button: Button = null
var _release_bell_icon: Control = null
var _title_release_bell_button: Button = null
var _title_release_bell_icon: Control = null
var _release_modal_backdrop: ColorRect = null
var _release_modal_panel: Panel = null
var _release_modal_root_vbox: VBoxContainer = null
var _release_modal_scroll: ScrollContainer = null
var _release_modal_vbox: VBoxContainer = null
var _release_modal_title_label: Label = null
var _release_mark_read_button: Button = null
var _release_modal_close_button: Button = null
var _release_welcome_title_label: Label = null
var _release_welcome_body_label: Label = null
var _release_notes_heading_label: Label = null
var _release_notes_body_label: RichTextLabel = null
var _release_download_button: Button = null
var _release_modal_readable_font: SystemFont = null
var _release_modal_readable_bold_font: SystemFont = null
var _release_modal_readable_italic_font: SystemFont = null
var _release_http_request: HTTPRequest = null

var last_read_release_tag: String:
	get:
		return _release_notes_ctrl.last_read_release_tag if _release_notes_ctrl != null else ""
	set(p_value):
		if _release_notes_ctrl != null:
			_release_notes_ctrl.last_read_release_tag = p_value
var _style_bell_normal: StyleBoxFlat = null
var _style_bell_hover: StyleBoxFlat = null

# Non-blocking Song Processing Loading Overlay
var _loading_overlay: ColorRect = null
var _loading_panel: PanelContainer = null
var _loading_spinner: Control = null
var _loading_title_label: Label = null
var _loading_stage_label: Label = null
var _loading_progress_track: Panel = null
var _loading_progress_fill: Panel = null
var _loading_percent_label: Label = null

var _file_dialog: FileDialog = null
var _transition_fade_rect: ColorRect = null
var _transition_tween: Tween = null

var _style_option_active: StyleBoxFlat = null
var _style_option_inactive: StyleBoxFlat = null
var _style_content_sheet: StyleBoxFlat = null
var _style_song_row_divider_normal: StyleBoxFlat = null
var _style_song_row_divider_hover: StyleBoxFlat = null
var _style_song_row_last_normal: StyleBoxFlat = null
var _style_song_row_last_hover: StyleBoxFlat = null
var _style_modal_panel: StyleBoxFlat = null
var _style_play_cta: StyleBoxFlat = null
var _style_exit_danger: StyleBoxFlat = null
var _style_floating_play: StyleBoxEmpty = null
var _style_loading_track: StyleBoxFlat = null
var _style_loading_fill: StyleBoxFlat = null
var _style_tab_indicator: StyleBoxFlat = null

var _song_entries: Array[Dictionary] = []
var _imported_entries: Array[Dictionary] = []
var _songs_marquee_items: Array[Dictionary] = []
var _imported_marquee_items: Array[Dictionary] = []
var _selected_entry: Dictionary = {}
var _active_tab: int = MenuTab.SONGS
var _selected_difficulty: int = AutoChartGenerator.Difficulty.NORMAL
var _selected_note_type_mode: int = AutoChartGenerator.NoteTypeMode.TAP_AND_HOLD
var _selected_speed_multiplier: int = LaneField.MIN_SPEED_MULTIPLIER
var _is_launching: bool = false
var _is_processing_song: bool = false
var _is_tab_transitioning: bool = false
var _tab_transition_tween: Tween = null
var _tab_transition_outgoing: Control = null
var _tab_transition_incoming: Control = null
var _pending_import_after_permission: bool = false
var _last_back_msec: int = -BACK_DEBOUNCE_MSEC
var _active_worker_task_id: int = -1
var _active_processing_job_id: int = 0
var _loading_anim_phase: float = 0.0
var _loading_target_progress: float = -1.0
var _loading_display_progress: float = 0.0
var _loading_indeterminate_phase: float = 0.0
var _last_displayed_loading_pct: int = -1

var _pulse_phase: float = 0.0
var _title_bass_boost: float = 0.0
var _live_menu_bass: float = 0.0
var _last_launch_sequence: Array[String] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_init_touch_preview_pool()


func _ready() -> void:
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.set_quit_on_go_back(false)
		tree.set_auto_accept_quit(false)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_theme_styles()
	_resolve_scene_nodes()
	_ensure_ui_nodes()
	_apply_external_fonts()
	_startup_overlay.setup(
		self,
		_font_registry,
		_get_startup_intro_targets,
		_on_startup_intro_finished,
		_play_menu_click_sfx
	)
	_connect_dependencies()
	reload_gameplay_effects_settings()
	run_storage_migration_if_needed()
	_reload_all_track_lists()
	_refresh_tab_visuals()
	_refresh_modal_option_styles()
	refresh_desktop_fullscreen_controls()
	_refresh_bgm_controls()
	_refresh_particle_controls()
	_refresh_background_controls()
	_refresh_gameplay_effects_controls()
	_sync_live_audio_monitoring()
	var returning_to_selector: bool = open_directly_to_selector
	if open_directly_to_selector:
		open_directly_to_selector = false
		show_browser_screen(MenuTab.SONGS)
	else:
		show_title_screen()

	if screen_safe_adapter != null:
		apply_hud_safe_rect(screen_safe_adapter.get_hud_safe_rect())
	else:
		apply_hud_safe_rect(Rect2(64.8, 0.0, 950.4, 1920.0))

	_connect_viewport_resize()
	sync_responsive_viewport_layout()
	load_release_read_state()
	_refresh_release_notes_modal_content()
	_queue_redraw_release_bells()
	_start_silent_release_check()

	_startup_overlay.start_sequence_if_needed(returning_to_selector, _resolve_menu_viewport_size())


func _process(p_delta: float) -> void:
	var dt: float = maxf(0.0, p_delta)
	_startup_overlay.step(dt)
	_pulse_phase += dt * 2.8
	_title_bass_boost = maxf(0.0, _title_bass_boost - (4.8 * dt))
	_live_menu_bass = maxf(0.0, _live_menu_bass - (3.8 * dt))

	var bgm_active: bool = menu_bgm_player != null and menu_bgm_player.is_bgm_enabled and menu_bgm_player.get_track_count() > 0
	var bgm_audible: bool = bgm_active and (
		audio_analyzer == null
		or not audio_analyzer.live_monitoring_enabled
		or audio_analyzer.is_audio_present()
	)
	var combined_energy: float = clampf(maxf(_title_bass_boost, _live_menu_bass), 0.0, 1.0) if bgm_audible else 0.0

	if _title_screen_container != null and _title_screen_container.visible and not is_playing_startup_intro():
		var ambient_wave: float = sin(_pulse_phase) * 0.5 + 0.5
		if _hero_title_label != null:
			_hero_title_label.pivot_offset = _hero_title_label.size * 0.5
			var title_scale: float = clampf(1.0 + (combined_energy * 0.14) + (ambient_wave * 0.018), 1.0, 1.14)
			_hero_title_label.scale = Vector2(title_scale, title_scale)
			var title_glow: float = clampf(0.35 + (combined_energy * 0.65), 0.35, 1.0)
			_hero_title_label.modulate = Color(
				lerpf(0.55, 1.0, title_glow),
				lerpf(0.95, 1.0, title_glow),
				1.0,
				1.0
			)

		if _hero_play_button != null:
			_hero_play_button.pivot_offset = _hero_play_button.size * 0.5
			var btn_scale: float = clampf(1.0 + (ambient_wave * 0.045) + (combined_energy * 0.12), 1.0, 1.14)
			_hero_play_button.scale = Vector2(btn_scale, btn_scale)
			var glow_mix: float = clampf((ambient_wave * 0.35) + (combined_energy * 0.65), 0.0, 1.0)
			_hero_play_button.modulate = Color(
				lerpf(0.45, 1.0, glow_mix),
				lerpf(0.94, 1.0, glow_mix),
				1.0,
				lerpf(0.84, 1.0, glow_mix)
			)

	if _browser_screen_container != null and _browser_screen_container.visible:
		if _active_tab == MenuTab.SONGS:
			_step_marquee_items(_songs_marquee_items, dt)
		elif _active_tab == MenuTab.IMPORT:
			_step_marquee_items(_imported_marquee_items, dt)

	if _loading_overlay != null and _loading_overlay.visible:
		_step_loading_overlay_animation(dt)

	if has_unread_release_notes():
		if _release_bell_icon != null and _release_bell_icon.is_visible_in_tree():
			_release_bell_icon.queue_redraw()
		if _title_release_bell_icon != null and _title_release_bell_icon.is_visible_in_tree():
			_title_release_bell_icon.queue_redraw()

	_step_touch_preview_pool(dt)


func _exit_tree() -> void:
	UiSfxPlayer.set_touch_scroll_suppressed(false)
	if _release_http_request != null and is_instance_valid(_release_http_request):
		_release_http_request.cancel_request()
	var display_ctrl: UiSfxPlayer = _get_global_display_controller()
	if display_ctrl != null and is_instance_valid(display_ctrl) and display_ctrl.fullscreen_mode_changed.is_connected(_on_desktop_fullscreen_mode_changed):
		display_ctrl.fullscreen_mode_changed.disconnect(_on_desktop_fullscreen_mode_changed)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.disconnect(_on_viewport_size_changed)
	var tree: SceneTree = get_tree()
	if tree != null:
		if tree.root != null and tree.root.size_changed.is_connected(_on_viewport_size_changed):
			tree.root.size_changed.disconnect(_on_viewport_size_changed)
		if tree.has_signal("on_request_permissions_result") and tree.is_connected("on_request_permissions_result", _on_android_permissions_result):
			tree.disconnect("on_request_permissions_result", _on_android_permissions_result)
	if _active_worker_task_id != -1:
		AndroidAudioDecoder.request_cancel()
		WorkerThreadPool.wait_for_task_completion(_active_worker_task_id)
		_active_worker_task_id = -1
	_startup_overlay.cleanup()
	if _tab_transition_tween != null:
		_tab_transition_tween.kill()
		_tab_transition_tween = null
	if _transition_tween != null:
		_transition_tween.kill()
		_transition_tween = null
	if _is_app_backgrounded:
		AudioServer.set_bus_mute(0, _master_was_muted_before_bg)
		_is_app_backgrounded = false
	_background_paused_players.clear()


func _notification(p_what: int) -> void:
	match p_what:
		NOTIFICATION_WM_GO_BACK_REQUEST, NOTIFICATION_WM_CLOSE_REQUEST:
			handle_back_request()
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			_handle_app_backgrounded()
		NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN:
			_handle_app_foregrounded()


func _collect_menu_audio_players() -> Array[AudioStreamPlayer]:
	var players: Array[AudioStreamPlayer] = []
	_append_audio_players_recursive(self, players)
	return players


func _append_audio_players_recursive(p_node: Node, p_out: Array[AudioStreamPlayer]) -> void:
	if p_node == null:
		return
	if p_node is AudioStreamPlayer:
		var ap: AudioStreamPlayer = p_node as AudioStreamPlayer
		if not p_out.has(ap):
			p_out.append(ap)
	var children: Array[Node] = p_node.get_children()
	for i: int in range(children.size()):
		_append_audio_players_recursive(children[i], p_out)


func _handle_app_backgrounded() -> void:
	if _is_app_backgrounded:
		AudioServer.set_bus_mute(0, true)
		return
	_is_app_backgrounded = true
	_master_was_muted_before_bg = AudioServer.is_bus_mute(0)
	_background_paused_players.clear()

	var players: Array[AudioStreamPlayer] = _collect_menu_audio_players()
	for i: int in range(players.size()):
		var ap: AudioStreamPlayer = players[i]
		if ap != null and ap.playing and not ap.stream_paused:
			ap.stream_paused = true
			_background_paused_players.append(ap)

	AudioServer.set_bus_mute(0, true)


func _handle_app_foregrounded() -> void:
	if not _is_app_backgrounded:
		return
	_is_app_backgrounded = false
	AudioServer.set_bus_mute(0, _master_was_muted_before_bg)

	var bgm_audio_player: AudioStreamPlayer = null
	if menu_bgm_player != null:
		bgm_audio_player = menu_bgm_player.get_node_or_null("MenuBgmAudioPlayer") as AudioStreamPlayer

	for i: int in range(_background_paused_players.size()):
		var ap: AudioStreamPlayer = _background_paused_players[i]
		if not is_instance_valid(ap):
			continue
		if ap == bgm_audio_player and menu_bgm_player != null and not menu_bgm_player.is_bgm_enabled:
			continue
		ap.stream_paused = false

	_background_paused_players.clear()


func _input(p_event: InputEvent) -> void:
	if _startup_overlay.handle_input(p_event, get_viewport()):
		return

	if p_event is InputEventKey:
		var key_event: InputEventKey = p_event as InputEventKey
		if key_event.pressed and not key_event.echo:
			var code: Key = key_event.keycode if key_event.keycode != KEY_NONE else key_event.physical_keycode
			if code == KEY_BACK:
				var vp: Viewport = get_viewport()
				if vp != null:
					vp.set_input_as_handled()
				handle_back_request()
		return

	if not is_playing_startup_intro():
		if p_event is InputEventScreenTouch:
			var st: InputEventScreenTouch = p_event as InputEventScreenTouch
			if st.pressed:
				_last_touch_preview_msec = Time.get_ticks_msec()
				spawn_touch_effect_preview(st.position)
		elif p_event is InputEventMouseButton:
			var mb: InputEventMouseButton = p_event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and mb.device != InputEvent.DEVICE_ID_EMULATION:
				var now_msec: int = Time.get_ticks_msec()
				if now_msec - _last_touch_preview_msec > 30:
					spawn_touch_effect_preview(mb.position)

	_touch_scroll_manager.handle_input(p_event, _find_touch_scroll_container_at, get_viewport())


func _configure_touch_scroll_container(p_scroll: ScrollContainer) -> void:
	_touch_scroll_manager.configure_scroll_container(p_scroll)


func _apply_scroll_children_mouse_filter(p_root: Node) -> void:
	_touch_scroll_manager.apply_scroll_children_mouse_filter(p_root)


func get_touch_scroll_containers() -> Array[ScrollContainer]:
	return _touch_scroll_manager.get_containers()


func _reset_touch_scroll_state() -> void:
	_touch_scroll_manager.reset_state()


func _find_touch_scroll_container_at(p_pos: Vector2) -> ScrollContainer:
	var blocked: bool = (
		_is_launching
		or _is_processing_song
		or is_playing_startup_intro()
		or _is_tab_transitioning
		or is_loading_overlay_visible()
		or is_exit_confirm_modal_open()
		or (_file_dialog != null and _file_dialog.visible)
	)
	return _touch_scroll_manager.find_container_at(
		p_pos,
		blocked,
		is_release_notes_modal_open(),
		_release_modal_scroll,
		is_song_modal_open(),
		_modal_scroll
	)


func _consume_suppressed_scroll_press() -> bool:
	return _touch_scroll_manager.consume_suppressed_press()


func _on_song_row_pressed(p_entry: Dictionary) -> void:
	if is_playing_startup_intro():
		return
	if _consume_suppressed_scroll_press():
		return
	open_song_setup_modal(p_entry)


func _unhandled_input(p_event: InputEvent) -> void:
	if p_event != null and p_event.is_action_pressed(&"ui_cancel"):
		var vp: Viewport = get_viewport()
		if vp != null:
			vp.set_input_as_handled()
		handle_back_request()


func _consume_back_debounce(p_now_msec: int = -1) -> bool:
	var now_msec: int = p_now_msec if p_now_msec >= 0 else Time.get_ticks_msec()
	if (now_msec - _last_back_msec) < BACK_DEBOUNCE_MSEC:
		return false
	_last_back_msec = now_msec
	return true


func handle_back_request(p_now_msec: int = -1) -> void:
	if _is_launching or _is_processing_song or is_playing_startup_intro() or is_showing_photosensitivity_warning():
		return
	if not _consume_back_debounce(p_now_msec):
		return
	if is_exit_confirm_modal_open():
		close_exit_confirm_modal()
		return
	if is_release_notes_modal_open():
		close_release_notes_modal()
		return
	if _file_dialog != null and _file_dialog.visible:
		_file_dialog.hide()
		return
	if is_song_modal_open():
		close_song_setup_modal()
		return
	open_exit_confirm_modal()


func _connect_viewport_resize() -> void:
	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.connect(_on_viewport_size_changed)
	var tree: SceneTree = get_tree()
	if tree != null and tree.root != null and tree.root != vp:
		if not tree.root.size_changed.is_connected(_on_viewport_size_changed):
			tree.root.size_changed.connect(_on_viewport_size_changed)


func _on_viewport_size_changed() -> void:
	sync_responsive_viewport_layout()


func _resolve_menu_viewport_size() -> Vector2:
	if size.x > 1.0 and size.y > 1.0:
		return size
	var vp_rect: Rect2 = get_viewport_rect()
	if vp_rect.size.x > 1.0 and vp_rect.size.y > 1.0:
		return vp_rect.size
	return Vector2(ScreenSafeAdapter.DEFAULT_VIEWPORT_WIDTH, ScreenSafeAdapter.DEFAULT_VIEWPORT_HEIGHT)


func _apply_full_bleed_control(p_ctrl: Control, p_explicit_size: Vector2) -> void:
	if p_ctrl == null:
		return
	if p_explicit_size.x > 1.0 and p_explicit_size.y > 1.0:
		p_ctrl.set_anchors_preset(Control.PRESET_TOP_LEFT)
		p_ctrl.position = Vector2.ZERO
		p_ctrl.size = p_explicit_size
	else:
		p_ctrl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func sync_responsive_viewport_layout(p_explicit_size: Vector2 = Vector2.ZERO) -> void:
	var has_explicit: bool = p_explicit_size.x > 1.0 and p_explicit_size.y > 1.0
	var vp_size: Vector2 = p_explicit_size
	if has_explicit:
		set_anchors_preset(Control.PRESET_TOP_LEFT)
		position = Vector2.ZERO
		size = vp_size
	else:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var vp_rect: Rect2 = get_viewport_rect()
		if vp_rect.size.x > 1.0 and vp_rect.size.y > 1.0:
			vp_size = vp_rect.size
		else:
			vp_size = Vector2(ScreenSafeAdapter.DEFAULT_VIEWPORT_WIDTH, ScreenSafeAdapter.DEFAULT_VIEWPORT_HEIGHT)

	var explicit_arg: Vector2 = vp_size if has_explicit else Vector2.ZERO
	if reactive_background != null:
		reactive_background.sync_full_viewport_bounds(explicit_arg)
	if reactive_particles_layer != null:
		reactive_particles_layer.sync_full_viewport_bounds(explicit_arg)
	_startup_overlay.sync_viewport_bounds(explicit_arg, vp_size)
	_apply_full_bleed_control(_transition_fade_rect, explicit_arg)
	_apply_full_bleed_control(_touch_preview_layer, explicit_arg)
	if screen_safe_adapter != null:
		screen_safe_adapter.recalculate_for_viewport_size(vp_size)


func apply_hud_safe_rect(p_hud_safe_rect: Rect2) -> void:
	_ensure_ui_nodes()
	var vp_size: Vector2 = _resolve_menu_viewport_size()

	var raw_safe_w: float = maxf(320.0, p_hud_safe_rect.size.x)
	var safe_h: float = maxf(480.0, p_hud_safe_rect.size.y)
	var is_landscape: bool = vp_size.x > vp_size.y
	var safe_w: float = raw_safe_w
	var container_x: float = p_hud_safe_rect.position.x
	if is_landscape:
		var landscape_max_w: float = minf(MENU_MAX_CONTENT_WIDTH_BASE_PX, vp_size.y * MENU_LANDSCAPE_MAX_WIDTH_RATIO)
		safe_w = clampf(minf(raw_safe_w, landscape_max_w), 320.0, raw_safe_w)
		container_x = p_hud_safe_rect.position.x + ((raw_safe_w - safe_w) * 0.5)

	_safe_container.position = Vector2(container_x, p_hud_safe_rect.position.y)
	_safe_container.size = Vector2(safe_w, safe_h)

	var ui_scale: float = clampf(safe_w / 900.0, 0.58, 1.0)
	var scaled_hero_font: int = maxi(48, int(round(float(TITLE_HERO_FONT_SIZE) * ui_scale)))
	var scaled_subtitle_font: int = maxi(20, int(round(float(TITLE_SUBTITLE_FONT_SIZE) * ui_scale)))
	var scaled_play_font: int = maxi(44, int(round(float(TITLE_PLAY_FONT_SIZE) * ui_scale)))
	var scaled_tab_font: int = maxi(20, int(round(float(TAB_FONT_SIZE) * ui_scale)))
	_hero_title_label.add_theme_font_size_override("font_size", scaled_hero_font)
	_hero_subtitle_label.add_theme_font_size_override("font_size", scaled_subtitle_font)
	_hero_play_button.add_theme_font_size_override("font_size", scaled_play_font)
	if _tab_songs_button != null:
		_tab_songs_button.add_theme_font_size_override("font_size", scaled_tab_font)
	if _tab_import_button != null:
		_tab_import_button.add_theme_font_size_override("font_size", scaled_tab_font)
	if _tab_settings_button != null:
		_tab_settings_button.add_theme_font_size_override("font_size", scaled_tab_font)

	_title_screen_container.position = Vector2.ZERO
	_title_screen_container.size = Vector2(safe_w, safe_h)

	var title_w: float = maxf(240.0, safe_w - 24.0)
	_hero_title_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_hero_title_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_hero_title_label.size = Vector2(title_w, 120.0)
	_hero_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var line_count: int = maxi(1, _hero_title_label.get_line_count())
	var line_h: float = float(maxi(scaled_hero_font, _hero_title_label.get_line_height()))
	var computed_title_h: float = (float(line_count) * line_h) + 20.0
	_hero_title_label.size = Vector2(title_w, computed_title_h)
	_hero_title_label.position = Vector2(12.0, safe_h * 0.22)
	_hero_title_label.pivot_offset = _hero_title_label.size * 0.5

	_hero_subtitle_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_hero_subtitle_label.size = Vector2(maxf(220.0, safe_w - 48.0), 56.0)
	_hero_subtitle_label.position = Vector2(
		24.0,
		_hero_title_label.position.y + _hero_title_label.size.y + 16.0
	)

	var hero_btn_w: float = minf(560.0 * ui_scale, safe_w - 48.0)
	var hero_btn_h: float = maxf(84.0, 128.0 * ui_scale)
	_hero_play_button.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_hero_play_button.size = Vector2(hero_btn_w, hero_btn_h)
	_hero_play_button.position = Vector2((safe_w - hero_btn_w) * 0.5, safe_h * 0.62)
	_hero_play_button.pivot_offset = _hero_play_button.size * 0.5

	var pad_x: float = 16.0
	var pad_y: float = 18.0
	_browser_screen_container.position = Vector2(pad_x, pad_y)
	_browser_screen_container.size = Vector2(
		maxf(280.0, safe_w - (pad_x * 2.0)),
		maxf(440.0, safe_h - (pad_y * 2.0))
	)

	# Full-bleed dimmed backdrops covering 100% of viewport with centered modals
	var full_offset: Vector2 = -_safe_container.position
	_song_modal_backdrop.position = full_offset
	_song_modal_backdrop.size = vp_size

	var modal_w: float = minf(900.0, safe_w - 24.0)
	var modal_h: float = minf(1140.0, safe_h - 48.0)
	_song_modal_panel.size = Vector2(modal_w, modal_h)
	_song_modal_panel.position = Vector2((vp_size.x - modal_w) * 0.5, (vp_size.y - modal_h) * 0.5)

	var modal_inner_w: float = maxf(240.0, modal_w - 52.0)
	var modal_inner_h: float = maxf(360.0, modal_h - 48.0)
	if _modal_scroll != null:
		_modal_scroll.position = Vector2(26.0, 24.0)
		_modal_scroll.size = Vector2(modal_inner_w, modal_inner_h)
		_modal_vbox.custom_minimum_size = Vector2(0.0, modal_inner_h)
	else:
		_modal_vbox.position = Vector2(26.0, 24.0)
		_modal_vbox.size = Vector2(modal_inner_w, modal_inner_h)

	if _exit_confirm_backdrop != null:
		_exit_confirm_backdrop.position = full_offset
		_exit_confirm_backdrop.size = vp_size

	_layout_release_bell_and_modal(safe_w, safe_h, vp_size, ui_scale, full_offset)
	_layout_exit_confirm_panel(safe_w, safe_h)
	_layout_loading_overlay(safe_w, safe_h)
	if not _is_tab_transitioning:
		_sync_all_tab_panel_geometries()
		call_deferred(&"_snap_tab_indicator_to_active")


func _layout_release_bell_and_modal(
	p_safe_w: float,
	p_safe_h: float,
	p_vp_size: Vector2,
	p_ui_scale: float,
	p_full_offset: Vector2
) -> void:
	var bell_sz: float = clampf(RELEASE_BELL_SIZE_PX * p_ui_scale, 56.0, RELEASE_BELL_SIZE_PX)
	var scaled_header_font: int = maxi(26, int(round(float(HEADER_TITLE_FONT_SIZE) * p_ui_scale)))
	if _browser_header_label != null:
		_browser_header_label.add_theme_font_size_override("font_size", scaled_header_font)
	if _browser_header_spacer != null:
		_browser_header_spacer.custom_minimum_size = Vector2(bell_sz, bell_sz)
	if _release_bell_button != null:
		_release_bell_button.custom_minimum_size = Vector2(bell_sz, bell_sz)
	if _title_release_bell_button != null:
		_title_release_bell_button.size = Vector2(bell_sz, bell_sz)
		_title_release_bell_button.position = Vector2(maxf(8.0, p_safe_w - bell_sz - 12.0), 18.0)
	_queue_redraw_release_bells()

	if _release_modal_backdrop != null:
		_release_modal_backdrop.position = p_full_offset
		_release_modal_backdrop.size = p_vp_size

	if _release_modal_panel != null:
		var modal_w: float = minf(900.0, p_safe_w - 24.0)
		var modal_h: float = minf(1180.0, p_safe_h - 48.0)
		_release_modal_panel.size = Vector2(modal_w, modal_h)
		_release_modal_panel.position = Vector2((p_vp_size.x - modal_w) * 0.5, (p_vp_size.y - modal_h) * 0.5)
		if _release_modal_root_vbox != null:
			var inner_w: float = maxf(240.0, modal_w - 52.0)
			var inner_h: float = maxf(320.0, modal_h - 48.0)
			_release_modal_root_vbox.position = Vector2(26.0, 24.0)
			_release_modal_root_vbox.size = Vector2(inner_w, inner_h)
			if _release_modal_vbox != null:
				_release_modal_vbox.custom_minimum_size = Vector2(maxf(200.0, inner_w - 8.0), 0.0)


func _layout_exit_confirm_panel(p_safe_w: float, p_safe_h: float) -> void:
	if _exit_confirm_panel == null:
		return
	var vp_size: Vector2 = _resolve_menu_viewport_size()
	var safe_w: float = maxf(320.0, p_safe_w)
	var safe_h: float = maxf(480.0, p_safe_h)
	var target_w: float = minf(860.0, safe_w - 48.0)
	var inner_w: float = maxf(200.0, target_w - 78.0)
	if _exit_confirm_title != null:
		_exit_confirm_title.autowrap_mode = TextServer.AUTOWRAP_OFF
		_exit_confirm_title.custom_minimum_size = Vector2(inner_w, 0.0)
		_exit_confirm_title.size = Vector2(inner_w, 56.0)
		_exit_confirm_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var lines: int = maxi(1, _exit_confirm_title.get_line_count())
		var line_h: float = float(maxi(42, _exit_confirm_title.get_line_height()))
		var title_h: float = (float(lines) * line_h) + 8.0
		_exit_confirm_title.custom_minimum_size = Vector2(inner_w, title_h)
		_exit_confirm_title.size = Vector2(inner_w, title_h)
	_exit_confirm_panel.custom_minimum_size = Vector2(target_w, 0.0)
	var min_size: Vector2 = _exit_confirm_panel.get_combined_minimum_size()
	var panel_w: float = minf(vp_size.x - 32.0, maxf(target_w, min_size.x))
	var panel_h: float = minf(safe_h - 64.0, maxf(min_size.y, 240.0))
	_exit_confirm_panel.size = Vector2(panel_w, panel_h)
	_exit_confirm_panel.position = Vector2((vp_size.x - panel_w) * 0.5, (vp_size.y - panel_h) * 0.5)


func show_title_screen() -> void:
	_ensure_ui_nodes()
	_reset_touch_scroll_state()
	_title_screen_container.visible = true
	_browser_screen_container.visible = false
	_song_modal_backdrop.visible = false
	if _release_modal_backdrop != null:
		_release_modal_backdrop.visible = false
	if _exit_confirm_backdrop != null:
		_exit_confirm_backdrop.visible = false


func show_browser_screen(p_tab: int = MenuTab.SONGS) -> void:
	_ensure_ui_nodes()
	_reset_touch_scroll_state()
	_cancel_tab_transition_immediately()
	_title_screen_container.visible = false
	_browser_screen_container.visible = true
	_song_modal_backdrop.visible = false
	if _release_modal_backdrop != null:
		_release_modal_backdrop.visible = false
	if _exit_confirm_backdrop != null:
		_exit_confirm_backdrop.visible = false
	select_tab(p_tab, false)


func select_tab(p_tab: int, p_animate: bool = true) -> void:
	if is_playing_startup_intro() or _is_processing_song or _is_launching:
		return
	if _is_tab_transitioning:
		return

	var target_tab: int = clampi(p_tab, MenuTab.SONGS, MenuTab.SETTINGS)
	var old_tab: int = _active_tab
	_reset_touch_scroll_state()

	var can_animate: bool = (
		p_animate
		and old_tab != target_tab
		and _browser_screen_container != null
		and _browser_screen_container.visible
		and _tab_content_viewport != null
		and is_inside_tree()
	)

	_active_tab = target_tab
	if _active_tab == MenuTab.SONGS:
		_reset_marquee_items(_songs_marquee_items)
	elif _active_tab == MenuTab.IMPORT:
		_reset_marquee_items(_imported_marquee_items)

	if not can_animate:
		_refresh_tab_visuals()
		_sync_all_tab_panel_geometries()
		call_deferred(&"_snap_tab_indicator_to_active")
		return

	_start_tab_transition(old_tab, target_tab)


func is_tab_transitioning() -> bool:
	return _is_tab_transitioning


func get_tab_indicator_bar() -> Panel:
	return _tab_indicator_bar


func get_tab_content_viewport() -> Control:
	return _tab_content_viewport


func _get_tab_container(p_tab: int) -> Control:
	match p_tab:
		MenuTab.SONGS:
			return _songs_tab_container
		MenuTab.IMPORT:
			return _import_tab_container
		MenuTab.SETTINGS:
			return _settings_tab_container
		_:
			return _songs_tab_container


func _get_tab_button(p_tab: int) -> Button:
	match p_tab:
		MenuTab.SONGS:
			return _tab_songs_button
		MenuTab.IMPORT:
			return _tab_import_button
		MenuTab.SETTINGS:
			return _tab_settings_button
		_:
			return _tab_songs_button


func _restore_tab_panel_geometry(p_panel: Control) -> void:
	if p_panel == null:
		return
	p_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	p_panel.position = Vector2.ZERO
	if _tab_content_viewport != null and _tab_content_viewport.size.x > 1.0 and _tab_content_viewport.size.y > 1.0:
		p_panel.size = _tab_content_viewport.size


func _sync_all_tab_panel_geometries() -> void:
	_restore_tab_panel_geometry(_songs_tab_container)
	_restore_tab_panel_geometry(_import_tab_container)
	_restore_tab_panel_geometry(_settings_tab_container)


func _snap_tab_indicator_to_active() -> void:
	if _tab_indicator_bar == null or _tabs_row == null:
		return
	var active_btn: Button = _get_tab_button(_active_tab)
	if active_btn == null:
		return
	var btn_w: float = active_btn.size.x
	var btn_x: float = active_btn.position.x
	if btn_w <= 1.0 and _tabs_bar_wrapper != null and _tabs_bar_wrapper.size.x > 1.0:
		var slot_w: float = (_tabs_bar_wrapper.size.x - 20.0) / 3.0
		btn_w = maxf(40.0, slot_w)
		btn_x = float(_active_tab) * (slot_w + 10.0)
	_tab_indicator_bar.position = Vector2(btn_x, 85.0)
	_tab_indicator_bar.size = Vector2(maxf(24.0, btn_w), TAB_INDICATOR_HEIGHT_PX)


func _cancel_tab_transition_immediately() -> void:
	if _tab_transition_tween != null:
		_tab_transition_tween.kill()
		_tab_transition_tween = null
	_is_tab_transitioning = false
	_tab_transition_outgoing = null
	_tab_transition_incoming = null
	_sync_all_tab_panel_geometries()


func _start_tab_transition(p_old_tab: int, p_new_tab: int) -> void:
	var outgoing: Control = _get_tab_container(p_old_tab)
	var incoming: Control = _get_tab_container(p_new_tab)
	if outgoing == null or incoming == null or outgoing == incoming:
		_refresh_tab_visuals()
		_sync_all_tab_panel_geometries()
		_snap_tab_indicator_to_active()
		return

	_is_tab_transitioning = true
	_tab_transition_outgoing = outgoing
	_tab_transition_incoming = incoming

	# Update tab button highlights immediately while indicator bar slides smoothly
	_set_option_highlight(_tab_songs_button, p_new_tab == MenuTab.SONGS)
	_set_option_highlight(_tab_import_button, p_new_tab == MenuTab.IMPORT)
	_set_option_highlight(_tab_settings_button, p_new_tab == MenuTab.SETTINGS)

	# Hide any non-participating tab (e.g. IMPORT when jumping SONGS <-> SETTINGS)
	var all_tabs: Array[Control] = [_songs_tab_container, _import_tab_container, _settings_tab_container]
	for i: int in range(all_tabs.size()):
		var tab_ctrl: Control = all_tabs[i]
		if tab_ctrl != null and tab_ctrl != outgoing and tab_ctrl != incoming:
			tab_ctrl.visible = false
			_restore_tab_panel_geometry(tab_ctrl)

	var vp_size: Vector2 = _tab_content_viewport.size
	var slide_w: float = maxf(240.0, vp_size.x)
	var direction: float = 1.0 if p_new_tab > p_old_tab else -1.0
	var overshoot_x: float = -direction * TAB_SLIDE_OVERSHOOT_PX

	_restore_tab_panel_geometry(outgoing)
	_restore_tab_panel_geometry(incoming)
	outgoing.visible = true
	incoming.visible = true
	outgoing.position.x = 0.0
	incoming.position.x = direction * slide_w

	# Ensure indicator bar starts from old tab button position
	var old_btn: Button = _get_tab_button(p_old_tab)
	var new_btn: Button = _get_tab_button(p_new_tab)
	if _tab_indicator_bar != null and old_btn != null and old_btn.size.x > 1.0:
		_tab_indicator_bar.position = Vector2(old_btn.position.x, 85.0)
		_tab_indicator_bar.size = Vector2(old_btn.size.x, TAB_INDICATOR_HEIGHT_PX)

	if _tab_transition_tween != null:
		_tab_transition_tween.kill()
		_tab_transition_tween = null

	_tab_transition_tween = create_tween()
	_tab_transition_tween.set_parallel(true)

	# Phase A (170ms): Horizontal directional slide + subtle overshoot (10px)
	_tab_transition_tween.tween_property(
		outgoing,
		"position:x",
		-direction * slide_w,
		TAB_SLIDE_MAIN_DURATION_SEC
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	_tab_transition_tween.tween_property(
		incoming,
		"position:x",
		overshoot_x,
		TAB_SLIDE_MAIN_DURATION_SEC
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	# Sliding neon indicator bar across total 220ms
	if _tab_indicator_bar != null and new_btn != null:
		var target_x: float = new_btn.position.x
		var target_w: float = new_btn.size.x
		if target_w <= 1.0 and _tabs_bar_wrapper != null and _tabs_bar_wrapper.size.x > 1.0:
			var slot_w: float = (_tabs_bar_wrapper.size.x - 20.0) / 3.0
			target_w = maxf(40.0, slot_w)
			target_x = float(p_new_tab) * (slot_w + 10.0)
		var total_dur: float = TAB_SLIDE_MAIN_DURATION_SEC + TAB_SLIDE_SETTLE_DURATION_SEC
		_tab_transition_tween.tween_property(
			_tab_indicator_bar,
			"position:x",
			target_x,
			total_dur
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_tab_transition_tween.tween_property(
			_tab_indicator_bar,
			"size:x",
			maxf(24.0, target_w),
			total_dur
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	# Phase B (50ms): Quick settle from overshoot back to exact x == 0.0
	_tab_transition_tween.tween_property(
		incoming,
		"position:x",
		0.0,
		TAB_SLIDE_SETTLE_DURATION_SEC
	).set_delay(TAB_SLIDE_MAIN_DURATION_SEC).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	_tab_transition_tween.chain().tween_callback(_finish_tab_transition)


func _finish_tab_transition() -> void:
	var outgoing: Control = _tab_transition_outgoing
	var incoming: Control = _tab_transition_incoming
	_tab_transition_tween = null
	_tab_transition_outgoing = null
	_tab_transition_incoming = null
	_is_tab_transitioning = false

	if outgoing != null and outgoing != incoming:
		outgoing.visible = false
		_restore_tab_panel_geometry(outgoing)

	_refresh_tab_visuals()
	_sync_all_tab_panel_geometries()
	_snap_tab_indicator_to_active()


func _on_tab_viewport_resized() -> void:
	if not _is_tab_transitioning:
		_sync_all_tab_panel_geometries()
		_snap_tab_indicator_to_active()


func get_active_tab() -> int:
	return _active_tab


func is_title_screen_visible() -> bool:
	return _title_screen_container != null and _title_screen_container.visible


func is_browser_screen_visible() -> bool:
	return _browser_screen_container != null and _browser_screen_container.visible


func is_song_modal_open() -> bool:
	return _song_modal_backdrop != null and _song_modal_backdrop.visible


func is_exit_confirm_modal_open() -> bool:
	return _exit_confirm_backdrop != null and _exit_confirm_backdrop.visible


func open_exit_confirm_modal() -> void:
	_ensure_ui_nodes()
	if _is_launching or _is_processing_song:
		return
	if _exit_confirm_backdrop != null:
		_exit_confirm_backdrop.visible = true
		if _safe_container != null:
			_layout_exit_confirm_panel(_safe_container.size.x, _safe_container.size.y)


func close_exit_confirm_modal() -> void:
	if _exit_confirm_backdrop != null:
		_exit_confirm_backdrop.visible = false


func open_song_setup_modal(p_entry: Dictionary) -> void:
	_ensure_ui_nodes()
	_reset_touch_scroll_state()
	if p_entry.is_empty():
		return
	_selected_entry = p_entry.duplicate()
	var is_demo: bool = _selected_entry.get("is_demo", false) as bool
	var title_resolved: bool = _selected_entry.get("title_resolved", false) as bool
	var audio_path: String = str(_selected_entry.get("audio_path", ""))
	var raw_title: String = str(_selected_entry.get("title", "")).strip_edges()
	var display_title: String = raw_title
	if is_demo or (title_resolved and not raw_title.is_empty()):
		display_title = raw_title if not raw_title.is_empty() else "Pista"
	elif not raw_title.is_empty():
		display_title = _format_song_display_title(raw_title)
	elif not audio_path.is_empty():
		display_title = _format_song_display_title(audio_path)
	else:
		display_title = "Pista"
	_selected_entry["title"] = display_title
	_modal_song_title_label.text = display_title
	_refresh_modal_record_label()
	_refresh_modal_option_styles()
	if _status_label != null:
		_status_label.text = ""
	if _play_button != null and not _is_launching:
		_play_button.disabled = false
	_song_modal_backdrop.visible = true


func close_song_setup_modal() -> void:
	if _is_launching or _is_processing_song:
		return
	_reset_touch_scroll_state()
	if _song_modal_backdrop != null:
		_song_modal_backdrop.visible = false


func select_difficulty(p_difficulty: int) -> void:
	_selected_difficulty = clampi(
		p_difficulty,
		AutoChartGenerator.Difficulty.EASY,
		AutoChartGenerator.Difficulty.HARD
	)
	_refresh_modal_option_styles()
	_refresh_modal_record_label()


func select_note_type_mode(p_mode: int) -> void:
	_selected_note_type_mode = clampi(
		p_mode,
		AutoChartGenerator.NoteTypeMode.TAP_AND_HOLD,
		AutoChartGenerator.NoteTypeMode.HOLD_AND_DOUBLE_TAP
	)
	_refresh_modal_option_styles()
	_refresh_modal_record_label()


func select_speed_multiplier(p_multiplier: int) -> void:
	_selected_speed_multiplier = clampi(
		p_multiplier,
		LaneField.MIN_SPEED_MULTIPLIER,
		LaneField.MAX_SPEED_MULTIPLIER
	)
	_refresh_modal_option_styles()


func select_track_by_index(p_index: int) -> void:
	if _song_entries.is_empty():
		return
	var clamped: int = clampi(p_index, 0, _song_entries.size() - 1)
	open_song_setup_modal(_song_entries[clamped])


func _sync_catalog_store_paths() -> void:
	_catalog_store.recent_tracks_path = _recent_tracks_path
	_catalog_store.imported_songs_dir = _imported_songs_dir
	_catalog_store.storage_settings_path = storage_settings_path


func run_storage_migration_if_needed() -> Dictionary:
	_sync_catalog_store_paths()
	return _catalog_store.run_storage_migration_if_needed()


func _get_active_supported_audio_extensions() -> PackedStringArray:
	return SongCatalogStore.get_active_supported_audio_extensions()


func _build_audio_file_dialog_filters() -> PackedStringArray:
	return SongCatalogStore.build_audio_file_dialog_filters()


func import_external_track_to_storage(p_source_path: String) -> Dictionary:
	_sync_catalog_store_paths()
	return _catalog_store.import_external_track(p_source_path)


func register_external_track(p_audio_path: String, p_open_modal: bool = true) -> void:
	var cleaned: String = p_audio_path.strip_edges()
	if cleaned.is_empty():
		return

	var import_result: Dictionary = import_external_track_to_storage(cleaned)
	var import_ok: bool = import_result.get("ok", false) as bool
	if not import_ok:
		var err_msg: String = str(import_result.get("error", "No se pudo importar la canción."))
		_set_import_status(err_msg, true)
		return

	var persisted_path: String = str(import_result.get("audio_path", ""))
	var display_title: String = str(import_result.get("title", "Pista"))
	var song_key: String = str(import_result.get("song_key", ChartCacheRepository.normalize_song_key(persisted_path)))

	_set_import_status("")
	_save_recent_track(persisted_path, display_title, song_key)
	_reload_all_track_lists()

	var count: int = _imported_entries.size()
	for i: int in range(count):
		var entry: Dictionary = _imported_entries[i]
		if str(entry.get("song_key", "")) == song_key:
			_selected_entry = entry.duplicate()
			if p_open_modal:
				show_browser_screen(MenuTab.IMPORT)
				open_song_setup_modal(entry)
			return


func get_track_entries() -> Array[Dictionary]:
	var combined: Array[Dictionary] = []
	combined.append_array(_song_entries)
	combined.append_array(_imported_entries)
	return combined


func get_song_entries() -> Array[Dictionary]:
	return _song_entries


func get_imported_entries() -> Array[Dictionary]:
	return _imported_entries


func get_selected_track() -> Dictionary:
	if not _selected_entry.is_empty():
		return _selected_entry
	if not _song_entries.is_empty():
		return _song_entries[0]
	return {}


func get_selected_difficulty() -> int:
	return _selected_difficulty


func get_selected_note_type_mode() -> int:
	return _selected_note_type_mode


func get_selected_speed_multiplier() -> int:
	return _selected_speed_multiplier


func is_play_button_disabled() -> bool:
	return _play_button != null and _play_button.disabled


func is_processing_song() -> bool:
	return _is_processing_song


func is_playing_startup_intro() -> bool:
	return _startup_overlay.is_playing_startup_intro()


func get_intro_wave_progress() -> float:
	return _startup_overlay.get_intro_wave_progress()


func is_loading_overlay_visible() -> bool:
	return _loading_overlay != null and _loading_overlay.visible


func get_loading_title_text() -> String:
	return _loading_title_label.text if _loading_title_label != null else ""


func get_loading_progress() -> float:
	return _loading_target_progress


func get_loading_anim_phase() -> float:
	return _loading_anim_phase


func get_active_processing_job_id() -> int:
	return _active_processing_job_id


func get_transition_fade_rect() -> ColorRect:
	return _transition_fade_rect


func get_status_text() -> String:
	return _status_label.text if _status_label != null else ""


func get_safe_container_rect() -> Rect2:
	if _safe_container == null:
		return Rect2()
	return Rect2(_safe_container.position, _safe_container.size)


func set_chart_cache_repository(p_repo: ChartCacheRepository) -> void:
	if p_repo != null:
		_chart_cache_repo = p_repo
		_rebuild_songs_list_ui()
		_rebuild_imported_list_ui()
		_refresh_modal_record_label()


func is_option_button_highlighted(p_button: Button) -> bool:
	if p_button == null or _style_option_active == null:
		return false
	return p_button.get_theme_stylebox("normal") == _style_option_active


func get_font_registry() -> UiFontRegistry:
	return _font_registry


func get_role_control_fonts() -> Dictionary:
	var first_rank_font: Font = null
	if _songs_list_vbox != null and _songs_list_vbox.get_child_count() > 0:
		var first_row: Node = _songs_list_vbox.get_child(0)
		var rank_lbl: Label = first_row.find_child("RowRankBadge", true, false) as Label
		if rank_lbl != null:
			first_rank_font = rank_lbl.get_theme_font("font")

	return {
		"title": _hero_title_label.get_theme_font("font") if _hero_title_label != null else null,
		"header_title": _browser_header_label.get_theme_font("font") if _browser_header_label != null else null,
		"hero_play": _hero_play_button.get_theme_font("font") if _hero_play_button != null else null,
		"tab": _tab_songs_button.get_theme_font("font") if _tab_songs_button != null else null,
		"rank_badge": first_rank_font,
	}


func get_first_song_marquee_state() -> Dictionary:
	return get_song_marquee_state(0)


func get_song_marquee_state(p_index: int) -> Dictionary:
	if p_index < 0 or p_index >= _songs_marquee_items.size():
		return {}
	var item: Dictionary = _songs_marquee_items[p_index]
	var clip: Control = item.get("clip", null) as Control
	var label: Label = item.get("label", null) as Label
	return {
		"clip_contents": clip.clip_contents if clip != null else false,
		"child_count": clip.get_child_count() if clip != null else 0,
		"offset": float(item.get("offset", 0.0)),
		"pause_remaining": float(item.get("pause_remaining", 0.0)),
		"label_x": label.position.x if label != null else 0.0,
		"text_width": float(item.get("text_width", 0.0)),
		"clip_width": clip.size.x if clip != null else 0.0,
		"clip_left_inset": clip.global_position.x - (clip.get_parent().get_parent().get_parent() as Control).global_position.x if clip != null and clip.get_parent() != null and clip.get_parent().get_parent() != null and clip.get_parent().get_parent().get_parent() is Control else 0.0,
	}


func get_modal_option_buttons() -> Dictionary:
	return {
		"diff_easy": _diff_easy_button,
		"diff_normal": _diff_normal_button,
		"diff_hard": _diff_hard_button,
		"mode_tap_hold": _mode_tap_hold_button,
		"mode_tap_only": _mode_tap_only_button,
		"mode_double_tap": _mode_double_tap_button,
		"mode_hold_double_tap": _mode_hold_double_tap_button,
		"speed_1x": _speed_1x_button,
		"speed_2x": _speed_2x_button,
		"speed_3x": _speed_3x_button,
		"speed_4x": _speed_4x_button,
	}


func _build_launch_payload(
	p_is_demo: bool,
	p_audio_path: String,
	p_title: String,
	p_preloaded_chart: ChartData = null,
	p_preloaded_stream: AudioStream = null,
	p_from_cache: bool = false
) -> Dictionary:
	return {
		"is_demo": p_is_demo,
		"audio_path": p_audio_path,
		"title": p_title,
		"difficulty": _selected_difficulty,
		"note_type_mode": _selected_note_type_mode,
		"speed_multiplier": _selected_speed_multiplier,
		"preloaded_chart": p_preloaded_chart,
		"preloaded_stream": p_preloaded_stream,
		"from_cache": p_from_cache,
	}


func prepare_session_launch_payload() -> Dictionary:
	var selected: Dictionary = get_selected_track()
	var is_demo: bool = selected.get("is_demo", true) as bool
	var audio_path: String = str(selected.get("audio_path", ""))
	var title: String = str(selected.get("title", "FeelYourBeats Demo 128 BPM"))

	var payload: Dictionary = _build_launch_payload(is_demo, audio_path, title)

	if is_demo or audio_path.is_empty() or audio_analyzer == null:
		return payload

	if not audio_path.begins_with("res://") and not FileAccess.file_exists(audio_path):
		payload["error"] = "No se encontró el archivo original de la canción (puede haberse movido o eliminado)."
		return payload

	var stream: AudioStream = audio_analyzer.load_audio_stream(audio_path)
	if stream == null:
		payload["error"] = "No se pudo cargar el archivo de audio."
		return payload

	var cache_key: String = _chart_cache_repo.build_cache_key(
		audio_path,
		_selected_difficulty,
		_selected_note_type_mode
	)
	var cached_chart: ChartData = _chart_cache_repo.load_cached_chart(cache_key)
	if cached_chart != null:
		if not title.is_empty():
			cached_chart.title = title
		payload["preloaded_chart"] = cached_chart
		payload["preloaded_stream"] = stream
		payload["from_cache"] = true
		return payload

	var analysis: Dictionary = audio_analyzer.analyze_audio_stream(stream)
	var duration_sec: float = analysis.get("duration_sec", 0.0) as float
	if duration_sec <= 0.0:
		payload["error"] = "El audio no contiene muestras válidas."
		return payload

	var generator: AutoChartGenerator = AutoChartGenerator.new()
	var chart: ChartData = generator.generate_from_analysis(
		audio_path.get_file().get_basename(),
		title,
		audio_path,
		analysis,
		_selected_difficulty,
		_selected_note_type_mode
	)
	var validation: Dictionary = chart.validate()
	if not (validation.get("valid", false) as bool):
		payload["error"] = "No se pudo generar un chart válido."
		return payload

	_chart_cache_repo.save_cached_chart(cache_key, chart)
	payload["preloaded_chart"] = chart
	payload["preloaded_stream"] = stream
	payload["from_cache"] = false
	return payload


func _on_hero_play_pressed() -> void:
	if is_playing_startup_intro():
		return
	show_browser_screen(MenuTab.SONGS)


func is_showing_photosensitivity_warning() -> bool:
	return _startup_overlay.is_showing_photosensitivity_warning()


func get_photosensitivity_elapsed_sec() -> float:
	return _startup_overlay.get_photosensitivity_elapsed_sec()


func get_photosensitivity_overlay() -> Control:
	return _startup_overlay.get_photosensitivity_overlay()


func can_continue_from_photosensitivity_warning() -> bool:
	return _startup_overlay.can_continue_from_photosensitivity_warning()


func request_continue_from_photosensitivity_warning() -> bool:
	return _startup_overlay.request_continue_from_photosensitivity_warning()


func _play_menu_click_sfx() -> void:
	var global_sfx: UiSfxPlayer = get_node_or_null("/root/GlobalUiSfx") as UiSfxPlayer
	if global_sfx != null:
		global_sfx.play_button_click()
	elif ui_sfx_player != null:
		ui_sfx_player.play_button_click()


func _get_startup_intro_targets() -> Dictionary:
	var on_title_screen: bool = _title_screen_container != null and _title_screen_container.visible
	return {
		"title": _hero_title_label if on_title_screen else _browser_header_label,
		"primary": _hero_play_button if on_title_screen else _tabs_row,
		"secondary": _hero_subtitle_label if on_title_screen else _content_sheet_panel,
	}


func _on_startup_intro_finished() -> void:
	var revealed_nodes: Array[Control] = [
		_hero_title_label,
		_hero_subtitle_label,
		_hero_play_button,
		_browser_header_label,
		_tabs_row,
		_content_sheet_panel,
	]
	for i: int in range(revealed_nodes.size()):
		var node_ctrl: Control = revealed_nodes[i]
		if node_ctrl != null:
			node_ctrl.modulate = Color(1.0, 1.0, 1.0, 1.0)
			node_ctrl.scale = Vector2.ONE

	if _safe_container != null:
		apply_hud_safe_rect(Rect2(_safe_container.position, _safe_container.size))


func get_last_launch_sequence() -> Array[String]:
	return _last_launch_sequence


func _on_play_button_pressed() -> void:
	if _is_launching or _is_processing_song or is_playing_startup_intro():
		return
	_is_launching = true
	_is_processing_song = true
	_active_processing_job_id += 1
	var job_id: int = _active_processing_job_id
	_last_launch_sequence.clear()
	_last_launch_sequence.append("processing_started")

	if _play_button != null:
		_play_button.disabled = true
	if _modal_close_button != null:
		_modal_close_button.disabled = true
	if _transition_fade_rect != null:
		_transition_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_transition_fade_rect.modulate = Color(1.0, 1.0, 1.0, 0.0)

	# Keep menu BGM and live spectrum monitoring active while processing the song
	_sync_live_audio_monitoring()

	var selected: Dictionary = get_selected_track()
	var is_demo: bool = selected.get("is_demo", true) as bool
	var audio_path: String = str(selected.get("audio_path", ""))
	var title: String = str(selected.get("title", "FeelYourBeats Demo 128 BPM"))
	var cache_key: String = ""
	var has_cache: bool = false
	if not is_demo and not audio_path.is_empty():
		cache_key = _chart_cache_repo.build_cache_key(
			audio_path,
			_selected_difficulty,
			_selected_note_type_mode
		)
		has_cache = _chart_cache_repo.has_cached_file(cache_key)

	var loading_title: String = "CARGANDO..." if (is_demo or has_cache) else "PROCESANDO CANCIÓN..."
	var initial_stage: String = "Cargando pista en caché..." if has_cache else ("Preparando demo..." if is_demo else "Leyendo archivo de audio...")
	_show_loading_overlay(loading_title, initial_stage, -1.0 if (is_demo or has_cache) else 0.05)

	if _status_label != null:
		_status_label.text = ""

	var tree: SceneTree = get_tree()
	if tree != null:
		await tree.process_frame
	if job_id != _active_processing_job_id or not is_inside_tree():
		return

	if is_demo or audio_path.is_empty() or audio_analyzer == null:
		var demo_payload: Dictionary = _build_launch_payload(true, "", title)
		_on_song_processing_completed(job_id, demo_payload)
		return

	var cached_chart: ChartData = _chart_cache_repo.load_cached_chart(cache_key) if has_cache else null
	if cached_chart != null and audio_path.begins_with("res://"):
		var cached_stream: AudioStream = audio_analyzer.load_audio_stream(audio_path)
		if cached_stream != null:
			if not title.is_empty():
				cached_chart.title = title
			var cached_payload: Dictionary = _build_launch_payload(
				false,
				audio_path,
				title,
				cached_chart,
				cached_stream,
				true
			)
			cached_payload["cache_key"] = cache_key
			_on_song_processing_progress(job_id, 1.0, "Pista lista")
			_on_song_processing_completed(job_id, cached_payload)
			return

	# Resolve res:// bundled AudioStream on main thread (fast ResourceLoader); external files decode on worker thread (even when chart is cached!)
	var res_stream: AudioStream = null
	if audio_path.begins_with("res://") and ResourceLoader.exists(audio_path):
		res_stream = audio_analyzer.load_audio_stream(audio_path)

	var mix_rate: float = maxf(8000.0, AudioServer.get_mix_rate())
	var job_cfg: Dictionary = {
		"job_id": job_id,
		"audio_path": audio_path,
		"title": title,
		"difficulty": _selected_difficulty,
		"note_type_mode": _selected_note_type_mode,
		"speed_multiplier": _selected_speed_multiplier,
		"cache_key": cache_key,
		"mix_rate": mix_rate,
		"bass_max_hz": audio_analyzer.bass_max_hz,
		"mid_max_hz": audio_analyzer.mid_max_hz,
		"preloaded_stream": res_stream,
		"preloaded_chart": cached_chart,
	}
	_active_worker_task_id = WorkerThreadPool.add_task(
		_run_song_processing_worker.bind(job_cfg),
		true,
		"FyB_SongProcessing"
	)


func _run_song_processing_worker(p_job: Dictionary) -> void:
	# Pure data & resource processing only: NEVER touch SceneTree or Control nodes directly here
	var job_id: int = int(p_job.get("job_id", 0))
	var audio_path: String = str(p_job.get("audio_path", ""))
	var title: String = str(p_job.get("title", "Pista"))
	var difficulty: int = int(p_job.get("difficulty", AutoChartGenerator.Difficulty.NORMAL))
	var note_type_mode: int = int(p_job.get("note_type_mode", AutoChartGenerator.NoteTypeMode.TAP_AND_HOLD))
	var speed_multiplier: int = int(p_job.get("speed_multiplier", LaneField.MIN_SPEED_MULTIPLIER))
	var cache_key: String = str(p_job.get("cache_key", ""))
	var mix_rate: float = float(p_job.get("mix_rate", 44100.0))
	var bass_max_hz: float = float(p_job.get("bass_max_hz", 200.0))
	var mid_max_hz: float = float(p_job.get("mid_max_hz", 2200.0))
	var preloaded_chart: ChartData = p_job.get("preloaded_chart", null) as ChartData

	call_deferred(&"_on_song_processing_progress", job_id, 0.10, "Leyendo archivo de audio...")

	var stream: AudioStream = p_job.get("preloaded_stream", null) as AudioStream
	if stream == null:
		if not audio_path.begins_with("res://") and not FileAccess.file_exists(audio_path):
			call_deferred(
				&"_on_song_processing_completed",
				job_id,
				{"error": "No se encontró el archivo original de la canción (puede haberse movido o eliminado)."}
			)
			return
		stream = AudioAnalyzer.load_external_audio_stream_data(audio_path)
	if stream == null:
		var native_err: String = AndroidAudioDecoder.get_last_decode_error()
		var err_text: String = "No se pudo leer o decodificar el archivo de audio."
		if not native_err.is_empty():
			err_text = "Error al decodificar audio (%s)." % native_err
		call_deferred(
			&"_on_song_processing_completed",
			job_id,
			{"error": err_text}
		)
		return

	if preloaded_chart != null:
		if not title.is_empty():
			preloaded_chart.title = title
		var cached_worker_payload: Dictionary = {
			"is_demo": false,
			"audio_path": audio_path,
			"title": title,
			"difficulty": difficulty,
			"note_type_mode": note_type_mode,
			"speed_multiplier": speed_multiplier,
			"preloaded_chart": preloaded_chart,
			"preloaded_stream": stream,
			"from_cache": true,
			"cache_key": cache_key,
		}
		call_deferred(&"_on_song_processing_progress", job_id, 1.0, "Pista lista")
		call_deferred(&"_on_song_processing_completed", job_id, cached_worker_payload)
		return

	call_deferred(&"_on_song_processing_progress", job_id, 0.15, "Analizando espectro y ritmo...")

	var progress_cb: Callable = func(p_pct: float) -> void:
		var mapped: float = lerpf(0.15, 0.82, clampf(p_pct, 0.0, 1.0))
		call_deferred(&"_on_song_processing_progress", job_id, mapped, "Analizando espectro y ritmo...")

	var analysis: Dictionary = AudioAnalyzer.analyze_audio_stream_data(
		stream,
		mix_rate,
		bass_max_hz,
		mid_max_hz,
		AudioAnalyzer.DEFAULT_HOP_SEC,
		progress_cb
	)
	var duration_sec: float = analysis.get("duration_sec", 0.0) as float
	if duration_sec <= 0.0:
		call_deferred(
			&"_on_song_processing_completed",
			job_id,
			{"error": "El audio no contiene muestras válidas."}
		)
		return

	call_deferred(&"_on_song_processing_progress", job_id, 0.86, "Generando mapa de notas...")

	var generator: AutoChartGenerator = AutoChartGenerator.new()
	var chart: ChartData = generator.generate_from_analysis(
		audio_path.get_file().get_basename(),
		title,
		audio_path,
		analysis,
		difficulty,
		note_type_mode
	)
	AudioAnalyzer.release_analysis_buffers(analysis)
	var validation: Dictionary = chart.validate()
	if not (validation.get("valid", false) as bool):
		call_deferred(
			&"_on_song_processing_completed",
			job_id,
			{"error": "No se pudo generar un chart válido para esta pista."}
		)
		return

	call_deferred(&"_on_song_processing_progress", job_id, 0.98, "Preparando partida...")

	var payload: Dictionary = {
		"is_demo": false,
		"audio_path": audio_path,
		"title": title,
		"difficulty": difficulty,
		"note_type_mode": note_type_mode,
		"speed_multiplier": speed_multiplier,
		"preloaded_chart": chart,
		"preloaded_stream": stream,
		"from_cache": false,
		"cache_key": cache_key,
	}
	call_deferred(&"_on_song_processing_completed", job_id, payload)


func _on_song_processing_progress(p_job_id: int, p_progress: float, p_stage_text: String) -> void:
	if p_job_id != _active_processing_job_id or not _is_processing_song:
		return
	_loading_target_progress = clampf(p_progress, 0.0, 1.0)
	if _loading_stage_label != null and not p_stage_text.is_empty():
		_loading_stage_label.text = p_stage_text


func _on_song_processing_completed(p_job_id: int, p_payload: Dictionary) -> void:
	if _active_worker_task_id != -1:
		WorkerThreadPool.wait_for_task_completion(_active_worker_task_id)
		_active_worker_task_id = -1

	if p_job_id != _active_processing_job_id:
		return

	if p_payload.has("error"):
		_abort_song_launch_with_error(str(p_payload["error"]))
		return

	var from_cache: bool = p_payload.get("from_cache", false) as bool
	var cache_key: String = str(p_payload.get("cache_key", ""))
	var chart: ChartData = p_payload.get("preloaded_chart", null) as ChartData
	if not from_cache and chart != null and not cache_key.is_empty():
		_chart_cache_repo.save_cached_chart(cache_key, chart)

	GameSession.set_pending_session(p_payload)
	_finish_song_launch_transition()


func _abort_song_launch_with_error(p_error_message: String) -> void:
	_is_processing_song = false
	_is_launching = false
	_hide_loading_overlay()

	if _transition_fade_rect != null:
		_transition_fade_rect.modulate = Color(1.0, 1.0, 1.0, 0.0)
		_transition_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _status_label != null:
		_status_label.text = p_error_message
	if _play_button != null:
		_play_button.disabled = false
	if _modal_close_button != null:
		_modal_close_button.disabled = false

	if menu_bgm_player != null and menu_bgm_player.is_bgm_enabled and not menu_bgm_player.is_playing():
		menu_bgm_player.resume_bgm()
	_sync_live_audio_monitoring()


func _finish_song_launch_transition() -> void:
	_is_processing_song = false
	_hide_loading_overlay()
	_last_launch_sequence.append("analysis_done")

	if _status_label != null:
		_status_label.text = "INICIANDO..."
	if _transition_fade_rect != null:
		_transition_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
		_transition_fade_rect.modulate = Color(1.0, 1.0, 1.0, 0.0)

	# Step 1: Smooth brief BGM fade-out & stop just before cassette SFX
	_last_launch_sequence.append("bgm_fade_started")
	if menu_bgm_player != null:
		await menu_bgm_player.fade_out_and_stop(BGM_FADEOUT_DURATION_SEC)
	if audio_analyzer != null:
		audio_analyzer.set_live_monitoring(false)
	if reactive_background != null:
		reactive_background.set_menu_bgm_active(false)
	_last_launch_sequence.append("bgm_stopped")

	if not is_inside_tree():
		return

	# Step 2: Cassette SFX + 2.5s visual fade-to-black simultaneously
	var transition_start_usec: int = Time.get_ticks_usec()
	if ui_sfx_player != null:
		ui_sfx_player.play_cassette_insert()
	_last_launch_sequence.append("cassette_started")

	if _transition_tween != null:
		_transition_tween.kill()
		_transition_tween = null

	if _transition_fade_rect != null:
		_transition_tween = create_tween()
		_transition_tween.tween_property(
			_transition_fade_rect,
			"modulate:a",
			1.0,
			TRANSITION_FADE_DURATION_SEC
		).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_last_launch_sequence.append("fade_started")

	if _transition_tween != null and _transition_tween.is_running():
		await _transition_tween.finished
	_transition_tween = null
	if not is_inside_tree():
		return

	var tree: SceneTree = get_tree()
	if tree != null:
		var elapsed_sec: float = float(Time.get_ticks_usec() - transition_start_usec) * USEC_TO_SEC
		var remaining_sec: float = TRANSITION_FADE_DURATION_SEC - elapsed_sec
		if remaining_sec > 0.005:
			await tree.create_timer(remaining_sec).timeout
	if not is_inside_tree():
		return

	if _transition_fade_rect != null:
		_transition_fade_rect.modulate = Color(1.0, 1.0, 1.0, 1.0)

	if allow_scene_change and tree != null:
		if not ResourceLoader.exists(GAME_SESSION_SCENE_PATH):
			_abort_song_launch_with_error("No se encontró la escena de partida.")
			return
		var change_err: Error = tree.change_scene_to_file(GAME_SESSION_SCENE_PATH)
		if change_err != OK:
			_abort_song_launch_with_error("No se pudo iniciar la escena de partida.")


func _show_loading_overlay(
	p_title: String,
	p_stage: String,
	p_initial_progress: float = -1.0
) -> void:
	_ensure_ui_nodes()
	_reset_touch_scroll_state()
	_loading_anim_phase = 0.0
	_loading_indeterminate_phase = 0.0
	_loading_target_progress = p_initial_progress
	_loading_display_progress = maxf(0.0, p_initial_progress)
	_last_displayed_loading_pct = -1
	if _loading_title_label != null:
		_loading_title_label.text = p_title
	if _loading_stage_label != null:
		_loading_stage_label.text = p_stage
	if _loading_overlay != null:
		_loading_overlay.visible = true
		if _safe_container != null:
			_layout_loading_overlay(_safe_container.size.x, _safe_container.size.y)
		_update_loading_progress_bar_visual()
	elif _loading_percent_label != null:
		_loading_percent_label.text = "%d%%" % int(round(_loading_display_progress * 100.0)) if p_initial_progress >= 0.0 else "..."


func _hide_loading_overlay() -> void:
	if _loading_overlay != null:
		_loading_overlay.visible = false


func _step_loading_overlay_animation(p_dt: float) -> void:
	_loading_anim_phase += p_dt * 4.8
	_loading_indeterminate_phase += p_dt * 1.45
	if _loading_target_progress >= 0.0:
		_loading_display_progress = lerpf(
			_loading_display_progress,
			_loading_target_progress,
			clampf(p_dt * 10.0, 0.0, 1.0)
		)
	if _loading_spinner != null:
		_loading_spinner.queue_redraw()
	_update_loading_progress_bar_visual()


func _update_loading_progress_bar_visual() -> void:
	if _loading_progress_track == null or _loading_progress_fill == null:
		return
	var track_w: float = maxf(1.0, _loading_progress_track.size.x)
	var track_h: float = maxf(8.0, _loading_progress_track.size.y)
	if _loading_target_progress >= 0.0:
		var pct: float = clampf(_loading_display_progress, 0.02, 1.0)
		_loading_progress_fill.position = Vector2.ZERO
		_loading_progress_fill.size = Vector2(track_w * pct, track_h)
		if _loading_percent_label != null:
			var pct_int: int = int(round(clampf(_loading_target_progress, 0.0, 1.0) * 100.0))
			if pct_int != _last_displayed_loading_pct:
				_last_displayed_loading_pct = pct_int
				_loading_percent_label.text = "%d%%" % pct_int
	else:
		var bar_w: float = track_w * 0.34
		var travel: float = maxf(0.0, track_w - bar_w)
		var wave: float = (sin(_loading_indeterminate_phase * PI) * 0.5) + 0.5
		_loading_progress_fill.position = Vector2(travel * wave, 0.0)
		_loading_progress_fill.size = Vector2(bar_w, track_h)
		if _loading_percent_label != null and _last_displayed_loading_pct != -2:
			_last_displayed_loading_pct = -2
			_loading_percent_label.text = "..."


func _draw_loading_spinner() -> void:
	if _loading_spinner == null:
		return
	var center: Vector2 = _loading_spinner.size * 0.5
	var radius: float = maxf(18.0, minf(center.x, center.y) - 8.0)

	# Subtle background ring
	_loading_spinner.draw_arc(
		center,
		radius,
		0.0,
		TAU,
		40,
		Color(0.22, 0.38, 0.54, 0.35),
		6.0,
		true
	)
	# Outer glowing cyan arc
	var start_a: float = _loading_anim_phase
	_loading_spinner.draw_arc(
		center,
		radius,
		start_a,
		start_a + (TAU * 0.34),
		32,
		Color(0.32, 0.96, 1.0, 0.35),
		13.0,
		true
	)
	_loading_spinner.draw_arc(
		center,
		radius,
		start_a,
		start_a + (TAU * 0.34),
		32,
		Color(0.55, 0.99, 1.0, 0.98),
		5.5,
		true
	)
	# Counter-rotating inner magenta/violet arc
	var start_b: float = -_loading_anim_phase * 1.35
	_loading_spinner.draw_arc(
		center,
		radius * 0.66,
		start_b,
		start_b + (TAU * 0.28),
		28,
		Color(0.86, 0.38, 1.0, 0.85),
		4.0,
		true
	)
	# Pulsing core dot
	var pulse: float = 0.72 + (0.28 * (sin(_loading_anim_phase * 1.6) * 0.5 + 0.5))
	_loading_spinner.draw_circle(center, 7.0 * pulse, Color(0.75, 1.0, 1.0, 0.92))


func _layout_loading_overlay(p_safe_w: float, p_safe_h: float) -> void:
	if _loading_overlay == null or _loading_panel == null:
		return
	var vp_size: Vector2 = _resolve_menu_viewport_size()
	var safe_w: float = maxf(320.0, p_safe_w)
	var safe_h: float = maxf(480.0, p_safe_h)
	var full_offset: Vector2 = -_safe_container.position if _safe_container != null else Vector2.ZERO
	_loading_overlay.position = full_offset
	_loading_overlay.size = vp_size

	var panel_w: float = minf(760.0, safe_w - 48.0)
	var panel_h: float = minf(410.0, safe_h - 64.0)
	_loading_panel.custom_minimum_size = Vector2(panel_w, panel_h)
	_loading_panel.size = Vector2(panel_w, panel_h)
	_loading_panel.position = Vector2((vp_size.x - panel_w) * 0.5, (vp_size.y - panel_h) * 0.5)


func _on_browse_button_pressed() -> void:
	request_audio_import()


func has_android_audio_permission(p_granted: PackedStringArray) -> bool:
	for i: int in range(p_granted.size()):
		var perm: String = p_granted[i]
		if perm == ANDROID_PERM_READ_MEDIA_AUDIO or perm == ANDROID_PERM_READ_EXTERNAL_STORAGE:
			return true
	return false


func request_audio_import(
	p_platform_name: String = OS.get_name(),
	p_granted_override: PackedStringArray = PackedStringArray(),
	p_use_override: bool = false
) -> bool:
	if _file_dialog == null:
		return false

	if p_platform_name != "Android":
		_pending_import_after_permission = false
		_set_import_status("")
		_open_import_file_dialog(p_platform_name)
		return true

	var granted_perms: PackedStringArray = p_granted_override if p_use_override else OS.get_granted_permissions()
	if has_android_audio_permission(granted_perms):
		_pending_import_after_permission = false
		_set_import_status("")
		_open_import_file_dialog(p_platform_name)
		return true

	_pending_import_after_permission = true
	_set_import_status("Solicitando permiso de acceso a audio...", false)
	if not p_use_override:
		var granted_immediately: bool = OS.request_permissions()
		if granted_immediately or has_android_audio_permission(OS.get_granted_permissions()):
			_pending_import_after_permission = false
			_set_import_status("")
			_open_import_file_dialog(p_platform_name)
			return true
	return false


func get_import_status_text() -> String:
	return _import_status_label.text if _import_status_label != null else ""


func _open_import_file_dialog(p_platform_name: String) -> void:
	if _file_dialog == null:
		return
	_file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_file_dialog.use_native_dialog = true
	_file_dialog.filters = _build_audio_file_dialog_filters()
	if p_platform_name == "Android":
		if DirAccess.dir_exists_absolute(ANDROID_SHARED_STORAGE_DIR):
			_file_dialog.current_dir = ANDROID_SHARED_STORAGE_DIR
		else:
			var downloads_dir: String = OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
			var shared_root: String = downloads_dir.get_base_dir() if not downloads_dir.is_empty() else ""
			if not shared_root.is_empty() and DirAccess.dir_exists_absolute(shared_root):
				_file_dialog.current_dir = shared_root
			elif not downloads_dir.is_empty() and DirAccess.dir_exists_absolute(downloads_dir):
				_file_dialog.current_dir = downloads_dir
	_file_dialog.popup_centered_ratio(0.85)


func _on_android_permissions_result(p_permission: String, p_granted: bool) -> void:
	if not _pending_import_after_permission:
		return
	var is_audio_perm: bool = (
		p_permission == ANDROID_PERM_READ_MEDIA_AUDIO
		or p_permission == ANDROID_PERM_READ_EXTERNAL_STORAGE
	)
	if p_granted or has_android_audio_permission(OS.get_granted_permissions()):
		_pending_import_after_permission = false
		_set_import_status("")
		_open_import_file_dialog("Android")
	elif is_audio_perm or p_permission.is_empty():
		_pending_import_after_permission = false
		_set_import_status(ANDROID_PERMISSION_DENIED_MESSAGE, true)


func _set_import_status(p_text: String, p_is_error: bool = false) -> void:
	if _import_status_label == null:
		return
	_import_status_label.text = p_text
	_import_status_label.visible = not p_text.is_empty()
	_import_status_label.add_theme_color_override(
		"font_color",
		Color(1.0, 0.42, 0.52, 1.0) if p_is_error else COLOR_TEXT_GOLD
	)


func _on_file_selected(p_path: String) -> void:
	_set_import_status("")
	register_external_track(p_path, true)


func _get_global_display_controller() -> UiSfxPlayer:
	var global_sfx: UiSfxPlayer = get_node_or_null("/root/GlobalUiSfx") as UiSfxPlayer
	if global_sfx != null:
		return global_sfx
	return ui_sfx_player


func get_desktop_display_section() -> VBoxContainer:
	return _desktop_display_section


func get_fullscreen_toggle_button() -> Button:
	return _fullscreen_toggle_button


func _on_fullscreen_toggle_pressed() -> void:
	if _consume_suppressed_scroll_press():
		return
	var display_ctrl: UiSfxPlayer = _get_global_display_controller()
	if display_ctrl != null:
		display_ctrl.toggle_desktop_fullscreen()
	refresh_desktop_fullscreen_controls()


func _on_desktop_fullscreen_mode_changed(_p_is_fullscreen: bool) -> void:
	refresh_desktop_fullscreen_controls()
	sync_responsive_viewport_layout()


func _on_bgm_toggle_pressed() -> void:
	if _consume_suppressed_scroll_press():
		return
	if menu_bgm_player != null:
		menu_bgm_player.set_bgm_enabled(not menu_bgm_player.is_bgm_enabled)
	_refresh_bgm_controls()
	_sync_live_audio_monitoring()


func _on_bgm_prev_pressed() -> void:
	if _consume_suppressed_scroll_press():
		return
	if menu_bgm_player != null:
		menu_bgm_player.prev_track()
	_refresh_bgm_controls()


func _on_bgm_next_pressed() -> void:
	if _consume_suppressed_scroll_press():
		return
	if menu_bgm_player != null:
		menu_bgm_player.next_track()
	_refresh_bgm_controls()


func _on_bgm_mode_pressed() -> void:
	if _consume_suppressed_scroll_press():
		return
	if menu_bgm_player != null:
		menu_bgm_player.set_auto_rotate(not menu_bgm_player.is_auto_rotate)
	_refresh_bgm_controls()


func _on_bgm_track_changed(_p_index: int, _p_name: String) -> void:
	_refresh_bgm_controls()


func _on_bgm_enabled_changed(_p_enabled: bool) -> void:
	_refresh_bgm_controls()
	_sync_live_audio_monitoring()


func get_reactive_particles_layer() -> ReactiveParticlesLayer:
	return reactive_particles_layer


func get_particles_config_snapshot() -> ReactiveParticlesConfig:
	return _particles_config.duplicate_config()


func set_particles_settings_path(p_path: String) -> void:
	particles_settings_path = p_path
	reload_particle_settings()


func reload_particle_settings() -> void:
	_particles_config.load_from_file(particles_settings_path)
	if not _particles_config.enabled:
		_particles_config.particle_type = ReactiveParticlesConfig.TYPE_NONE
		_particles_config.enabled = true
	if reactive_particles_layer != null:
		reactive_particles_layer.apply_config(_particles_config)
	_refresh_particle_controls()


func _apply_and_persist_particle_settings() -> void:
	_particles_config.save_to_file(particles_settings_path)
	if reactive_particles_layer != null:
		reactive_particles_layer.apply_config(_particles_config)
	_refresh_particle_controls()


func _on_particles_type_selected(p_type: String) -> void:
	if _consume_suppressed_scroll_press():
		return
	_particles_config.particle_type = ReactiveParticlesConfig.sanitize_type(p_type)
	_particles_config.enabled = true
	_apply_and_persist_particle_settings()


func _on_particles_density_selected(p_density: String) -> void:
	if _consume_suppressed_scroll_press():
		return
	if _particles_config.particle_type == ReactiveParticlesConfig.TYPE_NONE:
		return
	_particles_config.density = ReactiveParticlesConfig.sanitize_level(p_density)
	_apply_and_persist_particle_settings()


func _on_particles_reactivity_selected(p_reactivity: String) -> void:
	if _consume_suppressed_scroll_press():
		return
	if _particles_config.particle_type == ReactiveParticlesConfig.TYPE_NONE:
		return
	_particles_config.music_reactivity = ReactiveParticlesConfig.sanitize_level(p_reactivity)
	_apply_and_persist_particle_settings()


func get_background_config_snapshot() -> ReactiveBackgroundConfig:
	return _bg_config.duplicate_config()


func set_background_settings_path(p_path: String) -> void:
	background_settings_path = p_path
	reload_background_settings()


func reload_background_settings() -> void:
	_bg_config.load_from_file(background_settings_path)
	if reactive_background != null:
		reactive_background.apply_background_config(_bg_config)
	_refresh_background_controls()


func _apply_and_persist_background_settings() -> void:
	_bg_config.save_to_file(background_settings_path)
	if reactive_background != null:
		reactive_background.apply_background_config(_bg_config)
	_refresh_background_controls()


func _on_bg_style_selected(p_style: String) -> void:
	if _consume_suppressed_scroll_press():
		return
	_bg_config.style = ReactiveBackgroundConfig.sanitize_style(p_style)
	_apply_and_persist_background_settings()


func _on_bg_reactivity_selected(p_reactivity: String) -> void:
	if _consume_suppressed_scroll_press():
		return
	_bg_config.reactivity = ReactiveBackgroundConfig.sanitize_level(p_reactivity)
	_apply_and_persist_background_settings()


func get_gameplay_effects_config_snapshot() -> GameplayEffectsConfig:
	return _effects_config.duplicate_config()


func set_effects_settings_path(p_path: String) -> void:
	effects_settings_path = p_path
	reload_gameplay_effects_settings()


func reload_gameplay_effects_settings() -> void:
	_effects_config.load_from_file(effects_settings_path)
	if reactive_background != null:
		reactive_background.apply_gameplay_effects_config(_effects_config)
	_refresh_gameplay_effects_controls()


func _apply_and_persist_gameplay_effects_settings() -> void:
	_effects_config.save_to_file(effects_settings_path)
	if reactive_background != null:
		reactive_background.apply_gameplay_effects_config(_effects_config)
	_refresh_gameplay_effects_controls()


func _on_hit_effect_selected(p_style: String) -> void:
	if _consume_suppressed_scroll_press():
		return
	_effects_config.hit_effect = GameplayEffectsConfig.sanitize_hit_effect(p_style)
	_apply_and_persist_gameplay_effects_settings()


func _on_touch_effect_selected(p_style: String) -> void:
	if _consume_suppressed_scroll_press():
		return
	_effects_config.touch_effect = GameplayEffectsConfig.sanitize_touch_effect(p_style)
	_apply_and_persist_gameplay_effects_settings()
	var btn: Button = _touch_effect_buttons.get(_effects_config.touch_effect, null) as Button
	if btn != null:
		var btn_rect: Rect2 = btn.get_global_rect()
		spawn_touch_effect_preview(btn_rect.position + (btn_rect.size * 0.5))


func _on_vanish_effect_selected(p_style: String) -> void:
	if _consume_suppressed_scroll_press():
		return
	_effects_config.vanish_effect = GameplayEffectsConfig.sanitize_vanish_effect(p_style)
	_apply_and_persist_gameplay_effects_settings()


func _init_touch_preview_pool() -> void:
	_tp_active.resize(MAX_MENU_TOUCH_PREVIEWS)
	_tp_age.resize(MAX_MENU_TOUCH_PREVIEWS)
	_tp_duration.resize(MAX_MENU_TOUCH_PREVIEWS)
	_tp_pos.resize(MAX_MENU_TOUCH_PREVIEWS)
	_tp_variant.resize(MAX_MENU_TOUCH_PREVIEWS)
	for i: int in range(MAX_MENU_TOUCH_PREVIEWS):
		_tp_active[i] = 0
		_tp_age[i] = 0.0
		_tp_duration[i] = TouchEffectRenderer.WAVE_DURATION_SEC
		_tp_pos[i] = Vector2.ZERO
		_tp_variant[i] = 0
	_tp_cursor = 0


func spawn_touch_effect_preview(p_global_pos: Vector2) -> void:
	if _tp_active.size() != MAX_MENU_TOUCH_PREVIEWS:
		_init_touch_preview_pool()
	_tp_seed += 1
	var slot: int = _tp_cursor
	_tp_cursor = (_tp_cursor + 1) % MAX_MENU_TOUCH_PREVIEWS
	var local_pos: Vector2 = p_global_pos - global_position
	_tp_active[slot] = 1
	_tp_age[slot] = 0.0
	_tp_duration[slot] = TouchEffectRenderer.get_duration_for_style(_effects_config.touch_effect)
	_tp_pos[slot] = local_pos
	_tp_variant[slot] = posmod((_tp_seed * 5) + int(local_pos.x), TouchEffectRenderer.NOTE_VARIANT_COUNT)
	if _touch_preview_layer != null:
		_touch_preview_layer.queue_redraw()


func get_active_touch_preview_count() -> int:
	var count: int = 0
	for i: int in range(_tp_active.size()):
		if _tp_active[i] != 0:
			count += 1
	return count


func _step_touch_preview_pool(p_dt: float) -> void:
	var any_active: bool = false
	for i: int in range(_tp_active.size()):
		if _tp_active[i] == 0:
			continue
		var next_age: float = _tp_age[i] + p_dt
		if next_age >= _tp_duration[i]:
			_tp_active[i] = 0
		else:
			_tp_age[i] = next_age
		any_active = true
	if any_active and _touch_preview_layer != null:
		_touch_preview_layer.queue_redraw()


func _draw_touch_preview_layer() -> void:
	if _touch_preview_layer == null:
		return
	var style: String = _effects_config.touch_effect
	var base_col: Color = Color(0.38, 0.94, 1.0, 0.92)
	for i: int in range(_tp_active.size()):
		if _tp_active[i] == 0:
			continue
		var dur: float = maxf(0.01, _tp_duration[i])
		var t: float = clampf(_tp_age[i] / dur, 0.0, 1.0)
		_touch_preview_renderer.draw_touch_effect(
			_touch_preview_layer,
			_tp_pos[i],
			t,
			style,
			base_col,
			_tp_variant[i]
		)


func _on_bass_kick_pulsed(p_strength: float) -> void:
	_title_bass_boost = maxf(_title_bass_boost, clampf(p_strength, 0.0, 1.0))


func _on_menu_spectrum_updated(
	p_bass_energy: float,
	_p_mid_energy: float,
	_p_high_energy: float,
	_p_total_energy: float
) -> void:
	_live_menu_bass = maxf(_live_menu_bass, clampf(p_bass_energy, 0.0, 1.0))


func _on_modal_backdrop_gui_input(p_event: InputEvent) -> void:
	if _is_launching or _is_processing_song:
		return
	if p_event is InputEventMouseButton:
		var mb: InputEventMouseButton = p_event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and mb.device != InputEvent.DEVICE_ID_EMULATION:
			if _song_modal_panel != null and not _song_modal_panel.get_rect().has_point(mb.position):
				if _song_modal_backdrop != null:
					_song_modal_backdrop.accept_event()
				close_song_setup_modal()
	elif p_event is InputEventScreenTouch:
		var st: InputEventScreenTouch = p_event as InputEventScreenTouch
		if st.pressed:
			if _song_modal_panel != null and not _song_modal_panel.get_rect().has_point(st.position):
				if _song_modal_backdrop != null:
					_song_modal_backdrop.accept_event()
				close_song_setup_modal()


func _on_exit_confirm_backdrop_gui_input(p_event: InputEvent) -> void:
	if p_event is InputEventMouseButton:
		var mb: InputEventMouseButton = p_event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and mb.device != InputEvent.DEVICE_ID_EMULATION:
			if _exit_confirm_panel != null and not _exit_confirm_panel.get_rect().has_point(mb.position):
				if _exit_confirm_backdrop != null:
					_exit_confirm_backdrop.accept_event()
				close_exit_confirm_modal()
	elif p_event is InputEventScreenTouch:
		var st: InputEventScreenTouch = p_event as InputEventScreenTouch
		if st.pressed:
			if _exit_confirm_panel != null and not _exit_confirm_panel.get_rect().has_point(st.position):
				if _exit_confirm_backdrop != null:
					_exit_confirm_backdrop.accept_event()
				close_exit_confirm_modal()


func _on_exit_confirm_cancel_pressed() -> void:
	close_exit_confirm_modal()


func _on_exit_confirm_quit_pressed() -> void:
	if menu_bgm_player != null:
		menu_bgm_player.stop_bgm()
	if audio_analyzer != null:
		audio_analyzer.set_live_monitoring(false)
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.quit()


static func get_local_app_version() -> String:
	return ReleaseNotesController.get_local_app_version()


static func parse_semver_tuple(p_version_text: String) -> PackedInt32Array:
	return ReleaseNotesController.parse_semver_tuple(p_version_text)


static func compare_semver(p_version_a: String, p_version_b: String) -> int:
	return ReleaseNotesController.compare_semver(p_version_a, p_version_b)


static func is_remote_version_newer(p_remote_tag: String, p_local_version: String) -> bool:
	return ReleaseNotesController.is_remote_version_newer(p_remote_tag, p_local_version)


static func normalize_release_tag(p_tag_or_version: String) -> String:
	return ReleaseNotesController.normalize_release_tag(p_tag_or_version)


func load_release_read_state() -> void:
	_release_notes_ctrl.settings_path = release_state_settings_path
	_release_notes_ctrl.load_read_state()
	_queue_redraw_release_bells()


func save_release_read_state() -> void:
	_release_notes_ctrl.settings_path = release_state_settings_path
	_release_notes_ctrl.save_read_state()


func get_active_release_tag() -> String:
	return _release_notes_ctrl.get_active_release_tag()


func has_unread_release_notes() -> bool:
	return _release_notes_ctrl.has_unread_release_notes()


func mark_current_release_as_read() -> void:
	_release_notes_ctrl.settings_path = release_state_settings_path
	_release_notes_ctrl.mark_current_as_read()
	_queue_redraw_release_bells()
	close_release_notes_modal()


func _queue_redraw_release_bells() -> void:
	if _release_bell_icon != null:
		_release_bell_icon.queue_redraw()
	if _title_release_bell_icon != null:
		_title_release_bell_icon.queue_redraw()


func has_remote_update_available() -> bool:
	return _release_notes_ctrl.has_remote_update_available()


static func resolve_release_page_url(p_raw_html_url: String) -> String:
	return ReleaseNotesController.resolve_release_page_url(p_raw_html_url)


func get_remote_release_page_url() -> String:
	return _release_notes_ctrl.get_remote_release_page_url()


func get_remote_apk_download_url() -> String:
	return get_remote_release_page_url()


func get_release_bell_button() -> Button:
	return _release_bell_button


func get_release_mark_read_button() -> Button:
	return _release_mark_read_button


func get_release_close_button() -> Button:
	return _release_modal_close_button


func is_release_notes_modal_open() -> bool:
	return _release_modal_backdrop != null and _release_modal_backdrop.visible


func open_release_notes_modal() -> void:
	_ensure_ui_nodes()
	if _is_launching or _is_processing_song or is_playing_startup_intro() or is_showing_photosensitivity_warning():
		return
	_refresh_release_notes_modal_content()
	if _release_modal_backdrop != null:
		_release_modal_backdrop.visible = true
		_release_modal_backdrop.move_to_front()
	if _release_modal_scroll != null:
		_release_modal_scroll.scroll_vertical = 0


func close_release_notes_modal() -> void:
	if _release_modal_backdrop != null:
		_release_modal_backdrop.visible = false


func apply_release_payload_dict(p_payload: Dictionary) -> void:
	_release_notes_ctrl.apply_payload_dict(p_payload)
	_queue_redraw_release_bells()
	_refresh_release_notes_modal_content()


func _start_silent_release_check() -> void:
	if not enable_remote_release_check:
		return
	if _release_http_request == null:
		_release_http_request = HTTPRequest.new()
		_release_http_request.name = "ReleaseCheckHttpRequest"
		_release_http_request.use_threads = true
		_release_http_request.timeout = 8.0
		_release_http_request.request_completed.connect(_on_release_http_completed)
		add_child(_release_http_request)

	var url: String = GITHUB_LATEST_RELEASE_URL_FMT % GITHUB_REPO_SLUG
	var headers: PackedStringArray = PackedStringArray([
		GITHUB_HTTP_USER_AGENT,
		GITHUB_HTTP_ACCEPT,
	])
	var req_err: Error = _release_http_request.request(url, headers, HTTPClient.METHOD_GET)
	if req_err != OK:
		return


func _on_release_http_completed(
	p_result: int,
	p_response_code: int,
	_p_headers: PackedStringArray,
	p_body: PackedByteArray
) -> void:
	if p_result != HTTPRequest.RESULT_SUCCESS or p_response_code != 200:
		return
	if p_body.is_empty():
		return
	var json_text: String = p_body.get_string_from_utf8()
	var parsed: Variant = JSON.parse_string(json_text)
	if parsed is Dictionary:
		apply_release_payload_dict(parsed as Dictionary)


func _refresh_release_notes_modal_content() -> void:
	var vm: Dictionary = _release_notes_ctrl.build_modal_view_model()
	if _release_welcome_title_label != null:
		_release_welcome_title_label.text = str(vm.get("welcome_title", ""))
	if _release_welcome_body_label != null:
		_release_welcome_body_label.text = str(vm.get("welcome_body", ""))

	if _release_notes_heading_label != null:
		_release_notes_heading_label.text = str(vm.get("heading_text", ""))
		var is_update: bool = vm.get("is_update_heading", false) as bool
		_release_notes_heading_label.add_theme_color_override(
			"font_color",
			COLOR_TEXT_GOLD if is_update else COLOR_TEXT_ACCENT
		)

	if _release_notes_body_label != null:
		_release_notes_body_label.text = str(vm.get("notes_bbcode", ""))

	if _release_download_button != null:
		_release_download_button.visible = vm.get("can_download", false) as bool


static func _markdown_to_bbcode(p_markdown: String) -> String:
	return ReleaseNotesController.markdown_to_bbcode(p_markdown)


func _on_release_bell_pressed() -> void:
	if _is_launching or _is_processing_song or is_playing_startup_intro() or is_showing_photosensitivity_warning():
		return
	open_release_notes_modal()


func _on_release_download_pressed() -> void:
	var release_url: String = get_remote_release_page_url()
	if release_url.is_empty():
		return
	OS.shell_open(release_url)


func _on_release_modal_backdrop_gui_input(p_event: InputEvent) -> void:
	if p_event is InputEventMouseButton:
		var mb: InputEventMouseButton = p_event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and mb.device != InputEvent.DEVICE_ID_EMULATION:
			if _release_modal_panel != null and not _release_modal_panel.get_rect().has_point(mb.position):
				if _release_modal_backdrop != null:
					_release_modal_backdrop.accept_event()
				close_release_notes_modal()
	elif p_event is InputEventScreenTouch:
		var st: InputEventScreenTouch = p_event as InputEventScreenTouch
		if st.pressed:
			if _release_modal_panel != null and not _release_modal_panel.get_rect().has_point(st.position):
				if _release_modal_backdrop != null:
					_release_modal_backdrop.accept_event()
				close_release_notes_modal()


func _draw_release_bell_icon() -> void:
	_draw_bell_icon_on(_release_bell_icon)


func _draw_title_release_bell_icon() -> void:
	_draw_bell_icon_on(_title_release_bell_icon)


func _draw_bell_icon_on(p_canvas: Control) -> void:
	if p_canvas == null:
		return
	var sz: Vector2 = p_canvas.size
	var min_d: float = minf(sz.x, sz.y)
	if min_d <= 4.0:
		return
	var c: Vector2 = sz * 0.5
	var s: float = min_d * 0.31

	# Classic clean vector notification bell silhouette (top loop, flared dome, rim, clapper)
	var bell_pts: PackedVector2Array = PackedVector2Array([
		c + Vector2(0.0, -s * 0.96),
		c + Vector2(s * 0.44, -s * 0.84),
		c + Vector2(s * 0.66, -s * 0.40),
		c + Vector2(s * 0.72, s * 0.18),
		c + Vector2(s * 0.98, s * 0.56),
		c + Vector2(-s * 0.98, s * 0.56),
		c + Vector2(-s * 0.72, s * 0.18),
		c + Vector2(-s * 0.66, -s * 0.40),
		c + Vector2(-s * 0.44, -s * 0.84),
		c + Vector2(0.0, -s * 0.96),
	])
	var halo_col: Color = Color(0.28, 0.92, 1.0, 0.34)
	var fill_col: Color = Color(0.26, 0.88, 1.0, 0.16)
	var stroke_col: Color = Color(0.88, 0.99, 1.0, 0.96)

	p_canvas.draw_colored_polygon(bell_pts, fill_col)
	p_canvas.draw_polyline(bell_pts, halo_col, maxf(4.0, s * 0.24), true)
	p_canvas.draw_polyline(bell_pts, stroke_col, maxf(2.2, s * 0.12), true)

	# Top bell handle knob
	p_canvas.draw_circle(c + Vector2(0.0, -s * 1.08), maxf(2.4, s * 0.13), stroke_col)

	# Bottom clapper arc
	p_canvas.draw_arc(
		c + Vector2(0.0, s * 0.60),
		maxf(3.0, s * 0.28),
		0.15,
		PI - 0.15,
		14,
		stroke_col,
		maxf(2.2, s * 0.12),
		true
	)

	# Bright red unread indicator dot while last_read_release_tag != active_release_tag
	if has_unread_release_notes():
		var pulse: float = 0.80 + (0.20 * (sin(_pulse_phase * 1.4) * 0.5 + 0.5))
		var dot_pos: Vector2 = c + Vector2(s * 0.88, -s * 0.88)
		var dot_r: float = maxf(5.0, s * 0.30)
		p_canvas.draw_circle(
			dot_pos,
			dot_r * (1.75 * pulse),
			Color(COLOR_UPDATE_BADGE_GLOW.r, COLOR_UPDATE_BADGE_GLOW.g, COLOR_UPDATE_BADGE_GLOW.b, 0.42 * pulse)
		)
		p_canvas.draw_circle(dot_pos, dot_r, COLOR_UPDATE_BADGE)
		p_canvas.draw_circle(dot_pos, dot_r * 0.42, Color(1.0, 0.90, 0.92, 0.96))


func _on_safe_play_rect_changed(_p_play_rect: Rect2, p_hud_safe_rect: Rect2) -> void:
	apply_hud_safe_rect(p_hud_safe_rect)


func _resolve_scene_nodes() -> void:
	if screen_safe_adapter == null:
		screen_safe_adapter = get_node_or_null("ScreenSafeAdapter") as ScreenSafeAdapter
	if reactive_background == null:
		reactive_background = get_node_or_null("ReactiveBackground") as ReactiveBackground
	if reactive_particles_layer == null:
		reactive_particles_layer = get_node_or_null("ReactiveParticlesLayer") as ReactiveParticlesLayer
	if menu_bgm_player == null:
		menu_bgm_player = get_node_or_null("MenuBgmPlayer") as MenuBgmPlayer
	if ui_sfx_player == null:
		var global_sfx: Node = get_node_or_null("/root/GlobalUiSfx")
		if global_sfx is UiSfxPlayer:
			ui_sfx_player = global_sfx as UiSfxPlayer
		else:
			ui_sfx_player = get_node_or_null("UiSfxPlayer") as UiSfxPlayer
	if audio_analyzer == null:
		audio_analyzer = get_node_or_null("AudioAnalyzer") as AudioAnalyzer

	if screen_safe_adapter == null:
		screen_safe_adapter = ScreenSafeAdapter.new()
		screen_safe_adapter.name = "ScreenSafeAdapter"
		add_child(screen_safe_adapter)

	if reactive_background == null:
		reactive_background = ReactiveBackground.new()
		reactive_background.name = "ReactiveBackground"
		add_child(reactive_background)
		move_child(reactive_background, 0)

	if reactive_particles_layer == null:
		reactive_particles_layer = ReactiveParticlesLayer.new()
		reactive_particles_layer.name = "ReactiveParticlesLayer"
		add_child(reactive_particles_layer)

	if reactive_background != null and reactive_particles_layer.get_parent() == self:
		var bg_idx: int = reactive_background.get_index()
		if reactive_particles_layer.get_index() != bg_idx + 1:
			move_child(reactive_particles_layer, bg_idx + 1)

	if menu_bgm_player == null:
		menu_bgm_player = MenuBgmPlayer.new()
		menu_bgm_player.name = "MenuBgmPlayer"
		add_child(menu_bgm_player)

	if ui_sfx_player == null:
		ui_sfx_player = UiSfxPlayer.new()
		ui_sfx_player.name = "UiSfxPlayer"
		add_child(ui_sfx_player)

	if audio_analyzer == null:
		audio_analyzer = AudioAnalyzer.new()
		audio_analyzer.name = "AudioAnalyzer"
		add_child(audio_analyzer)


func _connect_dependencies() -> void:
	if screen_safe_adapter != null:
		if not screen_safe_adapter.safe_play_rect_changed.is_connected(_on_safe_play_rect_changed):
			screen_safe_adapter.safe_play_rect_changed.connect(_on_safe_play_rect_changed)

	if reactive_background != null and audio_analyzer != null:
		reactive_background.set_backdrop_mode(ReactiveBackground.BackdropMode.MENU)
		reactive_background.set_perimeter_wave_enabled(false)
		reactive_background.audio_analyzer = audio_analyzer
		reactive_background.connect_dependencies()
		reload_background_settings()
		if not reactive_background.bass_kick_pulsed.is_connected(_on_bass_kick_pulsed):
			reactive_background.bass_kick_pulsed.connect(_on_bass_kick_pulsed)
		if not audio_analyzer.spectrum_updated.is_connected(_on_menu_spectrum_updated):
			audio_analyzer.spectrum_updated.connect(_on_menu_spectrum_updated)

	if reactive_particles_layer != null:
		reactive_particles_layer.reactive_background = reactive_background
		reactive_particles_layer.audio_analyzer = audio_analyzer
		reactive_particles_layer.connect_dependencies()
		reload_particle_settings()

	if menu_bgm_player != null:
		if not menu_bgm_player.track_changed.is_connected(_on_bgm_track_changed):
			menu_bgm_player.track_changed.connect(_on_bgm_track_changed)
		if not menu_bgm_player.bgm_enabled_changed.is_connected(_on_bgm_enabled_changed):
			menu_bgm_player.bgm_enabled_changed.connect(_on_bgm_enabled_changed)

	var tree: SceneTree = get_tree()
	if tree != null and tree.has_signal("on_request_permissions_result"):
		if not tree.is_connected("on_request_permissions_result", _on_android_permissions_result):
			tree.connect("on_request_permissions_result", _on_android_permissions_result)

	var display_ctrl: UiSfxPlayer = _get_global_display_controller()
	if display_ctrl != null:
		if not display_ctrl.fullscreen_mode_changed.is_connected(_on_desktop_fullscreen_mode_changed):
			display_ctrl.fullscreen_mode_changed.connect(_on_desktop_fullscreen_mode_changed)

	if ui_sfx_player != null:
		var excluded: Array[BaseButton] = []
		if _play_button != null:
			UiSfxPlayer.mark_button_excluded(_play_button)
			excluded.append(_play_button)
		ui_sfx_player.enable_global_button_wiring()
		ui_sfx_player.bind_buttons_in_tree(self, excluded)


func _sync_live_audio_monitoring() -> void:
	var bgm_suppressed_for_transition: bool = _is_launching and not _is_processing_song
	var should_monitor: bool = (
		not bgm_suppressed_for_transition
		and menu_bgm_player != null
		and menu_bgm_player.is_bgm_enabled
		and menu_bgm_player.get_track_count() > 0
	)
	if audio_analyzer != null:
		audio_analyzer.set_live_monitoring(should_monitor)
	if reactive_background != null:
		reactive_background.set_menu_bgm_active(should_monitor)
	if reactive_particles_layer != null:
		reactive_particles_layer.set_audio_active(should_monitor)


func _format_song_display_title(p_raw_path: String) -> String:
	return SongCatalogStore.format_song_display_title(p_raw_path)


func _strip_trailing_content_hash(p_stem: String) -> String:
	return SongCatalogStore.strip_trailing_content_hash(p_stem)


func _resolve_imported_song_title(
	p_raw_source_path: String,
	p_audio_bytes: PackedByteArray = PackedByteArray(),
	p_persisted_file_path: String = ""
) -> String:
	return SongCatalogStore.resolve_imported_song_title(
		p_raw_source_path,
		p_audio_bytes,
		p_persisted_file_path
	)


func _reload_all_track_lists() -> void:
	_sync_catalog_store_paths()
	var snapshot: Dictionary = _catalog_store.build_catalog_snapshot()
	_song_entries = snapshot.get("song_entries", []) as Array[Dictionary]
	_imported_entries = snapshot.get("imported_entries", []) as Array[Dictionary]

	if _selected_entry.is_empty() and not _song_entries.is_empty():
		_selected_entry = _song_entries[0].duplicate()

	_rebuild_songs_list_ui()
	_rebuild_imported_list_ui()


func _update_persisted_imported_titles(p_upgraded_titles: Dictionary) -> void:
	_sync_catalog_store_paths()
	_catalog_store.update_persisted_imported_titles(p_upgraded_titles)


func _scan_bundled_songs() -> PackedStringArray:
	return SongCatalogStore.scan_bundled_songs()


func _load_imported_catalog_entries() -> Array[Dictionary]:
	_sync_catalog_store_paths()
	return _catalog_store.load_imported_catalog_entries()


func _save_recent_track(
	p_audio_path: String,
	p_display_title: String = "",
	p_song_key: String = ""
) -> void:
	_sync_catalog_store_paths()
	_catalog_store.save_recent_track(p_audio_path, p_display_title, p_song_key)


func _rebuild_songs_list_ui() -> void:
	_rebuild_entry_list(
		_songs_list_vbox,
		_song_entries,
		_songs_marquee_items,
		"SongRow",
		"No hay canciones disponibles."
	)


func _rebuild_imported_list_ui() -> void:
	_rebuild_entry_list(
		_import_list_vbox,
		_imported_entries,
		_imported_marquee_items,
		"ImportedRow",
		"Aún no has importado canciones desde tu dispositivo."
	)


func _rebuild_entry_list(
	p_container: VBoxContainer,
	p_entries: Array[Dictionary],
	p_marquee_target: Array[Dictionary],
	p_prefix: String,
	p_empty_message: String
) -> void:
	if p_container == null:
		return

	p_container.add_theme_constant_override("separation", 0)
	p_marquee_target.clear()
	var old_children: Array[Node] = p_container.get_children()
	for i: int in range(old_children.size()):
		p_container.remove_child(old_children[i])
		old_children[i].queue_free()

	if p_entries.is_empty():
		var empty_margin: MarginContainer = MarginContainer.new()
		empty_margin.name = "%sEmptyMargin" % p_prefix
		empty_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		empty_margin.add_theme_constant_override("margin_left", 28)
		empty_margin.add_theme_constant_override("margin_right", 28)
		empty_margin.add_theme_constant_override("margin_top", 56)
		empty_margin.add_theme_constant_override("margin_bottom", 32)
		var empty_label: Label = Label.new()
		empty_label.name = "%sEmptyLabel" % p_prefix
		empty_label.text = p_empty_message
		empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_label.add_theme_font_size_override("font_size", SONG_BADGE_FONT_SIZE)
		empty_label.modulate = COLOR_TEXT_INACTIVE
		empty_margin.add_child(empty_label)
		p_container.add_child(empty_margin)
		return

	var count: int = p_entries.size()
	for idx: int in range(count):
		var entry: Dictionary = p_entries[idx]
		var song_key: String = str(entry.get("song_key", ""))
		var entry_is_demo: bool = entry.get("is_demo", false) as bool
		var entry_title_resolved: bool = entry.get("title_resolved", false) as bool
		var entry_audio_path: String = str(entry.get("audio_path", ""))
		var entry_raw_title: String = str(entry.get("title", "")).strip_edges()
		var title: String = entry_raw_title
		if entry_is_demo or (entry_title_resolved and not entry_raw_title.is_empty()):
			title = entry_raw_title if not entry_raw_title.is_empty() else "Pista"
		elif not entry_raw_title.is_empty():
			title = _format_song_display_title(entry_raw_title)
		elif not entry_audio_path.is_empty():
			title = _format_song_display_title(entry_audio_path)
		else:
			title = "Pista"
		var summary: Dictionary = _chart_cache_repo.load_song_summary(song_key)
		var has_record: bool = summary.get("has_record", false) as bool
		var best_rank: String = str(summary.get("best_rank", ""))

		var row_btn: Button = Button.new()
		row_btn.name = "%s_%d" % [p_prefix, idx]
		row_btn.text = ""
		row_btn.mouse_filter = Control.MOUSE_FILTER_PASS
		row_btn.custom_minimum_size = Vector2(0.0, SONG_ROW_HEIGHT_PX)
		row_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row_btn.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		_apply_song_row_style(row_btn, idx < count - 1)
		row_btn.pressed.connect(_on_song_row_pressed.bind(entry))

		var row_margin: MarginContainer = MarginContainer.new()
		row_margin.name = "RowInnerMargin"
		row_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		row_margin.add_theme_constant_override("margin_left", ROW_INNER_MARGIN_X)
		row_margin.add_theme_constant_override("margin_right", ROW_INNER_MARGIN_X)
		row_margin.add_theme_constant_override("margin_top", 0)
		row_margin.add_theme_constant_override("margin_bottom", 0)
		row_btn.add_child(row_margin)

		var row_hbox: HBoxContainer = HBoxContainer.new()
		row_hbox.name = "RowContentHBox"
		row_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row_hbox.add_theme_constant_override("separation", ROW_TITLE_RANK_GAP_PX)
		row_margin.add_child(row_hbox)

		# Zone 1: Left clipped conditional marquee container (28 px left margin, 24 px gap before rank)
		var title_clip: Control = Control.new()
		title_clip.name = "RowTitleClip"
		title_clip.clip_contents = true
		title_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title_clip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title_clip.size_flags_vertical = Control.SIZE_EXPAND_FILL
		row_hbox.add_child(title_clip)

		var title_lbl: Label = _create_marquee_title_label("RowTitleLabel", title)
		title_clip.add_child(title_lbl)

		var measured_width: float = _measure_marquee_title_width(title_lbl, title)
		title_lbl.position = Vector2(0.0, 0.0)
		title_lbl.size = Vector2(measured_width + 16.0, SONG_ROW_HEIGHT_PX)

		p_marquee_target.append({
			"clip": title_clip,
			"label": title_lbl,
			"text_width": measured_width,
			"offset": 0.0,
			"pause_remaining": MARQUEE_INITIAL_PAUSE_SEC,
		})

		# Zone 2: Fixed right zone for Rank (58px neon blur) + Difficulty (30px)
		var rank_zone: HBoxContainer = HBoxContainer.new()
		rank_zone.name = "RowRankZone"
		rank_zone.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rank_zone.size_flags_vertical = Control.SIZE_EXPAND_FILL
		rank_zone.alignment = BoxContainer.ALIGNMENT_END
		rank_zone.add_theme_constant_override("separation", 12)
		row_hbox.add_child(rank_zone)

		var rank_lbl: Label = Label.new()
		rank_lbl.name = "RowRankBadge"
		var display_rank: String = best_rank if has_record else "--"
		rank_lbl.text = display_rank
		rank_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rank_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		rank_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		rank_lbl.custom_minimum_size = Vector2(96.0, 0.0)
		UiFontRegistry.apply_neon_rank_style(rank_lbl, display_rank, SONG_RANK_FONT_SIZE)
		rank_zone.add_child(rank_lbl)

		if has_record:
			var best_diff: int = int(summary.get("best_difficulty", AutoChartGenerator.Difficulty.NORMAL))
			var diff_lbl: Label = Label.new()
			diff_lbl.name = "RowDiffBadge"
			diff_lbl.text = "· %s" % ChartCacheRepository.difficulty_to_label(best_diff)
			diff_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			diff_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			diff_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			diff_lbl.add_theme_font_size_override("font_size", SONG_DIFF_FONT_SIZE)
			diff_lbl.add_theme_color_override("font_color", Color(0.92, 0.98, 1.0, 0.96))
			if _font_registry != null:
				_font_registry.apply_global_font_override(diff_lbl, 3)
			rank_zone.add_child(diff_lbl)

		p_container.add_child(row_btn)


func _create_marquee_title_label(p_name: String, p_text: String) -> Label:
	var lbl: Label = Label.new()
	lbl.name = p_name
	lbl.text = p_text
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	lbl.clip_text = false
	lbl.add_theme_font_size_override("font_size", SONG_ROW_FONT_SIZE)
	lbl.add_theme_color_override("font_color", COLOR_TEXT_ACTIVE)
	if _font_registry != null:
		_font_registry.apply_global_font_override(lbl, 3)
	return lbl


func _measure_marquee_title_width(p_label: Label, p_text: String) -> float:
	if p_label == null:
		return 240.0
	var used_font: Font = _font_registry.get_global_font() if _font_registry != null else null
	if used_font == null:
		used_font = p_label.get_theme_font("font")
	if used_font != null:
		var measured: Vector2 = used_font.get_string_size(
			p_text,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1.0,
			SONG_ROW_FONT_SIZE
		)
		return maxf(64.0, measured.x)
	return maxf(64.0, float(p_text.length()) * float(SONG_ROW_FONT_SIZE) * 0.62)


func _reset_marquee_items(p_items: Array[Dictionary]) -> void:
	var count: int = p_items.size()
	for i: int in range(count):
		var item: Dictionary = p_items[i]
		item["offset"] = 0.0
		item["pause_remaining"] = MARQUEE_INITIAL_PAUSE_SEC
		p_items[i] = item
		var label: Label = item.get("label", null) as Label
		if is_instance_valid(label):
			label.position = Vector2(0.0, 0.0)


func _step_marquee_items(p_items: Array[Dictionary], p_delta: float) -> void:
	var count: int = p_items.size()
	for i: int in range(count):
		var item: Dictionary = p_items[i]
		var clip: Control = item.get("clip", null) as Control
		var label: Label = item.get("label", null) as Label
		if not is_instance_valid(clip) or not is_instance_valid(label):
			continue

		var clip_w: float = clip.size.x
		var clip_h: float = clip.size.y if clip.size.y > 1.0 else SONG_ROW_HEIGHT_PX
		var text_w: float = float(item.get("text_width", 0.0))
		label.size = Vector2(maxf(clip_w, text_w + 16.0), clip_h)

		# Keep fixed left alignment until layout resolves or whenever the title fits completely
		if clip_w <= 1.0 or text_w <= clip_w:
			item["offset"] = 0.0
			item["pause_remaining"] = MARQUEE_INITIAL_PAUSE_SEC
			p_items[i] = item
			label.position = Vector2(0.0, 0.0)
			continue

		var pause_remaining: float = float(item.get("pause_remaining", MARQUEE_INITIAL_PAUSE_SEC))
		var move_dt: float = p_delta
		if pause_remaining > 0.0:
			if move_dt <= pause_remaining:
				pause_remaining -= move_dt
				move_dt = 0.0
			else:
				move_dt -= pause_remaining
				pause_remaining = 0.0

		var offset: float = float(item.get("offset", 0.0))
		var next_x: float = 0.0
		if move_dt > 0.0:
			var exit_distance: float = text_w + MARQUEE_EDGE_PAD_PX
			var cycle_span: float = exit_distance + clip_w
			offset += MARQUEE_SPEED_PX_PER_SEC * move_dt
			if offset >= cycle_span:
				offset = 0.0
				pause_remaining = MARQUEE_INITIAL_PAUSE_SEC
				next_x = 0.0
			else:
				next_x = -offset if offset <= exit_distance else (cycle_span - offset)

		item["offset"] = offset
		item["pause_remaining"] = pause_remaining
		p_items[i] = item
		label.position = Vector2(next_x, 0.0)


func _refresh_tab_visuals() -> void:
	if _songs_tab_container != null:
		_songs_tab_container.visible = (_active_tab == MenuTab.SONGS)
	if _import_tab_container != null:
		_import_tab_container.visible = (_active_tab == MenuTab.IMPORT)
	if _settings_tab_container != null:
		_settings_tab_container.visible = (_active_tab == MenuTab.SETTINGS)

	_set_option_highlight(_tab_songs_button, _active_tab == MenuTab.SONGS)
	_set_option_highlight(_tab_import_button, _active_tab == MenuTab.IMPORT)
	_set_option_highlight(_tab_settings_button, _active_tab == MenuTab.SETTINGS)


func _refresh_modal_option_styles() -> void:
	_set_option_highlight(_diff_easy_button, _selected_difficulty == AutoChartGenerator.Difficulty.EASY)
	_set_option_highlight(_diff_normal_button, _selected_difficulty == AutoChartGenerator.Difficulty.NORMAL)
	_set_option_highlight(_diff_hard_button, _selected_difficulty == AutoChartGenerator.Difficulty.HARD)

	_set_option_highlight(_mode_tap_hold_button, _selected_note_type_mode == AutoChartGenerator.NoteTypeMode.TAP_AND_HOLD)
	_set_option_highlight(_mode_tap_only_button, _selected_note_type_mode == AutoChartGenerator.NoteTypeMode.TAP_ONLY)
	_set_option_highlight(_mode_double_tap_button, _selected_note_type_mode == AutoChartGenerator.NoteTypeMode.DOUBLE_TAP)
	_set_option_highlight(_mode_hold_double_tap_button, _selected_note_type_mode == AutoChartGenerator.NoteTypeMode.HOLD_AND_DOUBLE_TAP)

	_set_option_highlight(_speed_1x_button, _selected_speed_multiplier == 1)
	_set_option_highlight(_speed_2x_button, _selected_speed_multiplier == 2)
	_set_option_highlight(_speed_3x_button, _selected_speed_multiplier == 3)
	_set_option_highlight(_speed_4x_button, _selected_speed_multiplier == 4)


func _refresh_modal_record_label() -> void:
	if _modal_record_label == null or _modal_record_rank_label == null or _modal_record_detail_label == null:
		return
	var selected: Dictionary = get_selected_track()
	var song_key: String = str(selected.get("song_key", ""))
	if song_key.is_empty():
		_modal_record_label.text = "SIN RÉCORD TODAVÍA"
		_modal_record_label.add_theme_color_override("font_color", COLOR_TEXT_INACTIVE)
		_modal_record_rank_label.text = "--"
		UiFontRegistry.apply_neon_rank_style(_modal_record_rank_label, "--", MODAL_RANK_FONT_SIZE)
		_modal_record_detail_label.text = ""
		return

	var summary: Dictionary = _chart_cache_repo.load_song_summary(song_key)
	var specific: Dictionary = _chart_cache_repo.load_song_record(
		song_key,
		_selected_difficulty,
		_selected_note_type_mode
	)
	if specific.get("has_record", false) as bool:
		var rank: String = str(specific.get("best_rank", ""))
		var score_val: int = int(specific.get("best_score", 0))
		var acc_val: float = float(specific.get("best_accuracy", 0.0))
		_modal_record_label.text = "MEJOR EN ESTE MODO:"
		_modal_record_label.add_theme_color_override("font_color", COLOR_TEXT_ACTIVE)
		_modal_record_rank_label.text = rank
		UiFontRegistry.apply_neon_rank_style(_modal_record_rank_label, rank, MODAL_RANK_FONT_SIZE)
		_modal_record_detail_label.text = "· %d pts (%.1f%%)" % [score_val, acc_val]
		_modal_record_detail_label.add_theme_color_override("font_color", COLOR_TEXT_ACTIVE)
	elif summary.get("has_record", false) as bool:
		var best_rank: String = str(summary.get("best_rank", ""))
		var best_diff: int = int(summary.get("best_difficulty", AutoChartGenerator.Difficulty.NORMAL))
		_modal_record_label.text = "MEJOR GLOBAL:"
		_modal_record_label.add_theme_color_override("font_color", COLOR_TEXT_ACTIVE)
		_modal_record_rank_label.text = best_rank
		UiFontRegistry.apply_neon_rank_style(_modal_record_rank_label, best_rank, MODAL_RANK_FONT_SIZE)
		_modal_record_detail_label.text = "· %s" % ChartCacheRepository.difficulty_to_label(best_diff)
		_modal_record_detail_label.add_theme_color_override("font_color", COLOR_TEXT_ACTIVE)
	else:
		_modal_record_label.text = "SIN RÉCORD TODAVÍA"
		_modal_record_label.add_theme_color_override("font_color", COLOR_TEXT_INACTIVE)
		_modal_record_rank_label.text = "--"
		UiFontRegistry.apply_neon_rank_style(_modal_record_rank_label, "--", MODAL_RANK_FONT_SIZE)
		_modal_record_detail_label.text = ""


func refresh_desktop_fullscreen_controls() -> void:
	var is_desktop: bool = UiSfxPlayer.is_desktop_platform()
	if _desktop_display_section != null:
		_desktop_display_section.visible = is_desktop
	if not is_desktop:
		return
	var display_ctrl: UiSfxPlayer = _get_global_display_controller()
	var is_fullscreen: bool = display_ctrl.is_desktop_fullscreen() if display_ctrl != null else false
	if _fullscreen_toggle_button != null:
		_fullscreen_toggle_button.text = "PANTALLA COMPLETA: ACTIVADA" if is_fullscreen else "PANTALLA COMPLETA: DESACTIVADA"
		_set_option_highlight(_fullscreen_toggle_button, is_fullscreen)


func _refresh_bgm_controls() -> void:
	var bgm_enabled: bool = menu_bgm_player.is_bgm_enabled if menu_bgm_player != null else true
	var track_name: String = menu_bgm_player.get_current_track_name() if menu_bgm_player != null else MenuBgmPlayer.EMPTY_TRACK_LABEL
	var auto_rotate: bool = menu_bgm_player.is_auto_rotate if menu_bgm_player != null else true

	if _bgm_toggle_button != null:
		_bgm_toggle_button.text = "BGM: ACTIVADO" if bgm_enabled else "BGM: APAGADO"
		_set_option_highlight(_bgm_toggle_button, bgm_enabled)

	if _bgm_track_label != null:
		_bgm_track_label.text = "PISTA ACTUAL: %s" % track_name

	if _bgm_mode_button != null:
		_bgm_mode_button.text = "MODO: AUTO" if auto_rotate else "MODO: FIJA"
		_set_option_highlight(_bgm_mode_button, auto_rotate)


func _refresh_particle_controls() -> void:
	for i: int in range(ReactiveParticlesConfig.SUPPORTED_TYPES.size()):
		var type_id: String = ReactiveParticlesConfig.SUPPORTED_TYPES[i]
		var btn: Button = _particles_type_buttons.get(type_id, null) as Button
		if btn != null:
			_set_option_highlight(btn, _particles_config.particle_type == type_id)

	var is_none_selected: bool = _particles_config.particle_type == ReactiveParticlesConfig.TYPE_NONE
	var sub_alpha: float = 0.45 if is_none_selected else 1.0
	if _particles_density_label != null:
		_particles_density_label.modulate.a = sub_alpha
	if _particles_density_row != null:
		_particles_density_row.modulate.a = sub_alpha
	if _particles_reactivity_label != null:
		_particles_reactivity_label.modulate.a = sub_alpha
	if _particles_reactivity_row != null:
		_particles_reactivity_row.modulate.a = sub_alpha

	for j: int in range(ReactiveParticlesConfig.SUPPORTED_LEVELS.size()):
		var level_id: String = ReactiveParticlesConfig.SUPPORTED_LEVELS[j]
		var density_btn: Button = _particles_density_buttons.get(level_id, null) as Button
		if density_btn != null:
			density_btn.disabled = is_none_selected
			_set_option_highlight(density_btn, _particles_config.density == level_id)
		var react_btn: Button = _particles_reactivity_buttons.get(level_id, null) as Button
		if react_btn != null:
			react_btn.disabled = is_none_selected
			_set_option_highlight(react_btn, _particles_config.music_reactivity == level_id)


func _refresh_background_controls() -> void:
	for i: int in range(ReactiveBackgroundConfig.SUPPORTED_STYLES.size()):
		var style_id: String = ReactiveBackgroundConfig.SUPPORTED_STYLES[i]
		var style_btn: Button = _bg_style_buttons.get(style_id, null) as Button
		if style_btn != null:
			_set_option_highlight(style_btn, _bg_config.style == style_id)

	for j: int in range(ReactiveBackgroundConfig.SUPPORTED_LEVELS.size()):
		var level_id: String = ReactiveBackgroundConfig.SUPPORTED_LEVELS[j]
		var level_btn: Button = _bg_reactivity_buttons.get(level_id, null) as Button
		if level_btn != null:
			_set_option_highlight(level_btn, _bg_config.reactivity == level_id)


func _refresh_gameplay_effects_controls() -> void:
	for i: int in range(GameplayEffectsConfig.SUPPORTED_HIT_EFFECTS.size()):
		var hit_id: String = GameplayEffectsConfig.SUPPORTED_HIT_EFFECTS[i]
		var hit_btn: Button = _hit_effect_buttons.get(hit_id, null) as Button
		if hit_btn != null:
			_set_option_highlight(hit_btn, _effects_config.hit_effect == hit_id)

	for j: int in range(GameplayEffectsConfig.SUPPORTED_TOUCH_EFFECTS.size()):
		var touch_id: String = GameplayEffectsConfig.SUPPORTED_TOUCH_EFFECTS[j]
		var touch_btn: Button = _touch_effect_buttons.get(touch_id, null) as Button
		if touch_btn != null:
			_set_option_highlight(touch_btn, _effects_config.touch_effect == touch_id)

	for k: int in range(GameplayEffectsConfig.SUPPORTED_VANISH_EFFECTS.size()):
		var vanish_id: String = GameplayEffectsConfig.SUPPORTED_VANISH_EFFECTS[k]
		var vanish_btn: Button = _vanish_effect_buttons.get(vanish_id, null) as Button
		if vanish_btn != null:
			_set_option_highlight(vanish_btn, _effects_config.vanish_effect == vanish_id)


func _set_option_highlight(p_button: Button, p_is_active: bool) -> void:
	if p_button == null:
		return
	var target_style: StyleBox = _style_option_active if p_is_active else _style_option_inactive
	_apply_stylebox_to_button(p_button, target_style)
	var text_col: Color = COLOR_TEXT_ACTIVE if p_is_active else COLOR_TEXT_INACTIVE
	p_button.add_theme_color_override("font_color", text_col)
	p_button.add_theme_color_override("font_hover_color", COLOR_TEXT_ACTIVE)
	p_button.add_theme_color_override("font_pressed_color", COLOR_TEXT_ACTIVE)
	p_button.add_theme_color_override("font_focus_color", text_col)
	p_button.add_theme_color_override("font_disabled_color", text_col)


func _apply_stylebox_to_button(p_button: Button, p_style: StyleBox) -> void:
	if p_button == null or p_style == null:
		return
	p_button.add_theme_stylebox_override("normal", p_style)
	p_button.add_theme_stylebox_override("hover", p_style)
	p_button.add_theme_stylebox_override("pressed", p_style)
	p_button.add_theme_stylebox_override("focus", p_style)
	p_button.add_theme_stylebox_override("disabled", p_style)


func _apply_song_row_style(p_button: Button, p_has_bottom_divider: bool) -> void:
	if p_button == null:
		return
	var normal_style: StyleBoxFlat = _style_song_row_divider_normal if p_has_bottom_divider else _style_song_row_last_normal
	var hover_style: StyleBoxFlat = _style_song_row_divider_hover if p_has_bottom_divider else _style_song_row_last_hover
	if normal_style != null:
		p_button.add_theme_stylebox_override("normal", normal_style)
		p_button.add_theme_stylebox_override("focus", normal_style)
	if hover_style != null:
		p_button.add_theme_stylebox_override("hover", hover_style)
		p_button.add_theme_stylebox_override("pressed", hover_style)


func _create_white_divider(p_name: String, p_margin_x: int = ROW_INNER_MARGIN_X) -> MarginContainer:
	var holder: MarginContainer = MarginContainer.new()
	holder.name = p_name
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	holder.custom_minimum_size = Vector2(0.0, DIVIDER_HEIGHT_PX)
	holder.add_theme_constant_override("margin_left", p_margin_x)
	holder.add_theme_constant_override("margin_right", p_margin_x)
	holder.add_theme_constant_override("margin_top", 0)
	holder.add_theme_constant_override("margin_bottom", 0)

	var line: ColorRect = ColorRect.new()
	line.name = "DividerLine"
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.color = COLOR_WHITE_DIVIDER
	line.custom_minimum_size = Vector2(0.0, DIVIDER_HEIGHT_PX)
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.add_child(line)
	return holder


func _create_song_row_stylebox(p_bg_color: Color, p_bottom_border_px: int) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = p_bg_color
	sb.set_border_width_all(0)
	sb.border_width_bottom = p_bottom_border_px
	sb.border_color = COLOR_ROW_BOTTOM_BORDER
	sb.set_corner_radius_all(0)
	sb.set_content_margin_all(0.0)
	return sb


static func _create_flat_stylebox(
	p_bg: Color,
	p_border: Color = Color(0.0, 0.0, 0.0, 0.0),
	p_border_width: int = 0,
	p_corner_radius: int = 0,
	p_shadow_color: Color = Color(0.0, 0.0, 0.0, 0.0),
	p_shadow_size: int = 0
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = p_bg
	if p_border_width > 0:
		sb.border_color = p_border
		sb.set_border_width_all(p_border_width)
	if p_corner_radius > 0:
		sb.set_corner_radius_all(p_corner_radius)
	if p_shadow_size > 0:
		sb.shadow_color = p_shadow_color
		sb.shadow_size = p_shadow_size
	return sb


func _build_theme_styles() -> void:
	_style_option_active = _create_flat_stylebox(
		Color(0.10, 0.44, 0.58, 0.94),
		Color(0.38, 0.96, 1.0, 1.0),
		3,
		12,
		Color(0.20, 0.90, 1.0, 0.35),
		6
	)
	_style_option_inactive = _create_flat_stylebox(
		Color(0.06, 0.09, 0.16, 0.84),
		Color(0.26, 0.36, 0.52, 0.55),
		1,
		12
	)
	_style_content_sheet = _create_flat_stylebox(COLOR_SHEET_BG, COLOR_SHEET_BORDER, 2, 22)
	_style_content_sheet.anti_aliasing = true

	_style_song_row_divider_normal = _create_song_row_stylebox(COLOR_ROW_REST_BG, ROW_BOTTOM_BORDER_PX)
	_style_song_row_divider_hover = _create_song_row_stylebox(COLOR_ROW_HOVER_BG, ROW_BOTTOM_BORDER_PX)
	_style_song_row_last_normal = _create_song_row_stylebox(COLOR_ROW_REST_BG, 0)
	_style_song_row_last_hover = _create_song_row_stylebox(COLOR_ROW_HOVER_BG, 0)

	_style_modal_panel = _create_flat_stylebox(
		Color(0.05, 0.07, 0.14, 0.96),
		Color(0.35, 0.92, 1.0, 0.92),
		3,
		18,
		Color(0.0, 0.0, 0.0, 0.65),
		18
	)
	_style_play_cta = _create_flat_stylebox(
		Color(0.10, 0.68, 0.64, 0.98),
		Color(0.65, 1.0, 0.94, 1.0),
		3,
		16,
		Color(0.22, 1.0, 0.88, 0.40),
		10
	)
	_style_exit_danger = _create_flat_stylebox(
		Color(0.56, 0.12, 0.22, 0.94),
		Color(1.0, 0.42, 0.56, 0.96),
		3,
		14,
		Color(1.0, 0.25, 0.45, 0.35),
		8
	)
	_style_floating_play = StyleBoxEmpty.new()
	_style_loading_track = _create_flat_stylebox(
		Color(0.08, 0.12, 0.22, 0.92),
		Color(0.30, 0.72, 0.92, 0.55),
		2,
		10
	)
	_style_loading_fill = _create_flat_stylebox(
		Color(0.28, 0.94, 1.0, 0.95),
		Color(0.0, 0.0, 0.0, 0.0),
		0,
		8,
		Color(0.24, 0.92, 1.0, 0.45),
		8
	)
	_style_tab_indicator = _create_flat_stylebox(
		Color(0.42, 0.98, 1.0, 1.0),
		Color(0.0, 0.0, 0.0, 0.0),
		0,
		3,
		Color(0.22, 0.92, 1.0, 0.65),
		8
	)
	_style_bell_normal = _create_flat_stylebox(
		Color(0.06, 0.10, 0.20, 0.72),
		Color(0.36, 0.92, 1.0, 0.62),
		2,
		39
	)
	_style_bell_hover = _create_flat_stylebox(
		Color(0.10, 0.18, 0.32, 0.88),
		Color(0.56, 0.98, 1.0, 0.95),
		2,
		39,
		Color(0.24, 0.92, 1.0, 0.40),
		8
	)


func _create_release_modal_system_font(p_weight: int, p_italic: bool) -> SystemFont:
	var font: SystemFont = SystemFont.new()
	font.font_names = PackedStringArray([
		"Sans-Serif",
		"Roboto",
		"Segoe UI",
		"Arial",
	])
	font.font_weight = p_weight
	font.font_italic = p_italic
	font.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	return font


func _ensure_release_modal_readable_font() -> SystemFont:
	if _release_modal_readable_font == null:
		_release_modal_readable_font = _create_release_modal_system_font(400, false)
	return _release_modal_readable_font


func _ensure_release_modal_readable_bold_font() -> SystemFont:
	if _release_modal_readable_bold_font == null:
		_release_modal_readable_bold_font = _create_release_modal_system_font(700, false)
	return _release_modal_readable_bold_font


func _ensure_release_modal_readable_italic_font() -> SystemFont:
	if _release_modal_readable_italic_font == null:
		_release_modal_readable_italic_font = _create_release_modal_system_font(400, true)
	return _release_modal_readable_italic_font


func _apply_release_notes_body_theme() -> void:
	if _release_notes_body_label == null:
		return
	var readable_font: SystemFont = _ensure_release_modal_readable_font()
	var bold_font: SystemFont = _ensure_release_modal_readable_bold_font()
	var italic_font: SystemFont = _ensure_release_modal_readable_italic_font()
	_release_notes_body_label.add_theme_font_override(&"normal_font", readable_font)
	_release_notes_body_label.add_theme_font_override(&"bold_font", bold_font)
	_release_notes_body_label.add_theme_font_override(&"italics_font", italic_font)
	_release_notes_body_label.add_theme_font_override(&"bold_italics_font", bold_font)
	_release_notes_body_label.add_theme_font_size_override(&"normal_font_size", 28)
	_release_notes_body_label.add_theme_font_size_override(&"bold_font_size", 28)
	_release_notes_body_label.add_theme_font_size_override(&"italics_font_size", 28)
	_release_notes_body_label.add_theme_font_size_override(&"bold_italics_font_size", 28)
	_release_notes_body_label.add_theme_color_override(&"default_color", COLOR_TEXT_INACTIVE)
	_release_notes_body_label.add_theme_constant_override(&"line_separation", 8)


func _apply_external_fonts() -> void:
	if _font_registry == null:
		_font_registry = UiFontRegistry.new()
	_font_registry.apply_global_theme(get_tree())
	_font_registry.apply_title_role(_hero_title_label, 10)
	_font_registry.apply_title_role(_browser_header_label, 7)
	_font_registry.apply_global_font_override(_hero_play_button, 6)
	_font_registry.apply_global_font_override(_exit_confirm_title, 3)
	_font_registry.apply_global_font_override(_exit_cancel_button, 2)
	_font_registry.apply_global_font_override(_exit_confirm_button, 2)
	_font_registry.apply_global_font_override(_import_status_label, 2)
	_font_registry.apply_global_font_override(_loading_title_label, 3)
	_font_registry.apply_global_font_override(_loading_stage_label, 2)
	_font_registry.apply_global_font_override(_loading_percent_label, 2)
	_font_registry.apply_global_font_override(_release_modal_title_label, 3)
	_font_registry.apply_global_font_override(_release_mark_read_button, 2)
	_font_registry.apply_global_font_override(_release_modal_close_button, 2)
	_font_registry.apply_global_font_override(_release_download_button, 3)

	# Clean sans-serif SystemFont exclusively for readable descriptive text inside the Release Notes modal
	var readable_font: SystemFont = _ensure_release_modal_readable_font()
	if _release_welcome_title_label != null:
		_release_welcome_title_label.add_theme_font_override(&"font", readable_font)
	if _release_welcome_body_label != null:
		_release_welcome_body_label.add_theme_font_override(&"font", readable_font)
	if _release_notes_heading_label != null:
		_release_notes_heading_label.add_theme_font_override(&"font", readable_font)
	_apply_release_notes_body_theme()


func _ensure_ui_nodes() -> void:
	if _safe_container != null:
		return

	_safe_container = Control.new()
	_safe_container.name = "SafeAreaContainer"
	_safe_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_safe_container)

	_build_title_screen_ui()
	_build_browser_screen_ui()
	_build_release_bell_and_modal_ui()
	_build_song_setup_modal_ui()
	_build_exit_confirm_modal_ui()
	_build_loading_overlay_ui()

	_file_dialog = FileDialog.new()
	_file_dialog.name = "AudioFileDialog"
	_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_file_dialog.use_native_dialog = true
	_file_dialog.filters = _build_audio_file_dialog_filters()
	_file_dialog.file_selected.connect(_on_file_selected)
	add_child(_file_dialog)

	_transition_fade_rect = ColorRect.new()
	_transition_fade_rect.name = "TransitionFadeRect"
	_transition_fade_rect.color = Color(0.0, 0.0, 0.0, 1.0)
	_transition_fade_rect.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_transition_fade_rect.z_index = TRANSITION_FADE_Z_INDEX
	_transition_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_transition_fade_rect)
	_transition_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_touch_preview_layer = Control.new()
	_touch_preview_layer.name = "TouchPreviewLayer"
	_touch_preview_layer.z_index = TOUCH_PREVIEW_Z_INDEX
	_touch_preview_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_touch_preview_layer.draw.connect(_draw_touch_preview_layer)
	add_child(_touch_preview_layer)
	_touch_preview_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _build_title_screen_ui() -> void:
	_title_screen_container = Control.new()
	_title_screen_container.name = "TitleScreenContainer"
	_title_screen_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_safe_container.add_child(_title_screen_container)

	_hero_title_label = Label.new()
	_hero_title_label.name = "HeroTitleLabel"
	_hero_title_label.text = "FEEL YOUR BEATS"
	_hero_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hero_title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hero_title_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_hero_title_label.add_theme_font_size_override("font_size", TITLE_HERO_FONT_SIZE)
	_hero_title_label.add_theme_color_override("font_color", COLOR_TEXT_ACCENT)
	_title_screen_container.add_child(_hero_title_label)

	_hero_subtitle_label = Label.new()
	_hero_subtitle_label.name = "HeroSubtitleLabel"
	_hero_subtitle_label.text = "TU MÚSICA · TU RITMO"
	_hero_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hero_subtitle_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hero_subtitle_label.add_theme_font_size_override("font_size", TITLE_SUBTITLE_FONT_SIZE)
	_hero_subtitle_label.add_theme_color_override("font_color", COLOR_TEXT_INACTIVE)
	_title_screen_container.add_child(_hero_subtitle_label)

	_hero_play_button = Button.new()
	_hero_play_button.name = "HeroPlayButton"
	_hero_play_button.text = "JUGAR"
	_hero_play_button.flat = true
	_hero_play_button.add_theme_font_size_override("font_size", TITLE_PLAY_FONT_SIZE)
	_hero_play_button.add_theme_color_override("font_color", COLOR_TEXT_ACTIVE)
	_hero_play_button.add_theme_color_override("font_hover_color", COLOR_TEXT_ACCENT)
	_hero_play_button.add_theme_color_override("font_pressed_color", COLOR_TEXT_GOLD)
	_apply_stylebox_to_button(_hero_play_button, _style_floating_play)
	_hero_play_button.pressed.connect(_on_hero_play_pressed)
	_title_screen_container.add_child(_hero_play_button)


func _build_browser_screen_ui() -> void:
	_browser_screen_container = VBoxContainer.new()
	_browser_screen_container.name = "BrowserScreenContainer"
	_browser_screen_container.visible = false
	_browser_screen_container.add_theme_constant_override("separation", 18)
	_safe_container.add_child(_browser_screen_container)

	# Dedicated top header HBoxContainer: left balance spacer + centered title + right bell (zero tab overlap)
	_browser_header_row = HBoxContainer.new()
	_browser_header_row.name = "BrowserHeaderRow"
	_browser_header_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_browser_header_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_browser_header_row.add_theme_constant_override("separation", 12)
	_browser_screen_container.add_child(_browser_header_row)

	_browser_header_spacer = Control.new()
	_browser_header_spacer.name = "BrowserHeaderLeftSpacer"
	_browser_header_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_browser_header_spacer.custom_minimum_size = Vector2(RELEASE_BELL_SIZE_PX, RELEASE_BELL_SIZE_PX)
	_browser_header_row.add_child(_browser_header_spacer)

	_browser_header_label = Label.new()
	_browser_header_label.name = "BrowserHeaderLabel"
	_browser_header_label.text = "FEEL YOUR BEATS"
	_browser_header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_browser_header_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_browser_header_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_browser_header_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_browser_header_label.clip_text = true
	_browser_header_label.add_theme_font_size_override("font_size", HEADER_TITLE_FONT_SIZE)
	_browser_header_label.add_theme_color_override("font_color", COLOR_TEXT_ACCENT)
	_browser_header_row.add_child(_browser_header_label)

	_release_bell_button = Button.new()
	_release_bell_button.name = "ReleaseNotesBellButton"
	_release_bell_button.text = ""
	_release_bell_button.tooltip_text = "Notas de versión"
	_release_bell_button.focus_mode = Control.FOCUS_NONE
	_release_bell_button.custom_minimum_size = Vector2(RELEASE_BELL_SIZE_PX, RELEASE_BELL_SIZE_PX)
	_release_bell_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_release_bell_button.add_theme_stylebox_override("normal", _style_bell_normal)
	_release_bell_button.add_theme_stylebox_override("hover", _style_bell_hover)
	_release_bell_button.add_theme_stylebox_override("pressed", _style_bell_hover)
	_release_bell_button.pressed.connect(_on_release_bell_pressed)
	_browser_header_row.add_child(_release_bell_button)

	_release_bell_icon = Control.new()
	_release_bell_icon.name = "ReleaseBellVectorIcon"
	_release_bell_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_release_bell_icon.draw.connect(_draw_release_bell_icon)
	_release_bell_button.add_child(_release_bell_icon)
	_release_bell_icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_tabs_bar_wrapper = Control.new()
	_tabs_bar_wrapper.name = "TopTabsBarWrapper"
	_tabs_bar_wrapper.custom_minimum_size = Vector2(0.0, 92.0)
	_tabs_bar_wrapper.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tabs_bar_wrapper.mouse_filter = Control.MOUSE_FILTER_PASS
	_browser_screen_container.add_child(_tabs_bar_wrapper)

	_tabs_row = HBoxContainer.new()
	_tabs_row.name = "TopTabsRow"
	_tabs_row.add_theme_constant_override("separation", 10)
	_tabs_bar_wrapper.add_child(_tabs_row)
	_tabs_row.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_tabs_row.offset_bottom = 84.0

	_tab_songs_button = _create_tab_button("TabSongsButton", "CANCIONES")
	_tab_songs_button.pressed.connect(select_tab.bind(MenuTab.SONGS))
	_tabs_row.add_child(_tab_songs_button)

	_tab_import_button = _create_tab_button("TabImportButton", "IMPORTAR")
	_tab_import_button.pressed.connect(select_tab.bind(MenuTab.IMPORT))
	_tabs_row.add_child(_tab_import_button)

	_tab_settings_button = _create_tab_button("TabSettingsButton", "AJUSTES")
	_tab_settings_button.pressed.connect(select_tab.bind(MenuTab.SETTINGS))
	_tabs_row.add_child(_tab_settings_button)

	_tab_indicator_bar = Panel.new()
	_tab_indicator_bar.name = "TabActiveIndicatorBar"
	_tab_indicator_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tab_indicator_bar.position = Vector2(0.0, 85.0)
	_tab_indicator_bar.size = Vector2(120.0, TAB_INDICATOR_HEIGHT_PX)
	_tab_indicator_bar.add_theme_stylebox_override("panel", _style_tab_indicator)
	_tabs_bar_wrapper.add_child(_tab_indicator_bar)

	# Unified full-height frosted translucent sheet below the top tabs
	_content_sheet_panel = PanelContainer.new()
	_content_sheet_panel.name = "ContentSheetPanel"
	_content_sheet_panel.clip_contents = true
	_content_sheet_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_sheet_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content_sheet_panel.add_theme_stylebox_override("panel", _style_content_sheet)
	_browser_screen_container.add_child(_content_sheet_panel)

	var sheet_inner: MarginContainer = MarginContainer.new()
	sheet_inner.name = "ContentSheetInner"
	sheet_inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sheet_inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sheet_inner.add_theme_constant_override("margin_left", 0)
	sheet_inner.add_theme_constant_override("margin_right", 0)
	sheet_inner.add_theme_constant_override("margin_top", 8)
	sheet_inner.add_theme_constant_override("margin_bottom", 8)
	_content_sheet_panel.add_child(sheet_inner)

	_tab_content_viewport = Control.new()
	_tab_content_viewport.name = "TabContentViewport"
	_tab_content_viewport.clip_contents = true
	_tab_content_viewport.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_content_viewport.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tab_content_viewport.mouse_filter = Control.MOUSE_FILTER_PASS
	_tab_content_viewport.resized.connect(_on_tab_viewport_resized)
	sheet_inner.add_child(_tab_content_viewport)

	# Tab 1: CANCIONES
	_songs_scroll = ScrollContainer.new()
	_songs_scroll.name = "SongsTabScroll"
	_tab_content_viewport.add_child(_songs_scroll)
	_songs_scroll.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_songs_tab_container = _songs_scroll

	_songs_list_vbox = VBoxContainer.new()
	_songs_list_vbox.name = "SongsListVBox"
	_songs_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_songs_list_vbox.add_theme_constant_override("separation", 0)
	_songs_scroll.add_child(_songs_list_vbox)
	_configure_touch_scroll_container(_songs_scroll)

	# Tab 2: IMPORTAR
	var import_vbox: VBoxContainer = VBoxContainer.new()
	import_vbox.name = "ImportTabContainer"
	import_vbox.add_theme_constant_override("separation", 16)
	import_vbox.visible = false
	_tab_content_viewport.add_child(import_vbox)
	import_vbox.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_import_tab_container = import_vbox

	var import_top_margin: MarginContainer = MarginContainer.new()
	import_top_margin.name = "ImportTopMargin"
	import_top_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	import_top_margin.add_theme_constant_override("margin_left", 24)
	import_top_margin.add_theme_constant_override("margin_right", 24)
	import_top_margin.add_theme_constant_override("margin_top", 18)
	import_top_margin.add_theme_constant_override("margin_bottom", 6)
	import_vbox.add_child(import_top_margin)

	var import_top_vbox: VBoxContainer = VBoxContainer.new()
	import_top_vbox.add_theme_constant_override("separation", 16)
	import_top_margin.add_child(import_top_vbox)

	_browse_button = Button.new()
	_browse_button.name = "ImportSongButton"
	_browse_button.text = "IMPORTAR CANCIÓN DEL DISPOSITIVO"
	_browse_button.custom_minimum_size = Vector2(0.0, 92.0)
	_browse_button.add_theme_font_size_override("font_size", 36)
	_browse_button.add_theme_color_override("font_color", COLOR_TEXT_ACTIVE)
	_apply_stylebox_to_button(_browse_button, _style_option_active)
	_browse_button.pressed.connect(_on_browse_button_pressed)
	import_top_vbox.add_child(_browse_button)

	_import_status_label = Label.new()
	_import_status_label.name = "ImportStatusLabel"
	_import_status_label.text = ""
	_import_status_label.visible = false
	_import_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_import_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_import_status_label.add_theme_font_size_override("font_size", 28)
	_import_status_label.add_theme_color_override("font_color", COLOR_TEXT_GOLD)
	import_top_vbox.add_child(_import_status_label)

	var imported_header: Label = Label.new()
	imported_header.name = "ImportedHeaderLabel"
	imported_header.text = "CANCIONES IMPORTADAS / RECIENTES"
	imported_header.add_theme_font_size_override("font_size", SECTION_FONT_SIZE)
	imported_header.add_theme_color_override("font_color", COLOR_TEXT_INACTIVE)
	import_top_vbox.add_child(imported_header)

	import_vbox.add_child(_create_white_divider("ImportSectionDivider", 24))

	_import_scroll = ScrollContainer.new()
	_import_scroll.name = "ImportedListScroll"
	_import_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_import_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	import_vbox.add_child(_import_scroll)

	_import_list_vbox = VBoxContainer.new()
	_import_list_vbox.name = "ImportedListVBox"
	_import_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_import_list_vbox.add_theme_constant_override("separation", 0)
	_import_scroll.add_child(_import_list_vbox)
	_configure_touch_scroll_container(_import_scroll)

	# Tab 3: AJUSTES (wrapped in ScrollContainer for touch scrolling and future growth)
	_settings_scroll = ScrollContainer.new()
	_settings_scroll.name = "SettingsTabScroll"
	_settings_scroll.visible = false
	_tab_content_viewport.add_child(_settings_scroll)
	_settings_scroll.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_settings_tab_container = _settings_scroll

	var settings_margin: MarginContainer = MarginContainer.new()
	settings_margin.name = "SettingsTabContainer"
	settings_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	settings_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settings_margin.add_theme_constant_override("margin_left", 28)
	settings_margin.add_theme_constant_override("margin_right", 28)
	settings_margin.add_theme_constant_override("margin_top", 28)
	settings_margin.add_theme_constant_override("margin_bottom", 28)
	_settings_scroll.add_child(settings_margin)

	var settings_vbox: VBoxContainer = VBoxContainer.new()
	settings_vbox.name = "SettingsContentVBox"
	settings_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settings_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	settings_vbox.add_theme_constant_override("separation", 28)
	settings_margin.add_child(settings_vbox)

	# Desktop-only display section (visible exclusively on Windows/PC, hidden on Android)
	_desktop_display_section = VBoxContainer.new()
	_desktop_display_section.name = "SettingsDesktopDisplaySection"
	_desktop_display_section.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_desktop_display_section.add_theme_constant_override("separation", 22)
	_desktop_display_section.visible = UiSfxPlayer.is_desktop_platform()
	settings_vbox.add_child(_desktop_display_section)

	var display_header: Label = Label.new()
	display_header.name = "SettingsDisplayHeader"
	display_header.text = "PANTALLA (PC · F11 / ALT+ENTER)"
	display_header.add_theme_font_size_override("font_size", SETTINGS_LABEL_FONT_SIZE)
	display_header.add_theme_color_override("font_color", COLOR_TEXT_ACCENT)
	_desktop_display_section.add_child(display_header)

	_fullscreen_toggle_button = Button.new()
	_fullscreen_toggle_button.name = "FullscreenToggleButton"
	_fullscreen_toggle_button.text = "PANTALLA COMPLETA: DESACTIVADA"
	_fullscreen_toggle_button.custom_minimum_size = Vector2(0.0, 90.0)
	_fullscreen_toggle_button.add_theme_font_size_override("font_size", 38)
	_fullscreen_toggle_button.pressed.connect(_on_fullscreen_toggle_pressed)
	_desktop_display_section.add_child(_fullscreen_toggle_button)

	_desktop_display_section.add_child(_create_white_divider("SettingsDivider_Display", 0))

	var settings_header: Label = Label.new()
	settings_header.name = "SettingsBgmHeader"
	settings_header.text = "MÚSICA DE FONDO DEL MENÚ (BGM)"
	settings_header.add_theme_font_size_override("font_size", SETTINGS_LABEL_FONT_SIZE)
	settings_header.add_theme_color_override("font_color", COLOR_TEXT_ACCENT)
	settings_vbox.add_child(settings_header)

	_bgm_toggle_button = Button.new()
	_bgm_toggle_button.name = "BgmToggleButton"
	_bgm_toggle_button.text = "BGM: ACTIVADO"
	_bgm_toggle_button.custom_minimum_size = Vector2(0.0, 90.0)
	_bgm_toggle_button.add_theme_font_size_override("font_size", 38)
	_bgm_toggle_button.pressed.connect(_on_bgm_toggle_pressed)
	settings_vbox.add_child(_bgm_toggle_button)

	settings_vbox.add_child(_create_white_divider("SettingsDivider_0", 0))

	_bgm_track_label = Label.new()
	_bgm_track_label.name = "BgmTrackLabel"
	_bgm_track_label.text = "PISTA ACTUAL: Sin BGM"
	_bgm_track_label.clip_text = true
	_bgm_track_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_bgm_track_label.add_theme_font_size_override("font_size", SETTINGS_LABEL_FONT_SIZE)
	_bgm_track_label.add_theme_color_override("font_color", COLOR_TEXT_ACTIVE)
	settings_vbox.add_child(_bgm_track_label)

	var bgm_nav_row: HBoxContainer = HBoxContainer.new()
	bgm_nav_row.name = "BgmNavRow"
	bgm_nav_row.add_theme_constant_override("separation", 14)
	settings_vbox.add_child(bgm_nav_row)

	_bgm_prev_button = _create_option_button("BgmPrevButton", "< ANTERIOR")
	_bgm_prev_button.pressed.connect(_on_bgm_prev_pressed)
	_apply_stylebox_to_button(_bgm_prev_button, _style_option_inactive)
	bgm_nav_row.add_child(_bgm_prev_button)

	_bgm_next_button = _create_option_button("BgmNextButton", "SIGUIENTE >")
	_bgm_next_button.pressed.connect(_on_bgm_next_pressed)
	_apply_stylebox_to_button(_bgm_next_button, _style_option_inactive)
	bgm_nav_row.add_child(_bgm_next_button)

	settings_vbox.add_child(_create_white_divider("SettingsDivider_1", 0))

	_bgm_mode_button = Button.new()
	_bgm_mode_button.name = "BgmModeButton"
	_bgm_mode_button.text = "MODO: AUTO"
	_bgm_mode_button.custom_minimum_size = Vector2(0.0, 88.0)
	_bgm_mode_button.add_theme_font_size_override("font_size", 36)
	_bgm_mode_button.pressed.connect(_on_bgm_mode_pressed)
	settings_vbox.add_child(_bgm_mode_button)

	settings_vbox.add_child(_create_white_divider("SettingsDivider_2", 0))

	var particles_header: Label = Label.new()
	particles_header.name = "SettingsParticlesHeader"
	particles_header.text = "PARTÍCULAS REACTIVAS"
	particles_header.add_theme_font_size_override("font_size", SETTINGS_LABEL_FONT_SIZE)
	particles_header.add_theme_color_override("font_color", COLOR_TEXT_ACCENT)
	settings_vbox.add_child(particles_header)

	var particles_type_label: Label = Label.new()
	particles_type_label.name = "ParticlesTypeLabel"
	particles_type_label.text = "TIPO DE PARTÍCULAS"
	particles_type_label.add_theme_font_size_override("font_size", 30)
	particles_type_label.add_theme_color_override("font_color", COLOR_TEXT_INACTIVE)
	settings_vbox.add_child(particles_type_label)

	_particles_type_buttons.clear()
	var particle_type_rows: Array[PackedStringArray] = [
		PackedStringArray([ReactiveParticlesConfig.TYPE_NONE, ReactiveParticlesConfig.TYPE_CIRCLES]),
		PackedStringArray([ReactiveParticlesConfig.TYPE_SQUARES, ReactiveParticlesConfig.TYPE_MIST]),
		PackedStringArray([ReactiveParticlesConfig.TYPE_SPARKLES, ReactiveParticlesConfig.TYPE_SHOOTING_STARS]),
	]
	for row_idx: int in range(particle_type_rows.size()):
		var type_row: HBoxContainer = HBoxContainer.new()
		type_row.name = "ParticlesTypeRow%d" % (row_idx + 1)
		type_row.add_theme_constant_override("separation", 12)
		settings_vbox.add_child(type_row)

		var row_ids: PackedStringArray = particle_type_rows[row_idx]
		for col_idx: int in range(row_ids.size()):
			var type_id: String = row_ids[col_idx]
			var type_btn: Button = _create_compact_settings_button(
				"ParticlesType_%s" % type_id,
				ReactiveParticlesConfig.type_to_label(type_id)
			)
			type_btn.pressed.connect(_on_particles_type_selected.bind(type_id))
			type_row.add_child(type_btn)
			_particles_type_buttons[type_id] = type_btn

	_particles_density_label = Label.new()
	_particles_density_label.name = "ParticlesDensityLabel"
	_particles_density_label.text = "DENSIDAD"
	_particles_density_label.add_theme_font_size_override("font_size", 30)
	_particles_density_label.add_theme_color_override("font_color", COLOR_TEXT_INACTIVE)
	settings_vbox.add_child(_particles_density_label)

	_particles_density_buttons.clear()
	_particles_density_row = HBoxContainer.new()
	_particles_density_row.name = "ParticlesDensityRow"
	_particles_density_row.add_theme_constant_override("separation", 12)
	settings_vbox.add_child(_particles_density_row)

	for d_idx: int in range(ReactiveParticlesConfig.SUPPORTED_LEVELS.size()):
		var d_id: String = ReactiveParticlesConfig.SUPPORTED_LEVELS[d_idx]
		var d_btn: Button = _create_compact_settings_button(
			"ParticlesDensity_%s" % d_id,
			ReactiveParticlesConfig.level_to_label(d_id)
		)
		d_btn.pressed.connect(_on_particles_density_selected.bind(d_id))
		_particles_density_row.add_child(d_btn)
		_particles_density_buttons[d_id] = d_btn

	_particles_reactivity_label = Label.new()
	_particles_reactivity_label.name = "ParticlesReactivityLabel"
	_particles_reactivity_label.text = "REACCIÓN MUSICAL"
	_particles_reactivity_label.add_theme_font_size_override("font_size", 30)
	_particles_reactivity_label.add_theme_color_override("font_color", COLOR_TEXT_INACTIVE)
	settings_vbox.add_child(_particles_reactivity_label)

	_particles_reactivity_buttons.clear()
	_particles_reactivity_row = HBoxContainer.new()
	_particles_reactivity_row.name = "ParticlesReactivityRow"
	_particles_reactivity_row.add_theme_constant_override("separation", 12)
	settings_vbox.add_child(_particles_reactivity_row)

	for r_idx: int in range(ReactiveParticlesConfig.SUPPORTED_LEVELS.size()):
		var r_id: String = ReactiveParticlesConfig.SUPPORTED_LEVELS[r_idx]
		var r_btn: Button = _create_compact_settings_button(
			"ParticlesReactivity_%s" % r_id,
			ReactiveParticlesConfig.level_to_label(r_id)
		)
		r_btn.pressed.connect(_on_particles_reactivity_selected.bind(r_id))
		_particles_reactivity_row.add_child(r_btn)
		_particles_reactivity_buttons[r_id] = r_btn

	settings_vbox.add_child(_create_white_divider("SettingsDivider_3", 0))

	var bg_header: Label = Label.new()
	bg_header.name = "SettingsBackgroundHeader"
	bg_header.text = "FONDO REACTIVO"
	bg_header.add_theme_font_size_override("font_size", SETTINGS_LABEL_FONT_SIZE)
	bg_header.add_theme_color_override("font_color", COLOR_TEXT_ACCENT)
	settings_vbox.add_child(bg_header)

	var bg_style_label: Label = Label.new()
	bg_style_label.name = "BackgroundStyleLabel"
	bg_style_label.text = "ESTILO DE FONDO"
	bg_style_label.add_theme_font_size_override("font_size", 30)
	bg_style_label.add_theme_color_override("font_color", COLOR_TEXT_INACTIVE)
	settings_vbox.add_child(bg_style_label)

	_bg_style_buttons.clear()
	var bg_style_rows: Array[PackedStringArray] = [
		PackedStringArray([
			ReactiveBackgroundConfig.STYLE_CLASSIC,
			ReactiveBackgroundConfig.STYLE_NEBULA,
			ReactiveBackgroundConfig.STYLE_AURORA,
		]),
		PackedStringArray([
			ReactiveBackgroundConfig.STYLE_ECLIPSE,
			ReactiveBackgroundConfig.STYLE_POLYGON,
		]),
	]
	for bg_row_idx: int in range(bg_style_rows.size()):
		var bg_row: HBoxContainer = HBoxContainer.new()
		bg_row.name = "BackgroundStyleRow%d" % (bg_row_idx + 1)
		bg_row.add_theme_constant_override("separation", 12)
		settings_vbox.add_child(bg_row)

		var row_styles: PackedStringArray = bg_style_rows[bg_row_idx]
		for col_idx: int in range(row_styles.size()):
			var b_id: String = row_styles[col_idx]
			var b_btn: Button = _create_compact_settings_button(
				"BackgroundStyle_%s" % b_id,
				ReactiveBackgroundConfig.style_to_label(b_id)
			)
			b_btn.pressed.connect(_on_bg_style_selected.bind(b_id))
			bg_row.add_child(b_btn)
			_bg_style_buttons[b_id] = b_btn

	var bg_react_label: Label = Label.new()
	bg_react_label.name = "BackgroundReactivityLabel"
	bg_react_label.text = "INTENSIDAD MUSICAL DEL FONDO"
	bg_react_label.add_theme_font_size_override("font_size", 30)
	bg_react_label.add_theme_color_override("font_color", COLOR_TEXT_INACTIVE)
	settings_vbox.add_child(bg_react_label)

	_bg_reactivity_buttons.clear()
	var bg_react_row: HBoxContainer = HBoxContainer.new()
	bg_react_row.name = "BackgroundReactivityRow"
	bg_react_row.add_theme_constant_override("separation", 12)
	settings_vbox.add_child(bg_react_row)

	for br_idx: int in range(ReactiveBackgroundConfig.SUPPORTED_LEVELS.size()):
		var br_id: String = ReactiveBackgroundConfig.SUPPORTED_LEVELS[br_idx]
		var br_btn: Button = _create_compact_settings_button(
			"BackgroundReactivity_%s" % br_id,
			ReactiveBackgroundConfig.level_to_label(br_id)
		)
		br_btn.pressed.connect(_on_bg_reactivity_selected.bind(br_id))
		bg_react_row.add_child(br_btn)
		_bg_reactivity_buttons[br_id] = br_btn

	settings_vbox.add_child(_create_white_divider("SettingsDivider_4", 0))

	var hit_fx_header: Label = Label.new()
	hit_fx_header.name = "SettingsHitEffectHeader"
	hit_fx_header.text = "EFECTO DE ACIERTO"
	hit_fx_header.add_theme_font_size_override("font_size", SETTINGS_LABEL_FONT_SIZE)
	hit_fx_header.add_theme_color_override("font_color", COLOR_TEXT_ACCENT)
	settings_vbox.add_child(hit_fx_header)

	_hit_effect_buttons.clear()
	var hit_fx_row: HBoxContainer = HBoxContainer.new()
	hit_fx_row.name = "HitEffectRow"
	hit_fx_row.add_theme_constant_override("separation", 10)
	settings_vbox.add_child(hit_fx_row)

	for hf_idx: int in range(GameplayEffectsConfig.SUPPORTED_HIT_EFFECTS.size()):
		var hf_id: String = GameplayEffectsConfig.SUPPORTED_HIT_EFFECTS[hf_idx]
		var hf_btn: Button = _create_compact_settings_button(
			"HitEffect_%s" % hf_id,
			GameplayEffectsConfig.hit_effect_to_label(hf_id)
		)
		hf_btn.add_theme_font_size_override("font_size", 28)
		hf_btn.pressed.connect(_on_hit_effect_selected.bind(hf_id))
		hit_fx_row.add_child(hf_btn)
		_hit_effect_buttons[hf_id] = hf_btn

	settings_vbox.add_child(_create_white_divider("SettingsDivider_5", 0))

	var vanish_fx_header: Label = Label.new()
	vanish_fx_header.name = "SettingsVanishEffectHeader"
	vanish_fx_header.text = "EFECTO DE IMPACTO"
	vanish_fx_header.add_theme_font_size_override("font_size", SETTINGS_LABEL_FONT_SIZE)
	vanish_fx_header.add_theme_color_override("font_color", COLOR_TEXT_ACCENT)
	settings_vbox.add_child(vanish_fx_header)

	_vanish_effect_buttons.clear()
	var vanish_rows: Array[PackedStringArray] = [
		PackedStringArray([
			GameplayEffectsConfig.VANISH_FIREWORK,
			GameplayEffectsConfig.VANISH_ZOOM_FADE,
			GameplayEffectsConfig.VANISH_FRACTURE,
		]),
		PackedStringArray([
			GameplayEffectsConfig.VANISH_WAVE,
			GameplayEffectsConfig.VANISH_DOUBLE_DIAMOND,
			GameplayEffectsConfig.VANISH_MUSICAL_NOTE,
		]),
	]
	for vf_row_idx: int in range(vanish_rows.size()):
		var vanish_fx_row: HBoxContainer = HBoxContainer.new()
		vanish_fx_row.name = "VanishEffectRow" if vf_row_idx == 0 else "VanishEffectRow%d" % (vf_row_idx + 1)
		vanish_fx_row.add_theme_constant_override("separation", 10)
		settings_vbox.add_child(vanish_fx_row)

		var row_ids: PackedStringArray = vanish_rows[vf_row_idx]
		for vf_col_idx: int in range(row_ids.size()):
			var vf_id: String = row_ids[vf_col_idx]
			var vf_btn: Button = _create_compact_settings_button(
				"VanishEffect_%s" % vf_id,
				GameplayEffectsConfig.vanish_effect_to_label(vf_id)
			)
			vf_btn.add_theme_font_size_override("font_size", 26)
			vf_btn.pressed.connect(_on_vanish_effect_selected.bind(vf_id))
			vanish_fx_row.add_child(vf_btn)
			_vanish_effect_buttons[vf_id] = vf_btn

	settings_vbox.add_child(_create_white_divider("SettingsDivider_6", 0))

	var touch_fx_header: Label = Label.new()
	touch_fx_header.name = "SettingsTouchEffectHeader"
	touch_fx_header.text = "EFECTO TÁCTIL (MENÚ)"
	touch_fx_header.add_theme_font_size_override("font_size", SETTINGS_LABEL_FONT_SIZE)
	touch_fx_header.add_theme_color_override("font_color", COLOR_TEXT_ACCENT)
	settings_vbox.add_child(touch_fx_header)

	_touch_effect_buttons.clear()
	var touch_fx_row: HBoxContainer = HBoxContainer.new()
	touch_fx_row.name = "TouchEffectRow"
	touch_fx_row.add_theme_constant_override("separation", 10)
	settings_vbox.add_child(touch_fx_row)

	for tf_idx: int in range(GameplayEffectsConfig.SUPPORTED_TOUCH_EFFECTS.size()):
		var tf_id: String = GameplayEffectsConfig.SUPPORTED_TOUCH_EFFECTS[tf_idx]
		var tf_btn: Button = _create_compact_settings_button(
			"TouchEffect_%s" % tf_id,
			GameplayEffectsConfig.touch_effect_to_label(tf_id)
		)
		tf_btn.add_theme_font_size_override("font_size", 26)
		tf_btn.pressed.connect(_on_touch_effect_selected.bind(tf_id))
		touch_fx_row.add_child(tf_btn)
		_touch_effect_buttons[tf_id] = tf_btn

	_configure_touch_scroll_container(_settings_scroll)


func _build_release_bell_and_modal_ui() -> void:
	# Matching top-right bell button on the Title Screen (clear of hero title/play button)
	_title_release_bell_button = Button.new()
	_title_release_bell_button.name = "TitleReleaseNotesBellButton"
	_title_release_bell_button.text = ""
	_title_release_bell_button.tooltip_text = "Notas de versión"
	_title_release_bell_button.focus_mode = Control.FOCUS_NONE
	_title_release_bell_button.add_theme_stylebox_override("normal", _style_bell_normal)
	_title_release_bell_button.add_theme_stylebox_override("hover", _style_bell_hover)
	_title_release_bell_button.add_theme_stylebox_override("pressed", _style_bell_hover)
	_title_release_bell_button.pressed.connect(_on_release_bell_pressed)
	if _title_screen_container != null:
		_title_screen_container.add_child(_title_release_bell_button)

	_title_release_bell_icon = Control.new()
	_title_release_bell_icon.name = "TitleReleaseBellVectorIcon"
	_title_release_bell_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_release_bell_icon.draw.connect(_draw_title_release_bell_icon)
	_title_release_bell_button.add_child(_title_release_bell_icon)
	_title_release_bell_icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_release_modal_backdrop = ColorRect.new()
	_release_modal_backdrop.name = "ReleaseNotesModalBackdrop"
	_release_modal_backdrop.color = Color(0.01, 0.02, 0.05, 0.82)
	_release_modal_backdrop.visible = false
	_release_modal_backdrop.z_index = RELEASE_MODAL_Z_INDEX
	_release_modal_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_release_modal_backdrop.gui_input.connect(_on_release_modal_backdrop_gui_input)
	_safe_container.add_child(_release_modal_backdrop)

	_release_modal_panel = Panel.new()
	_release_modal_panel.name = "ReleaseNotesModalPanel"
	_release_modal_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_release_modal_panel.add_theme_stylebox_override("panel", _style_modal_panel)
	_release_modal_backdrop.add_child(_release_modal_panel)

	_release_modal_root_vbox = VBoxContainer.new()
	_release_modal_root_vbox.name = "ReleaseNotesModalRootVBox"
	_release_modal_root_vbox.add_theme_constant_override("separation", 18)
	_release_modal_panel.add_child(_release_modal_root_vbox)

	_release_modal_title_label = Label.new()
	_release_modal_title_label.name = "ReleaseNotesTitleLabel"
	_release_modal_title_label.text = "NOTAS DE VERSIÓN"
	_release_modal_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_release_modal_title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_release_modal_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_release_modal_title_label.add_theme_font_size_override("font_size", MODAL_TITLE_FONT_SIZE)
	_release_modal_title_label.add_theme_color_override("font_color", COLOR_TEXT_ACCENT)
	_release_modal_root_vbox.add_child(_release_modal_title_label)

	_release_modal_root_vbox.add_child(_create_white_divider("ReleaseNotesDivider_0", 0))

	_release_modal_scroll = ScrollContainer.new()
	_release_modal_scroll.name = "ReleaseNotesModalScroll"
	_release_modal_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_release_modal_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_release_modal_root_vbox.add_child(_release_modal_scroll)

	_release_modal_vbox = VBoxContainer.new()
	_release_modal_vbox.name = "ReleaseNotesModalVBox"
	_release_modal_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_release_modal_vbox.add_theme_constant_override("separation", 20)
	_release_modal_scroll.add_child(_release_modal_vbox)

	var readable_font: SystemFont = _ensure_release_modal_readable_font()

	_release_welcome_title_label = Label.new()
	_release_welcome_title_label.name = "ReleaseWelcomeTitleLabel"
	_release_welcome_title_label.text = RELEASE_WELCOME_TITLE_FMT % get_local_app_version()
	_release_welcome_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_release_welcome_title_label.add_theme_font_override(&"font", readable_font)
	_release_welcome_title_label.add_theme_font_size_override("font_size", 36)
	_release_welcome_title_label.add_theme_color_override("font_color", COLOR_TEXT_GOLD)
	_release_modal_vbox.add_child(_release_welcome_title_label)

	_release_welcome_body_label = Label.new()
	_release_welcome_body_label.name = "ReleaseWelcomeBodyLabel"
	_release_welcome_body_label.text = RELEASE_WELCOME_GUIDE_TEXT
	_release_welcome_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_release_welcome_body_label.add_theme_font_override(&"font", readable_font)
	_release_welcome_body_label.add_theme_font_size_override("font_size", 30)
	_release_welcome_body_label.add_theme_color_override("font_color", COLOR_TEXT_ACTIVE)
	_release_welcome_body_label.add_theme_constant_override("line_spacing", 8)
	_release_modal_vbox.add_child(_release_welcome_body_label)

	_release_modal_vbox.add_child(_create_white_divider("ReleaseNotesDivider_1", 0))

	_release_notes_heading_label = Label.new()
	_release_notes_heading_label.name = "ReleaseNotesHeadingLabel"
	_release_notes_heading_label.text = "NOTAS DE LA VERSIÓN (v%s)" % get_local_app_version()
	_release_notes_heading_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_release_notes_heading_label.add_theme_font_override(&"font", readable_font)
	_release_notes_heading_label.add_theme_font_size_override("font_size", 34)
	_release_notes_heading_label.add_theme_color_override("font_color", COLOR_TEXT_ACCENT)
	_release_modal_vbox.add_child(_release_notes_heading_label)

	_release_notes_body_label = RichTextLabel.new()
	_release_notes_body_label.name = "ReleaseNotesBodyLabel"
	_release_notes_body_label.bbcode_enabled = true
	_release_notes_body_label.fit_content = true
	_release_notes_body_label.scroll_active = false
	_release_notes_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_release_notes_body_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_release_notes_body_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_apply_release_notes_body_theme()
	_release_notes_body_label.text = _markdown_to_bbcode(DEFAULT_RELEASE_NOTES_SUMMARY)
	_release_modal_vbox.add_child(_release_notes_body_label)

	_release_download_button = Button.new()
	_release_download_button.name = "ReleaseDownloadUpdateButton"
	_release_download_button.text = "DESCARGAR ACTUALIZACIÓN"
	_release_download_button.visible = false
	_release_download_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_release_download_button.custom_minimum_size = Vector2(0.0, PLAY_BUTTON_HEIGHT_PX)
	_release_download_button.add_theme_font_size_override("font_size", 34)
	_release_download_button.add_theme_color_override("font_color", COLOR_TEXT_ACTIVE)
	_apply_stylebox_to_button(_release_download_button, _style_play_cta)
	_release_download_button.pressed.connect(_on_release_download_pressed)
	_release_modal_vbox.add_child(_release_download_button)

	_release_modal_root_vbox.add_child(_create_white_divider("ReleaseNotesDivider_2", 0))

	# Fixed bottom action bar: MARCAR LEÍDO + CERRAR
	var footer_row: HBoxContainer = HBoxContainer.new()
	footer_row.name = "ReleaseNotesFooterRow"
	footer_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer_row.add_theme_constant_override("separation", 14)
	_release_modal_root_vbox.add_child(footer_row)

	_release_mark_read_button = Button.new()
	_release_mark_read_button.name = "ReleaseNotesMarkReadButton"
	_release_mark_read_button.text = "MARCAR LEÍDO"
	_release_mark_read_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_release_mark_read_button.custom_minimum_size = Vector2(0.0, 82.0)
	_release_mark_read_button.add_theme_font_size_override("font_size", 30)
	_release_mark_read_button.add_theme_color_override("font_color", COLOR_TEXT_ACTIVE)
	_apply_stylebox_to_button(_release_mark_read_button, _style_option_active)
	_release_mark_read_button.pressed.connect(mark_current_release_as_read)
	footer_row.add_child(_release_mark_read_button)

	_release_modal_close_button = Button.new()
	_release_modal_close_button.name = "ReleaseNotesCloseButton"
	_release_modal_close_button.text = "CERRAR"
	_release_modal_close_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_release_modal_close_button.custom_minimum_size = Vector2(0.0, 82.0)
	_release_modal_close_button.add_theme_font_size_override("font_size", 30)
	_release_modal_close_button.add_theme_color_override("font_color", COLOR_TEXT_INACTIVE)
	_apply_stylebox_to_button(_release_modal_close_button, _style_option_inactive)
	_release_modal_close_button.pressed.connect(close_release_notes_modal)
	footer_row.add_child(_release_modal_close_button)

	_configure_touch_scroll_container(_release_modal_scroll)


func _build_song_setup_modal_ui() -> void:
	_song_modal_backdrop = ColorRect.new()
	_song_modal_backdrop.name = "SongModalBackdrop"
	_song_modal_backdrop.color = Color(0.01, 0.02, 0.05, 0.80)
	_song_modal_backdrop.visible = false
	_song_modal_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_song_modal_backdrop.gui_input.connect(_on_modal_backdrop_gui_input)
	_safe_container.add_child(_song_modal_backdrop)

	_song_modal_panel = Panel.new()
	_song_modal_panel.name = "SongModalPanel"
	_song_modal_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_song_modal_panel.add_theme_stylebox_override("panel", _style_modal_panel)
	_song_modal_backdrop.add_child(_song_modal_panel)

	_modal_scroll = ScrollContainer.new()
	_modal_scroll.name = "SongModalScroll"
	_song_modal_panel.add_child(_modal_scroll)

	_modal_vbox = VBoxContainer.new()
	_modal_vbox.name = "SongModalVBox"
	_modal_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_modal_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_modal_vbox.add_theme_constant_override("separation", 18)
	_modal_scroll.add_child(_modal_vbox)

	var header_row: HBoxContainer = HBoxContainer.new()
	header_row.name = "ModalHeaderRow"
	header_row.add_theme_constant_override("separation", 12)
	_modal_vbox.add_child(header_row)

	_modal_song_title_label = Label.new()
	_modal_song_title_label.name = "ModalSongTitleLabel"
	_modal_song_title_label.text = "Canción"
	_modal_song_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_modal_song_title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_modal_song_title_label.clip_text = true
	_modal_song_title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_modal_song_title_label.add_theme_font_size_override("font_size", MODAL_TITLE_FONT_SIZE)
	_modal_song_title_label.add_theme_color_override("font_color", COLOR_TEXT_ACTIVE)
	header_row.add_child(_modal_song_title_label)

	_modal_close_button = Button.new()
	_modal_close_button.name = "ModalCloseButton"
	_modal_close_button.text = "CERRAR"
	_modal_close_button.custom_minimum_size = Vector2(168.0, 72.0)
	_modal_close_button.add_theme_font_size_override("font_size", 30)
	_apply_stylebox_to_button(_modal_close_button, _style_option_inactive)
	_modal_close_button.pressed.connect(close_song_setup_modal)
	header_row.add_child(_modal_close_button)

	_modal_record_row = HBoxContainer.new()
	_modal_record_row.name = "ModalRecordRow"
	_modal_record_row.add_theme_constant_override("separation", 14)
	_modal_vbox.add_child(_modal_record_row)

	_modal_record_label = Label.new()
	_modal_record_label.name = "ModalRecordLabel"
	_modal_record_label.text = "SIN RÉCORD TODAVÍA"
	_modal_record_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_modal_record_label.add_theme_font_size_override("font_size", MODAL_RECORD_FONT_SIZE)
	_modal_record_row.add_child(_modal_record_label)

	_modal_record_rank_label = Label.new()
	_modal_record_rank_label.name = "ModalRecordRankLabel"
	_modal_record_rank_label.text = "--"
	_modal_record_rank_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UiFontRegistry.apply_neon_rank_style(_modal_record_rank_label, "--", MODAL_RANK_FONT_SIZE)
	_modal_record_row.add_child(_modal_record_rank_label)

	_modal_record_detail_label = Label.new()
	_modal_record_detail_label.name = "ModalRecordDetailLabel"
	_modal_record_detail_label.text = ""
	_modal_record_detail_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_modal_record_detail_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_modal_record_detail_label.clip_text = true
	_modal_record_detail_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_modal_record_detail_label.add_theme_font_size_override("font_size", MODAL_RECORD_FONT_SIZE)
	_modal_record_row.add_child(_modal_record_detail_label)

	var diff_header: Label = Label.new()
	diff_header.text = "DIFICULTAD"
	diff_header.add_theme_font_size_override("font_size", SECTION_FONT_SIZE)
	diff_header.add_theme_color_override("font_color", COLOR_TEXT_ACCENT)
	_modal_vbox.add_child(diff_header)

	var diff_row: HBoxContainer = HBoxContainer.new()
	diff_row.name = "ModalDifficultyRow"
	diff_row.add_theme_constant_override("separation", 12)
	_modal_vbox.add_child(diff_row)

	_diff_easy_button = _create_option_button("DiffEasyButton", "FÁCIL")
	_diff_easy_button.pressed.connect(select_difficulty.bind(AutoChartGenerator.Difficulty.EASY))
	diff_row.add_child(_diff_easy_button)

	_diff_normal_button = _create_option_button("DiffNormalButton", "NORMAL")
	_diff_normal_button.pressed.connect(select_difficulty.bind(AutoChartGenerator.Difficulty.NORMAL))
	diff_row.add_child(_diff_normal_button)

	_diff_hard_button = _create_option_button("DiffHardButton", "DIFÍCIL")
	_diff_hard_button.pressed.connect(select_difficulty.bind(AutoChartGenerator.Difficulty.HARD))
	diff_row.add_child(_diff_hard_button)

	var mode_header: Label = Label.new()
	mode_header.text = "MODO DE NOTAS"
	mode_header.add_theme_font_size_override("font_size", SECTION_FONT_SIZE)
	mode_header.add_theme_color_override("font_color", COLOR_TEXT_ACCENT)
	_modal_vbox.add_child(mode_header)

	var mode_row_1: HBoxContainer = HBoxContainer.new()
	mode_row_1.name = "ModalNoteModeRow1"
	mode_row_1.add_theme_constant_override("separation", 12)
	_modal_vbox.add_child(mode_row_1)

	_mode_tap_hold_button = _create_option_button("ModeTapHoldButton", "TAP + HOLD")
	_mode_tap_hold_button.add_theme_font_size_override("font_size", 30)
	_mode_tap_hold_button.pressed.connect(select_note_type_mode.bind(AutoChartGenerator.NoteTypeMode.TAP_AND_HOLD))
	mode_row_1.add_child(_mode_tap_hold_button)

	_mode_tap_only_button = _create_option_button("ModeTapOnlyButton", "SOLO TAP")
	_mode_tap_only_button.add_theme_font_size_override("font_size", 30)
	_mode_tap_only_button.pressed.connect(select_note_type_mode.bind(AutoChartGenerator.NoteTypeMode.TAP_ONLY))
	mode_row_1.add_child(_mode_tap_only_button)

	var mode_row_2: HBoxContainer = HBoxContainer.new()
	mode_row_2.name = "ModalNoteModeRow2"
	mode_row_2.add_theme_constant_override("separation", 12)
	_modal_vbox.add_child(mode_row_2)

	_mode_double_tap_button = _create_option_button("ModeDoubleTapButton", "DOBLE TAP")
	_mode_double_tap_button.add_theme_font_size_override("font_size", 30)
	_mode_double_tap_button.pressed.connect(select_note_type_mode.bind(AutoChartGenerator.NoteTypeMode.DOUBLE_TAP))
	mode_row_2.add_child(_mode_double_tap_button)

	_mode_hold_double_tap_button = _create_option_button("ModeHoldDoubleTapButton", "HOLD + DOBLE TAP")
	_mode_hold_double_tap_button.add_theme_font_size_override("font_size", 28)
	_mode_hold_double_tap_button.pressed.connect(select_note_type_mode.bind(AutoChartGenerator.NoteTypeMode.HOLD_AND_DOUBLE_TAP))
	mode_row_2.add_child(_mode_hold_double_tap_button)

	var speed_header: Label = Label.new()
	speed_header.text = "VELOCIDAD"
	speed_header.add_theme_font_size_override("font_size", SECTION_FONT_SIZE)
	speed_header.add_theme_color_override("font_color", COLOR_TEXT_ACCENT)
	_modal_vbox.add_child(speed_header)

	var speed_row: HBoxContainer = HBoxContainer.new()
	speed_row.name = "ModalSpeedRow"
	speed_row.add_theme_constant_override("separation", 12)
	_modal_vbox.add_child(speed_row)

	_speed_1x_button = _create_option_button("Speed1xButton", "1x")
	_speed_1x_button.pressed.connect(select_speed_multiplier.bind(1))
	speed_row.add_child(_speed_1x_button)

	_speed_2x_button = _create_option_button("Speed2xButton", "2x")
	_speed_2x_button.pressed.connect(select_speed_multiplier.bind(2))
	speed_row.add_child(_speed_2x_button)

	_speed_3x_button = _create_option_button("Speed3xButton", "3x")
	_speed_3x_button.pressed.connect(select_speed_multiplier.bind(3))
	speed_row.add_child(_speed_3x_button)

	_speed_4x_button = _create_option_button("Speed4xButton", "4x")
	_speed_4x_button.pressed.connect(select_speed_multiplier.bind(4))
	speed_row.add_child(_speed_4x_button)

	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_modal_vbox.add_child(spacer)

	_status_label = Label.new()
	_status_label.name = "StatusLabel"
	_status_label.text = ""
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_font_size_override("font_size", STATUS_FONT_SIZE)
	_status_label.add_theme_color_override("font_color", COLOR_TEXT_GOLD)
	_modal_vbox.add_child(_status_label)

	_play_button = Button.new()
	_play_button.name = "PlayButton"
	_play_button.text = "JUGAR"
	_play_button.custom_minimum_size = Vector2(0.0, PLAY_BUTTON_HEIGHT_PX)
	_play_button.add_theme_font_size_override("font_size", PRIMARY_BUTTON_FONT_SIZE)
	_play_button.add_theme_color_override("font_color", COLOR_TEXT_ACTIVE)
	_apply_stylebox_to_button(_play_button, _style_play_cta)
	_play_button.pressed.connect(_on_play_button_pressed)
	_modal_vbox.add_child(_play_button)

	_configure_touch_scroll_container(_modal_scroll)


func _build_exit_confirm_modal_ui() -> void:
	_exit_confirm_backdrop = ColorRect.new()
	_exit_confirm_backdrop.name = "ExitConfirmBackdrop"
	_exit_confirm_backdrop.color = Color(0.01, 0.02, 0.06, 0.84)
	_exit_confirm_backdrop.visible = false
	_exit_confirm_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_exit_confirm_backdrop.gui_input.connect(_on_exit_confirm_backdrop_gui_input)
	_safe_container.add_child(_exit_confirm_backdrop)

	_exit_confirm_panel = PanelContainer.new()
	_exit_confirm_panel.name = "ExitConfirmPanel"
	_exit_confirm_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_exit_confirm_panel.add_theme_stylebox_override("panel", _style_modal_panel)
	_exit_confirm_backdrop.add_child(_exit_confirm_panel)

	var exit_margin: MarginContainer = MarginContainer.new()
	exit_margin.name = "ExitConfirmMargin"
	exit_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	exit_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	exit_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	exit_margin.add_theme_constant_override("margin_left", 36)
	exit_margin.add_theme_constant_override("margin_right", 36)
	exit_margin.add_theme_constant_override("margin_top", 40)
	exit_margin.add_theme_constant_override("margin_bottom", 40)
	_exit_confirm_panel.add_child(exit_margin)

	var exit_vbox: VBoxContainer = VBoxContainer.new()
	exit_vbox.name = "ExitConfirmVBox"
	exit_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	exit_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	exit_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	exit_vbox.add_theme_constant_override("separation", 34)
	exit_margin.add_child(exit_vbox)

	_exit_confirm_title = Label.new()
	_exit_confirm_title.name = "ExitConfirmTitleLabel"
	_exit_confirm_title.text = "¿SALIR DE FEEL YOUR BEATS?"
	_exit_confirm_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_exit_confirm_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_exit_confirm_title.autowrap_mode = TextServer.AUTOWRAP_OFF
	_exit_confirm_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_exit_confirm_title.add_theme_font_size_override("font_size", 42)
	_exit_confirm_title.add_theme_color_override("font_color", COLOR_TEXT_ACTIVE)
	exit_vbox.add_child(_exit_confirm_title)

	var buttons_row: HBoxContainer = HBoxContainer.new()
	buttons_row.name = "ExitConfirmButtonsRow"
	buttons_row.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buttons_row.add_theme_constant_override("separation", 24)
	exit_vbox.add_child(buttons_row)

	_exit_cancel_button = Button.new()
	_exit_cancel_button.name = "ExitConfirmCancelButton"
	_exit_cancel_button.text = "CANCELAR"
	_exit_cancel_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_exit_cancel_button.custom_minimum_size = Vector2(0.0, 96.0)
	_exit_cancel_button.add_theme_font_size_override("font_size", 36)
	_exit_cancel_button.add_theme_color_override("font_color", COLOR_TEXT_ACTIVE)
	_apply_stylebox_to_button(_exit_cancel_button, _style_option_active)
	_exit_cancel_button.pressed.connect(_on_exit_confirm_cancel_pressed)
	buttons_row.add_child(_exit_cancel_button)

	_exit_confirm_button = Button.new()
	_exit_confirm_button.name = "ExitConfirmQuitButton"
	_exit_confirm_button.text = "SALIR"
	_exit_confirm_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_exit_confirm_button.custom_minimum_size = Vector2(0.0, 96.0)
	_exit_confirm_button.add_theme_font_size_override("font_size", 36)
	_exit_confirm_button.add_theme_color_override("font_color", COLOR_TEXT_ACTIVE)
	_apply_stylebox_to_button(_exit_confirm_button, _style_exit_danger)
	_exit_confirm_button.pressed.connect(_on_exit_confirm_quit_pressed)
	buttons_row.add_child(_exit_confirm_button)


func _build_loading_overlay_ui() -> void:
	_loading_overlay = ColorRect.new()
	_loading_overlay.name = "SongLoadingOverlay"
	_loading_overlay.color = Color(0.02, 0.03, 0.08, 0.84)
	_loading_overlay.visible = false
	_loading_overlay.z_index = LOADING_OVERLAY_Z_INDEX
	_loading_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_safe_container.add_child(_loading_overlay)

	_loading_panel = PanelContainer.new()
	_loading_panel.name = "SongLoadingPanel"
	_loading_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_loading_panel.add_theme_stylebox_override("panel", _style_modal_panel)
	_loading_overlay.add_child(_loading_panel)

	var panel_margin: MarginContainer = MarginContainer.new()
	panel_margin.name = "SongLoadingMargin"
	panel_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel_margin.add_theme_constant_override("margin_left", 36)
	panel_margin.add_theme_constant_override("margin_right", 36)
	panel_margin.add_theme_constant_override("margin_top", 36)
	panel_margin.add_theme_constant_override("margin_bottom", 34)
	_loading_panel.add_child(panel_margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.name = "SongLoadingVBox"
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 20)
	panel_margin.add_child(vbox)

	var spinner_center: CenterContainer = CenterContainer.new()
	spinner_center.name = "LoadingSpinnerCenter"
	spinner_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(spinner_center)

	_loading_spinner = Control.new()
	_loading_spinner.name = "LoadingSpinner"
	_loading_spinner.custom_minimum_size = Vector2(96.0, 96.0)
	_loading_spinner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loading_spinner.draw.connect(_draw_loading_spinner)
	spinner_center.add_child(_loading_spinner)

	_loading_title_label = Label.new()
	_loading_title_label.name = "LoadingTitleLabel"
	_loading_title_label.text = "PROCESANDO CANCIÓN..."
	_loading_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_title_label.add_theme_font_size_override("font_size", 40)
	_loading_title_label.add_theme_color_override("font_color", COLOR_TEXT_ACCENT)
	vbox.add_child(_loading_title_label)

	_loading_stage_label = Label.new()
	_loading_stage_label.name = "LoadingStageLabel"
	_loading_stage_label.text = "Analizando espectro y ritmo..."
	_loading_stage_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_stage_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_loading_stage_label.add_theme_font_size_override("font_size", 28)
	_loading_stage_label.add_theme_color_override("font_color", COLOR_TEXT_INACTIVE)
	vbox.add_child(_loading_stage_label)

	_loading_progress_track = Panel.new()
	_loading_progress_track.name = "LoadingProgressTrack"
	_loading_progress_track.custom_minimum_size = Vector2(0.0, 22.0)
	_loading_progress_track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_loading_progress_track.clip_contents = true
	_loading_progress_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loading_progress_track.add_theme_stylebox_override("panel", _style_loading_track)
	vbox.add_child(_loading_progress_track)

	_loading_progress_fill = Panel.new()
	_loading_progress_fill.name = "LoadingProgressFill"
	_loading_progress_fill.position = Vector2.ZERO
	_loading_progress_fill.size = Vector2(0.0, 22.0)
	_loading_progress_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loading_progress_fill.add_theme_stylebox_override("panel", _style_loading_fill)
	_loading_progress_track.add_child(_loading_progress_fill)

	_loading_percent_label = Label.new()
	_loading_percent_label.name = "LoadingPercentLabel"
	_loading_percent_label.text = "0%"
	_loading_percent_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_percent_label.add_theme_font_size_override("font_size", 28)
	_loading_percent_label.add_theme_color_override("font_color", COLOR_TEXT_ACTIVE)
	vbox.add_child(_loading_percent_label)


func _create_tab_button(p_name: String, p_text: String) -> Button:
	var btn: Button = Button.new()
	btn.name = p_name
	btn.text = p_text
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0.0, 84.0)
	btn.add_theme_font_size_override("font_size", TAB_FONT_SIZE)
	return btn


func _create_option_button(p_name: String, p_text: String) -> Button:
	var btn: Button = Button.new()
	btn.name = p_name
	btn.text = p_text
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0.0, MODAL_OPTION_HEIGHT_PX)
	btn.add_theme_font_size_override("font_size", MODAL_OPTION_FONT_SIZE)
	return btn


func _create_compact_settings_button(p_name: String, p_text: String) -> Button:
	var btn: Button = Button.new()
	btn.name = p_name
	btn.text = p_text
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0.0, 72.0)
	btn.add_theme_font_size_override("font_size", 32)
	return btn
