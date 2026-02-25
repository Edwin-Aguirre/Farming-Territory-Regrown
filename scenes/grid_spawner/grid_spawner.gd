extends Node3D
class_name GridSpawner

@export_enum("Top Left", "Top Right", "Bottom Left", "Bottom Right", "Random")
var wave_start_corner: String = "Top Left"

@export var wave_delay: float = 0.1  # adjustable delay between waves

@export_enum("3", "5", "7", "9")
var grid_size_string: String = "5":
	set(value):
		grid_size_string = value
		# Regenerate the grid
		clear_existing_grid()
		generate_default_layout()
		spawn_grid()

@export_enum("1", "2")
var player_id: String = "1"

var player_has_won: bool = false

@export var tile_spacing: float = 1.0
@export var tile_scenes: Dictionary = {
	"EmptyPlot": preload("res://scenes/plots/empty_plot.tscn"),
	"BuyPlot": preload("res://scenes/plots/money_plot.tscn"),
}

@export var game_over_panel: GameOverPanel
@export var pause_menu: PauseMenu

var grid_size: int:
	get:
		return int(grid_size_string)

# All possible worth tiers ordered from low to high (small to big)
var all_worth_values: Array = ["10", "40", "70", "100"]

var grid_layout: Array = []

func _ready() -> void:
	grid_size_string = Game.grid_size_string
	tile_spacing = Game.tile_spacing

func _process(_delta: float) -> void:
	if player_has_won:
		return
	if bought_all_plots():
		game_over_panel.show_panel()
		pause_menu.can_open_menu = false
		pause_menu.timer.pause_timer()
		for players in pause_menu.player:
				players.process_mode = Node.PROCESS_MODE_DISABLED
		if player_id == "1":
			game_over_panel.player_1_wins.show()
		if player_id == "2" and pause_menu.player[1].selector == "Player 2":
			game_over_panel.player_2_wins.show()
		if player_id == "2" and pause_menu.player[1].selector == "Player AI":
			game_over_panel.player_ai_wins.show()

func bought_all_plots() -> bool:
	for plot in get_children():
		if plot.is_in_group("BuyPlot"):
				return false
	player_has_won = true
	return true

func clear_existing_grid() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()

func generate_default_layout() -> void:
	grid_layout.clear()
	@warning_ignore("integer_division")
	var center = grid_size / 2

	for y in range(grid_size):
		var row = []
		for x in range(grid_size):
			# Check if tile is center or one tile away in cardinal directions
			var is_cross_tile = (
				(x == center and y == center) or
				(x == center and y == center - 1) or
				(x == center and y == center + 1) or
				(x == center - 1 and y == center) or
				(x == center + 1 and y == center)
			)

			if is_cross_tile:
				row.append("EmptyPlot")
			else:
				row.append("BuyPlot")
		grid_layout.append(row)

func spawn_grid() -> void:
	@warning_ignore("integer_division")
	var offset = (grid_size / 2) * tile_spacing
	@warning_ignore("integer_division")
	var center = grid_size / 2
	@warning_ignore("integer_division")
	var num_layers = int(grid_size / 2)

	var worth_layers = all_worth_values.slice(0, num_layers)
	worth_layers.reverse()

	# Prepare tiles grouped by wave index
	var waves: Dictionary = {}

	for y in range(grid_size):
		for x in range(grid_size):
			var tile_type = grid_layout[y][x]
			var scene = tile_scenes.get(tile_type)
			if not scene:
				push_warning("Unknown tile type: " + str(tile_type))
				continue

			var instance = scene.instantiate()
			var tile_pos = Vector3(
				(x * tile_spacing) - offset,
				0,
				(y * tile_spacing) - offset
			)
			instance.position = tile_pos
			instance.visible = false  # hide initially

			if tile_type == "BuyPlot":
				var layer = max(abs(x - center), abs(y - center))
				var worth = "10"
				var reversed_layer = num_layers - layer
				if reversed_layer >= 0 and reversed_layer < worth_layers.size():
					worth = worth_layers[reversed_layer]
				instance.enable_money_worth = true
				instance.enable_money_spin = false
				instance.money_amount = worth
				instance.plot_type = "Buy Plot"

			add_child(instance)

			var wave_index = get_wave_key(x, y, grid_size)
			if not waves.has(wave_index):
				waves[wave_index] = []
			waves[wave_index].append(instance)


	# Animate waves
	animate_waves(waves)

func animate_waves(waves: Dictionary) -> void:
	var sorted_keys = waves.keys()
	sorted_keys.sort()

	var wave_counter: int = 0

	for key in sorted_keys:
		var tiles: Array = waves[key]
		for tile in tiles:
			tile.visible = true
			tile.scale = Vector3(0.001, 0.001, 0.001)

			var tween = create_tween()
			tween.tween_property(tile, "scale", Vector3.ONE, 0.3)\
				.set_trans(Tween.TRANS_BACK)\
				.set_ease(Tween.EASE_OUT)\
				.set_delay(wave_counter * wave_delay)
		wave_counter += 1

func get_wave_key(x: int, y: int, _grid_size: int) -> int:
	match wave_start_corner:
		"Top Left":
			return x + y
		"Top Right":
			return (_grid_size - 1 - x) + y
		"Bottom Left":
			return x + (_grid_size - 1 - y)
		"Bottom Right":
			return (_grid_size - 1 - x) + (_grid_size - 1 - y)
		"Random":
			var choices = ["Top Left", "Top Right", "Bottom Left", "Bottom Right"]
			wave_start_corner = choices[randi() % choices.size()]
			return get_wave_key(x, y, _grid_size) # retry with concrete corner
	return x + y  # fallback
