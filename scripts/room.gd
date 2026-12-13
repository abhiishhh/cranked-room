extends Node2D

const Config = preload("res://scripts/config.gd")

const FLOOR := preload("res://assets/room/floor.png")
const WALLS := preload("res://assets/room/walls.png")

var game


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if game == null:
		return
	var hue: float = game.hue
	var pulse: float = game.pulse
	var crank := float(game.level) / float(Config.MAX_LEVEL)
	var full := Rect2(0.0, 0.0, Config.SCREEN_W, Config.SCREEN_H)

	draw_rect(full.grow(60.0), Color.from_hsv(hue, 0.5, 0.05 + 0.02 * crank * pulse))

	var tint := Color.from_hsv(hue, 0.55, 1.0)
	var brightness := 0.85 + 0.9 * crank * pulse
	draw_texture_rect(FLOOR, full, false, Color(tint.r * brightness, tint.g * brightness, tint.b * brightness))

	var wall_tint := Color.from_hsv(fmod(hue + 0.5, 1.0), 0.35, 0.75 + 0.25 * pulse)
	draw_texture_rect(WALLS, full, false, wall_tint)

	draw_rect(Config.ROOM, Color.from_hsv(fmod(hue + 0.5, 1.0), 0.8, 1.0), false, 3.0)
