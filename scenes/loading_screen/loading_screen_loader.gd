extends Node
class_name LoadingScreenLoader

# Reference to the actual LoadingScreen scene
var loading_screen_scene := preload("res://scenes/loading_screen/loading_screen.tscn")
var instance: Node = null

func get_instance() -> Node:
	if instance == null:
		instance = loading_screen_scene.instantiate()
		get_tree().root.add_child(instance)
	return instance

func start_transition(scene_path: String, dir: int):
	var screen = get_instance()
	screen.start_transition(scene_path, dir)
