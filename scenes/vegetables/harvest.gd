extends Area3D

@export var vegetable_name : String

@onready var money: Node3D = $Money

var show_money: bool = true

func _ready() -> void:
	var data_path = "res://resources/vegetables/%s_data.tres" % vegetable_name.to_lower()
	var veg_data = load(data_path)
	if veg_data:
		rescale_growth_animation(vegetable_name.to_lower(), veg_data.grow_time)
	else:
		push_error("Missing VegetableData at %s" % data_path)

func pop_in_tween():
	if not is_visible_in_tree():
		show()
	
	scale = Vector3(0.001, 0.001, 0.001)

	var tween := create_tween()
	tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tween.tween_property(self, "scale", Vector3(1,1,1), 0.35)

func ready_to_harvest() -> void:
	if show_money:
		money.show()
	add_to_group("HarvestPlot")
	add_to_group(self.name)
	Audio.play_sfx(load(Audio.ready_to_harvest_sound))
	pop_in_tween()

func rescale_growth_animation(anim_name: String, new_length: float) -> void:
	var anim_player: AnimationPlayer = $AnimationPlayer
	var anim: Animation = anim_player.get_animation(anim_name)
	if anim == null:
		push_error("Animation not found: %s" % anim_name)
		return

	# --- Adjust only the FramedMeshInstance.current_frame track ---
	for track_idx in range(anim.get_track_count()):
		var path: NodePath = anim.track_get_path(track_idx)
		if str(path) == "FramedMeshInstance:current_frame":  # adjust to your node
			var key_count: int = anim.track_get_key_count(track_idx)
			if key_count == 0:
				push_warning("No keys to rescale.")
				continue

			# Read all frame values
			var frames := []
			for key_idx in range(key_count):
				frames.append(anim.track_get_key_value(track_idx, key_idx))

			# Clear all keys
			anim.track_remove_key(track_idx, key_count - 1)
			for i in range(key_count - 1, 0, -1):
				anim.track_remove_key(track_idx, i - 1)

			# Add keys back in **correct order** with evenly spaced times
			var step: float = new_length / float(key_count - 1)
			for i in range(key_count):
				anim.track_insert_key(track_idx, step * float(i), frames[i])

			# Set discrete mode so frames don't interpolate
			anim.track_set_interpolation_type(track_idx, Animation.INTERPOLATION_NEAREST)

	# --- Update animation length ---
	anim.length = new_length

	# --- Move 'ready_to_harvest' to end ---
	for track_idx in range(anim.get_track_count()):
		if anim.track_get_type(track_idx) == Animation.TYPE_METHOD:
			var key_count: int = anim.track_get_key_count(track_idx)
			for key_idx in range(key_count):
				var method_call: Dictionary = anim.track_get_key_value(track_idx, key_idx)
				if method_call.has("method") and method_call["method"] == "ready_to_harvest":
					anim.track_set_key_time(track_idx, key_idx, new_length)
