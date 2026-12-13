extends RefCounted

const SHEET := preload("res://assets/fonts/pixel_font.png")
const CHARS := " ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.:!?/-+',>=%"
const GLYPH_W := 5
const GLYPH_H := 7

const LEFT := 0
const CENTER := 1
const RIGHT := 2


func width(text: String, scale: int) -> float:
	return float(text.length() * (GLYPH_W + 1) * scale - scale)


func draw(canvas: CanvasItem, text: String, pos: Vector2, scale: int, color: Color, align: int = LEFT, shadow: bool = true) -> void:
	text = text.to_upper()
	var x := pos.x
	if align == CENTER:
		x -= width(text, scale) * 0.5
	elif align == RIGHT:
		x -= width(text, scale)
	if shadow:
		_draw_run(canvas, text, Vector2(x + scale, pos.y + scale), scale, Color(0.0, 0.0, 0.0, color.a * 0.8))
	_draw_run(canvas, text, Vector2(x, pos.y), scale, color)


func draw_wave(canvas: CanvasItem, text: String, pos: Vector2, scale: int, amplitude: float, speed: float, time: float) -> void:
	text = text.to_upper()
	var x := pos.x - width(text, scale) * 0.5
	for i in text.length():
		var bob := roundf(sin(time * speed + float(i) * 0.7) * amplitude / 3.0) * 3.0
		var color := Color.from_hsv(fmod(time * 0.4 + float(i) * 0.08, 1.0), 0.65, 1.0)
		_draw_glyph(canvas, text[i], Vector2(x + scale, pos.y + bob + scale), scale, Color(0.0, 0.0, 0.0, 0.8))
		_draw_glyph(canvas, text[i], Vector2(x, pos.y + bob), scale, color)
		x += float((GLYPH_W + 1) * scale)


func _draw_run(canvas: CanvasItem, text: String, pos: Vector2, scale: int, color: Color) -> void:
	var x := pos.x
	for i in text.length():
		_draw_glyph(canvas, text[i], Vector2(x, pos.y), scale, color)
		x += float((GLYPH_W + 1) * scale)


func _draw_glyph(canvas: CanvasItem, ch: String, pos: Vector2, scale: int, color: Color) -> void:
	var index := CHARS.find(ch)
	if index < 0:
		return
	var src := Rect2(index * GLYPH_W, 0, GLYPH_W, GLYPH_H)
	var dst := Rect2(pos, Vector2(GLYPH_W * scale, GLYPH_H * scale))
	canvas.draw_texture_rect_region(SHEET, dst, src, color)
