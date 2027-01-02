extends Enemy

const SpawnBullet := preload("res://objects/bullets/spawn_bullet.tscn")
const BULLET_SPEED: float = 80.0
const BULLET_ANGULAR_SPEED: float = 50.0

var _ang_offset := 0.0


func take_damage(dmg: float, hit_dir: Vector2) -> int:
	var fire_timer := $FireTimer
	if dmg > 0.0 and fire_timer.is_stopped():
		fire_timer.start()
		_on_fire_timer_timeout.call_deferred()
	
	var ret := super.take_damage(dmg, hit_dir)
	return ret


func _on_fire_timer_timeout() -> void:
	const RESOLUTION := 10
	for i in range(0, RESOLUTION):
		var ang := float(i) / RESOLUTION * TAU + _ang_offset
		_spawn_bullet(ang)
	_ang_offset += deg_to_rad(60)


func _spawn_bullet(ang: float) -> void:
	var bullet: Bullet = SpawnBullet.instantiate()
	add_sibling(bullet)
	bullet.global_position = global_position
	bullet.life = 2.0
	bullet.origin = global_position
	bullet.delta_radius = BULLET_SPEED
	bullet.delta_arc_length = BULLET_ANGULAR_SPEED
	bullet.angle = ang
