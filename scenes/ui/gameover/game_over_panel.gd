extends Node3D
class_name GameOverPanel

@export var color: Color
@export var timer: TimerUI

@onready var play_again_button: FramedMeshInstance = $"Play Again Button/Play Again"
@onready var quit_button: FramedMeshInstance = $"Quit Button/Quit"

@onready var player_1_wins: Node3D = $"Player 1 Wins"
@onready var player_2_wins: Node3D = $"Player 2 Wins"
@onready var player_ai_wins: Node3D = $"Player AI Wins"
@onready var ran_out_of_time: Node3D = $"Ran Out Of Time"

@export var panel_size: Vector3 = Vector3(2,2,2)

var buttons: Array[FramedMeshInstance] = []
var selected_index: int = 0
var input_enabled: bool = false

func _ready():
	buttons = [play_again_button, quit_button]
	input_enabled = false

func _process(_delta: float) -> void:
	timer_ran_out()
	if not input_enabled:
		return
	if Input.is_action_just_pressed("ui_down"):
		selected_index = (selected_index + 1) % buttons.size()
		highlight_selected()
	if Input.is_action_just_pressed("ui_up"):
		selected_index = (selected_index - 1 + buttons.size()) % buttons.size()
		highlight_selected()
	if Input.is_action_just_pressed("ui_accept"):
		activate_selected()

func timer_ran_out() -> void:
	if timer.is_timer_finished():
		ran_out_of_time.show()
		show_panel()
		var player = get_tree().get_nodes_in_group("Player")
		for players in player:
				players.process_mode = Node.PROCESS_MODE_DISABLED
		var pause_menu = get_tree().get_first_node_in_group("Pause")
		pause_menu.can_open_menu = false

func show_panel() -> void:
	#show()
	pop_in_tween()
	if Input.get_connected_joypads():
		highlight_selected()
	if not Input.get_connected_joypads():
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	await get_tree().create_timer(1).timeout
	input_enabled = true

func highlight_selected():
	for i in range(buttons.size()):
		if i == selected_index:
			highlight_button(buttons[i])
		else:
			unhighlight_button(buttons[i])
			

func highlight_button(button: FramedMeshInstance):
	play_tween(button)
	scale_up_tween(button)
	change_color(button, color)
	Input.start_joy_vibration(0, 0.1, 0.2, 0.05)

func unhighlight_button(button: FramedMeshInstance):
	change_color(button, Color.WHITE)
	scale_down_tween(button)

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

func scale_up_tween(button: FramedMeshInstance):
	if not self.is_visible_in_tree():
		return
	var tween := create_tween()
	tween.tween_property(button, "scale", Vector3(1.05, 1.05, 1.05), 0.1)

func scale_down_tween(button: FramedMeshInstance):
	if not self.is_visible_in_tree():
		return
	var tween := create_tween()
	tween.tween_property(button, "scale", Vector3(1, 1, 1), 0.1)

func play_tween(button: FramedMeshInstance):
	if not self.is_visible_in_tree():
		return
	var tween = create_tween()
	tween.tween_property(button, "position", Vector3(0, 0.1, 0), 0.1)
	tween.tween_property(button, "position", Vector3(0, -0.1, 0), 0.1)
	tween.tween_property(button, "position", Vector3(0, 0, 0), 0.1)
	Audio.play_sfx(load(Audio.ui_select_sound))

func change_color(button: FramedMeshInstance, new_color: Color):
	var material = button.get_active_material(0)
	material.set_shader_parameter("color", new_color)

func activate_selected():
	Audio.play_sfx(load(Audio.ui_confirm_sound))
	Input.start_joy_vibration(0, 0.3, 0.6, 0.12)
	match selected_index:
		0:
			toggle_play_again()
		1:
			toggle_quit()

func toggle_play_again() -> void:
	get_tree().reload_current_scene()

func toggle_quit() -> void:
	LoadingScreen.start_transition("res://scenes/ui/title/title.tscn", LoadingScreen.get_instance().Direction.DOWN)

func _on_play_again_button_mouse_entered() -> void:
	highlight_button(play_again_button)

func _on_quit_button_mouse_entered() -> void:
	highlight_button(quit_button)

func _on_play_again_button_mouse_exited() -> void:
	unhighlight_button(play_again_button)

func _on_quit_button_mouse_exited() -> void:
	unhighlight_button(quit_button)

func _on_play_again_button_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Audio.play_sfx(load(Audio.ui_confirm_sound))
			toggle_play_again()

func _on_quit_button_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Audio.play_sfx(load(Audio.ui_confirm_sound))
			toggle_quit()
