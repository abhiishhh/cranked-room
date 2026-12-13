extends Node2D

const Config = preload("res://scripts/config.gd")
const PixelFont = preload("res://scripts/pixel_font.gd")

const ICONS := preload("res://assets/sprites/icons.png")
const LABEL_COLOR := Color(0.75, 0.75, 0.9)

var game
var font := PixelFont.new()


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if game == null:
		return
	var hue: float = game.hue
	var pulse: float = game.pulse
	var level: int = game.level

	draw_rect(Rect2(0.0, 0.0, Config.SCREEN_W, 48.0), Color(0.05, 0.04, 0.09))
	draw_rect(Rect2(0.0, 45.0, Config.SCREEN_W, 3.0), Color.from_hsv(hue, 0.8, 0.9))
	draw_rect(Rect2(0.0, 42.0, Config.SCREEN_W, 3.0), Color(0.0, 0.0, 0.0, 0.4))

	draw_crank_meter(level, pulse)
	font.draw(self, str(level), Vector2(302.0, 8.0), 4, Color.from_hsv(fmod(hue * 3.0, 1.0), 0.6, 1.0))

	font.draw(self, "TIME", Vector2(Config.SCREEN_W * 0.5, 4.0), 2, LABEL_COLOR, PixelFont.CENTER)
	font.draw(self, "%.1f" % game.time_alive, Vector2(Config.SCREEN_W * 0.5, 22.0), 3, Color.WHITE, PixelFont.CENTER)

	draw_texture_rect_region(ICONS, Rect2(588.0, 12.0, 24.0, 24.0), Rect2(0, 0, 8, 8), Color(1.0, 0.45, 0.45))
	font.draw(self, "KILLS", Vector2(624.0, 4.0), 2, LABEL_COLOR)
	font.draw(self, str(game.kills), Vector2(624.0, 22.0), 3, Color.WHITE)

	draw_dash_meter()


func draw_crank_meter(level: int, pulse: float) -> void:
	font.draw(self, "CRANK", Vector2(24.0, 4.0), 2, LABEL_COLOR)
	var playing: bool = game.state == Config.State.PLAYING
	for i in Config.MAX_LEVEL:
		var box := Rect2(24.0 + float(i) * 24.0, 24.0, 20.0, 16.0)
		draw_rect(box.grow(2.0), Color.BLACK)
		draw_rect(box, Color(0.16, 0.15, 0.22))
		var seg := Color.from_hsv(float(i) / 14.0, 0.85, 1.0)
		if i < level:
			var glow := 1.0
			if i == level - 1:
				glow = 0.75 + 0.25 * pulse
			draw_rect(box, Color(seg.r * glow, seg.g * glow, seg.b * glow))
			draw_rect(Rect2(box.position, Vector2(box.size.x, 4.0)), Color(1.0, 1.0, 1.0, 0.3))
		elif i == level and level < Config.MAX_LEVEL and playing:
			var fill: float = box.size.x * clampf(game.level_timer / Config.SECONDS_PER_LEVEL, 0.0, 1.0)
			draw_rect(Rect2(box.position, Vector2(fill, box.size.y)), Color(seg.r * 0.5, seg.g * 0.5, seg.b * 0.5))


func draw_dash_meter() -> void:
	var player = game.player
	var is_ready: bool = player.dash_is_ready()
	var icon_color := Color(1.0, 0.9, 0.3) if is_ready else Color(0.5, 0.5, 0.6)
	draw_texture_rect_region(ICONS, Rect2(740.0, 12.0, 24.0, 24.0), Rect2(8, 0, 8, 8), icon_color)

	if is_ready:
		var blink := 1.0 if int(game.clock * 5.0) % 2 == 0 else 0.6
		font.draw(self, "DASH READY", Vector2(776.0, 4.0), 2, Color(1.0, 0.9, 0.3, blink))
	else:
		font.draw(self, "DASH", Vector2(776.0, 4.0), 2, LABEL_COLOR)

	var bar := Rect2(776.0, 24.0, 160.0, 14.0)
	draw_rect(bar.grow(2.0), Color.BLACK)
	draw_rect(bar, Color(0.16, 0.15, 0.22))
	var filled: float = 1.0 - player.dash_cooldown_left / player.dash_cooldown
	filled = clampf(filled, 0.0, 1.0)
	var bar_color := Color(1.0, 0.85, 0.2) if is_ready else Color(0.9, 0.5, 0.2)
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * filled, bar.size.y)), bar_color)
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * filled, 4.0)), Color(1.0, 1.0, 1.0, 0.3))
