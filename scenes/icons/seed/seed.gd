extends Node3D

@export_enum("Beet", "Cabbage", "Carrot", "Corn", "Red Pepper")
var vegetable_seed: String

@export var veg_data: VegetableData

@onready var seed_mesh: FramedMeshInstance = $SeedMesh

func _ready() -> void:
	if seed_mesh is FramedMeshInstance:
		match vegetable_seed:
			"Beet":
				seed_mesh.current_frame = 0
			"Cabbage":
				seed_mesh.current_frame = 1
			"Carrot":
				seed_mesh.current_frame = 2
			"Corn":
				seed_mesh.current_frame = 3
			"Red Pepper":
				seed_mesh.current_frame = 4
