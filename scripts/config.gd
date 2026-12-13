extends RefCounted

enum State { MENU, PLAYING, PICKING, DEAD }

const SCREEN_W := 960.0
const SCREEN_H := 540.0
const SCREEN_CENTER := Vector2(480.0, 270.0)
const PIXEL := 3.0

const ROOM := Rect2(48.0, 72.0, 864.0, 432.0)

const MAX_LEVEL := 11
const SECONDS_PER_LEVEL := 10.0
const MAX_ENEMIES := 60

const PLAYER_SPEED := 250.0
const PLAYER_RADIUS := 10.0
const DASH_SPEED := 720.0
const DASH_TIME := 0.16
const DASH_COOLDOWN := 0.7

const ENEMY_RADIUS := [11.0, 9.0, 15.0]
const ENEMY_SPEED := [1.0, 1.5, 0.65]
const ENEMY_SCALE := [3.0, 3.0, 4.0]
const ENEMY_COLORS := [Color(1.0, 0.45, 0.35), Color(0.8, 0.4, 1.0), Color(0.4, 1.0, 0.5)]

const BULLET_RADIUS := 6.0


static func snap(v: Vector2) -> Vector2:
	return (v / PIXEL).round() * PIXEL
