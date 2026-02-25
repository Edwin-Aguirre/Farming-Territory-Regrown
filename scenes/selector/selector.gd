extends Node3D
class_name Selector

var is_moving: bool
var start_pos: Vector3
var target_pos: Vector3
var time_to_move: float = 0.2
var is_selected: bool
var selected_plot: Area3D = null
var has_played_boundary_sfx: bool = false
var can_buy_plot: bool = true
var can_plant: bool = true

var grid_size
var tile_spacing: float = 1.0
var grid_spawner: Node = null
var grid_center: Vector3 = Vector3.ZERO

var half_extent: float:
	get:
		return (grid_size - 1) / 2.0 * tile_spacing

var vegetable_group_map = {
	"Beet": Vegetable.BEET,
	"Cabbage": Vegetable.CABBAGE,
	"Carrot": Vegetable.CARROT,
	"RedPepper": Vegetable.RED_PEPPER,
	"Corn": Vegetable.CORN,
}

var animal_group_map = {
	"Cow": Animal.COW,
	"Sheep": Animal.SHEEP,
	"Chicken": Animal.CHICKEN,
	"Pig": Animal.PIG,
	"Horse": Animal.HORSE,
}

@export_enum("Player 1", "Player 2", "Player AI", "Seed Shop", "Animal Shop")
var selector: String

@export_enum("Easy", "Medium", "Hard", "Expert")
var ai_difficulty: String = "Medium"

@export var max_shop_movement: int = 4
var current_index: int = 0

@onready var selector_mesh: FramedMeshInstance = $SelectorMesh
var player_id: int = 0

# --- AI Variables ---
var target_plot: Area3D = null
var ai_timer: float = 0.0
var ai_wait_time: float = 0.3
var ai_seed_index: int = 0

var gave_one_dollar: bool = false
var start_ai: bool = false

# -------------------- READY --------------------
func _ready() -> void:
	ai_difficulty = Game.difficulty
	choose_selector()
	
	if selector == "Player 1":
		grid_spawner = get_parent_node_3d().get_node("GridSpawner1")
	elif selector == "Player 2"  or selector == "Player AI":
		grid_spawner = get_parent_node_3d().get_node("GridSpawner2")
	
	if grid_spawner:
		tile_spacing = Game.tile_spacing
		grid_size = int(Game.grid_size_string)
		grid_center = grid_spawner.global_position

	start_pos = global_position

	if selector in ["Seed Shop", "Animal Shop"]:
		current_index = 0
		move_to_shop_index()
	
	await get_tree().create_timer(1).timeout
	start_ai = true

# -------------------- PROCESS --------------------
func _process(delta: float) -> void:
	player_planting()
	if is_moving:
		return
	
	match selector:
		"Player 1", "Player 2":
			player_movement()
			give_player_one_dollar()
		"Player AI":
			if start_ai:
				ai_behavior(delta)
		"Seed Shop":
			if get_parent_node_3d().is_in_group("Player AI"):
				ai_seed_shop_move()
			else:
				player_movement()
		"Animal Shop":
			player_movement()

# Used for when the player has zero $0
func give_player_one_dollar() -> void:
	var has_any_growing = false
	if grid_spawner:
		for plot in grid_spawner.get_children():
			# If it’s not an empty plot or buyable plot, it must have a plant growing
			if not plot.is_in_group("EmptyPlot") and not plot.is_in_group("BuyPlot"):
				has_any_growing = true
				break

	# Player gets $1 if broke and no plants growing
	if Player.player_money[player_id] == 0 and not has_any_growing:
		# Only give $1 once until their situation changes
		if not has_meta("gave_dollar") or not get_meta("gave_dollar"):
			Player.add_money(player_id, 1)
			set_meta("gave_dollar", true)
	else:
		# Reset once they plant or get money
		set_meta("gave_dollar", false)

# -------------------- AI LOGIC --------------------
func ai_behavior(delta: float):
	if not is_moving:
		# Adjust AI reaction speed based on difficulty
		match ai_difficulty:
			"Easy":
				ai_wait_time = 0.6
			"Medium":
				ai_wait_time = 0.3
			"Hard":
				ai_wait_time = 0.1
			"Expert":
				ai_wait_time = 0.0

		ai_timer -= delta
		if ai_timer > 0:
			return

		if Vegetable.current_selected_seed[player_id] == null:
			select_next_seed()

		# Choose a target plot
		if target_plot == null or not is_instance_valid(target_plot):
			target_plot = choose_next_plot()
			if target_plot == null:
				return

		var dir = (target_plot.global_position - global_position)
		var move_vec = Vector3.ZERO

		# Easy AI sometimes makes random moves
		if ai_difficulty == "Easy" and randi() % 3 == 0:
			move_vec = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).round()
		elif abs(dir.x) > 0.1:
			move_vec.x = sign(dir.x)
		elif abs(dir.z) > 0.1:
			move_vec.z = sign(dir.z)
		else:
			# Act on the plot when reached
			act_on_plot(target_plot)
			target_plot = null
			ai_timer = ai_wait_time
			select_next_seed()
			return

		move_player(move_vec)
		ai_timer = ai_wait_time

func ai_seed_shop_move():
	if selector != "Seed Shop":
		return
	var desired_seed = Vegetable.current_selected_seed[player_id]
	if desired_seed == null:
		return
	var veg_keys = vegetable_group_map.keys()
	var seed_index = veg_keys.find(desired_seed.name)
	if seed_index == -1:
		return
	if current_index != seed_index:
		current_index = seed_index
		move_to_shop_index()

func select_next_seed():
	var veg_list = vegetable_group_map.values()
	if veg_list.size() == 0:
		return

	match ai_difficulty:
		"Easy":
			# Pick a random seed
			Vegetable.current_selected_seed[player_id] = veg_list[randi() % veg_list.size()]
		"Medium":
			# Pick seeds in order
			Vegetable.current_selected_seed[player_id] = veg_list[ai_seed_index % veg_list.size()]
			ai_seed_index += 1
		"Hard", "Expert":
			# Pick the most profitable seed
			var best_seed = veg_list[0]
			for _seed in veg_list:
				if _seed.worth_amount > best_seed.worth_amount:
					best_seed = _seed
			Vegetable.current_selected_seed[player_id] = best_seed

func choose_next_plot() -> Area3D:
	var plots = grid_spawner.get_children()
	var _seed = Vegetable.current_selected_seed[player_id]

	# --- Easy AI ---
	if ai_difficulty == "Easy":
		var candidate_plots: Array = []
		for plot in plots:
			if plot.is_in_group("EmptyPlot") and _seed and Player.can_afford(player_id, _seed.buy_amount):
				candidate_plots.append(plot)
			elif plot.is_in_group("BuyPlot") and Player.can_afford(player_id, plot.money_amount.to_int()):
				candidate_plots.append(plot)
			elif plot.is_in_group("HarvestPlot"):
				candidate_plots.append(plot)
		if candidate_plots.size() > 0:
			candidate_plots.shuffle()
			return candidate_plots[0]
		return null

	# --- Medium AI ---
	if ai_difficulty == "Medium":
		var best_plot: Area3D = null
		var best_score: float = -INF
		for plot in plots:
			var score: float = -INF
			if plot.is_in_group("HarvestPlot"):
				score = 1000 - global_position.distance_to(plot.global_position)
			elif plot.is_in_group("EmptyPlot") and _seed and Player.can_afford(player_id, _seed.buy_amount):
				score = 500 - global_position.distance_to(plot.global_position)
			elif plot.is_in_group("BuyPlot") and Player.can_afford(player_id, plot.money_amount.to_int()):
				score = 300 - global_position.distance_to(plot.global_position)
			if score > best_score:
				best_score = score
				best_plot = plot
		return best_plot

	# --- Hard AI ---
	if ai_difficulty == "Hard":
		var best_plot: Area3D = null
		var best_score: float = -INF
		for plot in plots:
			var score: float = -INF
			if plot.is_in_group("HarvestPlot"):
				score = 1000 - global_position.distance_to(plot.global_position)
				var veg_name = plot.vegetable_name
				if vegetable_group_map.has(veg_name):
					score += vegetable_group_map[veg_name].worth_amount
			elif plot.is_in_group("EmptyPlot") and _seed and Player.can_afford(player_id, _seed.buy_amount):
				score = 500 - global_position.distance_to(plot.global_position)
				score += _seed.worth_amount
			elif plot.is_in_group("BuyPlot") and Player.can_afford(player_id, plot.money_amount.to_int()):
				score = 300 - global_position.distance_to(plot.global_position)
			if score > best_score:
				best_score = score
				best_plot = plot
		return best_plot

	# --- Expert AI ---
	if ai_difficulty == "Expert":
		var expansion_plots: Array = []
		var harvest_plots: Array = []

		for plot in plots:
			if plot.is_in_group("EmptyPlot") and _seed and Player.can_afford(player_id, _seed.buy_amount):
				expansion_plots.append(plot)
			elif plot.is_in_group("BuyPlot") and Player.can_afford(player_id, plot.money_amount.to_int()):
				expansion_plots.append(plot)
			elif plot.is_in_group("HarvestPlot"):
				harvest_plots.append(plot)

		if expansion_plots.size() > 0:
			# Pick nearest expansion plot
			var best_plot: Area3D = null
			var best_score: float = -INF
			for plot in expansion_plots:
				var score = 1000 - global_position.distance_to(plot.global_position)
				score += _seed.worth_amount  # Expert AI favors high-value seeds
				if score > best_score:
					best_score = score
					best_plot = plot
			return best_plot
		elif harvest_plots.size() > 0:
			# Pick nearest harvest plot
			var best_plot: Area3D = null
			var best_score: float = -INF
			for plot in harvest_plots:
				var score = 1000 - global_position.distance_to(plot.global_position)
				var veg_name = plot.vegetable_name
				if vegetable_group_map.has(veg_name):
					score += vegetable_group_map[veg_name].worth_amount
				if score > best_score:
					best_score = score
					best_plot = plot
			return best_plot

	return null

func act_on_plot(plot: Area3D):
	selected_plot = plot
	if plot.is_in_group("EmptyPlot"):
		var _seed = Vegetable.current_selected_seed[player_id]
		if _seed and Player.can_afford(player_id, _seed.buy_amount):
			Vegetable.plant(plot, _seed)
			Player.deduct_money(player_id, _seed.buy_amount)
			Audio.play_sfx(load(Audio.plant_sound))
	elif plot.is_in_group("HarvestPlot"):
		Vegetable.plant(plot, Vegetable.EMPTY_PLOT)
		Player.add_money(player_id, Vegetable.current_selected_seed[player_id].worth_amount)
		Audio.play_sfx(load(Audio.harvest_sound))
	elif plot.is_in_group("BuyPlot"):
		if Player.can_afford(player_id, plot.money_amount.to_int()):
			Player.deduct_money(player_id, plot.money_amount.to_int())
			Vegetable.plant(plot, Vegetable.EMPTY_PLOT)
			Audio.play_sfx(load(Audio.buy_plot_sound))
	selected_plot = null

# -------------------- PLAYER MOVEMENT --------------------
func player_movement() -> void:
	match selector:
		"Player 1", "Player 2", "Player AI":
			if Input.is_action_pressed(get_action("move_up")):
				move_player(Vector3.FORWARD)
				if not Game.has_moved.has("move_up"):
					Game.has_moved.append("move_up")
			if Input.is_action_pressed(get_action("move_down")):
				move_player(Vector3.BACK)
				if not Game.has_moved.has("move_down"):
					Game.has_moved.append("move_down")
			if Input.is_action_pressed(get_action("move_right")):
				move_player(Vector3.RIGHT)
				if not Game.has_moved.has("move_right"):
					Game.has_moved.append("move_right")
			if Input.is_action_pressed(get_action("move_left")):
				move_player(Vector3.LEFT)
				if not Game.has_moved.has("move_left"):
					Game.has_moved.append("move_left")

		"Seed Shop":
			if Input.is_action_pressed(get_action("shop_down")):
				current_index = (current_index + 1) % (max_shop_movement + 1)
				move_to_shop_index()
				Game.has_selected_seed.append(1)
			elif Input.is_action_pressed(get_action("shop_up")):
				current_index = (current_index - 1 + (max_shop_movement + 1)) % (max_shop_movement + 1)
				move_to_shop_index()

		"Animal Shop":
			if Input.is_action_pressed(get_action("shop_right")):
				current_index = (current_index + 1) % (max_shop_movement + 1)
				move_to_shop_index()
				Game.has_selected_animal.append(1)
			elif Input.is_action_pressed(get_action("shop_left")):
				current_index = (current_index - 1 + (max_shop_movement + 1)) % (max_shop_movement + 1)
				move_to_shop_index()

func move_player(direction: Vector3) -> void:
	var new_target = global_position + direction * tile_spacing

	if selector in ["Player 1", "Player 2", "Player AI"]:
		var offset = new_target - grid_center
		if abs(offset.x) > half_extent or abs(offset.z) > half_extent:
			if not has_played_boundary_sfx:
				Audio.play_sfx(load(Audio.cannot_afford_sound))
				has_played_boundary_sfx = true
			return
		else:
			has_played_boundary_sfx = false

	is_moving = true
	start_pos = global_position
	target_pos = new_target

	var tween: Tween = create_tween()
	tween.tween_property(self, "global_position", target_pos, time_to_move)
	tween.connect("finished", Callable(self, "_on_move_finished"))

func _on_move_finished() -> void:
	is_moving = false

# -------------------- PLAYER PLANTING / ANIMAL --------------------
func player_planting() -> void:
	if selector == "Player AI":
		return
	if Input.is_action_just_pressed(get_action("plant")) and selected_plot:
		if selected_plot.is_in_group("EmptyPlot") and can_plant:
			Input.start_joy_vibration(0, 0.3, 0.6, 0.12)
			Game.has_planted.append(1)
			var _seed = Vegetable.current_selected_seed[player_id]
			if _seed and Player.can_afford(player_id, _seed.buy_amount):
				Vegetable.plant(selected_plot, _seed)
				Player.deduct_money(player_id, _seed.buy_amount)
				Audio.play_sfx(load(Audio.plant_sound))
			else:
				Audio.play_sfx(load(Audio.cannot_afford_sound))
		elif selected_plot.is_in_group("HarvestPlot"):
			Vegetable.plant(selected_plot, Vegetable.EMPTY_PLOT)
			vegetable_harvest()
			Audio.play_sfx(load(Audio.harvest_sound))
		elif selected_plot.is_in_group("BuyPlot") and can_buy_plot:
			if Player.can_afford(player_id, selected_plot.money_amount.to_int()):
				Vegetable.plant(selected_plot, Vegetable.EMPTY_PLOT)
				Player.deduct_money(player_id, selected_plot.money_amount.to_int())
				Audio.play_sfx(load(Audio.buy_plot_sound))
				Game.has_bought_plot += 1
			else:
				Audio.play_sfx(load(Audio.cannot_afford_sound))

	if Input.is_action_just_pressed(get_action("buy_animal")) and selected_plot:
		if selected_plot.is_in_group("AnimalPlot"):
			Input.start_joy_vibration(0, 0.3, 0.6, 0.12)
			var animal_data = Animal.current_selected_animal[player_id]

			if not Player.can_afford(player_id, animal_data.buy_amount):
				Audio.play_sfx(load(Audio.cannot_afford_sound))
			elif not Animal.can_spawn(player_id, animal_data):
				Audio.play_sfx(load(Audio.cannot_afford_sound))
			else:
				var spawned = Animal.spawn(player_id, animal_data)
				if spawned != null:
					Player.apply_multiplier(player_id, animal_data.multiplier)
					Player.deduct_money(player_id, animal_data.buy_amount)
					Audio.play_sfx(load(Audio.buy_animal_sound))
					Game.has_bought_animal += 1

		selected_plot = null

# -------------------- AREA EVENTS --------------------
func _on_area_entered(area: Area3D) -> void:
	is_selected = true
	selection(area, is_selected)
	Input.start_joy_vibration(0, 0.1, 0.2, 0.05)

	if selector == "Seed Shop":
		seed_selection(area)
	elif selector == "Animal Shop":
		selected_plot = area
		animal_selection(area)

	if area.is_in_group("EmptyPlot") or area.is_in_group("BuyPlot") or area.is_in_group("HarvestPlot"):
		selected_plot = area

func _on_area_exited(area: Area3D) -> void:
	is_selected = false
	selection(area, is_selected)
	if area == selected_plot:
		selected_plot = null

func selection(area: Area3D, selected: bool) -> void:
	var mesh_instance = area.get_child(0)
	if mesh_instance:
		var material = mesh_instance.get_active_material(0)
		material.set("shader_parameter/emission", selected)

func seed_selection(area: Area3D) -> void:
	for group_name in vegetable_group_map.keys():
		if area.is_in_group(group_name):
			Vegetable.current_selected_seed[player_id] = vegetable_group_map[group_name]
			break

func animal_selection(area: Area3D) -> void:
	for group_name in animal_group_map.keys():
		if area.animal_data.name == group_name:
			Animal.current_selected_animal[player_id] = animal_group_map[group_name]
			break

func vegetable_harvest() -> void:
	Game.has_harvested_plot += 1
	var vegetable_name = selected_plot.vegetable_name
	if vegetable_group_map.has(vegetable_name):
		var veg_data = vegetable_group_map[vegetable_name]
		Player.add_money(player_id, veg_data.worth_amount)
	else:
		push_warning("Vegetable name not found in dictionary: " + vegetable_name)

# -------------------- SELECTOR HELPERS --------------------
func get_prefix() -> String:
	match selector:
		"Player 1": return "p1_"
		"Player 2": return "p2_"
		"Seed Shop":
			if get_parent_node_3d().is_in_group("Player 1"):
				player_id = 1
				return "p1_"
			if get_parent_node_3d().is_in_group("Player 2"):
				player_id = 2
				return "p2_"
		"Animal Shop":
			if get_parent_node_3d().is_in_group("Player 1"):
				player_id = 1
				return "p1_"
			if get_parent_node_3d().is_in_group("Player 2"):
				player_id = 2
				return "p2_"
	return ""

func get_action(base_name: String) -> String:
	return get_prefix() + base_name

func choose_selector() -> void:
	if selector_mesh is FramedMeshInstance:
		match selector:
			"Player 1":
				selector_mesh.current_frame = 0
				player_id = 1
			"Player 2":
				selector_mesh.current_frame = 1
				player_id = 2
			"Player AI":
				selector_mesh.current_frame = 2
				player_id = 2
			"Seed Shop", "Animal Shop":
				selector_mesh.current_frame = 3

func move_to_shop_index():
	var offset: Vector3

	if selector == "Seed Shop":
		offset = Vector3(0, 0, current_index * tile_spacing)
	elif selector == "Animal Shop":
		offset = Vector3(current_index * tile_spacing, 0, 0)
	else:
		return

	var new_target = start_pos + offset
	is_moving = true
	target_pos = new_target

	var tween = create_tween()
	tween.tween_property(self, "global_position", target_pos, time_to_move)
	tween.connect("finished", Callable(self, "_on_move_finished"))
