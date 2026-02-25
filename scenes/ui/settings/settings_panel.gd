extends Node3D

const SETTINGS_PATH := "user://settings.cfg"

@export var color: Color

@onready var music_button: FramedMeshInstance = $"Music Volume/Music"
@onready var sounds_button: FramedMeshInstance = $"Sound Volume/Sound"
@onready var window_button: FramedMeshInstance = $"Window Mode/Window"
@onready var resolution_button: FramedMeshInstance = $"Resolution Toggle/Resolution"
@onready var resolution_number: FramedMeshInstance = $"Resolution Toggle/ResolutionNumber"

@onready var music_volume_bars: Array[Node3D] = [
	$"Music Volume/Volume Bar0",
	$"Music Volume/Volume Bar1",
	$"Music Volume/Volume Bar2",
	$"Music Volume/Volume Bar3",
	$"Music Volume/Volume Bar4"
]

@onready var sound_volume_bars: Array[Node3D] = [
	$"Sound Volume/Volume Bar0",
	$"Sound Volume/Volume Bar1",
	$"Sound Volume/Volume Bar2",
	$"Sound Volume/Volume Bar3",
	$"Sound Volume/Volume Bar4"
]

var buttons: Array[FramedMeshInstance] = []
var selected_index: int = 0
var input_enabled: bool = false

func _ready():
	buttons = [music_button, sounds_button, resolution_button, window_button]
	load_settings()
	update_music_volume_bars()
	update_sound_volume_bars()

func _process(_delta: float) -> void:
	if not input_enabled:
		return
	if Input.is_action_just_pressed("ui_down"):
		selected_index = (selected_index + 1) % buttons.size()
		highlight_selected()
	if Input.is_action_just_pressed("ui_up"):
		selected_index = (selected_index - 1 + buttons.size()) % buttons.size()
		highlight_selected()
	if Input.is_action_just_pressed("ui_left"):
		if selected_index == 0:  # Music button
			Audio.music_volume_level = max(0, Audio.music_volume_level - 1)
			update_music_volume_bars()
			save_settings()
		if selected_index == 1:  # Sound button
			Audio.sound_volume_level = max(0, Audio.sound_volume_level - 1)
			update_sound_volume_bars()
			save_settings()
		if selected_index == 2:  # Resolution
			resolution_number.current_frame = max(0, resolution_number.current_frame + 1)
			update_resolution()
			save_settings()
	if Input.is_action_just_pressed("ui_right"):
		if selected_index == 0:  # Music button
			Audio.music_volume_level = min(5, Audio.music_volume_level + 1)
			update_music_volume_bars()
		if selected_index == 1:  # Sound button
			Audio.sound_volume_level = min(5,Audio.sound_volume_level + 1)
			update_sound_volume_bars()
		if selected_index == 2:  # Resolution
			resolution_number.current_frame = max(0, resolution_number.current_frame - 1)
			update_resolution()
			save_settings()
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
	tween.tween_property(button, "scale", Vector3(0.525, 0.525, 0.525), 0.1)

func scale_down_tween(button: FramedMeshInstance):
	if not self.is_visible_in_tree():
		return
	var tween := create_tween()
	tween.tween_property(button, "scale", Vector3(0.5, 0.5, 0.5), 0.1)

func play_tween(button: FramedMeshInstance):
	if not self.is_visible_in_tree():
		return
	var tween = create_tween()
	var x_pos := -1
	if button == window_button:
		x_pos = 0
	tween.tween_property(button, "position", Vector3(x_pos, 0.1, 0.55), 0.1)
	tween.tween_property(button, "position", Vector3(x_pos, -0.1, 0.55), 0.1)
	tween.tween_property(button, "position", Vector3(x_pos, 0, 0.55), 0.1)
	Audio.play_sfx(load(Audio.ui_select_sound))

func play_volume_tween(volume_bar: Node3D, i: int):
	var x_pos := i * 0.2
	var tween = create_tween()
	tween.tween_property(volume_bar, "position", Vector3(x_pos, 0.1, 0.15), 0.1)
	tween.tween_property(volume_bar, "position", Vector3(x_pos, -0.1, 0.15), 0.1)
	tween.tween_property(volume_bar, "position", Vector3(x_pos, 0, 0.15), 0.1)

func change_color(button: FramedMeshInstance, new_color: Color):
	var material = button.get_active_material(0)
	material.set_shader_parameter("color", new_color)

func activate_selected():
	Audio.play_sfx(load(Audio.ui_confirm_sound))
	Input.start_joy_vibration(0, 0.3, 0.6, 0.12)
	match selected_index:
		0:
			toggle_music()
		1:
			toggle_sounds()
		2:
			toggle_resolution()
		3:
			toggle_fullscreen()

func update_music_volume_bars():
	for i in range(music_volume_bars.size()):
		var bar = music_volume_bars[i]
		bar.visible = i < Audio.music_volume_level
		play_volume_tween(bar, i)
	var volume = float(Audio.music_volume_level) / 5.0
	Audio.set_music_volume(volume)
	Input.start_joy_vibration(0, 0.1, 0.2, 0.05)

func update_sound_volume_bars():
	for i in range(sound_volume_bars.size()):
		var bar = sound_volume_bars[i]
		bar.visible = i < Audio.sound_volume_level
		play_volume_tween(bar, i)
	var volume = float(Audio.sound_volume_level) / 5.0
	Audio.set_sfx_volume(volume)
	if not self.is_visible_in_tree():
		return
	Audio.play_sfx(load(Audio.ui_select_sound))
	Input.start_joy_vibration(0, 0.1, 0.2, 0.05)

func toggle_music():
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		Audio.music_volume_level = max(0, Audio.music_volume_level - 1)
		update_music_volume_bars()
	elif Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		Audio.music_volume_level = min(5, Audio.music_volume_level + 1)
		update_music_volume_bars()
	save_settings()

func toggle_sounds():
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		Audio.sound_volume_level = max(0, Audio.sound_volume_level - 1)
		update_sound_volume_bars()
	elif Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		Audio.sound_volume_level = min(5, Audio.sound_volume_level + 1)
		update_sound_volume_bars()
	save_settings()

func toggle_fullscreen():
	var current_mode = DisplayServer.window_get_mode()
	if current_mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		window_button.current_frame = 26  # Show "Fullscreen" text
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		window_button.current_frame = 27  # Show "Windowed" text
	save_settings()

func toggle_resolution():
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		resolution_number.current_frame += 1
	elif Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		resolution_number.current_frame -= 1

	resolution_number.current_frame = wrapi(resolution_number.current_frame, 0, 3)
	update_resolution()
	save_settings()

func update_resolution():
	match resolution_number.current_frame:
		0:
			set_render_scale(1.0)   # 4K / native
		1:
			set_render_scale(0.75)  # 1440p look
		2:
			set_render_scale(0.5)   # 1080p look
	
	play_resolution_tween()
	Audio.play_sfx(load(Audio.ui_select_sound))
	Input.start_joy_vibration(0, 0.1, 0.2, 0.05)

func play_resolution_tween():
	var tween := create_tween()
	tween.tween_property(resolution_number, "position", Vector3(0.75, 0.1, 0.55), 0.1)
	tween.tween_property(resolution_number, "position", Vector3(0.75, -0.1, 0.55), 0.1)
	tween.tween_property(resolution_number, "position", Vector3(0.75, 0, 0.55), 0.1)

func set_render_scale(_scale: float) -> void:
	var viewport := get_viewport()
	viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR
	viewport.scaling_3d_scale = _scale

func save_settings():
	var config := ConfigFile.new()
	config.set_value("audio", "music_volume_level", Audio.music_volume_level)
	config.set_value("audio", "sound_volume_level", Audio.sound_volume_level)
	config.set_value("display", "fullscreen", DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN)
	config.set_value("display", "resolution_frame", resolution_number.current_frame)
	config.set_value("display", "render_scale", get_viewport().scaling_3d_scale)
	config.save(SETTINGS_PATH)

func load_settings():
	var config := ConfigFile.new()
	var err := config.load(SETTINGS_PATH)
	if err != OK:
		return

	# Load audio levels
	if config.has_section_key("audio", "music_volume_level"):
		Audio.music_volume_level = config.get_value("audio", "music_volume_level", 3)
	if config.has_section_key("audio", "sound_volume_level"):
		Audio.sound_volume_level = config.get_value("audio", "sound_volume_level", 3)

	# Load window mode
	if config.has_section_key("display", "fullscreen"):
		var is_fullscreen = config.get_value("display", "fullscreen", false)
		if is_fullscreen:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			window_button.current_frame = 27
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			window_button.current_frame = 26

	# Load resolution scale
	if config.has_section_key("display", "resolution_frame"):
		resolution_number.current_frame = config.get_value("display", "resolution_frame", 0)
		update_resolution()

func _on_music_volume_mouse_entered() -> void:
	highlight_button(music_button)

func _on_sound_volume_mouse_entered() -> void:
	highlight_button(sounds_button)

func _on_window_mode_mouse_entered() -> void:
	highlight_button(window_button)

func _on_resolution_mouse_entered() -> void:
	highlight_button(resolution_button)

func _on_music_volume_mouse_exited() -> void:
	unhighlight_button(music_button)

func _on_sound_volume_mouse_exited() -> void:
	unhighlight_button(sounds_button)

func _on_window_mode_mouse_exited() -> void:
	unhighlight_button(window_button)

func _on_resolution_mouse_exited() -> void:
	unhighlight_button(resolution_button)

func _on_music_volume_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT or event.button_index == MOUSE_BUTTON_RIGHT:
			toggle_music()

func _on_sound_volume_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT or event.button_index == MOUSE_BUTTON_RIGHT:
			toggle_sounds()

func _on_window_mode_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Audio.play_sfx(load(Audio.ui_confirm_sound))
			toggle_fullscreen()

func _on_resolution_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT or event.button_index == MOUSE_BUTTON_RIGHT:
			Audio.play_sfx(load(Audio.ui_confirm_sound))
			toggle_resolution()
