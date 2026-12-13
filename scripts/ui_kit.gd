extends RefCounted


static func panel(canvas: CanvasItem, r: Rect2, fill: Color, border: Color) -> void:
	canvas.draw_rect(Rect2(r.position + Vector2(6.0, 6.0), r.size), Color(0.0, 0.0, 0.0, 0.5))
	canvas.draw_rect(r, Color(0.03, 0.02, 0.07))
	canvas.draw_rect(r.grow(-3.0), border)
	canvas.draw_rect(r.grow(-6.0), fill)
	canvas.draw_rect(Rect2(r.position + Vector2(6.0, 6.0), Vector2(r.size.x - 12.0, 3.0)), Color(1.0, 1.0, 1.0, 0.10))


static func keycap(canvas: CanvasItem, font, r: Rect2, label: String, pressed: bool) -> void:
	var push := Vector2(0.0, 3.0) if pressed else Vector2.ZERO
	canvas.draw_rect(Rect2(r.position + Vector2(0.0, 6.0), r.size), Color(0.05, 0.05, 0.1))
	var face := Rect2(r.position + push, r.size)
	canvas.draw_rect(face, Color(0.15, 0.15, 0.22))
	canvas.draw_rect(face.grow(-3.0), Color(1.0, 0.85, 0.3) if pressed else Color(0.9, 0.9, 0.98))
	var text_y := face.position.y + (face.size.y - 14.0) * 0.5
	font.draw(canvas, label, Vector2(face.position.x + face.size.x * 0.5, text_y), 2, Color(0.1, 0.1, 0.18), 1, false)
