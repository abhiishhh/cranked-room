extends Node2D

const Config = preload("res://scripts/config.gd")

const SHEETS := [
	preload("res://assets/sprites/grunt.png"),
	preload("res://assets/sprites/bat.png"),
	preload("res://assets/sprites/brute.png"),
]

var kind := 0
var speed := 100.0
var target: Node2D
var age := 0.0
var phase := randf() * TAU
var variation := randf_range(0.85, 1.15)

@onready var sprite: Sprite2D = $Sprite


func setup(new_kind: int, chase_target: Node2D, base_speed: float) -> void:
	kind = new_kind
	target = chase_target
	speed = base_speed
	sprite.texture = SHEETS[kind]
	sprite.scale = Vector2.ONE * float(Config.ENEMY_SCALE[kind])


func radius() -> float:
	return float(Config.ENEMY_RADIUS[kind])


func _process(delta: float) -> void:
	age += delta
	var dir := position.direction_to(target.position)
	if kind == 1:
		dir = (dir + dir.orthogonal() * sin(age * 6.0 + phase) * 0.8).normalized()
	position += dir * speed * float(Config.ENEMY_SPEED[kind]) * variation * delta

	sprite.frame = int(age * 6.0 + phase) % 2
	var bob := roundf(sin(age * 10.0 + phase) * 2.0 / 3.0) * 3.0
	sprite.position = Config.snap(global_position + Vector2(0.0, bob)) - global_position
	queue_redraw()


func _draw() -> void:
	var w := radius() * 2.0
	draw_rect(Rect2(-w * 0.5, radius() * 0.8, w, 6.0), Color(0.0, 0.0, 0.0, 0.35))
