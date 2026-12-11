extends CanvasLayer

var notice = null
var notice_root = null

const JOY_RADIUS := 76.0
const JOY_DEADZONE := 0.28
const SYNTHETIC_MOUSE_DEVICE := 777
const TITLE_BUTTON_HIT_GROW := 24.0
const EMULATED_MOUSE_SUPPRESS_MSEC := 180
const RENDER_COMPAT_PASSES_PER_SCENE := 6
const ITEM_POPUP_ACCEPT_TIMEOUT_MSEC := 1800
const ITEM_POPUP_RETRY_INTERVAL_MSEC := 50
const ITEM_POPUP_LOG_INTERVAL_MSEC := 500
const ITEM_POPUP_RESULT_MISSING := 0
const ITEM_POPUP_RESULT_WAITING := 1
const ITEM_POPUP_RESULT_ACCEPTED := 2
const TOUCH_ROLE_BUTTON := "button"
const TOUCH_ROLE_STICK := "stick"
const TOUCH_ROLE_AIM := "aim"
const TOUCH_ROLE_PASSTHROUGH := "passthrough"
const TOUCH_ROLE_MODAL := "modal"
const TOUCH_ROLE_MENU_GUI := "menu_gui"
const TOUCH_ROLE_MENU_BLOCKED := "menu_blocked"
const TOUCH_ROLE_GUI_CONTROL := "gui_control"
const TOUCH_ROLE_GUI_BLOCKED := "gui_blocked"
const TOUCH_ROLE_H_ACCELERATE := "h_accelerate"
const TOUCH_ROLE_H_PAUSE := "h_pause"
const TOUCH_ROLE_H_CHANGE_CLOTH := "h_change_cloth"
const TOUCH_ROLE_H_BLOCKED := "h_blocked"
const CONTINUE_PULSE_NONE := ""
const CONTINUE_PULSE_MODAL := "modal"
const CONTINUE_PULSE_GAMEPLAY := "gameplay"
const BACK_REQUEST_DEDUP_MSEC := 50
const ACTION_BUTTON_SIZE := Vector2(76, 76)
const ACTION_BUTTON_GAP := 8.0
const ACTION_BUTTON_MARGIN := 16.0
const ACTION_BUTTON_COLUMNS := 3
const ACTION_BUTTON_ROWS := 2
const VIRTUAL_UI_MOUSE_SUPPRESS_MSEC := 320
const INPUT_ROUTE_LOG_INTERVAL_MSEC := 500
const OPTION_MENU_ITEM_HEIGHT := 48.0
const OPTION_MENU_PADDING := 6.0
const OPTION_MENU_MIN_WIDTH := 220.0
const GUI_SCROLL_DRAG_THRESHOLD := 12.0
const H_PHASE_NORMAL := 1
const H_PHASE_FAST := 2
const H_PHASE_PAUSE := 3
const MOBILE_MOVE_STATE_IDLE := 1
const MOBILE_MOVE_STATE_RUN := 2
const MOBILE_MOVE_STATE_WALK := 3
const MOBILE_MOVE_STATE_FRONTWALK := 4
const MOBILE_RUN_SPEED := 210.0
const MOBILE_WALK_SPEED := 140.0
const MOBILE_RELOAD_SPEED := 70.0
const MOBILE_SAFE_ROOM_SPEED := 140.0
const DEBUG_INPUT_ROUTE_LOG := true
const DEBUG_MOUSE_LOG := false
const TITLE_BUTTONS := [
	{"button": "Start", "method": "_on_start_pressed"},
	{"button": "SafeHouse", "method": "_on_safe_room_pressed"},
	{"button": "EndlessMode", "method": "_on_endless_mode_pressed"},
	{"button": "Setting", "method": "_on_setting_pressed"},
]
const ACTIVE_SKILL_BUTTONS := {
	"skill_t": {"item": "matter_creation", "grid": Vector2i(0, -1)},
	"skill_e": {"item": "law_of_time", "grid": Vector2i(1, -1)},
	"skill_q": {"item": "power_of_maou", "grid": Vector2i(2, -1)},
}
const ACTION_BUTTONS := [
        {"label": "SELECT", "action": "all_down", "grid": Vector2i(0, 0)},
        {"label": "Y\nSWITCH", "action": "swith_weapon_next", "grid": Vector2i(1, 0)},
        {"label": "RELOAD", "action": "reload", "grid": Vector2i(2, 0)},
        {"label": "X\nINTERACT", "action": "interact", "grid": Vector2i(0, 1)},
        {"label": "B\nATTACK", "action": "melee_attack", "grid": Vector2i(2, 1)},
        {"label": "A\nDODGE", "action": "roll", "grid": Vector2i(1, 2)},
        {"label": "SKILL T", "action": "skill_t", "grid": Vector2i(0, -1)},
        {"label": "SKILL E", "action": "skill_e", "grid": Vector2i(1, -1)},
        {"label": "SKILL Q", "action": "skill_q", "grid": Vector2i(2, -1)},
]

var _enabled := false
var _move_touch := -1
var _aim_touch := -1
var _move_center := Vector2.ZERO
var _move_vector := Vector2.ZERO
var _input_anchor: Control
var _root_control: Control
var _title_control: Control
var _mobile_cursor: Sprite2D
var _stick_base: Panel
var _stick_knob: Panel
var _button_rects: Array[Rect2] = []
var _button_actions: Array[String] = []
var _button_controls: Array[Button] = []
var _touch_roles := {}
var _touch_actions := {}
var _menu_touch := -1
var _gui_touch := -1
var _gui_control: Control
var _gui_option_index := -1
var _gui_slider_start_value := 0.0
var _gui_slider_changed := false
var _gui_press_pos := Vector2.ZERO
var _gui_last_pos := Vector2.ZERO
var _gui_scroll_container: ScrollContainer
var _gui_scrolling := false
var _gui_semantic_card: Control
var _gui_selected_card: Control
var _mouse_gui_active := false
var _option_panel: Panel
var _option_source: OptionButton
var _option_buttons: Array[Button] = []
var _option_rects: Array[Rect2] = []
var _option_indices: Array[int] = []
var _mouse_button_action := ""
var _mouse_aim_active := false
var _last_mobile_facing_left := false
var _has_mobile_facing := false
var _mobile_move_visual_animation := ""
var _mobile_move_animation_player_id := 0
var _native_mouse_suppressed := false
var _native_modal_mouse_active := false
var _pressed_actions := {}
var _button_by_action := {}
var _last_pointer_pos := Vector2.ZERO
var _last_pointer_viewport_pos := Vector2.ZERO
var _last_aim_world_pos := Vector2.ZERO
var _has_pointer_viewport_pos := false
var _has_aim_world_pos := false
var _continue_press_active := false
var _last_title_button_name := ""
var _last_title_activation_msec := 0
var _mouse_event_position_mode := ""
var _last_mouse_debug_msec := 0
var _mouse_debug_count := 0
var _last_touch_input_msec := -1000000
var _render_compat_scene_id := 0
var _render_compat_pending_passes := 0
var _render_compat_global_done := false
var _item_popup_accept_pending := false
var _item_popup_accept_deadline_msec := 0
var _item_popup_next_attempt_msec := 0
var _item_popup_last_log_msec := 0
var _last_virtual_ui_touch_msec := -1000000
var _last_input_route_log_msec := 0
var _continue_pulse_pending := false
var _continue_pulse_kind := CONTINUE_PULSE_NONE
var _continue_pulse_source := ""
var _active_skill_pulse_pending := ""
var _active_skill_button_states := {}
var _pushed_action_releases := {}
var _back_request_pending := false
var _escape_release_pending := false
var _last_back_request_msec := -1000000
var _last_layout_viewport_size := Vector2.ZERO
var _input_capture_reorder_pending := false
var _blocking_gui_root_id := 0
var _choice_gui_root_id := 0
var _choice_gui_root_cache: Node
var _choice_gui_scan_frame := -1
var _melee_attack_locked := false
var _melee_locked_target := Vector2.ZERO
var _melee_locked_direction := Vector2.ZERO
var _melee_last_phase := -1
var _melee_was_active := false
var _h_scene_mode_active := false
var _h_scene_accelerating := false
var _h_scene_pause_pulse_pending := false
var _mouse_h_scene_role := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 100000
	process_physics_priority = 100000
	layer = 120
	_enabled = OS.has_feature("android") or DisplayServer.is_touchscreen_available()
	print("MobileInput ready enabled=", _enabled, " android=", OS.has_feature("android"), " touch=", DisplayServer.is_touchscreen_available(), " viewport=", get_viewport().get_visible_rect().size, " screen=", DisplayServer.screen_get_size(), " window=", get_window().size)
	if not _enabled:
		visible = false
		set_process_input(false)
		set_process_unhandled_input(false)
		return
	_build_overlay()
	_update_stick_visual(Vector2.ZERO)
	var window := get_window()
	if window != null and not window.go_back_requested.is_connected(_on_window_go_back_requested):
		window.go_back_requested.connect(_on_window_go_back_requested)
	var tree := get_tree()
	if tree != null and not tree.node_added.is_connected(_on_scene_tree_node_added):
		tree.node_added.connect(_on_scene_tree_node_added)
	_queue_input_capture_reorder()
	set_process(true)
	set_physics_process(true)
	set_process_input(true)
	set_process_unhandled_input(true)


func _process(_delta: float) -> void:
	if not _enabled or _root_control == null:
		return
	_ensure_input_capture_order()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	_process_back_request()
	_process_pushed_action_releases()
	_process_h_scene_pause_pulse()
	_update_action_button_layout()
	_sync_mobile_option_menu()
	var gameplay_scene := _should_show_controls()
	var h_scene_active := _is_h_scene_active()
	var choice_gui_root := _choice_gui_root()
	var blocking_gui_root := choice_gui_root if choice_gui_root != null else _blocking_game_gui_root()
	var blocking_gui_visible := blocking_gui_root != null
	_log_blocking_gui_change(blocking_gui_root)
	_log_choice_gui_change(choice_gui_root)
	var should_show_gameplay_controls := gameplay_scene and not blocking_gui_visible
	if _root_control.visible != should_show_gameplay_controls:
		_root_control.visible = should_show_gameplay_controls
		if not should_show_gameplay_controls:
			_release_all_actions()
	_sync_h_scene_mode(h_scene_active)
	_sync_interaction_select_button(should_show_gameplay_controls and not h_scene_active)
	var active_skill_buttons_enabled := should_show_gameplay_controls and not h_scene_active and not _is_game_paused()
	_sync_active_skill_buttons(active_skill_buttons_enabled)
	_process_active_skill_pulse(active_skill_buttons_enabled)
	if _title_control != null:
		_title_control.visible = false
	_apply_android_render_compat()
	_process_continue_pulse()
	_process_item_popup_accept()
	_sync_mobile_cursor(gameplay_scene)
	_apply_mobile_aim_override(should_show_gameplay_controls and not h_scene_active)


func _physics_process(_delta: float) -> void:
	if not _enabled or _root_control == null:
		return
	var combat_input_active := _root_control.visible and not _is_game_paused() and not _is_h_scene_active()
	_sync_mobile_move_state(combat_input_active)
	_sync_active_mobile_weapon_aim(combat_input_active)
	_apply_mobile_melee_override(combat_input_active)
	_apply_mobile_lock_on(combat_input_active)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and _enabled:
		_queue_back_request("notification")


func _on_window_go_back_requested() -> void:
	if _enabled:
		_queue_back_request("signal")


func _on_scene_tree_node_added(node: Node) -> void:
	var tree := get_tree()
	if not _enabled or tree == null or node == null or node == self:
		return
	_choice_gui_scan_frame = -1
	if node.get_parent() == tree.root:
		_queue_input_capture_reorder()


func _ensure_input_capture_order() -> void:
	var tree := get_tree()
	if tree == null or get_parent() != tree.root:
		return
	var root := tree.root
	var child_count := root.get_child_count()
	if child_count > 0 and root.get_child(child_count - 1) != self:
		_queue_input_capture_reorder()


func _queue_input_capture_reorder() -> void:
	if _input_capture_reorder_pending:
		return
	_input_capture_reorder_pending = true
	call_deferred("_move_input_capture_to_root_tail")


func _move_input_capture_to_root_tail() -> void:
	_input_capture_reorder_pending = false
	var tree := get_tree()
	if tree == null or not is_inside_tree() or get_parent() != tree.root:
		return
	var root := tree.root
	var target_index := root.get_child_count() - 1
	if target_index < 0 or root.get_child(target_index) == self:
		return
	root.move_child(self, target_index)
	push_warning("MobileInput input capture moved to root tail")


func _queue_back_request(source: String) -> void:
	var now := Time.get_ticks_msec()
	if now - _last_back_request_msec <= BACK_REQUEST_DEDUP_MSEC:
		_log_input_route("back duplicate ignored source=" + source, false)
		return
	_last_back_request_msec = now
	_back_request_pending = true
	_log_input_route("back queued source=" + source, true)


func _process_back_request() -> void:
	if _escape_release_pending:
		_escape_release_pending = false
		Input.action_release("escape")
		get_viewport().push_input(_make_action_event("escape", false), true)
		_log_input_route("back escape released", true)
	if not _back_request_pending:
		return
	_back_request_pending = false
	Input.action_press("escape")
	get_viewport().push_input(_make_action_event("escape", true), true)
	_escape_release_pending = true
	_log_input_route("back escape pressed", true)


func _input(event: InputEvent) -> void:
	_handle_input_event(event)


func _unhandled_input(event: InputEvent) -> void:
	_handle_input_event(event)


func _handle_input_event(event: InputEvent) -> void:
	if not _enabled:
		return
	if event is InputEventScreenTouch:
		var pos := _event_to_viewport_pos(event)
		_record_touch_input()
		_handle_touch(event, pos)
	elif event is InputEventScreenDrag:
		var pos := _event_to_viewport_pos(event)
		_record_touch_input()
		_handle_drag(event, pos)
	elif event is InputEventMouseButton:
		_handle_mouse_button(event, _event_to_viewport_pos(event))
	elif event is InputEventMouseMotion:
		_handle_mouse_motion(event, _event_to_viewport_pos(event))
	elif event is InputEventKey:
		_handle_key_event(event)


func _handle_touch(event: InputEventScreenTouch, pos: Vector2) -> void:
	if _root_control == null:
		return
	if _handle_h_scene_touch(event, pos):
		get_viewport().set_input_as_handled()
		return
	var existing_role: String = String(_touch_roles.get(event.index, ""))
	if not event.pressed and existing_role == TOUCH_ROLE_GUI_CONTROL:
		_finish_gui_interaction(pos)
		_gui_touch = -1
		_clear_touch(event.index)
		get_viewport().set_input_as_handled()
		return
	if not event.pressed and existing_role == TOUCH_ROLE_GUI_BLOCKED:
		_gui_touch = -1
		_clear_touch(event.index)
		get_viewport().set_input_as_handled()
		return
	var blocking_input_root := _blocking_input_gui_root(true) if event.pressed else null
	var mod_root := _mod_menu_gui_root()
	if event.pressed and _mod_menu_contains_point(mod_root, pos):
		_record_virtual_ui_touch()
		if _gui_touch == -1:
			_gui_touch = event.index
			if _begin_gui_interaction(pos, mod_root):
				_claim_touch(event.index, TOUCH_ROLE_GUI_CONTROL)
			else:
				_claim_touch(event.index, TOUCH_ROLE_GUI_BLOCKED)
		else:
			_claim_touch(event.index, TOUCH_ROLE_GUI_BLOCKED)
		get_viewport().set_input_as_handled()
		return
	if event.pressed and (_is_option_menu_visible() or blocking_input_root != null):
		var blocker_info: String = "<none>"
		if is_instance_valid(blocking_input_root):
			blocker_info = str(blocking_input_root.get_path()) + " [" + blocking_input_root.get_class() + "]"
		elif blocking_input_root != null:
			blocker_info = "<stale_reference>"
		_log_input_route("gui touch gate option_menu=" + str(_is_option_menu_visible()) + " blocker=" + blocker_info, false)
		_record_virtual_ui_touch()
		if _gui_touch == -1:
			_gui_touch = event.index
			if _begin_gui_interaction(pos, _mobile_gui_root()):
				_claim_touch(event.index, TOUCH_ROLE_GUI_CONTROL)
			else:
				_claim_touch(event.index, TOUCH_ROLE_GUI_BLOCKED)
		else:
			_claim_touch(event.index, TOUCH_ROLE_GUI_BLOCKED)
		get_viewport().set_input_as_handled()
		return
	var controls_visible := _root_control.visible
	if not controls_visible:
		if event.pressed and _is_title_scene():
			_record_virtual_ui_touch()
			_gui_touch = event.index
			if _begin_gui_interaction(pos, _find_title_scene()):
				_claim_touch(event.index, TOUCH_ROLE_GUI_CONTROL)
			else:
				_claim_touch(event.index, TOUCH_ROLE_GUI_BLOCKED)
			get_viewport().set_input_as_handled()
			return
		if _is_passthrough_mouse_scene():
			if event.pressed:
				_claim_touch(event.index, TOUCH_ROLE_PASSTHROUGH)
				_aim_touch = event.index
				_send_passthrough_mouse(pos, true, MOUSE_BUTTON_LEFT)
			elif _touch_roles.get(event.index, "") == TOUCH_ROLE_PASSTHROUGH:
				_aim_touch = -1
				_send_passthrough_mouse(pos, false, MOUSE_BUTTON_LEFT)
				_clear_touch(event.index)
			get_viewport().set_input_as_handled()
		return
	if event.pressed and _should_route_interact_to_modal():
		_record_virtual_ui_touch()
		_claim_touch(event.index, TOUCH_ROLE_MODAL)
		_request_modal_continue("screen_touch")
		get_viewport().set_input_as_handled()
		return
	if event.pressed and _is_game_paused():
		_record_virtual_ui_touch()
		_claim_touch(event.index, TOUCH_ROLE_GUI_BLOCKED)
		_log_input_route("paused touch blocked pos=" + str(pos), false)
		get_viewport().set_input_as_handled()
		return
	if event.pressed:
		var button_action := _button_action_at(pos)
		if button_action != "":
			_record_virtual_ui_touch()
			_claim_touch(event.index, TOUCH_ROLE_BUTTON, button_action)
			_press_button_action(button_action)
			get_viewport().set_input_as_handled()
			return
		if _is_on_stick_area(pos):
			_record_virtual_ui_touch()
			_claim_touch(event.index, TOUCH_ROLE_STICK)
			_move_touch = event.index
			_move_center = _default_stick_center()
			_update_move(pos)
			get_viewport().set_input_as_handled()
			return
		_claim_touch(event.index, TOUCH_ROLE_AIM)
		_aim_touch = event.index
		_send_mouse(pos, true, MOUSE_BUTTON_LEFT)
		get_viewport().set_input_as_handled()
		return
	else:
		var role: String = String(_touch_roles.get(event.index, ""))
		if role == TOUCH_ROLE_MODAL:
			_record_virtual_ui_touch()
			_clear_touch(event.index)
			get_viewport().set_input_as_handled()
			return
		if role == TOUCH_ROLE_BUTTON:
			_record_virtual_ui_touch()
			var action: String = String(_touch_actions.get(event.index, ""))
			_release_button_action(action)
			_clear_touch(event.index)
			get_viewport().set_input_as_handled()
			return
		if role == TOUCH_ROLE_STICK:
			_record_virtual_ui_touch()
			_move_touch = -1
			_update_move(_move_center)
			_release_move_actions()
			_update_stick_visual(Vector2.ZERO)
			_clear_touch(event.index)
			get_viewport().set_input_as_handled()
			return
		if role == TOUCH_ROLE_AIM:
			_aim_touch = -1
			_send_mouse(pos, false, MOUSE_BUTTON_LEFT)
			_clear_touch(event.index)
			get_viewport().set_input_as_handled()


func _handle_drag(event: InputEventScreenDrag, pos: Vector2) -> void:
	if _root_control == null:
		return
	var role: String = String(_touch_roles.get(event.index, ""))
	if _is_h_scene_touch_role(role):
		_record_virtual_ui_touch()
		get_viewport().set_input_as_handled()
		return
	if role == TOUCH_ROLE_GUI_CONTROL:
		_update_gui_interaction(pos)
		get_viewport().set_input_as_handled()
		return
	if role == TOUCH_ROLE_GUI_BLOCKED:
		get_viewport().set_input_as_handled()
		return
	if not _root_control.visible:
		if _is_passthrough_mouse_scene() and _touch_roles.get(event.index, "") == TOUCH_ROLE_PASSTHROUGH:
			_send_passthrough_mouse(pos, true, MOUSE_BUTTON_LEFT)
			get_viewport().set_input_as_handled()
		return
	if role == TOUCH_ROLE_STICK:
		_record_virtual_ui_touch()
		_update_move(pos)
		get_viewport().set_input_as_handled()
	elif role == TOUCH_ROLE_AIM:
		_send_mouse_motion(pos, true)
		get_viewport().set_input_as_handled()
	elif role == TOUCH_ROLE_BUTTON:
		_record_virtual_ui_touch()
		get_viewport().set_input_as_handled()
	elif role == TOUCH_ROLE_MODAL:
		_record_virtual_ui_touch()
		get_viewport().set_input_as_handled()


func _handle_mouse_button(event: InputEventMouseButton, pos: Vector2) -> void:
	if event.device == SYNTHETIC_MOUSE_DEVICE or event.button_index != MOUSE_BUTTON_LEFT:
		return
	if _root_control == null:
		return
	if _handle_h_scene_mouse_button(event, pos):
		get_viewport().set_input_as_handled()
		return
	if not event.pressed and _mouse_gui_active:
		_mouse_gui_active = false
		_finish_gui_interaction(pos)
		get_viewport().set_input_as_handled()
		return
	if not event.pressed and _native_modal_mouse_active:
		_native_modal_mouse_active = false
		_record_virtual_ui_touch()
		get_viewport().set_input_as_handled()
		return
	if _should_suppress_emulated_mouse():
		get_viewport().set_input_as_handled()
		return
	var blocking_input_root := _blocking_input_gui_root(true) if event.pressed else null
	var mod_root := _mod_menu_gui_root()
	if event.pressed and _mod_menu_contains_point(mod_root, pos):
		_record_virtual_ui_touch()
		if _gui_touch == -1:
			_gui_touch = event.index
			if _begin_gui_interaction(pos, mod_root):
				_claim_touch(event.index, TOUCH_ROLE_GUI_CONTROL)
			else:
				_claim_touch(event.index, TOUCH_ROLE_GUI_BLOCKED)
		else:
			_claim_touch(event.index, TOUCH_ROLE_GUI_BLOCKED)
		get_viewport().set_input_as_handled()
		return
	if event.pressed and (_is_option_menu_visible() or blocking_input_root != null or _is_title_scene()):
		_mouse_gui_active = true
		_begin_gui_interaction(pos, _mobile_gui_root())
		get_viewport().set_input_as_handled()
		return
	if event.pressed and _root_control.visible and _should_route_interact_to_modal():
		_native_modal_mouse_active = true
		_record_virtual_ui_touch()
		_request_modal_continue("mouse_compat")
		get_viewport().set_input_as_handled()
		return
	if event.pressed and _root_control.visible and _is_game_paused():
		_native_modal_mouse_active = true
		_record_virtual_ui_touch()
		_log_input_route("paused mouse blocked pos=" + str(pos), false)
		get_viewport().set_input_as_handled()
		return
	if not _root_control.visible:
		if _is_passthrough_mouse_scene():
			_send_passthrough_mouse(pos, event.pressed, MOUSE_BUTTON_LEFT)
			get_viewport().set_input_as_handled()
		return
	if event.pressed and _should_suppress_native_mouse_for_virtual_ui(pos):
		_native_mouse_suppressed = true
		_log_input_route("suppress native mouse down pos=" + str(pos), false)
		get_viewport().set_input_as_handled()
		return
	if not event.pressed and _native_mouse_suppressed:
		_native_mouse_suppressed = false
		_log_input_route("suppress native mouse up pos=" + str(pos), false)
		get_viewport().set_input_as_handled()
		return
	if _should_suppress_native_mouse_for_virtual_ui(pos):
		_log_input_route("suppress native mouse event pos=" + str(pos), false)
		get_viewport().set_input_as_handled()
		return
	if event.pressed:
		_mouse_aim_active = true
		_send_mouse(pos, true, MOUSE_BUTTON_LEFT)
		get_viewport().set_input_as_handled()
	else:
		if _mouse_aim_active:
			_mouse_aim_active = false
			_send_mouse(pos, false, MOUSE_BUTTON_LEFT)
			get_viewport().set_input_as_handled()


func _handle_mouse_motion(event: InputEventMouseMotion, pos: Vector2) -> void:
	if event.device == SYNTHETIC_MOUSE_DEVICE:
		return
	if _mouse_h_scene_role != "" or _is_h_scene_active():
		get_viewport().set_input_as_handled()
		return
	if _mouse_gui_active:
		_update_gui_interaction(pos)
		get_viewport().set_input_as_handled()
		return
	if _should_suppress_emulated_mouse():
		get_viewport().set_input_as_handled()
		return
	if _root_control == null or not _root_control.visible:
		return
	if _native_mouse_suppressed or _should_suppress_native_mouse_for_virtual_ui(pos):
		_log_input_route("suppress native mouse motion pos=" + str(pos), false)
		get_viewport().set_input_as_handled()
		return
	if _mouse_aim_active or (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		_send_mouse_motion(pos, true)
		get_viewport().set_input_as_handled()


func _handle_key_event(event: InputEventKey) -> void:
	if event.pressed and not event.echo and (event.keycode == KEY_F or event.physical_keycode == KEY_F):
		if _request_item_popup_accept():
			_release_continue_actions_for_popup()
			get_viewport().set_input_as_handled()


func _build_overlay() -> void:
	_input_anchor = Control.new()
	_input_anchor.name = "MobileInputCoordinateAnchor"
	_input_anchor.set_anchors_preset(Control.PRESET_FULL_RECT)
	_input_anchor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_input_anchor)

	_root_control = Control.new()
	_root_control.name = "MobileInputOverlay"
	_root_control.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root_control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_control.visible = false
	add_child(_root_control)

	_title_control = Control.new()
	_title_control.name = "TitleTouchOverlay"
	_title_control.set_anchors_preset(Control.PRESET_FULL_RECT)
	_title_control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_control.visible = false
	add_child(_title_control)

	_stick_base = Panel.new()
	_stick_base.name = "MoveStickBase"
	_stick_base.custom_minimum_size = Vector2(JOY_RADIUS * 2.0, JOY_RADIUS * 2.0)
	_stick_base.modulate = Color.WHITE
	_stick_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var base_style := StyleBoxFlat.new()
	base_style.bg_color = Color(0.025, 0.045, 0.075, 0.28)
	base_style.border_color = Color("#64748B")
	base_style.set_border_width_all(4)
	base_style.set_corner_radius_all(92)
	base_style.shadow_color = Color(0.1, 0.35, 0.65, 0.35)
	base_style.shadow_size = 12
	_stick_base.add_theme_stylebox_override("panel", base_style)
	_root_control.add_child(_stick_base)

	_stick_knob = Panel.new()
	_stick_knob.name = "MoveStickKnob"
	_stick_knob.custom_minimum_size = Vector2(58, 58)
	_stick_knob.modulate = Color.WHITE
	_stick_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var knob_style := StyleBoxFlat.new()
	knob_style.bg_color = Color(0.16, 0.22, 0.32, 0.55)
	knob_style.border_color = Color("#94A3B8")
	knob_style.set_border_width_all(3)
	knob_style.set_corner_radius_all(29)
	knob_style.shadow_color = Color(0.0, 0.0, 0.0, 0.5)
	knob_style.shadow_size = 8
	_stick_knob.add_theme_stylebox_override("panel", knob_style)
	_root_control.add_child(_stick_knob)

	for config in ACTION_BUTTONS:
		_button_by_action[config["action"]] = config
		_add_button(config["label"], config["action"])
	_update_action_button_layout(true)

	_mobile_cursor = Sprite2D.new()
	_mobile_cursor.name = "MobileCursor"
	_mobile_cursor.visible = false
	_mobile_cursor.z_index = 4096
	add_child(_mobile_cursor)

	_option_panel = Panel.new()
	_option_panel.name = "MobileOptionMenu"
	_option_panel.visible = false
	_option_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_option_panel.z_index = 4095
	add_child(_option_panel)


func _add_button(label: String, action: String) -> void:
	var button := Button.new()
	button.text = label
	button.focus_mode = Control.FOCUS_NONE
	button.size = ACTION_BUTTON_SIZE
	button.modulate = Color.WHITE
	button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.add_theme_font_size_override("font_size", 11)
	button.add_theme_color_override("font_color", Color("#F8FAFC"))
	button.add_theme_color_override("font_pressed_color", Color("#FFFFFF"))
	var accent := Color("#64748B")
	match action:
		"roll": accent = Color("#22C55E")
		"interact": accent = Color("#3B82F6")
		"melee_attack": accent = Color("#EF4444")
		"swith_weapon_next": accent = Color("#EAB308")
		"reload": accent = Color("#F97316")
		"skill_t", "skill_e", "skill_q": accent = Color("#A78BFA")
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.035, 0.07, 0.12, 0.28)
	normal.border_color = accent
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(50)
	normal.shadow_color = Color(accent.r, accent.g, accent.b, 0.35)
	normal.shadow_size = 6
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.08, 0.15, 0.23, 0.42)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(accent.r * 0.22, accent.g * 0.22, accent.b * 0.22, 0.58)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", normal)
	_root_control.add_child(button)
	_button_controls.append(button)
	_button_rects.append(Rect2(Vector2.ZERO, ACTION_BUTTON_SIZE))
	_button_actions.append(action)

func _update_action_button_layout(force: bool = false) -> void:
	if _root_control == null or _button_controls.size() != ACTION_BUTTONS.size():
		return
	var viewport_size := get_viewport().get_visible_rect().size
	if not force and viewport_size.is_equal_approx(_last_layout_viewport_size):
		return
	_last_layout_viewport_size = viewport_size
	var min_grid := Vector2i(0, -1)
	var max_grid := Vector2i(2, 2)
	var columns := max_grid.x - min_grid.x + 1
	var rows := max_grid.y - min_grid.y + 1
	var total_size := Vector2(ACTION_BUTTON_SIZE.x * columns + ACTION_BUTTON_GAP * (columns - 1), ACTION_BUTTON_SIZE.y * rows + ACTION_BUTTON_GAP * (rows - 1))
	var start := viewport_size - total_size - Vector2(ACTION_BUTTON_MARGIN, ACTION_BUTTON_MARGIN)
	for i in ACTION_BUTTONS.size():
		var grid: Vector2i = ACTION_BUTTONS[i]["grid"]
		var pos := start + Vector2(grid - min_grid) * (ACTION_BUTTON_SIZE + Vector2(ACTION_BUTTON_GAP, ACTION_BUTTON_GAP))
		var rect := Rect2(pos, ACTION_BUTTON_SIZE)
		_button_controls[i].position = rect.position
		_button_controls[i].size = rect.size
		_button_rects[i] = rect
func _sync_interaction_select_button(controls_active: bool) -> void:
	var button_index := _button_actions.find("all_down")
	if button_index < 0 or button_index >= _button_controls.size():
		return
	_button_controls[button_index].visible = controls_active and _has_two_interaction_options()


func _has_two_interaction_options() -> bool:
	var game := get_node_or_null("/root/Game")
	if game == null or not _object_has_property(game, "player"):
		return false
	var player = game.get("player")
	if not (player is Node) or not is_instance_valid(player):
		return false
	if not _object_has_property(player, "interacting_with") or player.get("interacting_with") == null:
		return false
	if not _object_has_property(player, "interaction_options"):
		return false
	var options = player.get("interaction_options")
	return options is Array and options.size() == 2


func _sync_active_skill_buttons(controls_active: bool) -> void:
	for action_value in ACTIVE_SKILL_BUTTONS:
		var action := String(action_value)
		var button_index := _button_actions.find(action)
		if button_index < 0 or button_index >= _button_controls.size():
			continue
		var item_name := String(ACTIVE_SKILL_BUTTONS[action]["item"])
		var visible_now := controls_active and _has_inventory_item(item_name)
		var ready_now := visible_now and _active_skill_unavailable_reason(action) == ""
		var button := _button_controls[button_index]
		button.visible = visible_now
		button.modulate = Color(1, 1, 1, 0.82 if ready_now else 0.38)
		var state := Vector2i(1 if visible_now else 0, 1 if ready_now else 0)
		if _active_skill_button_states.get(action, Vector2i(-1, -1)) != state:
			_active_skill_button_states[action] = state
			push_warning("MobileInput active skill button action=" + action + " visible=" + str(visible_now) + " ready=" + str(ready_now))


func _has_inventory_item(item_name: String) -> bool:
	var game := get_node_or_null("/root/Game")
	if game == null:
		return false
	var inventory = game.get("inventory_data")
	if inventory == null:
		return false
	var items = inventory.get("items")
	return typeof(items) == TYPE_DICTIONARY and int(items.get(item_name, 0)) == 1


func _active_skill_unavailable_reason(action: String) -> String:
	if not ACTIVE_SKILL_BUTTONS.has(action):
		return "unknown_action"
	var item_name := String(ACTIVE_SKILL_BUTTONS[action]["item"])
	if not _has_inventory_item(item_name):
		return "not_owned"
	var game := get_node_or_null("/root/Game")
	if game == null:
		return "game_missing"
	var in_battle = game.get("is_in_battle")
	if typeof(in_battle) != TYPE_BOOL or not in_battle:
		return "not_in_battle"
	var player_skill = game.get("player_skill")
	if player_skill == null or not player_skill.has_method("check_if_max"):
		return "skill_missing"
	if player_skill.call("check_if_max", item_name) != true:
		return "energy_not_full"
	if game.has_method("can_player_input") and game.call("can_player_input") != true:
		return "player_input_blocked"
	var player = game.get("player")
	if player != null and player.has_method("is_controllable") and player.call("is_controllable") != true:
		return "player_not_controllable"
	return ""


func _queue_active_skill_pulse(action: String) -> void:
	var reason := _active_skill_unavailable_reason(action)
	if reason != "":
		push_warning("MobileInput active skill unavailable action=" + action + " reason=" + reason)
		return
	if _active_skill_pulse_pending != "":
		return
	_active_skill_pulse_pending = action
	push_warning("MobileInput active skill queued action=" + action)


func _process_active_skill_pulse(controls_active: bool) -> void:
	if _active_skill_pulse_pending == "":
		return
	var action := _active_skill_pulse_pending
	_active_skill_pulse_pending = ""
	if not controls_active:
		push_warning("MobileInput active skill canceled action=" + action + " reason=controls_hidden")
		return
	var reason := _active_skill_unavailable_reason(action)
	if reason != "":
		push_warning("MobileInput active skill canceled action=" + action + " reason=" + reason)
		return
	_push_action_pulse_if_exists(action)
	push_warning("MobileInput active skill pulse action=" + action)


func _is_on_button(pos: Vector2) -> bool:
	for i in _button_rects.size():
		if i < _button_controls.size() and not _button_controls[i].visible:
			continue
		if _button_rects[i].has_point(pos):
			return true
	return false


func _button_action_at(pos: Vector2) -> String:
	for i in _button_rects.size():
		if i < _button_controls.size() and not _button_controls[i].visible:
			continue
		if _button_rects[i].has_point(pos):
			return _button_actions[i]
	return ""


func _update_move(pos: Vector2) -> void:
	var delta := pos - _move_center
	if delta.length() > JOY_RADIUS:
		delta = delta.normalized() * JOY_RADIUS
	_move_vector = delta / JOY_RADIUS
	_update_stick_visual(delta)
	_apply_move_actions(_move_vector)


func _apply_move_actions(vec: Vector2) -> void:
	_set_action("move_left", vec.x < -JOY_DEADZONE)
	_set_action("move_right", vec.x > JOY_DEADZONE)
	_set_action("move_up", vec.y < -JOY_DEADZONE)
	_set_action("move_down", vec.y > JOY_DEADZONE)


func _release_move_actions() -> void:
	for action in ["move_left", "move_right", "move_up", "move_down"]:
		_set_action(action, false)


func _is_on_stick_area(pos: Vector2) -> bool:
	return pos.distance_to(_default_stick_center()) <= JOY_RADIUS * 1.75


func _default_stick_center() -> Vector2:
	var viewport_size := get_viewport().get_visible_rect().size
	return Vector2(150, viewport_size.y - 150)


func _event_to_viewport_pos(event: InputEvent) -> Vector2:
	var local_event: InputEvent = event
	if _input_anchor != null:
		local_event = _input_anchor.make_input_local(event)
	return _clamp_viewport_pos(_event_position(local_event))


func _event_position(event: InputEvent) -> Vector2:
	if event is InputEventScreenTouch:
		return (event as InputEventScreenTouch).position
	if event is InputEventScreenDrag:
		return (event as InputEventScreenDrag).position
	if event is InputEventMouseButton:
		return (event as InputEventMouseButton).position
	if event is InputEventMouseMotion:
		return (event as InputEventMouseMotion).position
	return Vector2.ZERO


func _clamp_viewport_pos(pos: Vector2) -> Vector2:
	var viewport_size := get_viewport().get_visible_rect().size
	return pos.clamp(Vector2.ZERO, viewport_size)


func _input_to_viewport_pos(pos: Vector2) -> Vector2:
	return _clamp_viewport_pos(pos)


func _record_touch_input() -> void:
	_last_touch_input_msec = Time.get_ticks_msec()


func _should_suppress_emulated_mouse() -> bool:
	return Time.get_ticks_msec() - _last_touch_input_msec <= EMULATED_MOUSE_SUPPRESS_MSEC


func _record_virtual_ui_touch() -> void:
	_last_virtual_ui_touch_msec = Time.get_ticks_msec()


func _claim_touch(index: int, role: String, action: String = "") -> void:
	_touch_roles[index] = role
	if action != "":
		_touch_actions[index] = action
	else:
		_touch_actions.erase(index)
	if role != TOUCH_ROLE_STICK:
		_log_input_route("touch claim index=" + str(index) + " role=" + role + " action=" + action, true)


func _clear_touch(index: int) -> void:
	var role: String = String(_touch_roles.get(index, ""))
	var action: String = String(_touch_actions.get(index, ""))
	_touch_roles.erase(index)
	_touch_actions.erase(index)
	if index == _move_touch:
		_move_touch = -1
	if index == _aim_touch:
		_aim_touch = -1
	if role != "" and role != TOUCH_ROLE_STICK:
		_log_input_route("touch clear index=" + str(index) + " role=" + role + " action=" + action, true)


func _is_on_virtual_ui_area(pos: Vector2) -> bool:
	return _button_action_at(pos) != "" or _is_on_stick_area(pos)


func _should_suppress_native_mouse_for_virtual_ui(pos: Vector2) -> bool:
	if Time.get_ticks_msec() - _last_virtual_ui_touch_msec <= VIRTUAL_UI_MOUSE_SUPPRESS_MSEC:
		return true
	return _is_on_virtual_ui_area(pos)


func _log_input_route(message: String, force: bool) -> void:
	if not DEBUG_INPUT_ROUTE_LOG:
		return
	var now := Time.get_ticks_msec()
	if not force and now - _last_input_route_log_msec < INPUT_ROUTE_LOG_INTERVAL_MSEC:
		return
	_last_input_route_log_msec = now
	print("MobileInput route ", message)


func _release_all_actions() -> void:
	_release_h_scene_actions()
	_active_skill_pulse_pending = ""
	if _aim_touch != -1 or _mouse_aim_active:
		_send_mouse(_last_pointer_or_center(), false, MOUSE_BUTTON_LEFT)
	for action in _pressed_actions.keys():
		Input.action_release(action)
	for action in _pushed_action_releases.keys():
		Input.action_release(String(action))
		get_viewport().push_input(_make_action_event(String(action), false), true)
	_pressed_actions.clear()
	_touch_roles.clear()
	_touch_actions.clear()
	_mouse_button_action = ""
	_mouse_aim_active = false
	_native_mouse_suppressed = false
	_native_modal_mouse_active = false
	_mouse_gui_active = false
	_pushed_action_releases.clear()
	_move_touch = -1
	_aim_touch = -1
	_menu_touch = -1
	_gui_touch = -1
	_reset_gui_interaction()
	_update_stick_visual(Vector2.ZERO)


func _h_scene_controller() -> Node:
	var game: Variant = get_node_or_null("/root/Game")
	if game != null:
		var ui = game.get("UI")
		if ui is Node:
			var controller = ui.get("h_scene_controller")
			if controller is Node and is_instance_valid(controller):
				return controller as Node
	var scene := get_tree().current_scene
	if scene == null:
		return null
	var found := scene.find_child("HSceneController", true, false)
	if found is Node:
		return found as Node
	return null


func _is_h_scene_active() -> bool:
	var controller := _h_scene_controller()
	if controller == null or not _object_has_property(controller, "h_phase"):
		return false
	if controller is CanvasItem and not (controller as CanvasItem).is_visible_in_tree():
		return false
	var canvas = controller.get("canvas_layer")
	if not (canvas is CanvasLayer):
		canvas = controller.get_node_or_null("CanvasLayer")
	if not (canvas is CanvasLayer) or not (canvas as CanvasLayer).visible:
		return false
	var phase := _object_int_property(controller, "h_phase", -1)
	return phase == H_PHASE_NORMAL or phase == H_PHASE_FAST or phase == H_PHASE_PAUSE


func _sync_h_scene_mode(active: bool) -> void:
	if _h_scene_mode_active != active:
		_h_scene_mode_active = active
		if active:
			_release_all_actions()
			push_warning("MobileInput h scene mode entered")
		else:
			_release_h_scene_actions()
			push_warning("MobileInput h scene mode exited")
	if _stick_base != null:
		_stick_base.visible = not active
	if _stick_knob != null:
		_stick_knob.visible = not active
	for i in _button_controls.size():
		_button_controls[i].visible = not active or _button_actions[i] == "melee_attack"


func _is_h_scene_touch_role(role: String) -> bool:
	return role == TOUCH_ROLE_H_ACCELERATE or role == TOUCH_ROLE_H_PAUSE or role == TOUCH_ROLE_H_CHANGE_CLOTH or role == TOUCH_ROLE_H_BLOCKED


func _handle_h_scene_touch(event: InputEventScreenTouch, pos: Vector2) -> bool:
	var role: String = String(_touch_roles.get(event.index, ""))
	if _is_h_scene_touch_role(role):
		if not event.pressed:
			_finish_h_scene_pointer(role, pos)
			_clear_touch(event.index)
		return true
	if not _is_h_scene_active():
		return false
	if not _h_scene_mode_active:
		_sync_h_scene_mode(true)
	if not event.pressed:
		return true
	_record_virtual_ui_touch()
	role = _h_scene_role_at(pos)
	_claim_touch(event.index, role)
	_begin_h_scene_pointer(role, pos)
	return true


func _handle_h_scene_mouse_button(event: InputEventMouseButton, pos: Vector2) -> bool:
	if _mouse_h_scene_role != "":
		if not event.pressed:
			var role := _mouse_h_scene_role
			_mouse_h_scene_role = ""
			_finish_h_scene_pointer(role, pos)
		return true
	if not _is_h_scene_active():
		return false
	if not _h_scene_mode_active:
		_sync_h_scene_mode(true)
	if _should_suppress_emulated_mouse():
		return true
	if event.pressed:
		_record_virtual_ui_touch()
		_mouse_h_scene_role = _h_scene_role_at(pos)
		_begin_h_scene_pointer(_mouse_h_scene_role, pos)
	return true


func _h_scene_role_at(pos: Vector2) -> String:
	var change_cloth := _h_scene_change_cloth_button()
	if change_cloth != null and change_cloth.get_global_rect().has_point(pos):
		return TOUCH_ROLE_H_CHANGE_CLOTH
	if _button_action_at(pos) == "melee_attack":
		return TOUCH_ROLE_H_PAUSE
	return TOUCH_ROLE_H_ACCELERATE


func _begin_h_scene_pointer(role: String, pos: Vector2) -> void:
	_last_pointer_pos = pos
	_last_pointer_viewport_pos = pos
	_has_pointer_viewport_pos = true
	_set_mobile_cursor_position(pos)
	match role:
		TOUCH_ROLE_H_ACCELERATE:
			_set_h_scene_accelerating(true)
		TOUCH_ROLE_H_PAUSE:
			_set_h_scene_accelerating(false)
			_queue_h_scene_pause_pulse()
		TOUCH_ROLE_H_CHANGE_CLOTH:
			_set_h_scene_accelerating(false)


func _finish_h_scene_pointer(role: String, pos: Vector2) -> void:
	match role:
		TOUCH_ROLE_H_ACCELERATE:
			_set_h_scene_accelerating(false)
		TOUCH_ROLE_H_CHANGE_CLOTH:
			var button := _h_scene_change_cloth_button()
			if button != null and button.get_global_rect().has_point(pos) and not button.disabled:
				button.grab_focus()
				button.pressed.emit()
				push_warning("MobileInput h scene change cloth activated path=" + str(button.get_path()))


func _h_scene_change_cloth_button() -> TextureButton:
	var controller := _h_scene_controller()
	if controller == null:
		return null
	var button = controller.get("change_cloth")
	if not (button is TextureButton):
		button = controller.get_node_or_null("CanvasLayer/Control/VBoxContainer/ChangeCloth")
	if button is TextureButton:
		var texture_button := button as TextureButton
		if texture_button.visible and texture_button.is_visible_in_tree():
			return texture_button
	return null


func _set_h_scene_accelerating(pressed: bool) -> void:
	if _h_scene_accelerating == pressed:
		return
	_h_scene_accelerating = pressed
	if pressed:
		Input.action_press("shoot")
	else:
		Input.action_release("shoot")
	get_viewport().push_input(_make_action_event("shoot", pressed), true)
	push_warning("MobileInput h scene accelerate " + ("pressed" if pressed else "released"))


func _queue_h_scene_pause_pulse() -> void:
	if _h_scene_pause_pulse_pending:
		return
	_h_scene_pause_pulse_pending = true
	_log_input_route("h scene pause queued", true)


func _process_h_scene_pause_pulse() -> void:
	if not _h_scene_pause_pulse_pending:
		return
	_h_scene_pause_pulse_pending = false
	if not _is_h_scene_active():
		return
	_push_action_pulse_if_exists("melee_attack")
	push_warning("MobileInput h scene pause toggled")


func _release_h_scene_actions() -> void:
	_h_scene_pause_pulse_pending = false
	_mouse_h_scene_role = ""
	if _h_scene_accelerating:
		_set_h_scene_accelerating(false)


func _should_show_controls() -> bool:
	var scene := get_tree().current_scene
	if scene == null:
		return false
	var marker := (scene.name + " " + scene.scene_file_path).to_lower()
	if marker.contains("title") or marker.contains("logo") or marker.contains("loading"):
		return false
	return true


func _is_pause_menu_visible() -> bool:
	var pause_menu := _pause_menu_node()
	if pause_menu == null:
		return false
	return pause_menu.visible and pause_menu.is_visible_in_tree()


func _pause_menu_node() -> Control:
	var game: Variant = get_node_or_null("/root/Game")
	if game == null:
		return null
	var ui = game.get("UI")
	if not (ui is Node):
		return null
	var pause_menu = ui.get("pause_menu")
	if not (pause_menu is Control):
		pause_menu = ui.get_node_or_null("PauseMenu")
	if pause_menu is Control:
		return pause_menu as Control
	return null


func _blocking_game_gui_root() -> Control:
	for node in get_tree().get_nodes_in_group("synergy_popup"):
		if node is Control and (node as Control).is_visible_in_tree() and not node.get_parent().is_queued_for_deletion():
			return node as Control
	var cur_scene := get_tree().current_scene
	if cur_scene != null:
		if _object_has_property(cur_scene, "game_over_panel"):
			var endless_game_over = cur_scene.get("game_over_panel")
			if endless_game_over is Control and endless_game_over.visible and endless_game_over.is_visible_in_tree():
				return endless_game_over
		var noa_gui := cur_scene.find_child("NoaBlessingShop", true, false) as Control
		if noa_gui != null and noa_gui.visible and noa_gui.is_visible_in_tree():
			return noa_gui
	var game: Variant = get_node_or_null("/root/Game")
	if game == null:
		return null
	var ui = game.get("UI")
	if not (ui is Node):
		return null
	var ui_node := ui as Node
	var candidates: Array[Variant] = [
		ui_node.get("pause_menu"),
		ui_node.get("shop"),
		ui_node.get("weapon_box"),
		ui_node.get("recollection_panel"),
		ui_node.get("cg_gallery_panel"),
	]
	for candidate in candidates:
		if candidate is Control:
			var control := candidate as Control
			if control.visible and control.is_visible_in_tree():
				return control
	return null


func _blocking_input_gui_root(force_choice_scan: bool = false) -> Node:
	pass
	if notice_root != null:
		return notice_root
	var choice_root := _choice_gui_root(force_choice_scan)
	if choice_root != null:
		return choice_root
	return _blocking_game_gui_root()


	if notice == null or not notice.has_method("get_gui_root"):
		return null
	var root = notice.call("get_gui_root")
	if root is Control and (root as Control).visible and (root as Control).is_visible_in_tree():
		return root as Control
	return null


func _choice_gui_root(force_scan: bool = false) -> Node:
	var frame := Engine.get_process_frames()
	if not force_scan and frame == _choice_gui_scan_frame:
		if _choice_gui_root_cache == null or is_instance_valid(_choice_gui_root_cache):
			return _choice_gui_root_cache
	_choice_gui_scan_frame = frame
	var confirmation := _find_confirmation_gui_root(get_tree().root)
	if confirmation != null:
		_choice_gui_root_cache = confirmation
	else:
		_choice_gui_root_cache = _dialogic_choice_root()
	return _choice_gui_root_cache


func _find_confirmation_gui_root(node: Node) -> Control:
	if node == null or node == self:
		return null
	var canvas_item := node as CanvasItem
	if canvas_item != null and not canvas_item.is_visible_in_tree():
		return null
	var children := node.get_children(true)
	for i in range(children.size() - 1, -1, -1):
		var found := _find_confirmation_gui_root(children[i])
		if found != null:
			return found
	var control := node as Control
	if control != null and _is_confirmation_gui_control(control):
		return control
	return null


func _is_confirmation_gui_control(control: Control) -> bool:
	var script: Script = control.get_script()
	if script != null:
		var path := script.resource_path.to_lower()
		for marker in ["goto_battle_panel", "back_to_title_panel", "clear_game_progress_panel", "change_attachment_panel"]:
			if path.contains(marker):
				return true
	var yes := control.find_child("Yes", true, false) as BaseButton
	var no := control.find_child("No", true, false) as BaseButton
	if yes == null or no == null:
		return false
	if not yes.is_visible_in_tree() or not no.is_visible_in_tree():
		return false
	return _nearest_confirmation_owner(yes, no) == control


func _nearest_confirmation_owner(yes: BaseButton, no: BaseButton) -> Control:
	var current: Node = yes.get_parent()
	while current != null:
		if current is Control and (current == no.get_parent() or current.is_ancestor_of(no)):
			return current as Control
		current = current.get_parent()
	return null


func _dialogic_choice_root() -> Node:
	var buttons: Array[BaseButton] = []
	for candidate in get_tree().get_nodes_in_group("dialogic_choice_button"):
		if candidate is BaseButton:
			var button := candidate as BaseButton
			if button.visible and button.is_visible_in_tree():
				buttons.append(button)
	if buttons.is_empty():
		return null
	var current: Node = buttons[0]
	while current != null:
		var contains_all := true
		for button in buttons:
			if current != button and not current.is_ancestor_of(button):
				contains_all = false
				break
		if contains_all:
			return current
		current = current.get_parent()
	return buttons[0]


func _log_blocking_gui_change(root: Node) -> void:
	var root_id := root.get_instance_id() if root != null else 0
	if root_id == _blocking_gui_root_id:
		return
	_blocking_gui_root_id = root_id
	if root != null:
		push_warning("MobileInput blocking gui entered path=" + str(root.get_path()))
	else:
		push_warning("MobileInput blocking gui exited")


func _log_choice_gui_change(root: Node) -> void:
	var root_id := root.get_instance_id() if root != null else 0
	if root_id == _choice_gui_root_id:
		return
	_choice_gui_root_id = root_id
	if root != null:
		push_warning("MobileInput choice gui entered path=" + str(root.get_path()))
	else:
		push_warning("MobileInput choice gui exited")


func _mobile_gui_root() -> Node:
	if _is_option_menu_visible():
		return _option_panel
	if notice_root != null:
		return notice_root
	var choice_root := _choice_gui_root()
	if choice_root != null:
		return choice_root
	var blocking_root := _blocking_game_gui_root()
	if blocking_root != null:
		return blocking_root
	return _find_title_scene()


func _is_option_menu_visible() -> bool:
	return _option_panel != null and _option_panel.visible


func _begin_gui_interaction(pos: Vector2, root: Node) -> bool:
	_reset_gui_interaction()
	if _is_option_menu_visible():
		_gui_option_index = _option_item_at(pos)
		if _gui_option_index == -1:
			_close_mobile_option_menu()
		return true
	if root == null:
		return false
	var control := _find_gui_control_at(root, pos)
	if control == null:
		if _choice_gui_root() == root:
			push_warning("MobileInput choice outside blocked root=" + str(root.get_path()) + " pos=" + str(pos))
		return false
	_gui_control = control
	_gui_press_pos = pos
	_gui_last_pos = pos
	_gui_scroll_container = _scroll_container_for(control, root)
	_gui_scrolling = false
	_gui_semantic_card = _semantic_card_for_control(control, root)
	push_warning("MobileInput gui begin type=" + control.get_class() + " path=" + str(control.get_path()))
	if control is HSlider:
		var slider := control as HSlider
		_gui_slider_start_value = slider.value
		_gui_slider_changed = false
		slider.drag_started.emit()
		_update_slider_from_touch(slider, pos)
	elif control is BaseButton and not (control is OptionButton):
		var button := control as BaseButton
		if _gui_semantic_card != null:
			_focus_semantic_card(_gui_semantic_card)
		else:
			button.grab_focus()
		if not button.disabled:
			button.button_down.emit()
	return true


func _update_gui_interaction(pos: Vector2) -> void:
	if _gui_control == null or not is_instance_valid(_gui_control):
		return
	if _gui_control is HSlider:
		_update_slider_from_touch(_gui_control as HSlider, pos)
		_gui_last_pos = pos
		return
	if _gui_scroll_container != null and is_instance_valid(_gui_scroll_container):
		if not _gui_scrolling and pos.distance_to(_gui_press_pos) >= GUI_SCROLL_DRAG_THRESHOLD:
			_gui_scrolling = true
			if _gui_control is BaseButton:
				(_gui_control as BaseButton).button_up.emit()
			push_warning("MobileInput gui scroll started path=" + str(_gui_scroll_container.get_path()))
		if _gui_scrolling:
			var delta := pos - _gui_last_pos
			_gui_scroll_container.scroll_horizontal -= int(round(delta.x))
			_gui_scroll_container.scroll_vertical -= int(round(delta.y))
	_gui_last_pos = pos


func _finish_gui_interaction(pos: Vector2) -> void:
	if _gui_option_index != -1:
		var option_index := _gui_option_index
		var source := _option_source
		var inside := _option_item_at(pos) == option_index
		_reset_gui_interaction()
		if inside and source != null and is_instance_valid(source) and option_index >= 0:
			_select_mobile_option(source, option_index)
		else:
			_close_mobile_option_menu()
		return
	var control := _gui_control
	if control == null or not is_instance_valid(control):
		_reset_gui_interaction()
		return
	if _gui_scrolling:
		_reset_gui_interaction()
		return
	if control is HSlider:
		var slider := control as HSlider
		_update_slider_from_touch(slider, pos)
		var changed := _gui_slider_changed
		var final_value := slider.value
		_reset_gui_interaction()
		slider.drag_ended.emit(changed)
		push_warning("MobileInput slider committed path=" + str(slider.get_path()) + " value=" + str(final_value))
		return
	var inside := control.get_global_rect().has_point(pos)
	var semantic_card := _gui_semantic_card
	_reset_gui_interaction()
	if _is_semantic_focus_card(control):
		if inside:
			_focus_semantic_card(control)
		return
	if control is OptionButton:
		if inside and not (control as OptionButton).disabled:
			_open_mobile_option_menu(control as OptionButton)
		return
	if control is TabBar:
		var tab_bar := control as TabBar
		var tab_index := _tab_index_at(tab_bar, pos)
		_reset_gui_interaction()
		if tab_index >= 0 and not tab_bar.is_tab_disabled(tab_index):
			var tab_parent := tab_bar.get_parent()
			if tab_parent is TabContainer:
				(tab_parent as TabContainer).current_tab = tab_index
			else:
				tab_bar.current_tab = tab_index
			push_warning("MobileInput tab selected path=" + str(tab_bar.get_path()) + " index=" + str(tab_index))
		return
	if control is BaseButton:
		var button := control as BaseButton
		if not button.disabled:
			button.button_up.emit()
		if inside and not button.disabled:
			var button_path := str(button.get_path())
			var is_dialogic_choice := button.is_in_group("dialogic_choice_button")
			var dialogic_choice_index: Variant = button.get("choice_index") if is_dialogic_choice else null
			if semantic_card != null:
				_focus_semantic_card(semantic_card)
			if button.toggle_mode:
				button.button_pressed = not button.button_pressed
			button.pressed.emit()
			if is_dialogic_choice:
				push_warning("MobileInput dialogic choice activated path=" + button_path + " index=" + str(dialogic_choice_index))
			else:
				push_warning("MobileInput button activated path=" + button_path)


func _reset_gui_interaction() -> void:
	_gui_control = null
	_gui_option_index = -1
	_gui_slider_start_value = 0.0
	_gui_slider_changed = false
	_gui_press_pos = Vector2.ZERO
	_gui_last_pos = Vector2.ZERO
	_gui_scroll_container = null
	_gui_scrolling = false
	_gui_semantic_card = null


func _update_slider_from_touch(slider: HSlider, pos: Vector2) -> void:
	var rect := slider.get_global_rect()
	if rect.size.x <= 0.0:
		return
	var ratio := clampf((pos.x - rect.position.x) / rect.size.x, 0.0, 1.0)
	if slider.is_layout_rtl():
		ratio = 1.0 - ratio
	slider.ratio = ratio
	_gui_slider_changed = _gui_slider_changed or not is_equal_approx(slider.value, _gui_slider_start_value)


func _find_gui_control_at(node: Node, pos: Vector2) -> Control:
	if node == null:
		return null
	var canvas_item := node as CanvasItem
	if canvas_item != null and not canvas_item.is_visible_in_tree():
		return null
	var control := node as Control
	if control != null and control.clip_contents and not control.get_global_rect().has_point(pos):
		return null
	var children := node.get_children(true)
	for i in range(children.size() - 1, -1, -1):
		var hit := _find_gui_control_at(children[i], pos)
		if hit != null:
			return hit
	if control == null or control.mouse_filter == Control.MOUSE_FILTER_IGNORE:
		return null
	if not control.get_global_rect().has_point(pos):
		return null
	if _is_semantic_focus_card(control):
		return control
	if control is OptionButton:
		return control
	if control is HSlider:
		return control
	if control is TabBar:
		return control
	if control is BaseButton:
		return control
	if control is ScrollContainer:
		return control
	return null


func _semantic_card_for_control(control: Control, root: Node) -> Control:
	var current: Node = control
	while current != null:
		if current is Control and _is_semantic_focus_card(current as Control):
			return current as Control
		if current == root:
			break
		current = current.get_parent()
	return null


func _is_semantic_focus_card(control: Control) -> bool:
	if not (control is PanelContainer):
		return false
	var script: Script = control.get_script()
	if script != null:
		var path := script.resource_path.to_lower()
		if path.contains("weapon_slot_in_shop") or path.contains("shop_attachment_slot") or path.contains("weapon_slot_in_box"):
			return true
	if control.has_signal("show_box_description") and _object_has_property(control, "weapon_type"):
		return true
	if control.has_signal("show_description") and (_object_has_property(control, "weapon_type") or _object_has_property(control, "attachment_type")):
		return true
	return false


func _focus_semantic_card(card: Control) -> void:
	if card == null or not is_instance_valid(card):
		return
	var proxy := _semantic_card_proxy(card)
	if proxy == null:
		return
	if _gui_selected_card != null and is_instance_valid(_gui_selected_card) and _gui_selected_card != card:
		var previous_proxy := _semantic_card_proxy(_gui_selected_card)
		if (previous_proxy == null or not previous_proxy.has_focus()) and _gui_selected_card.has_method("_on_button_focus_exited"):
			_gui_selected_card.call("_on_button_focus_exited")
	proxy.grab_focus()
	if not proxy.has_focus():
		if card.has_method("_on_button_focus_entered"):
			card.call("_on_button_focus_entered")
		else:
			_emit_semantic_card_description(card)
	_gui_selected_card = card
	push_warning("MobileInput focus card path=" + str(card.get_path()) + " proxy=" + str(proxy.get_path()) + " disabled=" + str(proxy.disabled))


func _semantic_card_proxy(card: Control) -> BaseButton:
	var proxy = card.get("button")
	if proxy is BaseButton:
		return proxy as BaseButton
	var found := card.find_child("Button", true, false)
	if found is BaseButton:
		return found as BaseButton
	return null


func _emit_semantic_card_description(card: Control) -> void:
	if card.has_signal("show_box_description") and _object_has_property(card, "weapon_type"):
		card.emit_signal("show_box_description", card.get("weapon_type"))
		return
	if not card.has_signal("show_description"):
		return
	if _object_has_property(card, "attachment_type"):
		card.emit_signal("show_description", card.get("attachment_type"))
	elif _object_has_property(card, "weapon_type"):
		card.emit_signal("show_description", card.get("weapon_type"))


func _scroll_container_for(control: Control, root: Node) -> ScrollContainer:
	if control is ScrollContainer:
		return control as ScrollContainer
	var current := control.get_parent()
	while current != null:
		if current is ScrollContainer:
			return current as ScrollContainer
		if current == root:
			break
		current = current.get_parent()
	return null


func _tab_index_at(tab_bar: TabBar, pos: Vector2) -> int:
	var local_pos := pos - tab_bar.global_position
	for tab_index in tab_bar.tab_count:
		if tab_bar.get_tab_rect(tab_index).has_point(local_pos):
			return tab_index
	return -1


func _open_mobile_option_menu(source: OptionButton) -> void:
	_close_mobile_option_menu()
	if source == null or source.item_count <= 0:
		return
	_option_source = source
	var source_rect := source.get_global_rect()
	var width := maxf(source_rect.size.x, OPTION_MENU_MIN_WIDTH)
	var height := OPTION_MENU_PADDING * 2.0 + OPTION_MENU_ITEM_HEIGHT * source.item_count
	var viewport_size := get_viewport().get_visible_rect().size
	var x := clampf(source_rect.position.x, OPTION_MENU_PADDING, maxf(OPTION_MENU_PADDING, viewport_size.x - width - OPTION_MENU_PADDING))
	var below_y := source_rect.end.y
	var y := below_y if below_y + height <= viewport_size.y - OPTION_MENU_PADDING else source_rect.position.y - height
	y = clampf(y, OPTION_MENU_PADDING, maxf(OPTION_MENU_PADDING, viewport_size.y - height - OPTION_MENU_PADDING))
	_option_panel.position = Vector2(x, y)
	_option_panel.size = Vector2(width, height)
	for item_index in source.item_count:
		var button := Button.new()
		button.text = ("> " if source.selected == item_index else "") + source.get_item_text(item_index)
		button.disabled = source.is_item_disabled(item_index) or source.is_item_separator(item_index)
		button.focus_mode = Control.FOCUS_NONE
		button.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.position = Vector2(OPTION_MENU_PADDING, OPTION_MENU_PADDING + OPTION_MENU_ITEM_HEIGHT * item_index)
		button.size = Vector2(width - OPTION_MENU_PADDING * 2.0, OPTION_MENU_ITEM_HEIGHT)
		button.add_theme_font_size_override("font_size", 22)
		_option_panel.add_child(button)
		_option_buttons.append(button)
		_option_rects.append(Rect2(_option_panel.position + button.position, button.size))
		_option_indices.append(item_index)
	_option_panel.visible = true
	push_warning("MobileInput option menu opened path=" + str(source.get_path()) + " items=" + str(source.item_count))


func _option_item_at(pos: Vector2) -> int:
	for i in _option_rects.size():
		if _option_rects[i].has_point(pos):
			if i >= _option_buttons.size() or _option_buttons[i].disabled:
				return -2
			return _option_indices[i]
	return -1


func _select_mobile_option(source: OptionButton, item_index: int) -> void:
	if item_index < 0 or item_index >= source.item_count or source.is_item_disabled(item_index) or source.is_item_separator(item_index):
		_close_mobile_option_menu()
		return
	_close_mobile_option_menu()
	source.select(item_index)
	source.item_selected.emit(item_index)
	push_warning("MobileInput option selected path=" + str(source.get_path()) + " index=" + str(item_index))


func _close_mobile_option_menu() -> void:
	if _option_panel != null:
		_option_panel.visible = false
		for child in _option_panel.get_children():
			_option_panel.remove_child(child)
			child.queue_free()
	_option_buttons.clear()
	_option_rects.clear()
	_option_indices.clear()
	_option_source = null


func _sync_mobile_option_menu() -> void:
	if not _is_option_menu_visible():
		return
	if _option_source == null or not is_instance_valid(_option_source) or not _option_source.is_visible_in_tree():
		_close_mobile_option_menu()


func _is_title_scene() -> bool:
	return _find_title_scene() != null


func _is_passthrough_mouse_scene() -> bool:
	var scene := get_tree().current_scene
	if scene == null:
		return false
	var marker := (scene.name + " " + scene.scene_file_path).to_lower()
	return marker.contains("title") or marker.contains("settings") or marker.contains("menu")


func _handle_title_menu_tap(pos: Vector2, pressed: bool) -> bool:
	if not pressed:
		return false
	var scene := _find_title_scene()
	if scene == null:
		return false
	if not _is_title_menu_interactive(scene):
		return false
	var hit := _title_button_hit_at_pos(scene, pos)
	if hit.is_empty():
		print("MobileInput title tap miss pos=", pos, " rects=", _title_button_rect_debug(scene))
		return false
	return _call_title_button(scene, String(hit.get("method", "")), String(hit.get("button", "")))


func _find_title_scene() -> Node:
	var scene := get_tree().current_scene
	if _is_title_scene_candidate(scene):
		return scene
	return _find_title_scene_recursive(get_tree().root)


func _find_title_scene_recursive(node: Node) -> Node:
	if node == null:
		return null
	if _is_title_scene_candidate(node):
		return node
	for child in node.get_children():
		var found := _find_title_scene_recursive(child)
		if found != null:
			return found
	return null


func _is_title_scene_candidate(node: Node) -> bool:
	if node == null:
		return false
	var marker := (node.name + " " + node.scene_file_path).to_lower()
	if not marker.contains("title"):
		return false
	var start_button := node.find_child("Start", true, false) as Button
	var setting_button := node.find_child("Setting", true, false) as Button
	return start_button != null and setting_button != null


func _is_title_menu_interactive(scene: Node) -> bool:
	var setting_panel := scene.find_child("SettingPanel", true, false) as CanvasItem
	if setting_panel != null and setting_panel.visible:
		return false
	var menu := scene.find_child("Menu", true, false) as CanvasItem
	if menu != null and not menu.visible:
		return false
	return true


func _title_button_hit_at_pos(scene: Node, pos: Vector2) -> Dictionary:
	for spec in TITLE_BUTTONS:
		var button_name: String = spec["button"]
		var button := scene.find_child(button_name, true, false) as Button
		if button != null:
			var rect := button.get_global_rect().grow(TITLE_BUTTON_HIT_GROW)
			if rect.has_point(pos):
				return {
					"button": button_name,
					"method": spec["method"],
					"pos": pos,
				}
	return {}


func _title_pos_candidates(pos: Vector2) -> Array[Vector2]:
	return [pos]


func _title_button_rect_debug(scene: Node) -> Array[String]:
	var parts: Array[String] = []
	for spec in TITLE_BUTTONS:
		var button_name: String = spec["button"]
		var button := scene.find_child(button_name, true, false) as Button
		if button != null:
			parts.append(str(button_name, " rect=", button.get_global_rect(), " visible=", button.visible, " disabled=", button.disabled))
		else:
			parts.append(str(button_name, " missing"))
	return parts


func _call_title_button(scene: Node, method_name: String, button_name: String) -> bool:
	var button := scene.find_child(button_name, true, false) as Button
	if button != null and button.disabled:
		print("MobileInput title button disabled=", button_name)
		return true
	if button != null:
		button.grab_focus()
	var now := Time.get_ticks_msec()
	if _last_title_button_name == button_name and now - _last_title_activation_msec < 350:
		return true
	_last_title_button_name = button_name
	_last_title_activation_msec = now
	print("MobileInput title activate button=", button_name, " method=", method_name)
	if notice != null and notice.has_method("request_title_action"):
		var handled = notice.call("request_title_action", scene, method_name, button_name)
		if handled == true:
			return true
	if method_name != "" and scene.has_method(method_name):
		scene.call(method_name)
		return true
	if button != null:
		button.pressed.emit()
		return true
	return false


func _set_action(action: String, pressed: bool) -> void:
	if pressed:
		_press_action(action)
	else:
		_release_action(action)


func _press_button_action(action: String) -> void:
	if action == "":
		return
	_log_input_route("button press action=" + action, true)
	if action == "interact":
		if not _request_modal_continue("virtual_f"):
			_queue_continue_pulse(CONTINUE_PULSE_GAMEPLAY, "virtual_f")
		return
	if action == "all_down":
		if _has_two_interaction_options():
			_push_action_pulse_if_exists(action)
			push_warning("MobileInput interaction option switched")
		return
	if ACTIVE_SKILL_BUTTONS.has(action):
		_queue_active_skill_pulse(action)
		return
	_press_action(action)


func _release_button_action(action: String) -> void:
	if action == "":
		return
	_log_input_route("button release action=" + action, true)
	if action == "interact":
		return
	if action == "all_down":
		return
	if ACTIVE_SKILL_BUTTONS.has(action):
		return
	_release_action(action)


func _request_modal_continue(source: String) -> bool:
	if not _should_route_interact_to_modal():
		return false
	_log_input_route("modal request source=" + source, true)
	push_warning("MobileInput modal request source=" + source)
	_queue_continue_pulse(CONTINUE_PULSE_MODAL, source)
	return true


func _queue_continue_pulse(kind: String, source: String = "") -> void:
	if kind == CONTINUE_PULSE_NONE:
		return
	if _continue_pulse_pending:
		if kind == CONTINUE_PULSE_MODAL:
			_continue_pulse_kind = CONTINUE_PULSE_MODAL
			if _continue_pulse_source == "":
				_continue_pulse_source = source
		_log_input_route("continue already queued kind=" + _continue_pulse_kind, false)
		return
	_continue_pulse_pending = true
	_continue_pulse_kind = kind
	_continue_pulse_source = source
	_log_input_route("continue queued kind=" + kind + " source=" + source, true)


func _process_continue_pulse() -> void:
	if not _continue_pulse_pending:
		return
	var kind := _continue_pulse_kind
	var source := _continue_pulse_source
	_continue_pulse_pending = false
	_continue_pulse_kind = CONTINUE_PULSE_NONE
	_continue_pulse_source = ""
	if kind == CONTINUE_PULSE_MODAL:
		_run_modal_continue_pulse(source)
	else:
		_run_gameplay_continue_pulse()


func _run_modal_continue_pulse(source: String = "") -> void:
	var result := _try_accept_item_popup_now(false)
	if result == ITEM_POPUP_RESULT_ACCEPTED:
		_release_continue_actions_for_popup()
		_clear_item_popup_accept_request()
		_log_input_route("modal direct accepted source=" + source, true)
		return
	if result == ITEM_POPUP_RESULT_WAITING:
		_schedule_item_popup_accept_request()
		_log_input_route("popup waiting can_input", true)
		return
	if _has_item_popup_visual():
		_schedule_item_popup_accept_request()
		_log_input_route("popup exact node pending source=" + source, true)
		return
	if _choice_gui_root() != null:
		_log_input_route("modal pulse blocked by choice gui source=" + source, true)
		return
	if _is_dialogic_active():
		_emit_continue_action_pulse(["interact", "dialogic_default_action", "skip"], "dialogic continue pulse")
		return
	_emit_continue_action_pulse(["interact"], "modal fallback gameplay pulse")


func _run_gameplay_continue_pulse() -> void:
	if _should_route_interact_to_modal():
		_run_modal_continue_pulse("gameplay_recheck")
		return
	_emit_continue_action_pulse(["interact"], "gameplay interact pulse")


func _emit_continue_action_pulse(actions: Array[String], message: String) -> void:
	_log_input_route(message, true)
	for action in actions:
		_push_action_pulse_if_exists(action)


func _should_route_interact_to_modal() -> bool:
	if not _find_item_get_info_nodes().is_empty():
		return true
	if _has_item_popup_visual():
		return true
	if _choice_gui_root() != null:
		return false
	return _is_dialogic_active()


func _is_game_paused() -> bool:
	var game: Variant = get_node_or_null("/root/Game")
	if game == null:
		return false
	var paused = game.get("pause")
	return typeof(paused) == TYPE_BOOL and paused


func _is_dialogic_active() -> bool:
	var dialogic: Variant = get_node_or_null("/root/Dialogic")
	if dialogic == null:
		return false
	var current = dialogic.get("current_timeline")
	return current != null


func _press_action(action: String) -> void:
	if _pressed_actions.get(action, false):
		return
	Input.action_press(action)
	_emit_action_event(action, true)
	_pressed_actions[action] = true


func _release_action(action: String) -> void:
	if not _pressed_actions.get(action, false):
		return
	Input.action_release(action)
	_emit_action_event(action, false)
	_pressed_actions.erase(action)


func _tap_action(action: String) -> void:
	Input.action_press(action)
	_emit_action_event(action, true)
	call_deferred("_release_tapped_action", action)


func _tap_action_if_exists(action: String) -> void:
	if InputMap.has_action(action):
		_tap_action(action)


func _push_action_pulse_if_exists(action: String) -> void:
	if not InputMap.has_action(action):
		return
	Input.action_press(action)
	get_viewport().push_input(_make_action_event(action, true), true)
	_pushed_action_releases[action] = true


func _process_pushed_action_releases() -> void:
	if _pushed_action_releases.is_empty():
		return
	var actions := _pushed_action_releases.keys()
	_pushed_action_releases.clear()
	for action_value in actions:
		var action := String(action_value)
		Input.action_release(action)
		get_viewport().push_input(_make_action_event(action, false), true)


func _release_tapped_action(action: String) -> void:
	Input.action_release(action)
	_emit_action_event(action, false)


func _start_continue_press() -> void:
	_press_button_action("interact")


func _finish_continue_press() -> void:
	for action in ["interact", "dialogic_default_action", "skip", "ui_accept"]:
		if InputMap.has_action(action):
			Input.action_release(action)
			_emit_action_event(action, false)
		_pressed_actions.erase(action)
	_continue_press_active = false


func _emit_action_event(action: String, pressed: bool) -> void:
	Input.parse_input_event(_make_action_event(action, pressed))


func _make_action_event(action: String, pressed: bool) -> InputEventAction:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	event.strength = 1.0 if pressed else 0.0
	return event


func _send_mouse(pos: Vector2, pressed: bool, button_index: int) -> void:
	var adjusted := _adjust_mouse_pos(pos)
	_last_pointer_pos = pos
	_send_mouse_motion(pos, pressed, button_index)
	var event_pos := adjusted
	var event := InputEventMouseButton.new()
	event.device = SYNTHETIC_MOUSE_DEVICE
	event.button_index = button_index
	event.position = event_pos
	event.global_position = event_pos
	event.pressed = pressed
	event.button_mask = _button_mask_for(button_index) if pressed else 0
	Input.parse_input_event(event)


func _send_passthrough_mouse(pos: Vector2, pressed: bool, button_index: int) -> void:
	var passthrough_pos := pos
	if _is_title_scene():
		passthrough_pos = _title_passthrough_pos(pos)
	_send_mouse_raw(passthrough_pos, pressed, button_index)


func _send_menu_gui_mouse(pos: Vector2, pressed: bool) -> void:
	if pressed:
		_send_menu_gui_mouse_motion(pos, false)
	else:
		_send_menu_gui_mouse_motion(pos, true)
	var event_pos := _clamp_viewport_pos(pos)
	var event := InputEventMouseButton.new()
	event.device = SYNTHETIC_MOUSE_DEVICE
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = event_pos
	event.global_position = event_pos
	event.pressed = pressed
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	get_viewport().push_input(event, true)
	_log_input_route("pause menu mouse " + ("pressed" if pressed else "released") + " pos=" + str(event_pos), true)


func _send_menu_gui_mouse_motion(pos: Vector2, pressed: bool) -> void:
	var event_pos := _clamp_viewport_pos(pos)
	_last_pointer_pos = event_pos
	_last_pointer_viewport_pos = event_pos
	_has_pointer_viewport_pos = true
	_set_mobile_cursor_position(event_pos)
	var event := InputEventMouseMotion.new()
	event.device = SYNTHETIC_MOUSE_DEVICE
	event.position = event_pos
	event.global_position = event_pos
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	get_viewport().push_input(event, true)


func _title_passthrough_pos(pos: Vector2) -> Vector2:
	var scene := _find_title_scene()
	if scene == null:
		return pos
	if _candidate_hits_interactive_title_control(scene, pos):
		return pos
	return pos


func _candidate_hits_interactive_title_control(node: Node, pos: Vector2) -> bool:
	var canvas_item := node as CanvasItem
	if canvas_item != null and not canvas_item.visible:
		return false
	var control := node as Control
	if control != null and (node is BaseButton or node is Range):
		if control.get_global_rect().grow(12).has_point(pos):
			return true
	for child in node.get_children():
		if _candidate_hits_interactive_title_control(child, pos):
			return true
	return false


func _send_mouse_raw(pos: Vector2, pressed: bool, button_index: int) -> void:
	_send_mouse_motion_raw(pos, pressed, button_index)
	var event_pos := _clamp_viewport_pos(pos)
	var event := InputEventMouseButton.new()
	event.device = SYNTHETIC_MOUSE_DEVICE
	event.button_index = button_index
	event.position = event_pos
	event.global_position = event_pos
	event.pressed = pressed
	event.button_mask = _button_mask_for(button_index) if pressed else 0
	Input.parse_input_event(event)


func _send_mouse_motion(pos: Vector2, pressed: bool, button_index: int = MOUSE_BUTTON_LEFT) -> void:
	var adjusted := _adjust_mouse_pos(pos)
	_last_pointer_pos = pos
	_last_pointer_viewport_pos = adjusted
	_has_pointer_viewport_pos = true
	_set_mobile_aim_world_from_viewport(adjusted)
	_warp_mouse_to(adjusted)
	_set_mobile_cursor_position(adjusted)
	_debug_mouse_position("motion", pos, adjusted)
	var event_pos := adjusted
	var event := InputEventMouseMotion.new()
	event.device = SYNTHETIC_MOUSE_DEVICE
	event.position = event_pos
	event.global_position = event_pos
	event.button_mask = _button_mask_for(button_index) if pressed else 0
	Input.parse_input_event(event)


func _send_mouse_motion_raw(pos: Vector2, pressed: bool, button_index: int = MOUSE_BUTTON_LEFT) -> void:
	_last_pointer_pos = pos
	var adjusted := _clamp_viewport_pos(pos)
	_last_pointer_viewport_pos = adjusted
	_has_pointer_viewport_pos = true
	_warp_mouse_to(adjusted)
	_set_mobile_cursor_position(adjusted)
	_debug_mouse_position("motion_raw", pos, adjusted)
	var event_pos := adjusted
	var event := InputEventMouseMotion.new()
	event.device = SYNTHETIC_MOUSE_DEVICE
	event.position = event_pos
	event.global_position = event_pos
	event.button_mask = _button_mask_for(button_index) if pressed else 0
	Input.parse_input_event(event)


func _adjust_mouse_pos(pos: Vector2) -> Vector2:
	return _input_to_viewport_pos(pos)


func _warp_mouse_to(pos: Vector2) -> void:
	var viewport_pos := _clamp_viewport_pos(pos)
	Input.warp_mouse(viewport_pos)
	get_viewport().warp_mouse(viewport_pos)


func _ensure_mouse_event_position_mode(pos: Vector2) -> void:
	_mouse_event_position_mode = "viewport"


func _mouse_event_pos(viewport_pos: Vector2) -> Vector2:
	return _clamp_viewport_pos(viewport_pos)


func _parse_mouse_motion_at(event_pos: Vector2, pressed: bool, button_index: int) -> void:
	var event := InputEventMouseMotion.new()
	event.device = SYNTHETIC_MOUSE_DEVICE
	event.position = event_pos
	event.global_position = event_pos
	event.button_mask = _button_mask_for(button_index) if pressed else 0
	Input.parse_input_event(event)


func _sync_mobile_cursor(controls_visible: bool) -> void:
	var game: Variant = get_node_or_null("/root/Game")
	var game_cursor: Variant = null
	if game != null:
		game_cursor = game.get("cursor")
	if game_cursor is Sprite2D:
		var cursor_node := game_cursor as Sprite2D
		cursor_node.visible = false
		if _mobile_cursor != null:
			_mobile_cursor.texture = cursor_node.texture
			_mobile_cursor.offset = cursor_node.offset
			_mobile_cursor.scale = cursor_node.scale
			_mobile_cursor.modulate = cursor_node.modulate
	if _mobile_cursor == null:
		return
	_mobile_cursor.visible = controls_visible and _has_pointer_viewport_pos and _mobile_cursor.texture != null
	if _mobile_cursor.visible:
		_set_mobile_cursor_position(_last_pointer_viewport_pos)


func _set_mobile_cursor_position(pos: Vector2) -> void:
	if _mobile_cursor != null:
		_mobile_cursor.global_position = _clamp_viewport_pos(pos)


func _set_mobile_aim_world_from_viewport(pos: Vector2) -> void:
	_last_aim_world_pos = _viewport_to_world_pos(pos)
	_has_aim_world_pos = true
	_sync_active_mobile_weapon_aim(true)


func _viewport_to_world_pos(pos: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform().affine_inverse() * _clamp_viewport_pos(pos)


func _apply_mobile_aim_override(controls_visible: bool) -> void:
	if not controls_visible or _is_game_paused():
		_clear_mobile_melee_lock()
		return
	var game: Variant = get_node_or_null("/root/Game")
	if game == null:
		_clear_mobile_melee_lock()
		return
	var player = game.get("player")
	if not (player is Node2D):
		_clear_mobile_melee_lock()
		return
	var player_node := player as Node2D
	if _is_safe_room_scene():
		_clear_mobile_melee_lock()
		_sync_mobile_visual_facing(player_node, false)
		return
	var aim_controls_active := _is_mobile_aim_active() or _active_melee_state(player_node) != null
	if not aim_controls_active or not _has_aim_world_pos:
		_clear_mobile_melee_lock()
		_sync_mobile_visual_facing(player_node, false)
		return
	_sync_mobile_weapon_aim(player_node)
	_apply_mobile_melee_override(true, player_node)


func _sync_mobile_move_state(controls_visible: bool) -> void:
	if not controls_visible:
		_clear_mobile_move_animation_override()
		return
	var game: Variant = get_node_or_null("/root/Game")
	if game == null:
		_clear_mobile_move_animation_override()
		return
	var player = game.get("player")
	if not (player is Node2D) or not is_instance_valid(player):
		_clear_mobile_move_animation_override()
		return
	var player_node := player as Node2D
	var move_state := _active_move_state(player_node)
	if move_state == null:
		_clear_mobile_move_animation_override()
		return
	var move_direction := _mobile_move_direction(player_node)
	if move_direction.length_squared() <= 0.0001:
		_clear_mobile_move_animation_override()
		return

	var desired_speed := MOBILE_RUN_SPEED
	var desired_animation := "run"
	var reloading: bool = player_node.has_method("is_reloading") and player_node.call("is_reloading") == true
	if _is_safe_room_scene():
		desired_speed = MOBILE_SAFE_ROOM_SPEED
		desired_animation = "front_walk"
		if absf(move_direction.x) > JOY_DEADZONE:
			_set_mobile_player_facing(player_node, move_direction.x < 0.0)
	else:
		var aim_active := _is_mobile_aim_active() and _has_aim_world_pos
		var facing_left := _last_mobile_facing_left
		if aim_active:
			var aim_direction := _mobile_direction_from_player(player_node)
			if aim_direction != Vector2.ZERO:
				facing_left = aim_direction.x <= 0.0
				_set_mobile_player_facing(player_node, facing_left)
		elif absf(move_direction.x) > JOY_DEADZONE:
			facing_left = move_direction.x < 0.0
			_set_mobile_player_facing(player_node, facing_left)

		var moving_left := move_direction.x < -JOY_DEADZONE
		var moving_right := move_direction.x > JOY_DEADZONE
		var moving_backward := aim_active and ((facing_left and moving_right) or (not facing_left and moving_left))
		if reloading:
			desired_speed = MOBILE_RELOAD_SPEED
			desired_animation = "walk" if moving_backward else "front_walk"
		elif moving_backward:
			desired_speed = MOBILE_WALK_SPEED
			desired_animation = "walk"

	if _object_has_property(move_state, "speed"):
		move_state.set("speed", desired_speed)
	if _object_has_property(move_state, "move_state"):
		move_state.set("move_state", _original_move_state_target(player_node, move_direction, reloading))
	_sync_mobile_move_animation(player_node, desired_animation)


func _sync_mobile_visual_facing(player_node: Node2D, use_aim: bool) -> void:
	if use_aim and _has_aim_world_pos:
		var aim_direction := _mobile_direction_from_player(player_node)
		if aim_direction != Vector2.ZERO:
			_set_mobile_player_facing(player_node, aim_direction.x <= 0.0)
		return
	var move_direction := _mobile_move_direction(player_node)
	if absf(move_direction.x) > JOY_DEADZONE:
		_set_mobile_player_facing(player_node, move_direction.x < 0.0)
	elif _has_mobile_facing and not _is_safe_room_scene():
		_set_mobile_player_facing(player_node, _last_mobile_facing_left)


func _set_mobile_player_facing(player_node: Node2D, facing_left: bool) -> void:
	_last_mobile_facing_left = facing_left
	_has_mobile_facing = true
	var sprite = player_node.get("sprite_2d")
	if not (sprite is Sprite2D):
		sprite = player_node.get_node_or_null("Sprite2D")
	if sprite is Sprite2D:
		(sprite as Sprite2D).flip_h = facing_left


func _sync_active_mobile_weapon_aim(controls_visible: bool) -> void:
	if not controls_visible or _is_game_paused() or _is_safe_room_scene():
		return
	if not _is_mobile_aim_active() or not _has_aim_world_pos:
		return
	var game: Variant = get_node_or_null("/root/Game")
	if game == null:
		return
	var player = game.get("player")
	if player is Node2D and is_instance_valid(player):
		_sync_mobile_weapon_aim(player as Node2D)



func _sync_mobile_weapon_aim(player_node: Node2D) -> void:
	var direction := _mobile_direction_from_player(player_node)
	if direction == Vector2.ZERO:
		return

	_last_mobile_facing_left = direction.x <= 0.0
	_has_mobile_facing = true

	var weapon_manager = player_node.get("weapon_manager")
	if not (weapon_manager is Node2D):
		weapon_manager = player_node.get_node_or_null("WeaponManager")

	if weapon_manager is Node2D:
		var weapon_manager_node := weapon_manager as Node2D
		var aim_position: Vector2 = _last_aim_world_pos

		if player_node.has_method("get_auto_aim_target"):
			var auto_target = player_node.get_auto_aim_target()

			if auto_target is Node2D and is_instance_valid(auto_target):
				if auto_target.has_method("get_body_center"):
					aim_position = auto_target.get_body_center()

		weapon_manager_node.look_at(aim_position)

		var current_weapon = weapon_manager_node.get("current_weapon")
		if current_weapon != null:
			var recoil = current_weapon.get("recoil_angle")
			if typeof(recoil) == TYPE_FLOAT or typeof(recoil) == TYPE_INT:
				weapon_manager_node.rotation += float(recoil)

		weapon_manager_node.scale.y = 1.0 if direction.x > 0.0 else -1.0

	_set_mobile_player_facing(player_node, direction.x <= 0.0)


func _sync_mobile_move_animation(player_node: Node2D, desired_animation: String) -> void:
	var animation_player = player_node.get("animation_player")
	if not (animation_player is AnimationPlayer):
		animation_player = player_node.get_node_or_null("AnimationPlayer")
	if not (animation_player is AnimationPlayer):
		_clear_mobile_move_animation_override()
		return
	var animation_player_node := animation_player as AnimationPlayer
	var animation_player_id := animation_player_node.get_instance_id()
	if _mobile_move_animation_player_id != animation_player_id:
		_mobile_move_animation_player_id = animation_player_id
		_mobile_move_visual_animation = ""
	if not animation_player_node.has_animation(desired_animation):
		return
	if animation_player_node.current_animation != desired_animation:
		animation_player_node.play(desired_animation)
	_mobile_move_visual_animation = desired_animation


func _clear_mobile_move_animation_override() -> void:
	_mobile_move_visual_animation = ""
	_mobile_move_animation_player_id = 0


func _is_mobile_aim_active() -> bool:
	return _aim_touch != -1 or _mouse_aim_active


func _is_safe_room_scene() -> bool:
	var scene := get_tree().current_scene
	return scene != null and String(scene.name).to_lower() == "saferoom"


func _mobile_move_direction(player_node: Node2D) -> Vector2:
	if _object_has_property(player_node, "direction"):
		var player_direction = player_node.get("direction")
		if player_direction is Vector2:
			return player_direction as Vector2
	if _move_touch != -1:
		return _move_vector
	return Vector2.ZERO


func _original_move_state_target(player_node: Node2D, move_direction: Vector2, reloading: bool) -> int:
	if _is_safe_room_scene():
		return MOBILE_MOVE_STATE_FRONTWALK
	var native_facing_left := true
	if player_node.has_method("mouse_direction"):
		var native_direction = player_node.call("mouse_direction")
		if native_direction is Vector2 and (native_direction as Vector2).length_squared() > 0.0001:
			native_facing_left = (native_direction as Vector2).x <= 0.0
	var moving_left := move_direction.x < -JOY_DEADZONE
	var moving_right := move_direction.x > JOY_DEADZONE
	var moving_backward := (native_facing_left and moving_right) or (not native_facing_left and moving_left)
	if moving_backward:
		return MOBILE_MOVE_STATE_WALK
	if reloading:
		return MOBILE_MOVE_STATE_FRONTWALK
	return MOBILE_MOVE_STATE_RUN


func _apply_mobile_lock_on(controls_visible: bool) -> void:
	if not controls_visible:
		return
	var game := get_node_or_null("/root/Game")
	if game == null:
		return
	var player = game.get("player")
	if not (player is Node2D) or not is_instance_valid(player):
		return
	var player_skill = game.get("player_skill")
	if not (player_skill is Node) or not is_instance_valid(player_skill):
		return
	if not _object_has_property(player_skill, "is_lock_searching") or player_skill.get("is_lock_searching") != true:
		return
	if not player_skill.has_method("try_add_lock"):
		return

	var query := PhysicsPointQueryParameters2D.new()
	query.position = _last_aim_world_pos
	query.collision_mask = 0xFFFFFFFF
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var hits := (player as Node2D).get_world_2d().direct_space_state.intersect_point(query, 32)
	for hit in hits:
		var collider = hit.get("collider")
		if not (collider is Area2D):
			continue
		var hurtbox := collider as Area2D
		if not hurtbox.has_method("receive_hit") or not hurtbox.has_signal("hurt"):
			continue
		var target := _mobile_lock_target_from_hurtbox(hurtbox)
		if target == null or not _mobile_lock_target_is_alive(target):
			continue
		var added = player_skill.call("try_add_lock", target)
		if added == true:
			push_warning("MobileInput insight locked target=" + str(target.get_path()) + " world_pos=" + str(_last_aim_world_pos))


func _mobile_lock_target_from_hurtbox(hurtbox: Area2D) -> Node2D:
	var current: Node = hurtbox
	while current != null:
		if current is Node2D and current.is_in_group("enemies") and current.has_method("get_body_center"):
			return current as Node2D
		current = current.get_parent()
	return null


func _mobile_lock_target_is_alive(target: Node2D) -> bool:
	if not _object_has_property(target, "stats"):
		return true
	var stats = target.get("stats")
	if not (stats is Object) or not _object_has_property(stats, "health"):
		return true
	var health = stats.get("health")
	if typeof(health) == TYPE_INT or typeof(health) == TYPE_FLOAT:
		return float(health) > 0.0
	return true


func _apply_mobile_melee_override(controls_visible: bool, player_node: Node2D = null) -> void:
	if not controls_visible:
		_clear_mobile_melee_lock()
		return
	if player_node == null:
		var game: Variant = get_node_or_null("/root/Game")
		if game == null:
			_clear_mobile_melee_lock()
			return
		var player = game.get("player")
		if not (player is Node2D):
			_clear_mobile_melee_lock()
			return
		player_node = player as Node2D
	var melee_state := _active_melee_state(player_node)
	if melee_state == null:
		_clear_mobile_melee_lock()
		return
	var phase := _object_int_property(melee_state, "phase", -1)
	var is_attacking := phase == 3
	var locked_now := false
	if is_attacking and (not _melee_attack_locked or not _melee_was_active or _melee_last_phase != 3):
		_lock_mobile_melee_target(player_node)
		locked_now = _melee_attack_locked
	elif not is_attacking:
		_melee_attack_locked = false
	var direction := _melee_locked_direction if _melee_attack_locked else _mobile_melee_direction_from_player(player_node)
	if direction == Vector2.ZERO:
		return
	var melee_node := _sync_mobile_melee_node(player_node, direction)
	_sync_mobile_melee_state(melee_state, direction)
	if locked_now:
		_log_mobile_melee_lock(melee_node, melee_state, direction)
	_melee_last_phase = phase
	_melee_was_active = true


func _active_melee_state(player_node: Node2D) -> Node:
	var state_node := _active_player_state(player_node)
	if state_node == null or state_node.name != "MeleeAttack":
		return null
	return state_node


func _active_move_state(player_node: Node2D) -> Node:
	var state_node := _active_player_state(player_node)
	if state_node == null or state_node.name != "MoveState":
		return null
	return state_node


func _active_player_state(player_node: Node2D) -> Node:
	var limbo_hsm = player_node.get("limbo_hsm")
	if not (limbo_hsm is Node):
		limbo_hsm = player_node.get_node_or_null("LimboHSM")
	if not (limbo_hsm is Node):
		return null
	var hsm_node := limbo_hsm as Node
	if not hsm_node.has_method("get_active_state"):
		return null
	var active_state = hsm_node.call("get_active_state")
	if not (active_state is Node):
		return null
	return active_state as Node


func _lock_mobile_melee_target(player_node: Node2D) -> void:
	var direction := _mobile_melee_direction_from_player(player_node)
	if direction == Vector2.ZERO:
		return
	_melee_attack_locked = true
	_melee_locked_target = player_node.global_position + direction * 100.0
	_melee_locked_direction = direction


func _clear_mobile_melee_lock() -> void:
	_melee_attack_locked = false
	_melee_locked_target = Vector2.ZERO
	_melee_locked_direction = Vector2.ZERO
	_melee_last_phase = -1
	_melee_was_active = false


func get_mobile_aim_position() -> Vector2:
	return _last_aim_world_pos


func is_mobile_aim_active() -> bool:
	return _is_mobile_aim_active() and _has_aim_world_pos

func _mobile_direction_from_player(player_node: Node2D) -> Vector2:
	var delta := _last_aim_world_pos - player_node.global_position
	if delta.length_squared() <= 0.0001:
		return Vector2.ZERO
	return delta.normalized()


func _mobile_melee_direction_from_player(player_node: Node2D) -> Vector2:
	if _move_vector.length() > JOY_DEADZONE:
		return _move_vector.normalized()
	if _has_mobile_facing:
		return Vector2.LEFT if _last_mobile_facing_left else Vector2.RIGHT
	var sprite = player_node.get("sprite_2d")
	if not (sprite is Sprite2D):
		sprite = player_node.get_node_or_null("Sprite2D")
	if sprite is Sprite2D and (sprite as Sprite2D).flip_h:
		return Vector2.LEFT
	return Vector2.RIGHT


func _sync_mobile_melee_node(player_node: Node2D, direction: Vector2) -> Node2D:
	var melee = player_node.get("melee_attack")
	if not (melee is Node2D):
		melee = player_node.get_node_or_null("MeleeAttack")
	if not (melee is Node2D):
		return null
	var melee_node := melee as Node2D
	melee_node.global_rotation = direction.angle()
	melee_node.scale = Vector2(1.0, 1.0 if direction.x > 0.0 else -1.0)
	var damage = melee_node.get("damage")
	if damage != null and _object_has_property(damage, "direction"):
		damage.set("direction", direction)
	return melee_node


func _sync_mobile_melee_state(melee_state: Node, direction: Vector2) -> void:
	if _object_has_property(melee_state, "dash_direction"):
		melee_state.set("dash_direction", direction)


func _log_mobile_melee_lock(melee_node: Node2D, melee_state: Node, direction: Vector2) -> void:
	var damage_direction: Variant = null
	var rotation_value: Variant = null
	if melee_node != null:
		rotation_value = melee_node.global_rotation
		var damage = melee_node.get("damage")
		if damage != null and _object_has_property(damage, "direction"):
			damage_direction = damage.get("direction")
	var dash_direction: Variant = null
	if _object_has_property(melee_state, "dash_direction"):
		dash_direction = melee_state.get("dash_direction")
	push_warning("MobileInput melee locked target=" + str(_melee_locked_target) + " direction=" + str(direction) + " rotation=" + str(rotation_value) + " damage_direction=" + str(damage_direction) + " dash_direction=" + str(dash_direction))


func _object_int_property(object: Object, property_name: String, fallback: int) -> int:
	if not _object_has_property(object, property_name):
		return fallback
	var value = object.get(property_name)
	if typeof(value) == TYPE_INT:
		return int(value)
	return fallback


func _object_has_property(object: Object, property_name: String) -> bool:
	if object == null:
		return false
	for property in object.get_property_list():
		if String(property.get("name", "")) == property_name:
			return true
	return false


func _apply_android_render_compat() -> void:
	if not OS.has_feature("android"):
		return
	var scene := get_tree().current_scene
	var scene_id := scene.get_instance_id() if scene != null else 0
	if scene_id != _render_compat_scene_id:
		_render_compat_scene_id = scene_id
		_render_compat_pending_passes = RENDER_COMPAT_PASSES_PER_SCENE

	if not _render_compat_global_done:
		_render_compat_global_done = _hide_global_shader_overlays()

	if _render_compat_pending_passes <= 0:
		return
	_render_compat_pending_passes -= 1
	if scene != null:
		_disable_canvas_light_shadows(scene)


func _hide_global_shader_overlays() -> bool:
	var game := get_node_or_null("/root/Game")
	if game == null:
		return false
	_hide_shader_overlay(game.get_node_or_null("CinemaMode/Vignette"))
	_hide_shader_overlay(game.get_node_or_null("CanvasLayer/TimeStop"))
	return true


func _hide_shader_overlay(node: Node) -> void:
	var overlay := node as CanvasItem
	if overlay == null:
		return
	overlay.visible = false


func _disable_canvas_light_shadows(node: Node) -> void:
	var light := node as Light2D
	if light != null:
		light.shadow_enabled = false
	for child in node.get_children():
		_disable_canvas_light_shadows(child)


func _viewport_to_window_mouse_pos(pos: Vector2) -> Vector2:
	return get_viewport().get_stretch_transform() * pos


func _debug_mouse_position(context: String, raw: Vector2, adjusted: Vector2) -> void:
	if not DEBUG_MOUSE_LOG:
		return
	var now := Time.get_ticks_msec()
	if _mouse_debug_count >= 10 and now - _last_mouse_debug_msec < 1000:
		return
	_mouse_debug_count += 1
	_last_mouse_debug_msec = now
	print("MobileInput mouse ", context, " raw=", raw, " adjusted=", adjusted, " window=", _viewport_to_window_mouse_pos(adjusted), " viewport=", get_viewport().get_visible_rect().size, " screen=", DisplayServer.screen_get_size(), " window_size=", get_window().size, " current=", get_viewport().get_mouse_position(), " mode=", _mouse_event_position_mode)


func _last_pointer_or_center() -> Vector2:
	if _last_pointer_pos != Vector2.ZERO:
		return _last_pointer_pos
	return get_viewport().get_visible_rect().size * 0.5


func _button_mask_for(button_index: int) -> int:
	if button_index == MOUSE_BUTTON_RIGHT:
		return MOUSE_BUTTON_MASK_RIGHT
	return MOUSE_BUTTON_MASK_LEFT


func _emit_key_event(keycode_value: int, pressed: bool) -> void:
	Input.parse_input_event(_make_key_event(keycode_value, pressed, false))


func _emit_physical_key_event(physical_keycode_value: int, pressed: bool) -> void:
	Input.parse_input_event(_make_key_event(physical_keycode_value, pressed, true))


func _make_key_event(keycode_value: int, pressed: bool, physical_only: bool) -> InputEventKey:
	var event := InputEventKey.new()
	if physical_only:
		event.keycode = 0
		event.physical_keycode = keycode_value
	else:
		event.keycode = keycode_value
		event.physical_keycode = keycode_value
	if keycode_value >= KEY_A and keycode_value <= KEY_Z:
		event.unicode = keycode_value + 32
	elif keycode_value >= KEY_0 and keycode_value <= KEY_9:
		event.unicode = keycode_value
	elif keycode_value == KEY_SPACE:
		event.unicode = 32
	event.pressed = pressed
	return event


func _process_item_popup_accept() -> void:
	if not _item_popup_accept_pending:
		return
	var now := Time.get_ticks_msec()
	if now < _item_popup_next_attempt_msec:
		return
	var result := _try_accept_item_popup_now(true)
	if result == ITEM_POPUP_RESULT_ACCEPTED:
		_release_continue_actions_for_popup()
		_clear_item_popup_accept_request()
		return
	if now >= _item_popup_accept_deadline_msec:
		var popups := _find_item_get_info_nodes()
		var popup := popups[0] if not popups.is_empty() else null
		_log_item_popup("pending timed out", popup, true)
		_clear_item_popup_accept_request()
		return
	if result == ITEM_POPUP_RESULT_MISSING:
		if _has_item_popup_visual() or _is_game_paused():
			_item_popup_next_attempt_msec = now + ITEM_POPUP_RETRY_INTERVAL_MSEC
			return
		_log_item_popup("pending cleared; popup missing", null, true)
		_clear_item_popup_accept_request()
		return
	_item_popup_next_attempt_msec = now + ITEM_POPUP_RETRY_INTERVAL_MSEC


func _request_item_popup_accept() -> bool:
	var result := _try_accept_item_popup_now(false)
	if result == ITEM_POPUP_RESULT_ACCEPTED:
		_clear_item_popup_accept_request()
		return true
	if result == ITEM_POPUP_RESULT_WAITING:
		_schedule_item_popup_accept_request()
		return true
	if _has_item_popup_visual():
		_schedule_item_popup_accept_request()
		return true
	return false


func _schedule_item_popup_accept_request() -> void:
	var now := Time.get_ticks_msec()
	if _item_popup_accept_pending:
		_item_popup_next_attempt_msec = min(_item_popup_next_attempt_msec, now + ITEM_POPUP_RETRY_INTERVAL_MSEC)
		return
	_item_popup_accept_pending = true
	_item_popup_accept_deadline_msec = now + ITEM_POPUP_ACCEPT_TIMEOUT_MSEC
	_item_popup_next_attempt_msec = now + ITEM_POPUP_RETRY_INTERVAL_MSEC
	var popups := _find_item_get_info_nodes()
	var popup := popups[0] if not popups.is_empty() else null
	_log_item_popup("waiting for can_input", popup, false)


func _clear_item_popup_accept_request() -> void:
	_item_popup_accept_pending = false
	_item_popup_accept_deadline_msec = 0
	_item_popup_next_attempt_msec = 0


func _release_continue_actions_for_popup() -> void:
	for action in ["interact", "dialogic_default_action", "skip", "ui_accept"]:
		if InputMap.has_action(action):
			Input.action_release(action)
			_emit_action_event(action, false)
			_pressed_actions.erase(action)
			_pushed_action_releases.erase(action)
	_continue_press_active = false


func _deliver_interact_to_item_popups() -> bool:
	return _try_accept_item_popup_now(false) == ITEM_POPUP_RESULT_ACCEPTED


func _try_accept_item_popup_now(log_waiting: bool) -> int:
	var popups := _find_item_get_info_nodes()
	if popups.is_empty():
		return ITEM_POPUP_RESULT_MISSING
	if not log_waiting:
		_log_item_popup("exact node found", popups[0], true)
	var waiting_node: Node = null
	for popup in popups:
		var result := _try_accept_single_item_popup(popup)
		if result == ITEM_POPUP_RESULT_ACCEPTED:
			return ITEM_POPUP_RESULT_ACCEPTED
		if result == ITEM_POPUP_RESULT_WAITING and waiting_node == null:
			waiting_node = popup
	if waiting_node != null:
		if log_waiting:
			_log_item_popup("waiting for can_input", waiting_node, false)
		return ITEM_POPUP_RESULT_WAITING
	return ITEM_POPUP_RESULT_MISSING


func _try_accept_single_item_popup(node: Node) -> int:
	if node == null or not is_instance_valid(node) or node.is_queued_for_deletion():
		return ITEM_POPUP_RESULT_MISSING
	var can_input = node.get("can_input")
	if typeof(can_input) != TYPE_BOOL:
		return ITEM_POPUP_RESULT_MISSING
	if not can_input:
		return ITEM_POPUP_RESULT_WAITING
	var action_event := _make_action_event("interact", true)
	if node.has_method("_input"):
		node.call("_input", action_event)
	if is_instance_valid(node) and not node.is_queued_for_deletion():
		if not _accept_item_get_info_node(node):
			_log_item_popup("input delivered but fallback did not accept", node, true)
			return ITEM_POPUP_RESULT_WAITING
	_log_item_popup("accepted", node, true)
	return ITEM_POPUP_RESULT_ACCEPTED


func _find_item_get_info_nodes() -> Array[Node]:
	var nodes: Array[Node] = []
	_find_item_get_info_nodes_recursive(get_tree().root, nodes)
	return nodes


func _find_item_get_info_nodes_recursive(node: Node, nodes: Array[Node]) -> void:
	if node == null:
		return
	if _is_item_get_info_node(node):
		nodes.append(node)
	for child in node.get_children():
		_find_item_get_info_nodes_recursive(child, nodes)


func _log_item_popup(message: String, node: Node, force: bool) -> void:
	var now := Time.get_ticks_msec()
	if not force and now - _item_popup_last_log_msec < ITEM_POPUP_LOG_INTERVAL_MSEC:
		return
	_item_popup_last_log_msec = now
	var item_value: Variant = null
	var can_input_value: Variant = null
	var node_path := ""
	var script_path := ""
	if node != null and is_instance_valid(node):
		item_value = node.get("item")
		can_input_value = node.get("can_input")
		node_path = str(node.get_path())
		var node_script: Script = node.get_script()
		if node_script != null:
			script_path = node_script.resource_path
	print("MobileInput item popup ", message, " node=", node_path, " script=", script_path, " item=", item_value, " can_input=", can_input_value)
	if message == "accepted":
		push_warning("MobileInput popup accepted item=" + str(item_value))


func _is_item_get_info_node(node: Node) -> bool:
	var item = node.get("item")
	if typeof(item) == TYPE_STRING and str(item).begins_with("blessing_synergy:"):
		return false
	var can_input = node.get("can_input")
	if typeof(item) == TYPE_STRING and typeof(can_input) == TYPE_BOOL:
		return true
	var script: Script = node.get_script()
	if script == null:
		return false
	var path: String = script.resource_path.to_lower()
	return path.ends_with("scripts/props/item_get_info.gd") or path.ends_with("scripts/props/item_get_info.gdc")


func _has_item_popup_visual() -> bool:
	return _has_item_popup_visual_recursive(get_tree().root)


func _has_item_popup_visual_recursive(node: Node) -> bool:
	if node == null:
		return false
	if _looks_like_item_get_info_canvas(node):
		return true
	for child in node.get_children():
		if _has_item_popup_visual_recursive(child):
			return true
	return false


func _looks_like_item_get_info_canvas(node: Node) -> bool:
	if not (node is CanvasLayer):
		return false
	if typeof(node.get("item")) == TYPE_STRING and str(node.get("item")).begins_with("blessing_synergy:"):
		return false
	var canvas_item := node as CanvasItem
	if canvas_item != null and not canvas_item.visible:
		return false
	if node.has_node("Control/Container/MarginContainer/HBoxContainer/VBoxContainer/LabelInstruction"):
		return true
	if _has_descendant_named(node, "LabelInstruction"):
		return true
	if _has_descendant_text(node, "[F]") and (_has_descendant_text(node, "继续") or _has_descendant_text(node, "Continue") or _has_descendant_text(node, "CONTINUE")):
		return true
	return false


func _has_descendant_named(node: Node, target_name: String) -> bool:
	if node.name == target_name:
		return true
	for child in node.get_children():
		if _has_descendant_named(child, target_name):
			return true
	return false


func _has_descendant_text(node: Node, needle: String) -> bool:
	var text_value = node.get("text")
	if typeof(text_value) == TYPE_STRING and String(text_value).contains(needle):
		return true
	for child in node.get_children():
		if _has_descendant_text(child, needle):
			return true
	return false


func _accept_item_get_info_node(node: Node) -> bool:
	var item_value = node.get("item")
	if typeof(item_value) != TYPE_STRING:
		return false
	var game: Variant = get_node_or_null("/root/Game")
	if game == null:
		return false
	var inventory: Variant = game.get("inventory_data")
	var weapon_stats: Variant = game.get("weapon_current_stats")
	var cursor: Variant = game.get("cursor")
	var sound_manager: Variant = get_node_or_null("/root/SoundManager")

	match item_value:
		"old_pendant":
			if weapon_stats != null:
				weapon_stats.set("quick_slot_1", "Revolver")
				weapon_stats.set("quick_slot_5", "Sword")
			_set_inventory_item(inventory, "old_pendant", 1)
			_emit_inventory_item(inventory, "old_pendant")
			_emit_inventory_item(inventory, "REVOLVER")
			_emit_inventory_item(inventory, "LONGSWORD")
		"heart_container":
			_add_inventory_item(inventory, "heart_container", 1)
			_emit_inventory_item(inventory, "heart_container")
		"body_of_plunder":
			_set_inventory_item(inventory, "body_of_plunder", 1)
		"holy_water", "holy_water_noa":
			var effect_manager: Variant = game.get("effect_manager")
			if effect_manager != null and effect_manager.has_method("spawn_heal_effect"):
				effect_manager.call("spawn_heal_effect")
			var player_stats: Variant = game.get("player_stats")
			if player_stats != null and player_stats.has_method("full_heal"):
				player_stats.call("full_heal")
			var dialogue_manager: Variant = game.get("dialogue_manager")
			_emit_object_signal(dialogue_manager, "set_dialogue")
		"eye_of_insight":
			_set_inventory_item(inventory, "eye_of_insight", 1)
		"blessing_of_the_angel":
			_set_inventory_item(inventory, "blessing_of_the_angel", 1)
		"katana":
			if weapon_stats != null:
				weapon_stats.set("quick_slot_5", "Katana")
			game.set("is_in_story", true)
			var dialogic: Variant = get_node_or_null("/root/Dialogic")
			if dialogic != null and dialogic.has_method("start"):
				dialogic.call("start", "chapter2", "2-boss-save-2")
		"ring":
			_set_inventory_item(inventory, "ring", 1)
			_emit_inventory_item(inventory, "ring")
		"law_of_time":
			_set_inventory_item(inventory, "law_of_time", 1)
		"matter_creation":
			_set_inventory_item(inventory, "matter_creation", 1)
		"power_of_maou":
			_set_inventory_item(inventory, "power_of_maou", 1)
		_:
			return false

	if cursor != null and cursor.has_method("check_weapon_cursor"):
		cursor.call("check_weapon_cursor")
	game.set("pause", false)
	if sound_manager != null and sound_manager.has_method("play_sfx"):
		sound_manager.call("play_sfx", "OpenShop")
	node.queue_free()
	get_viewport().set_input_as_handled()
	return true


func _set_inventory_item(inventory: Variant, item_name: String, value: int) -> void:
	if inventory == null:
		return
	var items = inventory.get("items")
	if typeof(items) == TYPE_DICTIONARY:
		items[item_name] = value
		inventory.set("items", items)


func _add_inventory_item(inventory: Variant, item_name: String, value: int) -> void:
	if inventory == null:
		return
	var items = inventory.get("items")
	if typeof(items) == TYPE_DICTIONARY:
		items[item_name] = int(items.get(item_name, 0)) + value
		inventory.set("items", items)


func _emit_inventory_item(inventory: Variant, item_name: String) -> void:
	_emit_object_signal(inventory, "item_get", item_name, true)


func _emit_object_signal(object_value: Variant, signal_name: String, arg: Variant = null, has_arg: bool = false) -> void:
	if object_value == null:
		return
	var signal_value = object_value.get(signal_name)
	if signal_value is Signal:
		if has_arg:
			signal_value.emit(arg)
		else:
			signal_value.emit()


func _update_stick_visual(delta: Vector2) -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var center := _move_center
	if center == Vector2.ZERO:
		center = _default_stick_center()
	_stick_base.position = center - _stick_base.custom_minimum_size * 0.5
	_stick_knob.position = center + delta - _stick_knob.custom_minimum_size * 0.5


func _mod_menu_gui_root() -> Node:
	var game := get_node_or_null("/root/Game")
	if game == null:
		return null
	var ui = game.get("UI")
	if not (ui is Node):
		return null
	var panel := ui.get_node_or_null("ModMenuPanel") as Control
	var button := ui.get_node_or_null("ModMenuButton") as Control
	if panel != null and panel.visible and panel.is_visible_in_tree():
		return ui
	if button != null and button.is_visible_in_tree():
		return ui
	return null


func _mod_menu_contains_point(root: Node, pos: Vector2) -> bool:
	if root == null:
		return false
	var button := root.get_node_or_null("ModMenuButton") as Control
	var panel := root.get_node_or_null("ModMenuPanel") as Control
	if button != null and button.is_visible_in_tree() and button.get_global_rect().has_point(pos):
		return true
	if panel != null and panel.visible and panel.is_visible_in_tree() and panel.get_global_rect().has_point(pos):
		return true
	return false

func get_mobile_melee_direction(player_node: Node2D) -> Vector2:
	if not _enabled or _root_control == null or not _root_control.visible:
		return Vector2.ZERO
	return _mobile_melee_direction_from_player(player_node)
