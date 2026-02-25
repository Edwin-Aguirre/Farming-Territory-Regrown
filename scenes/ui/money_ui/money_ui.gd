extends Node3D

# Which player this UI belongs to
@export var player_id: int = 1  # set to 1 or 2 in the inspector

# Reference to digit nodes (from left to right or right to left)
@onready var digits := [
	$Digit0,
	$Digit1,
	$Digit2,
	$Digit3,
]

@export_color_no_alpha var money_color

func _process(_delta: float) -> void:
	update_display()

func update_display():
	var money_str := str(Player.player_money[player_id])
	var digit_count := money_str.length()

	# Start filling digits from the LEFT (Digit0)
	for i in range(digits.size()):
		if i < digit_count:
			var digit := int(money_str[i])
			var material = digits[i].get_active_material(0)
			digits[i].current_frame = digit
			digits[i].visible = true
			material.set_shader_parameter("color", money_color)
		else:
			# Hide remaining digits on the RIGHT
			digits[i].visible = false
