extends Node3D

@export_enum("Title Menu", "Pause Menu")
var menu_type: String = "Title Menu"

@export var color: Color

@onready var play: FramedMeshInstance = $"Play Button/Play"
@onready var settings: FramedMeshInstance = $"Settings Button/Settings"
@onready var controls: FramedMeshInstance = $"Controls Button/Controls"
@onready var quit: FramedMeshInstance = $"Quit Button/Quit"
@onready var controls_panel: Node3D = $"Controls Panel"
@onready var settings_panel: Node3D = $"Settings Panel"
@onready var gamemode_panel: Node3D = $"Gamemode Panel"

var buttons: Array[FramedMeshInstance] = []
var selected_index: int = 0
var input_enabled: bool = true
var original_color: Color

func _ready():
	buttons = [play, settings, controls, quit]
	get_original_color()
	if Input.get_connected_joypads():
		highlight_selected()
	if menu_type == "Pause Menu":
		play.current_frame = 22
	Player.reset()
	Animal.reset()
	Vegetable.reset()
	get_tree().paused = false

# Mouse interaction
func _on_play_button_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Audio.play_sfx(load(Audio.ui_confirm_sound))
			if menu_type == "Title Menu":
				input_enabled = false
				gamemode_panel.show()
				gamemode_panel.input_enabled = true
				gamemode_panel.pop_in_tween()
				for button in buttons:
					button.get_parent_node_3d().input_ray_pickable = false
			if menu_type == "Pause Menu":
				get_parent_node_3d().pop_out_tween()
				get_tree().paused = false
				for players in get_parent_node_3d().player:
					players.process_mode = Node.PROCESS_MODE_INHERIT
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _on_settings_button_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Audio.play_sfx(load(Audio.ui_confirm_sound))
			input_enabled = false
			settings_panel.show()
			settings_panel.input_enabled = true
			settings_panel.pop_in_tween()
			for button in buttons:
				button.get_parent_node_3d().input_ray_pickable = false

func _on_controls_button_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Audio.play_sfx(load(Audio.ui_confirm_sound))
			controls_panel.show()
			controls_panel.pop_in_tween()
			input_enabled = false
			for button in buttons:
				button.get_parent_node_3d().input_ray_pickable = false

func _on_quit_button_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Audio.play_sfx(load(Audio.ui_confirm_sound))
			if menu_type == "Title Menu":
				get_tree().quit()
			if menu_type == "Pause Menu":
				LoadingScreen.start_transition("res://scenes/ui/title/title.tscn", LoadingScreen.get_instance().Direction.DOWN)

# Hover effects
func _on_play_button_mouse_entered() -> void:
	highlight_button(play)

func _on_settings_button_mouse_entered() -> void:
	highlight_button(settings)

func _on_controls_button_mouse_entered() -> void:
	highlight_button(controls)

func _on_quit_button_mouse_entered() -> void:
	highlight_button(quit)

func _on_play_button_mouse_exited() -> void:
	unhighlight_button(play)

func _on_settings_button_mouse_exited() -> void:
	unhighlight_button(settings)

func _on_controls_button_mouse_exited() -> void:
	unhighlight_button(controls)

func _on_quit_button_mouse_exited() -> void:
	unhighlight_button(quit)

# Keyboard input
func _process(_delta: float) -> void:
	if not input_enabled:
		return
	if Input.is_action_just_pressed("ui_down"):
		selected_index = (selected_index + 1) % buttons.size()
		highlight_selected()
	elif Input.is_action_just_pressed("ui_up"):
		selected_index = (selected_index - 1 + buttons.size()) % buttons.size()
		highlight_selected()
	elif Input.is_action_just_pressed("ui_accept"):
		activate_selected()

# Highlighting logic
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
	change_color(button, original_color)
	scale_down_tween(button)

func unhighlight_all():
	for button in buttons:
		unhighlight_button(button)

# Tween animation
func play_tween(button: FramedMeshInstance):
	if not self.is_visible_in_tree():
		return
	var tween := create_tween()
	tween.tween_property(button, "position", Vector3(0, -2.7, 0), 0.1)
	tween.tween_property(button, "position", Vector3(0, -2.9, 0), 0.1)
	tween.tween_property(button, "position", Vector3(0, -2.8, 0), 0.1)
	Audio.play_sfx(load(Audio.ui_select_sound))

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

# Color change
func change_color(button: FramedMeshInstance, new_color: Color):
	var material = button.get_active_material(0)
	material.set_shader_parameter("color", new_color)

# Get Original color
func get_original_color() -> void:
	var material = buttons[0].get_active_material(0)
	original_color = material.get_shader_parameter("color")

# Button activation
func activate_selected():
	Audio.play_sfx(load(Audio.ui_confirm_sound))
	Input.start_joy_vibration(0, 0.3, 0.6, 0.12)
	match selected_index:
		0:
			if menu_type == "Title Menu":
				input_enabled = false
				gamemode_panel.show()
				gamemode_panel.highlight_selected()
				gamemode_panel.pop_in_tween()
				await get_tree().create_timer(0.05).timeout
				gamemode_panel.input_enabled = true
				for button in buttons:
					button.get_parent_node_3d().input_ray_pickable = false
			if menu_type == "Pause Menu":
				get_parent_node_3d().pop_out_tween()
				for players in get_parent_node_3d().player:
					players.process_mode = Node.PROCESS_MODE_INHERIT
				get_tree().paused = false
		1:
			input_enabled = false
			settings_panel.show()
			settings_panel.highlight_selected()
			settings_panel.pop_in_tween()
			await get_tree().create_timer(0.05).timeout
			settings_panel.input_enabled = true
		2:
			controls_panel.show()
			controls_panel.pop_in_tween()
			input_enabled = false
		3:
			if menu_type == "Title Menu":
				get_tree().quit()
			if menu_type == "Pause Menu":
				get_tree().paused = false
				LoadingScreen.start_transition("res://scenes/ui/title/title.tscn", LoadingScreen.get_instance().Direction.DOWN)
