extends Node2D

const Config = preload("res://scripts/config.gd")
const ICONS := preload("res://assets/sprites/abilities.png")
const BLADE_ORBIT := 52.0

var game
var shields := 0
var spin := 0.0
var gun_timer := 0.0
var shots: Array = []
var ring_radius := 0.0
var ring_time := 0.0
var ring_pos := Vector2.ZERO


func reset() -> void:
	shields = 0
	spin = 0.0
	gun_timer = 0.0
	ring_time = 0.0
	shots.clear()


func _process(delta: float) -> void:
	ring_time = maxf(ring_time - delta, 0.0)
	queue_redraw()


func update(delta: float) -> void:
	spin += delta * 3.5
	for pos in blade_positions():
		hit_enemies(pos, 12.0)
	update_gun(delta)


func blade_positions() -> Array:
	var list: Array = []
	var count: int = game.abilities.level_of("blade")
	for i in count:
		list.append(game.player.position + Vector2.from_angle(spin + TAU * i / count) * BLADE_ORBIT)
	return list


func hit_enemies(pos: Vector2, reach: float) -> bool:
	for enemy in game.enemies.get_children():
		if not enemy.is_queued_for_deletion() and enemy.position.distance_to(pos) < reach + enemy.radius():
			game.smash_enemy(enemy)
			return true
	return false


func update_gun(delta: float) -> void:
	var level: int = game.abilities.level_of("gun")
	if level > 0:
		gun_timer -= delta
		if gun_timer <= 0.0:
			var target := closest_enemy()
			if target:
				gun_timer = 1.5 - 0.35 * level
				var aim: Vector2 = game.player.position.direction_to(target.position)
				shots.append({"pos": game.player.position, "vel": aim * 520.0})

	for i in range(shots.size() - 1, -1, -1):
		shots[i]["pos"] += shots[i]["vel"] * delta
		if hit_enemies(shots[i]["pos"], 5.0) or not Config.ROOM.has_point(shots[i]["pos"]):
			shots.remove_at(i)


func closest_enemy() -> Node2D:
	var best: Node2D = null
	var best_distance := INF
	for enemy in game.enemies.get_children():
		var distance: float = enemy.position.distance_to(game.player.position)
		if not enemy.is_queued_for_deletion() and distance < best_distance:
			best = enemy
			best_distance = distance
	return best


func shockwave() -> void:
	var level: int = game.abilities.level_of("shock")
	if level == 0:
		return
	ring_pos = game.player.position
	ring_radius = 55.0 + 25.0 * level
	ring_time = 0.25
	for enemy in game.enemies.get_children():
		if enemy.position.distance_to(ring_pos) < ring_radius + enemy.radius():
			game.smash_enemy(enemy)
	for bullet in game.bullets.get_children():
		if bullet.position.distance_to(ring_pos) < ring_radius:
			bullet.queue_free()


func _draw() -> void:
	if game == null or not game.player.visible:
		return
	if ring_time > 0.0:
		var grow := 1.0 - ring_time / 0.25
		draw_arc(ring_pos, ring_radius * grow, 0.0, TAU, 32, Color(1.0, 0.7, 0.2, ring_time * 4.0), 6.0)
	for pos in blade_positions():
		draw_texture_rect_region(ICONS, Rect2(Config.snap(pos - Vector2(18.0, 18.0)), Vector2(36.0, 36.0)), Rect2(48, 0, 12, 12))
	for shot in shots:
		draw_rect(Rect2(Config.snap(shot["pos"]) - Vector2(3.0, 3.0), Vector2(9.0, 9.0)), Color(0.85, 0.5, 1.0))
	for i in shields:
		draw_arc(game.player.position, 24.0 + i * 5.0, 0.0, TAU, 24, Color(0.3, 0.85, 1.0, 0.8), 3.0)
