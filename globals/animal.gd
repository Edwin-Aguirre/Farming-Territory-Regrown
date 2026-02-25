extends Node

const CHICKEN = preload("res://resources/animals/chicken_data.tres")
const COW = preload("res://resources/animals/cow_data.tres")
const HORSE = preload("res://resources/animals/horse_data.tres")
const PIG = preload("res://resources/animals/pig_data.tres")
const SHEEP = preload("res://resources/animals/sheep_data.tres")

var current_selected_animal := {
	1: COW, # Player 1
	2: COW, # Player 2
	3: COW  # AI
}

# Dictionary of player_id -> spawn_point
var spawn_points := {}

# Dictionary of player_id -> { resource: count }
var spawned_counts := {}

func set_spawn_point(player_id: int, node: Node3D) -> void:
	spawn_points[player_id] = node
	if not spawned_counts.has(player_id):
		spawned_counts[player_id] = {}

func can_spawn(player_id: int, animal_data: Resource) -> bool:
	if not spawned_counts.has(player_id):
		spawned_counts[player_id] = {}
	var count = spawned_counts[player_id].get(animal_data, 0)
	return count < animal_data.buy_limit

func spawn(player_id: int, animal_data: Resource) -> Node3D:
	if not spawn_points.has(player_id) or animal_data == null:
		push_warning("Invalid spawn() call: missing spawn point or data.")
		return null

	# Check buy limit first
	if not can_spawn(player_id, animal_data):
		push_warning("%s cannot be spawned: buy limit reached." % animal_data.name)
		return null

	var spawn_point: Node3D = spawn_points[player_id]

	# Instance the animal
	var animal: Node3D = animal_data.packed_scene.instantiate()
	animal.name = animal_data.name

	# Add animal to parent
	if spawn_point.get_parent():
		spawn_point.get_parent().add_child(animal)
	else:
		add_child(animal)

	# Place animal above spawn point
	animal.global_position = spawn_point.global_position + Vector3(0, 0.8, 0)

	# Track count (instead of modifying resource)
	spawned_counts[player_id][animal_data] = spawned_counts[player_id].get(animal_data, 0) + 1

	return animal

func reset() -> void:
	spawn_points.clear()
	spawned_counts.clear()
	for animals in current_selected_animal.keys():
		current_selected_animal[animals] = COW
