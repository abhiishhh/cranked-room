extends Node

const SOUNDS := {
	"dash": preload("res://assets/audio/dash.wav"),
	"kill": preload("res://assets/audio/kill.wav"),
	"level_up": preload("res://assets/audio/level_up.wav"),
	"die": preload("res://assets/audio/die.wav"),
	"start": preload("res://assets/audio/start.wav"),
}
const MUSIC := preload("res://assets/audio/music_loop.wav")

var pool: Array = []
var next_player := 0
var music_player: AudioStreamPlayer


func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		pool.append(p)

	var loop := MUSIC.duplicate() as AudioStreamWAV
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_begin = 0
	loop.loop_end = int(loop.data.size() * 0.5)

	music_player = AudioStreamPlayer.new()
	music_player.stream = loop
	music_player.volume_db = -8.0
	add_child(music_player)


func play(sound_name: String, pitch: float = 1.0, volume_db: float = 0.0) -> void:
	var p: AudioStreamPlayer = pool[next_player]
	next_player = (next_player + 1) % pool.size()
	p.stream = SOUNDS[sound_name]
	p.pitch_scale = pitch
	p.volume_db = volume_db
	p.play()


func start_music() -> void:
	music_player.pitch_scale = 1.0
	music_player.play()


func stop_music() -> void:
	music_player.stop()


func set_music_pitch(pitch: float) -> void:
	music_player.pitch_scale = pitch
