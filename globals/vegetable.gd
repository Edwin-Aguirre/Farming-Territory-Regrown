extends Node

const EMPTY_PLOT = preload("res://resources/empty_plot.tres")
const BEET = preload("res://resources/vegetables/beet_data.tres")
const CABBAGE = preload("res://resources/vegetables/cabbage_data.tres")
const CARROT = preload("res://resources/vegetables/carrot_data.tres")
const CORN = preload("res://resources/vegetables/corn_data.tres")
const RED_PEPPER = preload("res://resources/vegetables/redpepper_data.tres")

var current_selected_seed := {
	1: BEET, # Player 1
	2: BEET, # Player 2
	3: BEET  # AI
}

func pop_out_tween(area: Area3D):
	var tween := create_tween()
	tween.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	tween.tween_property(area, "scale", Vector3(0.001, 0.001, 0.001), 0.25)
	tween.tween_callback(area.queue_free)

func plant(area: Area3D, vegetable_scene: Resource) -> void:
	if area == null or vegetable_scene == null:
		push_warning("Invalid parameters passed to plant()")
		return

	var plot_parent: Node = area.get_parent()
	if plot_parent == null:
		push_warning("Area has no parent.")
		return

	# Store transform before freeing the plot
	var plot_transform: Transform3D = area.transform
	#area.queue_free()
	
	# Mark plot unusable instantly
	area.set_collision_layer(0)
	area.set_collision_mask(0)
	area.remove_from_group("EmptyPlot")
	area.remove_from_group("HarvestPlot")
	area.remove_from_group("BuyPlot")

	pop_out_tween(area)

	# Instance the vegetable and add to the parent
	var vegetable: Node3D = vegetable_scene.packed_scene.instantiate()
	vegetable.name = vegetable_scene.name
	vegetable.transform = plot_transform
	plot_parent.add_child(vegetable)

func reset() -> void:
	for seeds in current_selected_seed.keys():
		current_selected_seed[seeds] = BEET
