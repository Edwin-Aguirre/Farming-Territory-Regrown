extends CharacterBody3D

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D

@export var walk_radius: float = 5.0
@export var walk_speed: float = 2.0
@export var wait_time: float = 2.0

var destination_set: bool = false
var time_until_next_move: float = 0.0

var stuck_timer: float = 0.0
var last_position: Vector3 = Vector3.ZERO

func _ready():
	randomize()
	nav_agent.avoidance_enabled = true
	nav_agent.target_position = global_position
	time_until_next_move = wait_time
	last_position = global_position

func _physics_process(delta: float) -> void:
	time_until_next_move -= delta
	
	# If waiting to pick new destination
	if time_until_next_move <= 0.0 and not destination_set:
		_set_random_destination()
	
	if destination_set:
		var next_path_pos = nav_agent.get_next_path_position()
		var direction = (next_path_pos - global_position).normalized()
		velocity = direction * walk_speed
		move_and_slide()
		
		# Check if close enough to destination
		if global_position.distance_to(nav_agent.target_position) < 0.5:
			destination_set = false
			time_until_next_move = wait_time
			velocity = Vector3.ZERO
	
		# Stuck detection: hasn't moved significantly?
		if global_position.distance_to(last_position) < 0.05:
			stuck_timer += delta
		else:
			stuck_timer = 0.0
			last_position = global_position
		
		# Reset if stuck too long
		if stuck_timer > 3.0:
			destination_set = false
			time_until_next_move = wait_time
			stuck_timer = 0.0
			velocity = Vector3.ZERO

func _set_random_destination() -> void:
	var attempt = 0
	var valid_target = null
	
	while attempt < 10 and valid_target == null:
		attempt += 1
		var angle = randf() * TAU
		var radius = randf_range(1.0, walk_radius)  # Avoid very close spots
		var offset = Vector3(cos(angle), 0, sin(angle)) * radius
		var candidate = global_position + offset
		
		var nav_map = nav_agent.get_navigation_map()
		var nav_point = NavigationServer3D.map_get_closest_point(nav_map, candidate)
		
		# Ensure the point is sufficiently far from current position (buffer)
		if global_position.distance_to(nav_point) > 1.5:
			valid_target = nav_point
	
	if valid_target != null:
		nav_agent.target_position = valid_target
		destination_set = true
	else:
		time_until_next_move = wait_time
