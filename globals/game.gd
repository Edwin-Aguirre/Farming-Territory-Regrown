extends Node

const DEFAULT_SIZE: String = "3"

var grid_size_string: String = DEFAULT_SIZE # Default to easy mode size
var tile_spacing: float = 1.0
var difficulty: String

var has_moved: Array[String]
var has_selected_seed: Array[int]
var has_planted: Array[int]
var has_selected_animal: Array[int]
var has_bought_animal: int = 0
var has_harvested_plot: int = 0
var has_bought_plot: int = 0

func reset_tutorial() -> void:
	has_moved.clear()
	has_selected_seed.clear()
	has_planted.clear()
	has_selected_animal.clear()
	has_bought_animal = 0
	has_harvested_plot = 0
	has_bought_plot = 0
