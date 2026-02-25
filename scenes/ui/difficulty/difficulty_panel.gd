extends Node3D

@export var color: Color
@export var gamemode_panel: Node3D

@onready var tutorial_button: FramedMeshInstance = $"Farm Size/Tutorial Button/Tutorial"
@onready var small_button: FramedMeshInstance = $"Farm Size/Small Button/Small"
@onready var medium_button: FramedMeshInstance = $"Farm Size/Medium Button/Medium"
@onready var large_button: FramedMeshInstance = $"Farm Size/Large Button/Large"

@onready var easy_button: FramedMeshInstance = $"AI Difficulty/Easy Button/Easy"
@onready var normal_button: FramedMeshInstance = $"AI Difficulty/Normal Button/Normal"
@onready var hard_button: FramedMeshInstance = $"AI Difficulty/Hard Button/Hard"
@onready var expert_button: FramedMeshInstance = $"AI Difficulty/Expert Button/Expert"

@onready var grid_spawner: GridSpawner = $GridSpawner
@onready var ground: FramedMeshInstance = $Ground

@onready var farm_size: Node3D = $"Farm Size"
@onready var ai_difficulty: Node3D = $"AI Difficulty"

var buttons: Array[FramedMeshInstance] = []
var selected_index: int = 0
var input_enabled: bool = false
var ai_mode_selected: bool = false

func _ready():
	buttons = [tutorial_button, small_button, medium_button, large_button]
	input_enabled = false

func _process(_delta: float) -> void:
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
	elif Input.is_action_just_pressed("open_close_menu"):
		pop_out_tween()
		#hide()
		get_parent_node_3d().input_enabled = false
		input_enabled = false
		button_setup(false)
		gamemode_panel.show()
		gamemode_panel.input_enabled = true
		gamemode_panel.pop_in_tween()
		for button in get_parent_node_3d().buttons:
			button.get_parent_node_3d().input_ray_pickable = false

func button_setup(mode_picked: bool):
	ai_mode_selected = mode_picked
	if ai_mode_selected == false:
		farm_size.show()
		ai_difficulty.hide()
		buttons = [tutorial_button, small_button, medium_button, large_button]
	else:
		farm_size.hide()
		pop_in_tween()
		ai_difficulty.show()
		buttons = [easy_button, normal_button, hard_button, expert_button]
	
	# Always reset to first button in the new list
	selected_index = 0
	if Input.get_connected_joypads():
		highlight_selected()

func pop_in_tween():
	if not is_visible_in_tree():
		show()
	
	scale = Vector3(0.001, 0.001, 0.001)

	var tween := create_tween()
	tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tween.tween_property(self, "scale", Vector3(4, 4, 4), 0.35)

func pop_out_tween():
	var tween := create_tween()
	tween.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	tween.tween_property(self, "scale", Vector3(0.001, 0.001, 0.001), 0.25)
	tween.connect("finished", Callable(self, "hide"))

func highlight_selected():
	for i in range(buttons.size()):
		if i == selected_index:
			highlight_button(buttons[i])
		else:
			unhighlight_button(buttons[i])
			
	if not ai_mode_selected:
		update_farm_preview()

func highlight_button(button: FramedMeshInstance):
	play_tween(button)
	scale_up_tween(button)
	change_color(button, color)
	Input.start_joy_vibration(0, 0.1, 0.2, 0.05)

func unhighlight_button(button: FramedMeshInstance):
	change_color(button, Color.WHITE)
	scale_down_tween(button)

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
	if ai_mode_selected:
		match selected_index:
			0:
				toggle_easy()
			1:
				toggle_medium()
			2:
				toggle_hard()
			3:
				toggle_expert()
	else:
		match selected_index:
			0:
				toggle_tutorial_size()
			1:
				toggle_small_size()
			2:
				toggle_medium_size()
			3:
				toggle_large_size()

func toggle_tutorial_size() -> void:
	if gamemode_panel.mode_picked == "AI":
		button_setup(true)
	else:
		LoadingScreen.start_transition("res://scenes/farm/farm_tutorial.tscn", LoadingScreen.get_instance().Direction.UP)
		Game.grid_size_string = "3"

func toggle_small_size() -> void:
	if gamemode_panel.mode_picked == "Singleplayer":
		LoadingScreen.start_transition("res://scenes/farm/farm.tscn", LoadingScreen.get_instance().Direction.UP)
	if gamemode_panel.mode_picked == "Multiplayer":
		LoadingScreen.start_transition("res://scenes/farm/farm_multiplayer.tscn", LoadingScreen.get_instance().Direction.UP)
	if gamemode_panel.mode_picked == "AI":
		button_setup(true)
	Game.grid_size_string = "5"

func toggle_medium_size() -> void:
	if gamemode_panel.mode_picked == "Singleplayer":
		LoadingScreen.start_transition("res://scenes/farm/farm.tscn", LoadingScreen.get_instance().Direction.UP)
	if gamemode_panel.mode_picked == "Multiplayer":
		LoadingScreen.start_transition("res://scenes/farm/farm_multiplayer.tscn", LoadingScreen.get_instance().Direction.UP)
	if gamemode_panel.mode_picked == "AI":
		button_setup(true)
	Game.grid_size_string = "7"

func toggle_large_size() -> void:
	if gamemode_panel.mode_picked == "Singleplayer":
		LoadingScreen.start_transition("res://scenes/farm/farm.tscn", LoadingScreen.get_instance().Direction.UP)
	if gamemode_panel.mode_picked == "Multiplayer":
		LoadingScreen.start_transition("res://scenes/farm/farm_multiplayer.tscn", LoadingScreen.get_instance().Direction.UP)
	if gamemode_panel.mode_picked == "AI":
		button_setup(true)
	Game.grid_size_string = "9"

func toggle_easy() -> void:
	LoadingScreen.start_transition("res://scenes/farm/farm_ai.tscn", LoadingScreen.get_instance().Direction.UP)
	Game.difficulty = "Easy"

func toggle_medium() -> void:
	LoadingScreen.start_transition("res://scenes/farm/farm_ai.tscn", LoadingScreen.get_instance().Direction.UP)
	Game.difficulty = "Medium"

func toggle_hard() -> void:
	LoadingScreen.start_transition("res://scenes/farm/farm_ai.tscn", LoadingScreen.get_instance().Direction.UP)
	Game.difficulty = "Hard"

func toggle_expert() -> void:
	LoadingScreen.start_transition("res://scenes/farm/farm_ai.tscn", LoadingScreen.get_instance().Direction.UP)
	Game.difficulty = "Expert"

func update_farm_preview():
	match selected_index:
		0:
			grid_spawner.grid_size_string = "3"
			grid_spawner.spawn_grid()
			ground.current_frame = 0
		1:
			grid_spawner.grid_size_string = "5"
			grid_spawner.spawn_grid()
			ground.current_frame = 1
		2:
			grid_spawner.grid_size_string = "7"
			grid_spawner.spawn_grid()
			ground.current_frame = 2
		3:
			grid_spawner.grid_size_string = "9"
			grid_spawner.spawn_grid()
			ground.current_frame = 3

func _on_tutorial_button_mouse_entered() -> void:
	highlight_button(tutorial_button)
	grid_spawner.grid_size_string = "3"
	ground.current_frame = 0

func _on_small_button_mouse_entered() -> void:
	highlight_button(small_button)
	grid_spawner.grid_size_string = "5"
	ground.current_frame = 1

func _on_medium_button_mouse_entered() -> void:
	highlight_button(medium_button)
	grid_spawner.grid_size_string = "7"
	ground.current_frame = 2

func _on_large_button_mouse_entered() -> void:
	highlight_button(large_button)
	grid_spawner.grid_size_string = "9"
	ground.current_frame = 3

func _on_easy_button_mouse_entered() -> void:
	highlight_button(easy_button)

func _on_normal_button_mouse_entered() -> void:
	highlight_button(normal_button)

func _on_hard_button_mouse_entered() -> void:
	highlight_button(hard_button)

func _on_expert_button_mouse_entered() -> void:
	highlight_button(expert_button)

func _on_tutorial_button_mouse_exited() -> void:
	unhighlight_button(tutorial_button)
	grid_spawner.clear_existing_grid()
	grid_spawner.spawn_grid()

func _on_small_button_mouse_exited() -> void:
	unhighlight_button(small_button)
	grid_spawner.clear_existing_grid()
	grid_spawner.spawn_grid()

func _on_medium_button_mouse_exited() -> void:
	unhighlight_button(medium_button)
	grid_spawner.clear_existing_grid()
	grid_spawner.spawn_grid()

func _on_large_button_mouse_exited() -> void:
	unhighlight_button(large_button)
	grid_spawner.clear_existing_grid()
	grid_spawner.spawn_grid()

func _on_easy_button_mouse_exited() -> void:
	unhighlight_button(easy_button)

func _on_normal_button_mouse_exited() -> void:
	unhighlight_button(normal_button)

func _on_hard_button_mouse_exited() -> void:
	unhighlight_button(hard_button)

func _on_expert_button_mouse_exited() -> void:
	unhighlight_button(expert_button)

func _on_tutorial_button_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Audio.play_sfx(load(Audio.ui_confirm_sound))
			toggle_tutorial_size()

func _on_small_button_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Audio.play_sfx(load(Audio.ui_confirm_sound))
			toggle_small_size()

func _on_medium_button_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Audio.play_sfx(load(Audio.ui_confirm_sound))
			toggle_medium_size()

func _on_large_button_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Audio.play_sfx(load(Audio.ui_confirm_sound))
			toggle_large_size()

func _on_easy_button_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Audio.play_sfx(load(Audio.ui_confirm_sound))
			toggle_easy()

func _on_normal_button_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Audio.play_sfx(load(Audio.ui_confirm_sound))
			toggle_medium()

func _on_hard_button_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Audio.play_sfx(load(Audio.ui_confirm_sound))
			toggle_hard()

func _on_expert_button_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Audio.play_sfx(load(Audio.ui_confirm_sound))
			toggle_expert()
