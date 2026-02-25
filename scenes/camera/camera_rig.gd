extends Node3D

@export var target: Selector
@export var follow_speed: float = 1.0 
@export var zoom_speed: float = 2.0
@export var target_zoom: float = 50.0  # Lower = zoom in, Higher = zoom out 

func _process(delta: float) -> void:
	if target:
		var target_position = target.global_position
		target_position.y = global_position.y  # Lock Y axis
		global_position = global_position.lerp(target_position, clamp(follow_speed * delta, 0.0, 1.0))

func focus_on(new_target: Node3D, new_zoom: float = 50.0, duration: float = 1.5):
	var tween = create_tween()
	
	# Position transition
	tween.tween_property(self, "global_position", new_target.global_position, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Zoom transition
	tween.tween_property(get_child(0), "size", new_zoom, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	target = new_target
	target_zoom = new_zoom
