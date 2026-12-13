extends Node2D

const Config = preload("res://scripts/config.gd")

const SCANLINES := preload("res://assets/room/scanlines.png")

var game


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var full := Rect2(0.0, 0.0, Config.SCREEN_W, Config.SCREEN_H)
	if game != null and game.flash > 0.0:
		draw_rect(full, Color(1.0, 1.0, 1.0, game.flash * 0.5))
	draw_texture_rect(SCANLINES, full, false)
