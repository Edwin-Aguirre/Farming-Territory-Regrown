extends MeshInstance3D

@export var slide_duration: float = 1.5
@onready var text: MeshInstance3D = $Text
@onready var player_move_buttons: Node3D = $"Text/Player Move Buttons"
@onready var seed_shop_move_buttons: Node3D = $"Text/Seed Shop Move Buttons"
@onready var animal_shop_buttons: Node3D = $"Text/Animal Shop Buttons"
@onready var plant_buttons: Node3D = $"Text/Plant Buttons"
@onready var buy_animal_buttons: Node3D = $"Text/Buy Animal Buttons"
@onready var buy_plots_buttons: Node3D = $"Text/Buy Plots Buttons"
@onready var harvest_plots_buttons: Node3D = $"Text/Harvest Plots Buttons"
@onready var stats_buttons: Node3D = $"Text/Stats Buttons"

var active_step: String = ""  # Track which tutorial step is currently active

# ------------------------------------------------------------
# 🟩 INITIALIZATION
# ------------------------------------------------------------
func _ready() -> void:
	text.mesh.font_size = 25
	_setup_controller_ui()

func _setup_controller_ui() -> void:
	var connected_pads = Input.get_connected_joypads()

	if connected_pads.size() == 0:
		for node in [
			player_move_buttons, seed_shop_move_buttons, animal_shop_buttons,
			plant_buttons, buy_animal_buttons, buy_plots_buttons, harvest_plots_buttons, stats_buttons
		]:
			node.get_child(0).show()
	else:
		for node in [
			player_move_buttons, seed_shop_move_buttons, animal_shop_buttons,
			plant_buttons, buy_animal_buttons, buy_plots_buttons, harvest_plots_buttons, stats_buttons
		]:
			node.get_child(1).show()

	for device_id in Input.get_connected_joypads():
		var _name = Input.get_joy_name(device_id).to_lower()
		if "xbox" in _name or "xinput" in _name:
			plant_buttons.get_node("Controller/Button2").show()
			buy_animal_buttons.get_node("Controller/Button2").show()
			buy_plots_buttons.get_node("Controller/Button2").show()
			harvest_plots_buttons.get_node("Controller/Button2").show()
			stats_buttons.get_node("Controller/Button2").show()
		elif "ps" in _name or "playstation" in _name or "dualshock" in _name or "dualsense" in _name:
			plant_buttons.get_node("Controller/Button").show()
			buy_animal_buttons.get_node("Controller/Button").show()
			buy_plots_buttons.get_node("Controller/Button").show()
			harvest_plots_buttons.get_node("Controller/Button").show()
			stats_buttons.get_node("Controller/Button").show()

# ------------------------------------------------------------
# 🟨 SLIDE ANIMATIONS
# ------------------------------------------------------------
func slide_in():
	show()
	var tween = create_tween()
	var final_y = 2
	tween.tween_property(self, "position:y", final_y, slide_duration)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_OUT)

func slide_out():
	var tween = create_tween()
	var offscreen_y = position.y + 13
	tween.tween_property(self, "position:y", offscreen_y, slide_duration)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN)
	await tween.finished
	hide()
	_clear_buttons()
	active_step = ""
	set_process(false)

func _clear_buttons():
	player_move_buttons.hide()
	seed_shop_move_buttons.hide()
	animal_shop_buttons.hide()
	plant_buttons.hide()
	buy_animal_buttons.hide()
	buy_plots_buttons.hide()
	harvest_plots_buttons.hide()
	stats_buttons.hide()

# ------------------------------------------------------------
# 🟩 DYNAMIC TEXT UPDATES
# ------------------------------------------------------------
func _process(_delta: float) -> void:
	match active_step:
		"movement":
			_update_movement_text()
		"seed":
			_update_seed_text()
		"plant_seed":
			_update_plant_seed_text()
		"animal":
			_update_animal_text()
		"buy_animal":
			_update_buy_animal_text()
		"harvest_plot":
			_update_harvest_plot_text()
		"purchase_plot":
			_update_purchase_plot_text()
		_:
			set_process(false)

# ------------------------------------------------------------
# 🟦 TEXT SETUP FUNCTIONS (called from tutorial manager)
# ------------------------------------------------------------
func movement_text() -> void:
	active_step = "movement"
	player_move_buttons.show()
	_update_movement_text()
	set_process(true)

func seed_text() -> void:
	active_step = "seed"
	seed_shop_move_buttons.show()
	_update_seed_text()
	set_process(true)

func seed_explanation_text() -> void:
	active_step = ""
	stats_buttons.show()
	text.mesh.font_size = 20
	text.mesh.text = "Each seed has its own stats.
Grow time, buy price, and sell price.

In game press          to view the stats."

func seed_description_text() -> void:
	active_step = "seed_description"
	_update_seed_text_description()
	set_process(true)

func plant_seed_text() -> void:
	active_step = "plant_seed"
	text.mesh.font_size = 25
	plant_buttons.show()
	_update_plant_seed_text()
	set_process(true)

func animal_text() -> void:
	active_step = "animal"
	animal_shop_buttons.show()
	_update_animal_text()
	set_process(true)

func buy_animal_text() -> void:
	active_step = "buy_animal"
	buy_animal_buttons.show()
	text.mesh.font_size = 20
	_update_buy_animal_text()
	set_process(true)

func animal_explanation_text() -> void:
	active_step = ""
	text.mesh.font_size = 20
	text.mesh.text = "Buying an animal gives a
multiplier for profit earned.

Checking the stats panel will
show each multiplier amount."

func harvest_explanation_text() -> void:
	active_step = ""
	text.mesh.font_size = 25
	text.mesh.text = "When you see the money icon, 
that indicates when the crop 
is ready for harvesting."

func harvest_plot_text() -> void:
	active_step = "harvest_plot"
	harvest_plots_buttons.show()
	text.mesh.font_size = 25
	_update_harvest_plot_text()
	set_process(true)

func buy_plot_text() -> void:
	active_step = ""
	text.mesh.font_size = 20
	text.mesh.text = "These are plots that can be
purchased. 
After buying, 
they can be used to plant."

func purchase_plot_text() -> void:
	active_step = "purchase_plot"
	buy_plots_buttons.show()
	text.mesh.font_size = 20
	_update_purchase_plot_text()
	set_process(true)

# ------------------------------------------------------------
# 🟧 INTERNAL UPDATE HELPERS
# ------------------------------------------------------------
func _update_movement_text() -> void:
	var move_count = min(Game.has_moved.size(), 4)
	text.mesh.text = "This is your selector. 
Use               to move.

Move: [ %s/4 ]" % move_count

func _update_seed_text() -> void:
	var move_count = min(Game.has_selected_seed.size(), 4)
	text.mesh.text = "This is the seed shop. 
Use          to select a seed.

Move: [ %s/4 ]" % move_count

func _update_seed_text_description() -> void:
	text.mesh.text = str(Vegetable.current_selected_seed[1].description)

func _update_plant_seed_text() -> void:
	var planted = min(Game.has_planted.size(), 3)
	text.mesh.text = "After selecting a seed,
choose an empty plot to plant.
Use                    to Plant

Plant: [ %s/3 ]" % planted

func _update_animal_text() -> void:
	var move_count = min(Game.has_selected_animal.size(), 4)
	text.mesh.text = "This is the animal shop. 
Use          to select an animal.

Move: [ %s/4 ]" % move_count

func _update_buy_animal_text() -> void:
	var bought := int(Game.has_bought_animal)
	text.mesh.text = "After selecting an animal,
Use               to buy an animal.

(Only one of each can be bought)

Buy: [ %s/1 ]" % bought

func _update_harvest_plot_text() -> void:
	var harvest = min(Game.has_harvested_plot, 3)
	text.mesh.text = "Use               to harvest a plot.
Upon harvesting, you'll 
recieve money.

Harvested: [ %s/3 ]" % harvest

func _update_purchase_plot_text() -> void:
	var purchased = min(Game.has_bought_plot, 4)
	text.mesh.text = "The Number above represents the
cost. To win, buy all of these plots.
Use               to buy a plot.

Buy: [ %s/4 ]" % purchased
