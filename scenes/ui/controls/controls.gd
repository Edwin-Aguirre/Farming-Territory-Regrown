extends Node3D

@export_enum("Player 1", "Player 2")
var select_player: String

@export_enum("Keyboard", "Controller")
var player_input: String

@export var panel_color: Color

@onready var panel: MeshInstance3D = $Panel/Panel
@onready var player: FramedMeshInstance = $Player/Player

# Key references
@onready var key_map := {
	"up": $"Player Movement/Up Key",
	"left": $"Player Movement/Left Key",
	"down": $"Player Movement/Down Key",
	"right": $"Player Movement/Right Key",
	"move_down": $"Vegetable Shop/Move Down Key",
	"move_right": $"Animal Shop/Move Right Key",
	"buy_vegetable": $"Buy Vegetable/Buy Vegetable Key",
	"buy_animal": $"Buy Animal/Buy Animal Key",
	"menu": $"Open Close Menu/Open Close Menu Key",
}

# VOX resources
const UI_BUTTONS = preload("res://models/ui/UI Buttons.vox")
const UI_KEYS = preload("res://models/ui/UI Keys.vox")
const UI_TEXT = preload("res://models/ui/UI Text.vox")

# Frame data
const FRAME_DATA = {
	"Keyboard": {
		"Player 1": {
			"player": 6,
			"up": 0, "left": 1, "down": 2, "right": 3,
			"move_down": 4, "move_right": 5,
			"buy_vegetable": 6, "buy_animal": 7, "menu": 8,
		},
		"Player 2": {
			"player": 7,
			"up": 9, "left": 12, "down": 10, "right": 11,
			"move_down": 13, "move_right": 14,
			"buy_vegetable": 16, "buy_animal": 15, "menu": 8,
		}
	},
	"Xbox": {
		"player": 21,
		"up": 12, "left": 13, "down": 14, "right": 15,
		"move_down": 18, "move_right": 19,
		"buy_vegetable": 9, "buy_animal": 10, "menu": 11,
	},
	"PlayStation": {
		"player": 20,
		"up": 12, "left": 13, "down": 14, "right": 15,
		"move_down": 18, "move_right": 19,
		"buy_vegetable": 0, "buy_animal": 1, "menu": 2,
	}
}

func _ready() -> void:
	panel_setup()
	update_panel_visibility()
	update_panel_positions()
	Input.joy_connection_changed.connect(_on_joy_connection_changed)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("open_close_menu"):
		get_parent_node_3d().pop_out_tween()
		get_parent_node_3d().get_parent_node_3d().input_enabled = true
		for button in get_parent_node_3d().get_parent_node_3d().buttons:
			button.get_parent_node_3d().input_ray_pickable = true

func change_color(panel_mesh: MeshInstance3D, new_color: Color):
	var material = panel_mesh.get_active_material(0)
	material.set_shader_parameter("color", new_color)

# --- PANEL SETUP ---
func panel_setup() -> void:
	change_color(panel, panel_color)

	var vox_resource: Resource
	match player_input:
		"Keyboard":
			vox_resource = UI_KEYS
		"Controller":
			vox_resource = UI_BUTTONS
		_:
			vox_resource = UI_TEXT

	for key in key_map.values():
		key.frames = vox_resource
		key.position.z = 0 if player_input == "Controller" else key.position.z

	if player_input == "Keyboard":
		var frames = FRAME_DATA["Keyboard"].get(select_player, {})
		player.current_frame = frames.get("player", 0)
		for _name in key_map.keys():
			key_map[_name].current_frame = frames.get(_name, 0)
	elif player_input == "Controller":
		var controller_type = get_controller_type_for_player(select_player)
		var frames = FRAME_DATA.get(controller_type, {})
		player.current_frame = frames.get("player", 0)
		for _name in key_map.keys():
			key_map[_name].current_frame = frames.get(_name, 0)

		# Change panel color based on controller type
		if controller_type == "Xbox":
			change_color(panel, Color(0.2, 0.596, 0.294))
		elif controller_type == "PlayStation":
			change_color(panel, Color(0.0, 0.412, 0.667))

# --- CONTROLLER DETECTION ---
func get_controller_types() -> Array:
	var controller_types: Array = []
	for device_id in Input.get_connected_joypads():
		var _name = Input.get_joy_name(device_id).to_lower()
		if "xbox" in _name or "xinput" in _name:
			controller_types.append("Xbox")
		elif "ps" in _name or "playstation" in _name or "dualshock" in _name or "dualsense" in _name:
			controller_types.append("PlayStation")
	return controller_types

func get_controller_type_for_player(player_label: String) -> String:
	var controllers = get_controller_types()
	if controllers.is_empty():
		return "Unknown"

	if player_label == "Player 1":
		return controllers[0]
	elif player_label == "Player 2" and controllers.size() > 1:
		# only assign if different type
		if controllers[1] != controllers[0]:
			return controllers[1]
		else:
			return "Duplicate"
	else:
		return controllers[0]

# --- PANEL VISIBILITY LOGIC ---
func update_panel_visibility() -> void:
	var controllers = get_controller_types()
	
	if player_input == "Keyboard":
		# Keyboard panel should show only if the corresponding player does NOT have a controller
		var player_has_controller = false
		if select_player == "Player 1":
			player_has_controller = controllers.size() >= 1
		elif select_player == "Player 2":
			player_has_controller = controllers.size() >= 2 and controllers[1] != "Duplicate"
		
		if player_has_controller:
			hide()
		else:
			show()
		return

	# Controller panels
	if controllers.size() == 0:
		hide()  # no controller → hide controller panels
	elif controllers.size() == 1:
		if select_player == "Player 1":
			show()
		else:
			hide()
	elif controllers.size() >= 2:
		if controllers[0] != controllers[1]:
			# Two different controller types → show both panels
			show()
		else:
			if select_player == "Player 1":
				show()
			else:
				hide()

func update_panel_positions() -> void:
	if player_input == "Keyboard":
		#position.x = 0.0  # Keyboard panels are centered individually
		return

	var controllers = get_controller_types()

	if controllers.size() <= 1:
		if select_player == "Player 1":
			position.x = -6.5
		else:
			hide()
	elif controllers.size() >= 2:
		if controllers[0] != controllers[1]:
			if select_player == "Player 1":
				position.x = -6.5
			elif select_player == "Player 2":
				position.x = 6.5
		else:
			if select_player == "Player 1":
				position.x = 0.0
			else:
				hide()


func _on_joy_connection_changed(_device_id: int, _connected: bool) -> void:
	panel_setup()
	update_panel_visibility()
	update_panel_positions()
