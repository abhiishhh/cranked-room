extends Node2D

const Config = preload("res://scripts/config.gd")

var velocity := Vector2.ZERO

@onready var sprite: Sprite2D = $Sprite


func _process(delta: float) -> void:
	position += velocity * delta
	if not Config.ROOM.grow(60.0).has_point(position):
		queue_free()
		return
	sprite.position = Config.snap(global_position) - global_position
