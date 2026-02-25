extends Area3D

@export var animal_data: AnimalData

@onready var animal: MeshInstance3D = $Animal

func _ready() -> void:
	if animal is MeshInstance3D:
		match animal_data:
			Animal.COW:
				animal.mesh = Animal.COW.mesh
				animal.position = Animal.COW.position
				animal.scale = Animal.COW.scale
			Animal.SHEEP:
				animal.mesh = Animal.SHEEP.mesh
				animal.position = Animal.SHEEP.position
				animal.scale = Animal.SHEEP.scale
			Animal.CHICKEN:
				animal.mesh = Animal.CHICKEN.mesh
				animal.position = Animal.CHICKEN.position
				animal.scale = Animal.CHICKEN.scale
			Animal.PIG:
				animal.mesh = Animal.PIG.mesh
				animal.position = Animal.PIG.position
				animal.scale = Animal.PIG.scale
			Animal.HORSE:
				animal.mesh = Animal.HORSE.mesh
				animal.position = Animal.HORSE.position
