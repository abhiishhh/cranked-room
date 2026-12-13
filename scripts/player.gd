extends Node2D

signal dash_started
signal dash_trail(pos: Vector2)

const Config = preload("res://scripts/config.gd")

var facing := Vector2.RIGHT
var moving := false
var dash_dir := Vector2.RIGHT
var dash_time_left := 0.0
var dash_cooldown_left := 0.0
var anim_time := 0.0

var move_speed := Config.PLAYER_SPEED
var dash_time := Config.DASH_TIME
var dash_cooldown := Config.DASH_COOLDOWN
var safe_time := 0.0

@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	set_active(false)


func set_active(on: bool) -> void:
	visible = on
	set_process(on)


func reset() -> void:
	position = Config.SCREEN_CENTER
	facing = Vector2.RIGHT
	dash_time_left = 0.0
	dash_cooldown_left = 0.0
	moving = false
	move_speed = Config.PLAYER_SPEED
	dash_time = Config.DASH_TIME
	dash_cooldown = Config.DASH_COOLDOWN
	safe_time = 0.0


func is_dashing() -> bool:
	return dash_time_left > 0.0


func dash_is_ready() -> bool:
	return dash_cooldown_left <= 0.0


func try_dash() -> void:
	if dash_cooldown_left > 0.0:
		return
	dash_dir = facing
	dash_time_left = dash_time
	dash_cooldown_left = dash_cooldown
	dash_started.emit()


func _process(delta: float) -> void:
	var dir := read_direction()
	moving = dir != Vector2.ZERO
	if moving:
		facing = dir

	dash_cooldown_left = maxf(dash_cooldown_left - delta, 0.0)
	if dash_time_left > 0.0:
		dash_time_left -= delta
		position += dash_dir * Config.DASH_SPEED * delta
		dash_trail.emit(position)
	else:
		position += dir * move_speed * delta

	var r := Config.PLAYER_RADIUS
	position.x = clampf(position.x, Config.ROOM.position.x + r, Config.ROOM.end.x - r)
	position.y = clampf(position.y, Config.ROOM.position.y + r, Config.ROOM.end.y - r)

	safe_time = maxf(safe_time - delta, 0.0)
	modulate.a = 0.4 if safe_time > 0.0 and int(safe_time * 12.0) % 2 == 0 else 1.0

	update_sprite(delta)
	queue_redraw()


func read_direction() -> Vector2:
	var dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		dir.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		dir.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		dir.y += 1.0
	return dir.normalized()


func update_sprite(delta: float) -> void:
	anim_time += delta
	var frame := 0
	var hop := 0.0
	if moving and not is_dashing():
		frame = int(anim_time * 9.0) % 2
		hop = -3.0 if frame == 1 else 0.0
	sprite.frame = frame
	sprite.modulate = Color(1.6, 1.6, 1.6) if is_dashing() else Color.WHITE
	sprite.position = Config.snap(global_position + Vector2(0.0, hop)) - global_position


func _draw() -> void:
	draw_rect(Rect2(-15.0, 9.0, 30.0, 6.0), Color(0.0, 0.0, 0.0, 0.35))
	if is_dashing():
		draw_rect(Rect2(-24.0, -24.0, 48.0, 48.0), Color(1.0, 1.0, 1.0, 0.35))
