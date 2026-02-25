extends Node
class_name Tutorial

@onready var camera_rig: Node3D = $"../CameraRig"
@onready var seed_shop: Node3D = $"../Shops/SeedShop"
@onready var player: Selector = $"../Selector"
@onready var text_panel: MeshInstance3D = $"Text Panel"
@onready var animal_shop: Node3D = $"../Shops/AnimalShop"
@onready var animal_pen: MeshInstance3D = $"../Animal Pen/AnimalPenNavMesh/AnimalPen"
@onready var grid_spawner_1: GridSpawner = $"../GridSpawner1"
@onready var pause_menu: PauseMenu = $"../CameraRig/Pause Menu"

var step: int = 0
var phase: int = 0
var step_in_progress: bool = false
var previous_zoom: float = 50.0

# ✅ Define automatic conditions for step completion
var step_conditions := {
	0: func() -> bool: return Game.has_moved.size() >= 4,
	1: func() -> bool: return Game.has_selected_seed.size() >= 4,
	2: func() -> bool: return true,
	3: func() -> bool: return Game.has_planted.size() >= 3,
	4: func() -> bool: return Game.has_selected_animal.size() >= 4,
	5: func() -> bool: return Game.has_bought_animal >= 1,
	6: func() -> bool: return true,
	7: func() -> bool: return true,
	8: func() -> bool: return Game.has_harvested_plot >= 3,
	9: func() -> bool: return true,
	10: func() -> bool: return Game.has_bought_plot >= 4,
}

func _ready() -> void:
	player.process_mode = Node.PROCESS_MODE_DISABLED
	player.can_plant = false
	player.can_buy_plot = false
	Player.add_money(1, 9999)
	Game.reset_tutorial()
	start_tutorial()
	pause_menu.menu_opened.connect(_on_pause_menu_opened)
	pause_menu.menu_closed.connect(_on_pause_menu_closed)

func _process(_delta: float) -> void:
	# ✅ Check each frame if the condition for the current step is met
	if step_conditions.has(step) and step_conditions[step].call():
		if not step_in_progress:
			step_in_progress = true
			next_step()

func _on_pause_menu_opened() -> void:
	# Save the current zoom (camera size)
	previous_zoom = camera_rig.target_zoom
	# Smoothly zoom out to default view
	camera_rig.focus_on(camera_rig.target, 10, 0.5)  # Larger size = zoomed out


func _on_pause_menu_closed() -> void:
	# Smoothly return to previous zoom level
	camera_rig.focus_on(camera_rig.target, previous_zoom, 0.5)

# -------------------------------------------------------------
# 🟩 TUTORIAL SEQUENCING
# -------------------------------------------------------------
func start_tutorial() -> void:
	step_in_progress = true
	camera_rig.focus_on(player, 7, 1)
	await get_tree().create_timer(1).timeout
	text_panel.movement_text()
	text_panel.slide_in()
	player.process_mode = Node.PROCESS_MODE_INHERIT
	step_in_progress = false  # Wait for player to move (condition 0)

func next_step() -> void:
	step_in_progress = true

	match step:
		# ---------------------------------------------------------
		# STEP 0: Select Seed Tutorial
		# ---------------------------------------------------------
		0:
			text_panel.slide_out()
			await get_tree().create_timer(1).timeout
			camera_rig.focus_on(seed_shop, 7, 1)
			await get_tree().create_timer(1).timeout
			text_panel.seed_text()
			text_panel.position.x = -2
			text_panel.slide_in()
			step += 1
			step_in_progress = false
			player.process_mode = Node.PROCESS_MODE_DISABLED

		# ---------------------------------------------------------
		# STEP 1: Explain Seed Stats Tutorial
		# ---------------------------------------------------------
		1:
			text_panel.slide_out()
			await get_tree().create_timer(1).timeout
			camera_rig.focus_on(seed_shop, 7, 1)
			await get_tree().create_timer(1).timeout
			text_panel.seed_explanation_text()
			text_panel.position.x = -2
			text_panel.slide_in()
			
			# 🕒 Add a short delay so the player can read it
			await get_tree().create_timer(10.0).timeout
			
			step += 1
			step_in_progress = false
			player.process_mode = Node.PROCESS_MODE_DISABLED

		# ---------------------------------------------------------
		# STEP 2: Plant Seed Tutorial
		# ---------------------------------------------------------
		2:
			text_panel.slide_out()
			await get_tree().create_timer(1).timeout
			camera_rig.focus_on(player, 7, 1)
			await get_tree().create_timer(1).timeout
			text_panel.plant_seed_text()
			text_panel.position.x = 5
			text_panel.position.z = 2
			text_panel.slide_in()
			step += 1
			step_in_progress = false
			player.process_mode = Node.PROCESS_MODE_INHERIT
			player.can_plant = true

		# ---------------------------------------------------------
		# STEP 3: Select Animal Tutorial
		# ---------------------------------------------------------
		3:
			player.process_mode = Node.PROCESS_MODE_DISABLED
			player.can_plant = false
			text_panel.slide_out()
			await get_tree().create_timer(1).timeout
			camera_rig.focus_on(animal_shop, 7, 1)
			await get_tree().create_timer(1).timeout
			text_panel.animal_text()
			text_panel.position.x = -3
			text_panel.position.z = 12
			text_panel.slide_in()
			step += 1
			step_in_progress = false

		# ---------------------------------------------------------
		# STEP 4: Buy Animal Tutorial
		# ---------------------------------------------------------
		4:
			player.process_mode = Node.PROCESS_MODE_DISABLED
			text_panel.slide_out()
			await get_tree().create_timer(1).timeout
			camera_rig.focus_on(animal_pen, 7, 1)
			await get_tree().create_timer(1).timeout
			text_panel.buy_animal_text()
			text_panel.position.z = 5
			text_panel.position.x = 15
			text_panel.slide_in()
			step += 1
			step_in_progress = false

		# ---------------------------------------------------------
		# STEP 5: Explain Animal Multiplier Tutorial
		# ---------------------------------------------------------
		5:
			text_panel.slide_out()
			await get_tree().create_timer(1).timeout
			camera_rig.focus_on(animal_pen, 7, 1)
			await get_tree().create_timer(1).timeout
			text_panel.animal_explanation_text()
			text_panel.position.z = 5
			text_panel.position.x = 15
			text_panel.slide_in()
			
			# 🕒 Add a short delay so the player can read it
			await get_tree().create_timer(10.0).timeout
			
			step += 1
			step_in_progress = false
			player.process_mode = Node.PROCESS_MODE_DISABLED

		# ---------------------------------------------------------
		# STEP 6: Explain Harvest Plots
		# ---------------------------------------------------------
		6:
			player.process_mode = Node.PROCESS_MODE_DISABLED
			text_panel.slide_out()
			await get_tree().create_timer(1).timeout
			camera_rig.focus_on(player, 7, 1)
			await get_tree().create_timer(1).timeout
			text_panel.harvest_explanation_text()
			text_panel.position.x = 5
			text_panel.position.z = 2
			text_panel.slide_in()
			highlight_plots("HarvestPlot", true)
			
			# 🕒 Add a short delay so the player can read it
			await get_tree().create_timer(10.0).timeout
			
			step += 1
			step_in_progress = false

		# ---------------------------------------------------------
		# STEP 7: Harvest plot tutorial
		# ---------------------------------------------------------
		7:
			text_panel.slide_out()
			await get_tree().create_timer(1).timeout
			camera_rig.focus_on(player, 7, 1)
			await get_tree().create_timer(1).timeout
			text_panel.harvest_plot_text()
			text_panel.position.x = 5
			text_panel.position.z = 2
			text_panel.slide_in()
			step += 1
			step_in_progress = false
			player.process_mode = Node.PROCESS_MODE_INHERIT

		# ---------------------------------------------------------
		# STEP 8: Explain Buy Plots
		# ---------------------------------------------------------
		8:
			player.process_mode = Node.PROCESS_MODE_DISABLED
			text_panel.slide_out()
			await get_tree().create_timer(1).timeout
			camera_rig.focus_on(player, 7, 1)
			await get_tree().create_timer(1).timeout
			text_panel.buy_plot_text()
			text_panel.position.x = 5
			text_panel.position.z = 2
			text_panel.slide_in()
			highlight_plots("BuyPlot", true)
			
			# 🕒 Add a short delay so the player can read it
			await get_tree().create_timer(10.0).timeout
			
			step += 1
			step_in_progress = false

		# ---------------------------------------------------------
		# STEP 9: Purchase plot tutorial
		# ---------------------------------------------------------
		9:
			text_panel.slide_out()
			await get_tree().create_timer(1).timeout
			camera_rig.focus_on(player, 7, 1)
			await get_tree().create_timer(1).timeout
			text_panel.purchase_plot_text()
			text_panel.position.x = 5
			text_panel.position.z = 2
			text_panel.slide_in()
			step += 1
			step_in_progress = false
			player.process_mode = Node.PROCESS_MODE_INHERIT
			player.can_buy_plot = true

		# ---------------------------------------------------------
		# STEP 10: End tutorial
		# ---------------------------------------------------------
		10:
			highlight_plots("BuyPlot", false)
			text_panel.slide_out()
			camera_rig.focus_on(player, 10, 1)
			await get_tree().create_timer(1).timeout
			step += 1
			step_in_progress = false

		_:
			step_in_progress = false

# -------------------------------------------------------------
# 🔆 Highlight Plots Utility
# -------------------------------------------------------------
func highlight_plots(plot_type: String, highlighted: bool) -> void:
	for plot in grid_spawner_1.get_children():
		if plot.is_in_group(plot_type):
			var mat = plot.get_child(0).get_active_material(0)
			if mat:
				mat.set("shader_parameter/emission", highlighted)
