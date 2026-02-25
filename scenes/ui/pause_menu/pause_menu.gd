extends MeshInstance3D
class_name PauseMenu

@export var player: Array[Node3D]
@export var timer: TimerUI
@export var panel_size: Vector3 = Vector3(2,2,2)

var was_opened_with_mouse := false  # Track how the menu was opened
var can_open_menu: bool = true

signal menu_opened
signal menu_closed

func _ready() -> void:
	visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("open_close_menu") and can_open_menu:
		# Determine if ESC came from mouse, keyboard, or controller
		var is_keyboard_or_controller := event is InputEventKey

		if is_submenu_open():
			return
		else:
			toggle_ui_panel(is_keyboard_or_controller)

func toggle_ui_panel(show_cursor: bool = true) -> void:
	if visible:
		# CLOSE the pause menu
		pop_out_tween()
		#visible = false
		get_tree().paused = false
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		if player:
			for players in player:
				players.process_mode = Node.PROCESS_MODE_INHERIT
		timer.resume_timer()
		emit_signal("menu_closed")
	else:
		# OPEN the pause menu
		visible = true
		get_tree().paused = true
		timer.pause_timer()
		pop_in_tween()

		# Show mouse cursor only if opened with keyboard/controller
		if show_cursor:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

		if player:
			for players in player:
				players.process_mode = Node.PROCESS_MODE_DISABLED
		emit_signal("menu_opened")

func pop_in_tween():
	if not is_visible_in_tree():
		show()
	
	scale = Vector3(0.001, 0.001, 0.001)

	var tween := create_tween()
	tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tween.tween_property(self, "scale", panel_size, 0.35)

func pop_out_tween():
	var tween := create_tween()
	tween.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	tween.tween_property(self, "scale", Vector3(0.001, 0.001, 0.001), 0.25)
	tween.connect("finished", Callable(self, "hide"))

func is_submenu_open() -> bool:
	var button_ui := get_child(0) as Node3D
	return button_ui.settings_panel.visible or button_ui.controls_panel.visible or button_ui.gamemode_panel.visible
