extends Node2D

const Config = preload("res://scripts/config.gd")
const EnemyScene := preload("res://scenes/enemy.tscn")
const BulletScene := preload("res://scenes/bullet.tscn")

const Abilities = preload("res://scripts/abilities.gd")

const HIT_WORDS := ["BAM!", "POW!", "ZAP!", "WHAM!", "BONK!", "SMASH!"]

var state: int = Config.State.MENU

var level := 1
var level_timer := 0.0
var time_alive := 0.0
var kills := 0
var best_time := 0.0
var got_new_best := false
var dead_time := 0.0

var spawn_timer := 1.0
var shoot_timer := 1.0

var abilities := Abilities.new()

var shake := 0.0
var flash := 0.0
var banner_time := 0.0
var banner_text := ""

var clock := 0.0
var hue := 0.0
var pulse := 0.0

@onready var world: Node2D = $World
@onready var room: Node2D = $World/Room
@onready var enemies: Node2D = $World/Enemies
@onready var bullets: Node2D = $World/Bullets
@onready var player: Node2D = $World/Player
@onready var effects: Node2D = $World/Effects
@onready var hud: Node2D = $Hud
@onready var screens: Node2D = $Screens
@onready var overlay: Node2D = $Overlay
@onready var sound: Node = $Sound
@onready var powers: Node2D = $World/Powers
@onready var ability_menu: Node2D = $AbilityMenu


func _ready() -> void:
	randomize()
	room.game = self
	hud.game = self
	screens.game = self
	overlay.game = self
	powers.game = self
	ability_menu.game = self
	ability_menu.picked.connect(_on_ability_picked)
	player.dash_started.connect(_on_player_dash_started)
	player.dash_trail.connect(effects.add_trail)


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.keycode != KEY_SPACE and event.keycode != KEY_ENTER:
		return
	match state:
		Config.State.MENU:
			start_game()
		Config.State.DEAD:
			if dead_time > 0.5:
				start_game()
		Config.State.PLAYING:
			player.try_dash()


func _process(delta: float) -> void:
	clock += delta
	hue = fmod(clock * 0.02 * float(level), 1.0)
	pulse = 0.5 + 0.5 * sin(clock * (2.0 + float(level) * 1.2))

	shake = lerpf(shake, 0.0, 1.0 - exp(-8.0 * delta))
	flash = move_toward(flash, 0.0, delta * 3.0)
	banner_time = maxf(banner_time - delta, 0.0)
	if shake > 0.1:
		world.position = Config.snap(Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * shake)
	else:
		world.position = Vector2.ZERO

	if state == Config.State.PLAYING:
		update_game(delta)
	elif state == Config.State.DEAD:
		dead_time += delta



func start_game() -> void:
	state = Config.State.PLAYING
	clear_world()
	abilities.reset()
	powers.reset()
	set_frozen(false)
	level = 1
	level_timer = 0.0
	time_alive = 0.0
	kills = 0
	spawn_timer = 1.0
	shoot_timer = 1.0
	flash = 0.4
	banner_time = 1.2
	banner_text = "GO!"
	player.reset()
	player.set_active(true)
	sound.start_music()
	sound.play("start")


func clear_world() -> void:
	for node in enemies.get_children():
		enemies.remove_child(node)
		node.queue_free()
	for node in bullets.get_children():
		bullets.remove_child(node)
		node.queue_free()
	effects.clear()


func game_over() -> void:
	state = Config.State.DEAD
	dead_time = 0.0
	got_new_best = time_alive > best_time
	best_time = maxf(best_time, time_alive)
	shake = 40.0
	flash = 1.0
	effects.burst(player.position, 60, Color(0.4, 1.0, 1.0), 320.0)
	player.set_active(false)
	sound.stop_music()
	sound.play("die")


func level_up() -> void:
	level += 1
	level_timer = 0.0
	shake = 14.0 + level * 2.0
	flash = 0.6
	banner_time = 1.6
	banner_text = "CRANKED TO 11!!!" if level == Config.MAX_LEVEL else "CRANK " + str(level)
	sound.set_music_pitch(1.0 + float(level - 1) * 0.07)
	sound.play("level_up", 1.0 + float(level) * 0.03)
	effects.burst(Config.SCREEN_CENTER, 40 + level * 6, Color.from_hsv(randf(), 0.8, 1.0), 380.0)
	for enemy in enemies.get_children():
		enemy.speed = enemy_base_speed()



func update_game(delta: float) -> void:
	time_alive += delta
	if level < Config.MAX_LEVEL:
		level_timer += delta
		if level_timer >= Config.SECONDS_PER_LEVEL:
			level_up()
			open_ability_menu()
			return

	spawn_timer -= delta
	if spawn_timer <= 0.0:
		spawn_timer = lerpf(1.5, 0.3, float(level - 1) / 10.0)
		spawn_enemy()

	powers.update(delta)
	check_enemy_hits()
	if state != Config.State.PLAYING:
		return

	update_shooting(delta)
	check_bullet_hits()


func enemy_base_speed() -> float:
	return (55.0 + float(level) * 16.0) * abilities.slow_factor()


func random_edge_point() -> Vector2:
	var room_rect := Config.ROOM
	match randi() % 4:
		0:
			return Vector2(randf_range(room_rect.position.x, room_rect.end.x), room_rect.position.y)
		1:
			return Vector2(randf_range(room_rect.position.x, room_rect.end.x), room_rect.end.y)
		2:
			return Vector2(room_rect.position.x, randf_range(room_rect.position.y, room_rect.end.y))
	return Vector2(room_rect.end.x, randf_range(room_rect.position.y, room_rect.end.y))


func pick_enemy_kind() -> int:
	var roll := randf()
	if level >= 6 and roll < 0.2:
		return 2
	if level >= 3 and roll < 0.5:
		return 1
	return 0


func spawn_enemy() -> void:
	if enemies.get_child_count() >= Config.MAX_ENEMIES:
		return
	var pos := random_edge_point()
	for i in 6:
		if pos.distance_to(player.position) > 180.0:
			break
		pos = random_edge_point()

	var enemy = EnemyScene.instantiate()
	enemy.position = pos
	enemies.add_child(enemy)
	enemy.setup(pick_enemy_kind(), player, enemy_base_speed())
	effects.burst(pos, 5, Color(1.0, 0.3, 0.3), 60.0)


func check_enemy_hits() -> void:
	for enemy in enemies.get_children():
		if enemy.is_queued_for_deletion():
			continue
		var reach: float = Config.PLAYER_RADIUS + enemy.radius()
		if enemy.position.distance_to(player.position) >= reach:
			continue
		if player.is_dashing():
			smash_enemy(enemy)
		elif take_hit():
			return


func take_hit() -> bool:
	if player.safe_time > 0.0:
		return false
	if powers.shields > 0:
		powers.shields -= 1
		player.safe_time = 1.5
		shake = 16.0
		effects.burst(player.position, 30, Color(0.3, 0.8, 1.0), 260.0)
		return false
	game_over()
	return true


func smash_enemy(enemy: Node2D) -> void:
	if enemy.is_queued_for_deletion():
		return
	var color: Color = Config.ENEMY_COLORS[enemy.kind]
	effects.burst(enemy.position, 18, color, 220.0)
	effects.add_hit_text(enemy.position, HIT_WORDS[randi() % HIT_WORDS.size()], color)
	enemy.queue_free()
	kills += 1
	shake = maxf(shake, 5.0)
	sound.play("kill", randf_range(0.8, 1.4), -4.0)


func update_shooting(delta: float) -> void:
	if level < 4:
		return
	shoot_timer -= delta
	if shoot_timer > 0.0:
		return
	shoot_timer = lerpf(2.0, 0.25, float(level - 4) / 7.0)
	var shots := 1 + int((level - 4) / 3.0)
	for i in shots:
		fire_bullet()


func fire_bullet() -> void:
	var bullet = BulletScene.instantiate()
	bullet.position = random_edge_point()
	var aim: Vector2 = bullet.position.direction_to(player.position).rotated(randf_range(-0.15, 0.15))
	bullet.velocity = aim * (120.0 + float(level) * 14.0) * abilities.slow_factor()
	bullets.add_child(bullet)


func check_bullet_hits() -> void:
	for bullet in bullets.get_children():
		if bullet.is_queued_for_deletion():
			continue
		if bullet.position.distance_to(player.position) >= Config.PLAYER_RADIUS + Config.BULLET_RADIUS:
			continue
		if player.is_dashing():
			effects.burst(bullet.position, 6, Color(1.0, 0.9, 0.2), 120.0)
			bullet.queue_free()
		elif take_hit():
			bullet.queue_free()
			return


func _on_player_dash_started() -> void:
	shake = maxf(shake, 4.0)
	sound.play("dash", randf_range(0.9, 1.1))
	powers.shockwave()


func set_frozen(frozen: bool) -> void:
	var mode := Node.PROCESS_MODE_DISABLED if frozen else Node.PROCESS_MODE_INHERIT
	for node in [player, enemies, bullets, powers]:
		node.process_mode = mode


func open_ability_menu() -> void:
	var choices := abilities.roll_choices()
	if choices.is_empty():
		return
	state = Config.State.PICKING
	set_frozen(true)
	ability_menu.open(choices)


func _on_ability_picked(id: String) -> void:
	var old_slow := abilities.slow_factor()
	abilities.add(id)
	match id:
		"boots":
			player.move_speed += Config.PLAYER_SPEED * 0.15
		"quick":
			player.dash_cooldown *= 0.75
		"long":
			player.dash_time += Config.DASH_TIME * 0.3
		"shield":
			powers.shields += 1
		"slow":
			for enemy in enemies.get_children():
				enemy.speed = enemy_base_speed()
			for bullet in bullets.get_children():
				bullet.velocity *= abilities.slow_factor() / old_slow
	state = Config.State.PLAYING
	set_frozen(false)
	player.safe_time = 1.0
	banner_time = 1.0
	sound.play("start")
