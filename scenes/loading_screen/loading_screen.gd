extends Control

@export_multiline var tips: Array[String]

@onready var canvas_layer = $CanvasLayer
@onready var background = $CanvasLayer/Background
@onready var tips_label: Label = $CanvasLayer/TipsLabel

@onready var top: TextureRect = $CanvasLayer/Farming
@onready var middle: TextureRect = $CanvasLayer/Territory
@onready var bottom: TextureRect = $CanvasLayer/Regrown

var last_tip_index = -1

signal transition_finished

enum Direction { UP, DOWN, LEFT, RIGHT }

func _ready() -> void:
	canvas_layer.visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	randomize()
	call_deferred("start_bounce")

func start_bounce():
	var tween = create_tween().set_loops()

	tween.tween_property(top, "offset_top", top.offset_top - 10, 0.3)
	tween.tween_property(middle, "offset_top", middle.offset_top - 10, 0.3)
	tween.tween_property(bottom, "offset_top", bottom.offset_top - 10, 0.3)
	
	tween.tween_property(top, "offset_top", top.offset_top, 0.3)
	tween.tween_property(middle, "offset_top", middle.offset_top, 0.3)
	tween.tween_property(bottom, "offset_top", bottom.offset_top, 0.3)
	

func show_random_tip():
	var index = last_tip_index
	while index == last_tip_index:
		index = randi() % tips.size()
	tips_label.text = tips[index]
	last_tip_index = index

# Call this to start the transition to the next scene
func start_transition(next_scene_path: String, slide_dir: int = Direction.UP):
	show_random_tip()
	canvas_layer.visible = true
	# Move CanvasLayer off-screen first (entering)
	canvas_layer.offset = _offscreen_offset(slide_dir, true)
	
	var tween = create_tween()
	
	# Slide in
	tween.tween_property(canvas_layer, "offset", Vector2.ZERO, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	# Stay briefly
	tween.tween_interval(2.5)
	
	# Change scene at midpoint
	tween.tween_callback(Callable(self, "_change_scene").bind(next_scene_path))
	
	# Slide out
	tween.tween_property(canvas_layer, "offset", _offscreen_offset(slide_dir, false), 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	
	tween.finished.connect(_on_transition_finished)

# Helper to calculate off-screen positions
func _offscreen_offset(slide_dir: int, entering: bool) -> Vector2:
	@warning_ignore("shadowed_variable_base_class")
	var size = get_viewport().size
	if slide_dir == Direction.UP:
		if entering:
			return Vector2(0, size.y)
		else:
			return Vector2(0, -size.y)
	elif slide_dir == Direction.DOWN:
		if entering:
			return Vector2(0, -size.y)
		else:
			return Vector2(0, size.y)
	elif slide_dir == Direction.LEFT:
		if entering:
			return Vector2(size.x, 0)
		else:
			return Vector2(-size.x, 0)
	elif slide_dir == Direction.RIGHT:
		if entering:
			return Vector2(-size.x, 0)
		else:
			return Vector2(size.x, 0)
	return Vector2.ZERO

# Change the scene
func _change_scene(next_scene_path: String):
	get_tree().change_scene_to_file(next_scene_path)

func _on_transition_finished():
	canvas_layer.visible = false
	emit_signal("transition_finished")
