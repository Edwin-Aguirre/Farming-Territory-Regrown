extends Node3D

@export_enum("Seed Plot", "Animal Plot")
var plot_type: String

@onready var can_buy: FramedMeshInstance = $CanBuy
@onready var cannot_buy: FramedMeshInstance = $CannotBuy

var player_id: int = 1  # Assign in the editor (1 or 2)

func _process(_delta: float) -> void:
	# Detect which player this plot belongs to
	if get_parent_node_3d().get_parent_node_3d().is_in_group("Player 1"):
		player_id = 1
	elif get_parent_node_3d().get_parent_node_3d().is_in_group("Player 2"):
		player_id = 2

	var money = Player.player_money[player_id]

	if plot_type == "Seed Plot":
		var veg_data = get_parent().veg_data
		if veg_data and money >= veg_data.buy_amount:
			_show_can_buy()
		else:
			_show_cannot_buy()

	elif plot_type == "Animal Plot":
		var animal_data = get_parent().animal_data
		if animal_data and Player.can_afford(player_id, animal_data.buy_amount) and Animal.can_spawn(player_id, animal_data):
			_show_can_buy()
		else:
			_show_cannot_buy()


func _show_can_buy() -> void:
	can_buy.show()
	cannot_buy.hide()

func _show_cannot_buy() -> void:
	cannot_buy.show()
	can_buy.hide()
