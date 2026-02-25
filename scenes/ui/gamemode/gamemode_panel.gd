extends Node3D

@export var color: Color
@export var difficulty_panel: Node3D

@onready var singleplayer_button: FramedMeshInstance = $"Singleplayer Button/Singleplayer"
@onready var local_multiplayer_button: FramedMeshInstance = $"Local Multi Button/Local Multiplayer"
@onready var ai_button: FramedMeshInstance = $"AI Button/AI"

@onready var singleplayer_farm: FramedMeshInstance = $"Singleplayer Farm"
@onready var local_multi_farm: FramedMeshInstance = $"Local Multi Farm"
@onready var ai_farm: FramedMeshInstance = $"AI Farm"

var buttons: Array[FramedMeshInstance] = []
var selected_index: int = 0
var input_enabled: bool = false
var mode_picked: String

func _ready():
	buttons = [singleplayer_button, local_multiplayer_button, ai_button]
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
		get_parent_node_3d().input_enabled = true
		input_enabled = false
		for button in get_parent_node_3d().buttons:
			button.get_parent_node_3d().input_ray_pickable = true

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
	match selected_index:
		0:
			toggle_single_player()
			difficulty_panel.highlight_selected()
		1:
			toggle_local_multi_player()
			difficulty_panel.highlight_selected()
		2:
			toggle_vesus_ai()
			difficulty_panel.highlight_selected()

func toggle_single_player() -> void:
	open_difficulty_panel()
	mode_picked = "Singleplayer"

func toggle_local_multi_player() -> void:
	open_difficulty_panel()
	mode_picked = "Multiplayer"

func toggle_vesus_ai() -> void:
	open_difficulty_panel()
	mode_picked = "AI"

func open_difficulty_panel() -> void:
	await get_tree().create_timer(0.05).timeout
	difficulty_panel.show()
	difficulty_panel.input_enabled = true
	difficulty_panel.pop_in_tween()
	difficulty_panel.grid_spawner.grid_size_string = Game.DEFAULT_SIZE
	difficulty_panel.ground.current_frame = 0
	input_enabled = false
	hide()
	if Input.get_connected_joypads():
		difficulty_panel.highlight_selected()

func update_farm_preview():
	match selected_index:
		0:
			singleplayer_farm.show()
			local_multi_farm.hide()
			ai_farm.hide()
		1:
			singleplayer_farm.hide()
			local_multi_farm.show()
			ai_farm.hide()
		2:
			singleplayer_farm.hide()
			local_multi_farm.hide()
			ai_farm.show()

func _on_singleplayer_button_mouse_entered() -> void:
	highlight_button(singleplayer_button)
	singleplayer_farm.show()
	local_multi_farm.hide()
	ai_farm.hide()

func _on_local_multi_button_mouse_entered() -> void:
	highlight_button(local_multiplayer_button)
	local_multi_farm.show()
	singleplayer_farm.hide()
	ai_farm.hide()

func _on_ai_button_mouse_entered() -> void:
	highlight_button(ai_button)
	ai_farm.show()
	singleplayer_farm.hide()
	local_multi_farm.hide()

func _on_singleplayer_button_mouse_exited() -> void:
	unhighlight_button(singleplayer_button)

func _on_local_multi_button_mouse_exited() -> void:
	unhighlight_button(local_multiplayer_button)

func _on_ai_button_mouse_exited() -> void:
	unhighlight_button(ai_button)

func _on_singleplayer_button_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Audio.play_sfx(load(Audio.ui_confirm_sound))
			toggle_single_player()

func _on_local_multi_button_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Audio.play_sfx(load(Audio.ui_confirm_sound))
			toggle_local_multi_player()

func _on_ai_button_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Audio.play_sfx(load(Audio.ui_confirm_sound))
			toggle_vesus_ai()
