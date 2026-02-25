extends Node3D
class_name TimerUI

@onready var digit_0: FramedMeshInstance = $Digit0
@onready var digit_1: FramedMeshInstance = $Digit1
@onready var digit_2: FramedMeshInstance = $Digit2
@onready var digit_3: FramedMeshInstance = $Digit3

@onready var digits := [
	digit_0,  # Tens of minutes
	digit_1,  # Minutes
	digit_2,  # Tens of seconds
	digit_3,  # Seconds
]

# --- Start time inputs ---
@export var start_time_minutes: int = 15
@export var start_time_seconds: int = 0

# --- Timer state ---
var time_left: float
var is_paused: bool = false
var has_finished: bool = false

func _ready() -> void:
	time_left = (start_time_minutes * 60) + start_time_seconds
	update_display()

func _process(delta: float) -> void:
	if is_paused or has_finished:
		return
	
	if time_left > 0:
		time_left -= delta
		if time_left <= 0:
			time_left = 0
			has_finished = true
	
	update_display()

func update_display():
	var total_seconds := int(time_left)
	@warning_ignore("integer_division")
	var minutes := total_seconds / 60
	var seconds := total_seconds % 60
	@warning_ignore("integer_division")
	var digit_values = [
		int(minutes / 10),
		int(minutes % 10),
		int(seconds / 10),
		int(seconds % 10),
	]

	for i in range(4):
		digits[i].current_frame = digit_values[i]
		digits[i].visible = true

# --- Pause/Resume ---
func pause_timer():
	is_paused = true

func resume_timer():
	if not has_finished:
		is_paused = false

# --- Check if finished ---
func is_timer_finished() -> bool:
	return has_finished

# --- Optional: Reset the timer ---
func reset_timer():
	time_left = (start_time_minutes * 60) + start_time_seconds
	has_finished = false
	is_paused = false
	update_display()
