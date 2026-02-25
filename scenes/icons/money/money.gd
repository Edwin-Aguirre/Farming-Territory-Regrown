extends Node3D

@export var enable_money_worth: bool
@export var enable_money_spin: bool

@export_enum("10", "40", "70", "100")
var money_amount: String

@export_enum("Buy Plot", "Money Plot")
var plot_type: String

@onready var money_count: MeshInstance3D = $Money/MoneyCount
@onready var animation_player: AnimationPlayer = $Money/AnimationPlayer
@onready var plot: MeshInstance3D = $Plot

func _ready() -> void:
	money_count.visible = enable_money_worth
	if money_count is FramedMeshInstance:
		match money_amount:
			"10":
				money_count.current_frame = 0
			"40":
				money_count.current_frame = 1
			"70":
				money_count.current_frame = 2
			"100":
				money_count.current_frame = 3
	
	if plot is FramedMeshInstance:
		match plot_type:
			"Money Plot":
				plot.current_frame = 0
			"Buy Plot":
				plot.current_frame = 1
	
	
	if enable_money_spin:
		animation_player.play("spin")
	else:
		animation_player.stop()
