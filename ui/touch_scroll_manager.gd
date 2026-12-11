class_name TouchScrollManager
extends RefCounted

const TOUCH_SCROLL_DEADZONE_PX: int = 20
const TOUCH_SCROLL_DRAG_THRESHOLD_PX: float = 18.0

var _containers: Array[ScrollContainer] = []
var _active_touch_index: int = -1
var _active_container: ScrollContainer = null
var _start_pos: Vector2 = Vector2.ZERO
var _last_pos: Vector2 = Vector2.ZERO
var _start_v: int = 0
var _accum_y: float = 0.0
var _drag_active: bool = false
var _suppress_button_press: bool = false


func configure_scroll_container(p_scroll: ScrollContainer) -> void:
	if p_scroll == null:
		return
	p_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	p_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	p_scroll.scroll_deadzone = TOUCH_SCROLL_DEADZONE_PX
	p_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	if not _containers.has(p_scroll):
		_containers.append(p_scroll)
	apply_scroll_children_mouse_filter(p_scroll)


func apply_scroll_children_mouse_filter(p_root: Node) -> void:
	if p_root == null:
		return
	var children: Array[Node] = p_root.get_children()
	for i: int in range(children.size()):
		var child: Node = children[i]
		if child is BaseButton:
			var btn: BaseButton = child as BaseButton
			btn.mouse_filter = Control.MOUSE_FILTER_PASS
		elif child is Control:
			var ctrl: Control = child as Control
			if ctrl.mouse_filter == Control.MOUSE_FILTER_STOP:
				ctrl.mouse_filter = Control.MOUSE_FILTER_PASS
		apply_scroll_children_mouse_filter(child)


func get_containers() -> Array[ScrollContainer]:
	return _containers


func reset_state() -> void:
	_active_touch_index = -1
	_active_container = null
	_start_pos = Vector2.ZERO
	_last_pos = Vector2.ZERO
	_start_v = 0
	_accum_y = 0.0
	_drag_active = false
	_suppress_button_press = false
	UiSfxPlayer.set_touch_scroll_suppressed(false)


func find_container_at(
	p_pos: Vector2,
	p_is_blocked: bool,
	p_release_modal_open: bool,
	p_release_scroll: ScrollContainer,
	p_song_modal_open: bool,
	p_song_scroll: ScrollContainer
) -> ScrollContainer:
	if p_is_blocked:
		return null

	if p_release_modal_open:
		if p_release_scroll != null and p_release_scroll.is_visible_in_tree() and p_release_scroll.get_global_rect().has_point(p_pos):
			return p_release_scroll
		return null

	if p_song_modal_open:
		if p_song_scroll != null and p_song_scroll.is_visible_in_tree() and p_song_scroll.get_global_rect().has_point(p_pos):
			return p_song_scroll
		return null

	for i: int in range(_containers.size()):
		var candidate: ScrollContainer = _containers[i]
		if candidate == null or candidate == p_song_scroll or candidate == p_release_scroll:
			continue
		if candidate.is_visible_in_tree() and candidate.get_global_rect().has_point(p_pos):
			return candidate
	return null


static func get_scroll_max_vertical(p_scroll: ScrollContainer) -> int:
	if p_scroll == null or p_scroll.get_child_count() == 0:
		return 0
	var content_node: Control = p_scroll.get_child(0) as Control
	if content_node == null:
		return 0
	var content_h: float = maxf(content_node.size.y, content_node.get_combined_minimum_size().y)
	var viewport_h: float = p_scroll.size.y
	if viewport_h <= 0.0:
		return 0
	return maxi(0, int(ceil(content_h - viewport_h)))


func handle_input(p_event: InputEvent, p_target_resolver: Callable, p_viewport: Viewport) -> void:
	if p_event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = p_event as InputEventScreenTouch
		if touch.pressed:
			_suppress_button_press = false
			_drag_active = false
			_accum_y = 0.0
			var resolved: Variant = p_target_resolver.call(touch.position) if p_target_resolver.is_valid() else null
			var target_scroll: ScrollContainer = resolved as ScrollContainer
			if target_scroll != null:
				_active_touch_index = touch.index
				_active_container = target_scroll
				_start_pos = touch.position
				_last_pos = touch.position
				_start_v = target_scroll.scroll_vertical
			else:
				_active_touch_index = -1
				_active_container = null
		elif touch.index == _active_touch_index:
			_suppress_button_press = _drag_active
			_active_touch_index = -1
			_active_container = null
			_drag_active = false
		UiSfxPlayer.set_touch_scroll_suppressed(_drag_active or _suppress_button_press)
		return

	if p_event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = p_event as InputEventScreenDrag
		if drag.index != _active_touch_index or _active_container == null:
			return
		var step_y: float = drag.position.y - _last_pos.y
		if absf(step_y) < 0.001 and absf(drag.relative.y) > 0.001:
			step_y = drag.relative.y
		_last_pos = drag.position
		_accum_y += absf(step_y)
		var net_y: float = drag.position.y - _start_pos.y
		var effective_travel: float = maxf(_accum_y, absf(net_y))

		if effective_travel > TOUCH_SCROLL_DRAG_THRESHOLD_PX:
			_drag_active = true
			_suppress_button_press = true
			var max_v: int = get_scroll_max_vertical(_active_container)
			if max_v > 0:
				var target_v: int = clampi(_start_v - int(round(net_y)), 0, max_v)
				_active_container.scroll_vertical = target_v
			else:
				_active_container.scroll_vertical = 0
			if p_viewport != null:
				p_viewport.set_input_as_handled()
		UiSfxPlayer.set_touch_scroll_suppressed(_drag_active or _suppress_button_press)
		return

	if p_event is InputEventMouseButton:
		var mb: InputEventMouseButton = p_event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and _active_touch_index == -1:
			_suppress_button_press = false
	UiSfxPlayer.set_touch_scroll_suppressed(_drag_active or _suppress_button_press)


func consume_suppressed_press() -> bool:
	if _drag_active or _suppress_button_press:
		_suppress_button_press = false
		UiSfxPlayer.set_touch_scroll_suppressed(_drag_active)
		return true
	UiSfxPlayer.set_touch_scroll_suppressed(false)
	return false


func is_drag_active() -> bool:
	return _drag_active
