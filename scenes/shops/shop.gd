extends Node3D

@export_enum("Seed Shop 1", "Animal Shop 1", "Seed Shop 2", "Animal Shop 2")
var shop: String

@onready var selector: Area3D = $Selector

func _ready() -> void:
	selector.selector = shop
