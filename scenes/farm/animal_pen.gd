extends Node3D

@export var player_id: int = 1

func _ready() -> void:
	Animal.set_spawn_point(player_id, self)
