extends Node

@onready var music_player = $MusicPlayer
@onready var sfx_pool: Node = $SFXPool

var sfx_players: Array[AudioStreamPlayer] = []
var sfx_index: int = 0
var is_sfx_muted: bool = false
var current_music: AudioStream = null
var is_music_muted: bool = false

var music_volume_level: int = 5  # Start at full volume (5/5)
var sound_volume_level: int = 5  # Start at full volume (5/5)

var cannot_move_sound = "res://audio/bong_001.ogg"
var plant_sound = "res://audio/footstep_grass_002.ogg"
var harvest_sound = "res://audio/footstep_grass_004.ogg"
var buy_plot_sound = "res://audio/footstep_grass_000.ogg"
var ready_to_harvest_sound = "res://audio/select_006.ogg"
var cannot_afford_sound = "res://audio/error_006.ogg"
var ui_select_sound = "res://audio/drop_003.ogg"
var ui_confirm_sound = "res://audio/drop_004.ogg"
var buy_animal_sound = "res://audio/footstep_grass_001.ogg"

func _ready():
	sfx_players.clear()
	for node in sfx_pool.get_children():
		var player := node as AudioStreamPlayer
		if player != null:
			sfx_players.append(player)

func play_music(stream: AudioStream, loop: bool = true):
	if current_music == stream:
		return  # Already playing this music
	current_music = stream
	music_player.stream = stream
	music_player.loop = loop
	if not is_music_muted:
		music_player.play()

func stop_music():
	music_player.stop()
	current_music = null

func pause_music():
	music_player.stream_paused = true

func resume_music():
	if not is_music_muted:
		music_player.stream_paused = false

func play_sfx(stream: AudioStream):
	if is_sfx_muted or stream == null:
		return
	var player = sfx_players[sfx_index]
	player.stop()
	player.stream = stream
	player.play()
	sfx_index = (sfx_index + 1) % sfx_players.size()

func set_music_volume(volume: float):
	music_player.volume_db = linear_to_db(clamp(volume, 0.0, 1.0))

func set_sfx_volume(volume: float):
	var db_volume = linear_to_db(clamp(volume, 0.0, 1.0))
	for player in sfx_players:
		player.volume_db = db_volume

func mute_music(mute: bool):
	is_music_muted = mute
	if mute:
		music_player.stop()
	elif current_music:
		music_player.play()

func mute_sfx(mute: bool):
	is_sfx_muted = mute
