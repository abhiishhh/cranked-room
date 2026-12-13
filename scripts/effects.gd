extends Node2D

const Config = preload("res://scripts/config.gd")
const PixelFont = preload("res://scripts/pixel_font.gd")

const HERO := preload("res://assets/sprites/hero.png")

var font := PixelFont.new()
var particles: Array = []
var ghosts: Array = []
var hit_texts: Array = []


func clear() -> void:
	particles.clear()
	ghosts.clear()
	hit_texts.clear()


func burst(pos: Vector2, count: int, color: Color, speed: float) -> void:
	for i in count:
		var angle := randf() * TAU
		var vel := Vector2(cos(angle), sin(angle)) * randf_range(0.2, 1.0) * speed
		var life := randf_range(0.3, 0.8)
		var size := 3.0 if randf() < 0.7 else 6.0
		particles.append({"pos": pos, "vel": vel, "life": life, "max_life": life, "color": color, "size": size})


func add_trail(pos: Vector2) -> void:
	ghosts.append({"pos": pos, "life": 0.25})
	burst(pos, 1, Color(0.6, 1.0, 1.0), 25.0)


func add_hit_text(pos: Vector2, text: String, color: Color) -> void:
	hit_texts.append({"pos": pos, "text": text, "life": 0.7, "color": color})


func _process(delta: float) -> void:
	for i in range(particles.size() - 1, -1, -1):
		var p: Dictionary = particles[i]
		p["life"] = float(p["life"]) - delta
		if float(p["life"]) <= 0.0:
			particles.remove_at(i)
			continue
		var vel: Vector2 = p["vel"]
		p["pos"] = (p["pos"] as Vector2) + vel * delta
		p["vel"] = vel.lerp(Vector2.ZERO, 1.0 - exp(-3.0 * delta))

	for i in range(ghosts.size() - 1, -1, -1):
		ghosts[i]["life"] = float(ghosts[i]["life"]) - delta
		if float(ghosts[i]["life"]) <= 0.0:
			ghosts.remove_at(i)

	for i in range(hit_texts.size() - 1, -1, -1):
		var t: Dictionary = hit_texts[i]
		t["life"] = float(t["life"]) - delta
		t["pos"] = (t["pos"] as Vector2) + Vector2(0.0, -45.0 * delta)
		if float(t["life"]) <= 0.0:
			hit_texts.remove_at(i)

	queue_redraw()


func _draw() -> void:
	for g in ghosts:
		var alpha := float(g["life"]) / 0.25 * 0.5
		var top_left := Config.snap((g["pos"] as Vector2) - Vector2(18.0, 18.0))
		draw_texture_rect_region(HERO, Rect2(top_left, Vector2(36.0, 36.0)), Rect2(0, 0, 12, 12), Color(0.4, 0.95, 1.0, alpha))

	for p in particles:
		var color: Color = p["color"]
		color.a = clampf(float(p["life"]) / float(p["max_life"]) * 1.5, 0.0, 1.0)
		var size: float = p["size"]
		draw_rect(Rect2(Config.snap(p["pos"]), Vector2(size, size)), color)

	for t in hit_texts:
		var color: Color = t["color"]
		color.a = clampf(float(t["life"]) / 0.4, 0.0, 1.0)
		font.draw(self, t["text"], t["pos"], 3, color, PixelFont.CENTER)
