extends Node2D

const Config = preload("res://scripts/config.gd")
const PixelFont = preload("res://scripts/pixel_font.gd")
const UiKit = preload("res://scripts/ui_kit.gd")

const HERO := preload("res://assets/sprites/hero.png")
const GRUNT := preload("res://assets/sprites/grunt.png")
const BAT := preload("res://assets/sprites/bat.png")
const BRUTE := preload("res://assets/sprites/brute.png")

var game
var font := PixelFont.new()


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if game == null:
		return
	match game.state:
		Config.State.PLAYING:
			draw_banner()
		Config.State.MENU:
			draw_menu()
		Config.State.DEAD:
			draw_game_over()


func draw_banner() -> void:
	if game.banner_time <= 0.0:
		return
	var alpha: float = minf(1.0, game.banner_time * 3.0) * 0.55
	var mid := Config.SCREEN_H * 0.5
	draw_rect(Rect2(0.0, mid - 66.0, Config.SCREEN_W, 132.0), Color(0.0, 0.0, 0.0, alpha))

	var text_size := 9 if game.level == Config.MAX_LEVEL else 12
	if int(game.clock * 14.0) % 2 == 0:
		text_size -= 1
	font.draw_wave(self, game.banner_text, Vector2(Config.SCREEN_W * 0.5, mid - text_size * 3.5), text_size, 6.0, 12.0, game.clock)


func draw_menu() -> void:
	var t: float = game.clock
	var cx := Config.SCREEN_W * 0.5
	draw_rect(Config.ROOM, Color(0.0, 0.0, 0.0, 0.6))

	font.draw_wave(self, "CRANKED", Vector2(cx, 90.0), 11, 9.0, 3.0, t)
	font.draw_wave(self, "ROOM", Vector2(cx, 182.0), 7, 6.0, 4.0, t)

	var sheets := [HERO, GRUNT, BAT, BRUTE]
	var xs := [270.0, 410.0, 550.0, 690.0]
	for i in 4:
		var hop := absf(sin(t * 4.0 + float(i) * 0.8)) * 16.0
		var frame := int(t * 5.0 + float(i)) % 2
		var sprite_scale := 6 if i == 3 else 5
		draw_character(sheets[i], frame, Vector2(xs[i], 300.0 - hop), sprite_scale)

	UiKit.panel(self, Rect2(150.0, 340.0, 660.0, 140.0), Color(0.07, 0.06, 0.14), Color(0.5, 0.4, 0.9))
	var keys := [["W", KEY_W], ["A", KEY_A], ["S", KEY_S], ["D", KEY_D]]
	for k in 4:
		var cap := Rect2(180.0 + float(k) * 38.0, 358.0, 32.0, 30.0)
		UiKit.keycap(self, font, cap, keys[k][0], Input.is_key_pressed(keys[k][1]))
	font.draw(self, "MOVE", Vector2(360.0, 365.0), 2, Color(0.9, 0.9, 1.0))
	UiKit.keycap(self, font, Rect2(180.0, 400.0, 150.0, 30.0), "SPACE", Input.is_key_pressed(KEY_SPACE))
	font.draw(self, "DASH: INVINCIBLE + SMASHES ENEMIES", Vector2(350.0, 407.0), 2, Color(1.0, 0.9, 0.3))
	font.draw(self, "EVERY 10 SECONDS: CRANK UP + PICK AN ABILITY", Vector2(cx, 448.0), 2, Color(0.75, 0.85, 1.0), PixelFont.CENTER)

	var blink := 0.55 + 0.45 * sin(t * 6.0)
	font.draw(self, "PRESS SPACE TO START", Vector2(cx, 490.0), 3, Color(1.0, 1.0, 1.0, blink), PixelFont.CENTER)


func draw_character(sheet: Texture2D, frame: int, center: Vector2, sprite_scale: int) -> void:
	var size := Vector2(12.0, 12.0) * float(sprite_scale)
	var top_left := Config.snap(center - size * 0.5)
	draw_texture_rect_region(sheet, Rect2(top_left, size), Rect2(frame * 12, 0, 12, 12))


func rank_name() -> String:
	var level: int = game.level
	if level >= 11:
		return "CRANKED TO 11"
	if level >= 9:
		return "RED LINE"
	if level >= 7:
		return "OVERDRIVE"
	if level >= 5:
		return "REV HEAD"
	if level >= 3:
		return "TURNED UP"
	return "WARM UP"


func draw_game_over() -> void:
	var t: float = game.clock
	var cx := Config.SCREEN_W * 0.5
	var label := Color(0.75, 0.75, 0.9)
	draw_rect(Config.ROOM, Color(0.0, 0.0, 0.0, 0.6))
	UiKit.panel(self, Rect2(170.0, 112.0, 620.0, 340.0), Color(0.10, 0.04, 0.07), Color(1.0, 0.3, 0.3))

	var shake := Vector2.ZERO
	if game.dead_time < 0.6:
		shake = Config.snap(Vector2(randf_range(-2.0, 2.0), randf_range(-2.0, 2.0)))
	font.draw(self, "YOU GOT CRANKED", Vector2(cx, 138.0) + shake, 6, Color(1.0, 0.35, 0.35), PixelFont.CENTER)

	font.draw(self, "RANK", Vector2(cx, 204.0), 2, label, PixelFont.CENTER)
	font.draw(self, rank_name(), Vector2(cx, 226.0), 4, Color(1.0, 0.9, 0.3), PixelFont.CENTER)

	draw_rect(Rect2(210.0, 270.0, 540.0, 3.0), Color(1.0, 1.0, 1.0, 0.15))
	font.draw(self, "CRANK", Vector2(260.0, 290.0), 2, label)
	font.draw(self, str(game.level) + "/11", Vector2(260.0, 312.0), 3, Color.WHITE)
	font.draw(self, "TIME", Vector2(430.0, 290.0), 2, label)
	font.draw(self, "%.1fS" % game.time_alive, Vector2(430.0, 312.0), 3, Color.WHITE)
	font.draw(self, "KILLS", Vector2(600.0, 290.0), 2, label)
	font.draw(self, str(game.kills), Vector2(600.0, 312.0), 3, Color.WHITE)

	if game.got_new_best:
		var rainbow := Color.from_hsv(fmod(t * 1.5, 1.0), 0.6, 1.0)
		font.draw(self, "NEW BEST TIME!", Vector2(cx, 362.0), 3, rainbow, PixelFont.CENTER)
	else:
		font.draw(self, "BEST %.1fS" % game.best_time, Vector2(cx, 362.0), 3, Color(1.0, 0.9, 0.4), PixelFont.CENTER)

	if game.dead_time > 0.5:
		var blink := 0.55 + 0.45 * sin(t * 6.0)
		font.draw(self, "PRESS SPACE TO RETRY", Vector2(cx, 412.0), 3, Color(1.0, 1.0, 1.0, blink), PixelFont.CENTER)
