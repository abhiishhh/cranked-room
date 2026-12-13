extends Node2D

signal picked(id: String)

const Config = preload("res://scripts/config.gd")
const PixelFont = preload("res://scripts/pixel_font.gd")
const UiKit = preload("res://scripts/ui_kit.gd")
const Abilities = preload("res://scripts/abilities.gd")
const ICONS := preload("res://assets/sprites/abilities.png")

var game
var font := PixelFont.new()
var choices: Array = []
var selected := 1
var wait := 0.0


func open(new_choices: Array) -> void:
	choices = new_choices
	selected = mini(1, choices.size() - 1)
	wait = 0.5


func card_rect(i: int) -> Rect2:
	var left := Config.SCREEN_CENTER.x - (choices.size() * 290.0 - 20.0) * 0.5
	return Rect2(left + i * 290.0, 160.0, 270.0, 260.0)


func is_open() -> bool:
	return game != null and game.state == Config.State.PICKING


func _process(delta: float) -> void:
	wait = maxf(wait - delta, 0.0)
	if is_open() and Input.get_last_mouse_velocity() != Vector2.ZERO:
		for i in choices.size():
			if card_rect(i).has_point(get_global_mouse_position()):
				selected = i
	queue_redraw()


func _input(event: InputEvent) -> void:
	if not is_open() or wait > 0.0:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		for i in choices.size():
			if card_rect(i).has_point(get_global_mouse_position()):
				choose(i)
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1, KEY_2, KEY_3:
				choose(event.keycode - KEY_1)
			KEY_A, KEY_LEFT:
				selected = posmod(selected - 1, choices.size())
			KEY_D, KEY_RIGHT:
				selected = posmod(selected + 1, choices.size())
			KEY_SPACE, KEY_ENTER:
				get_viewport().set_input_as_handled()
				choose(selected)


func choose(i: int) -> void:
	if i < choices.size():
		picked.emit(Abilities.LIST[choices[i]]["id"])


func _draw() -> void:
	if not is_open():
		return
	draw_rect(Config.ROOM, Color(0.0, 0.0, 0.0, 0.7))
	var cx := Config.SCREEN_CENTER.x
	font.draw(self, "PICK AN ABILITY", Vector2(cx, 100.0), 5, Color(1.0, 0.9, 0.3), PixelFont.CENTER)

	for i in choices.size():
		var index: int = choices[i]
		var ability: Dictionary = Abilities.LIST[index]
		var card := card_rect(i)
		if i == selected:
			card.position.y -= 9.0
		var border := Color(1.0, 0.85, 0.3) if i == selected else Color(0.4, 0.35, 0.7)
		UiKit.panel(self, card, Color(0.07, 0.06, 0.14), border)
		var mid := card.position.x + card.size.x * 0.5
		var top := card.position.y
		draw_texture_rect_region(ICONS, Rect2(mid - 36.0, top + 24.0, 72.0, 72.0), Rect2(index * 12, 0, 12, 12))
		font.draw(self, ability["name"], Vector2(mid, top + 114.0), 2, Color.WHITE, PixelFont.CENTER)
		var lines: Array = ability["text"]
		for n in lines.size():
			font.draw(self, lines[n], Vector2(mid, top + 148.0 + n * 22.0), 2, Color(0.75, 0.75, 0.9), PixelFont.CENTER)
		var level: int = game.abilities.level_of(ability["id"])
		font.draw(self, "LEVEL %d/%d" % [level + 1, ability["max"]], Vector2(mid, top + 204.0), 2, border, PixelFont.CENTER)
		font.draw(self, "PRESS %d" % (i + 1), Vector2(mid, top + 232.0), 2, Color.WHITE, PixelFont.CENTER)
