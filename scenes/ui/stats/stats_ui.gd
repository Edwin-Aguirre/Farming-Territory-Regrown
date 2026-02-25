extends Node3D

@onready var beet_grow_time_text: MeshInstance3D = $"Vegetable Stats/Beet Text/Beet Grow Time Text"
@onready var cabbage_grow_time_text: MeshInstance3D = $"Vegetable Stats/Cabbage Text/Cabbage Grow Time Text"
@onready var carrot_grow_time_text: MeshInstance3D = $"Vegetable Stats/Carrot Text/Carrot Grow Time Text"
@onready var red_pepper_grow_time_text: MeshInstance3D = $"Vegetable Stats/Red Pepper Text/Red Pepper Grow Time Text"
@onready var corn_grow_time_text: MeshInstance3D = $"Vegetable Stats/Corn Text/Corn Grow Time Text"

@onready var beet_buy_text: MeshInstance3D = $"Vegetable Stats/Beet Text/Beet Buy Text"
@onready var cabbage_buy_text: MeshInstance3D = $"Vegetable Stats/Cabbage Text/Cabbage Buy Text"
@onready var carrot_buy_text: MeshInstance3D = $"Vegetable Stats/Carrot Text/Carrot Buy Text"
@onready var red_pepper_buy_text: MeshInstance3D = $"Vegetable Stats/Red Pepper Text/Red Pepper Buy Text"
@onready var corn_buy_text: MeshInstance3D = $"Vegetable Stats/Corn Text/Corn Buy Text"

@onready var beet_sell_text: MeshInstance3D = $"Vegetable Stats/Beet Text/Beet Sell Text"
@onready var cabbage_sell_text: MeshInstance3D = $"Vegetable Stats/Cabbage Text/Cabbage Sell Text"
@onready var carrot_sell_text: MeshInstance3D = $"Vegetable Stats/Carrot Text/Carrot Sell Text"
@onready var red_pepper_sell_text: MeshInstance3D = $"Vegetable Stats/Red Pepper Text/Red Pepper Sell Text"
@onready var corn_sell_text: MeshInstance3D = $"Vegetable Stats/Corn Text/Corn Sell Text"

@onready var cow_animation: AnimationPlayer = $"Animal Stats/Cow/Cow Animation"
@onready var sheep_animation: AnimationPlayer = $"Animal Stats/Sheep/Sheep Animation"
@onready var chicken_animation: AnimationPlayer = $"Animal Stats/Chicken/Chicken Animation"
@onready var pig_animation: AnimationPlayer = $"Animal Stats/Pig/Pig Animation"
@onready var horse_animation: AnimationPlayer = $"Animal Stats/Horse/Horse Animation"

var beet = Vegetable.BEET
var cabbage = Vegetable.CABBAGE
var carrot = Vegetable.CARROT
var red_pepper = Vegetable.RED_PEPPER
var corn = Vegetable.CORN

var vegetable_sell_text: Array[MeshInstance3D] = []

func _ready() -> void:
	vegetable_sell_text = [beet_sell_text,cabbage_sell_text,carrot_sell_text,red_pepper_sell_text,corn_sell_text]
	update_vegetable_grow_time_text()
	update_vegetable_buy_text()
	update_vegetable_sell_text()

func _process(_delta: float) -> void:
	if Input.is_action_pressed("p1_buy_animal"):
		update_vegetable_multiplier_text()
		update_vegetable_multiplier_color()

func update_vegetable_grow_time_text() -> void:
	beet_grow_time_text.mesh.text = "{amount} sec".format({"amount": beet.grow_time})
	cabbage_grow_time_text.mesh.text = "{amount} sec".format({"amount": cabbage.grow_time})
	carrot_grow_time_text.mesh.text = "{amount} sec".format({"amount": carrot.grow_time})
	red_pepper_grow_time_text.mesh.text = "{amount} sec".format({"amount": red_pepper.grow_time})
	corn_grow_time_text.mesh.text = "{amount} sec".format({"amount": corn.grow_time})

func update_vegetable_buy_text() -> void:
	beet_buy_text.mesh.text = "${amount}".format({"amount": beet.buy_amount})
	cabbage_buy_text.mesh.text = "${amount}".format({"amount": cabbage.buy_amount})
	carrot_buy_text.mesh.text = "${amount}".format({"amount": carrot.buy_amount})
	red_pepper_buy_text.mesh.text = "${amount}".format({"amount": red_pepper.buy_amount})
	corn_buy_text.mesh.text = "${amount}".format({"amount": corn.buy_amount})

func update_vegetable_sell_text() -> void:
	beet_sell_text.mesh.text = "${amount}".format({"amount": beet.worth_amount})
	cabbage_sell_text.mesh.text = "${amount}".format({"amount": cabbage.worth_amount})
	carrot_sell_text.mesh.text = "${amount}".format({"amount": carrot.worth_amount})
	red_pepper_sell_text.mesh.text = "${amount}".format({"amount": red_pepper.worth_amount})
	corn_sell_text.mesh.text = "${amount}".format({"amount": corn.worth_amount})

func update_vegetable_multiplier_text() -> void:
	var multiplier = Player.money_multiplier[1]

	for vegetables in vegetable_sell_text:
		vegetables.mesh.font_size = 13
		vegetables.position.x = 0.80

	# Each vegetable text line shows: "Beet sell price: $2 → $4"
	beet_sell_text.mesh.text = "${base} → ${mult}".format({
		"base": beet.worth_amount,
		"mult": beet.worth_amount * multiplier
	})

	cabbage_sell_text.mesh.text = "${base} → ${mult}".format({
		"base": cabbage.worth_amount,
		"mult": cabbage.worth_amount * multiplier
	})

	carrot_sell_text.mesh.text = "${base} → ${mult}".format({
		"base": carrot.worth_amount,
		"mult": carrot.worth_amount * multiplier
	})

	red_pepper_sell_text.mesh.text = "${base} → ${mult}".format({
		"base": red_pepper.worth_amount,
		"mult": red_pepper.worth_amount * multiplier
	})

	corn_sell_text.mesh.text = "${base} → ${mult}".format({
		"base": corn.worth_amount,
		"mult": corn.worth_amount * multiplier
	})

func update_vegetable_multiplier_color() -> void:
	match Player.money_multiplier[1]:
		2:
			beet_sell_text.get_active_material(0).set_shader_parameter("color", Color("0098dc"))
			cow_animation.play("move")
		5:
			beet_sell_text.get_active_material(0).set_shader_parameter("color", Color("5ac54f"))
			sheep_animation.play("move")
		9:
			beet_sell_text.get_active_material(0).set_shader_parameter("color", Color("ffeb57"))
			chicken_animation.play("move")
		14:
			beet_sell_text.get_active_material(0).set_shader_parameter("color", Color("ed7614"))
			pig_animation.play("move")
		20:
			beet_sell_text.get_active_material(0).set_shader_parameter("color", Color("c42430"))
			horse_animation.play("move")
