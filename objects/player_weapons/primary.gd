extends PlayerWeapon

const PlayerBullet := preload("res://objects/bullets/player_bullet.tscn")
# Not to be confused with Fuzzle.
const MuzzleFlash := preload("res://objects/particles/muzzle_flash.tscn")

@export var fire_cooldown_length: float = 0.15
@export var bullet_speed: float = 600.0

var _fire_cooldown := 0.0


func _physics_process(delta: float) -> void:
	_fire_cooldown = move_toward(_fire_cooldown, 0.0, delta)


func get_fire_mode() -> int:
	return PlayerWeapon.FIRE_MODE_AUTOMATIC


func can_fire() -> bool:
	return true


func fire(aim_dir: Vector2) -> void:
	var holder: Node2D = get_parent()
	if _fire_cooldown <= 0.0 and Input.is_action_pressed("fire"):
		var fire_dir := aim_dir.normalized()
		
		# Create the muzzle flash.
		var flash: Node2D = MuzzleFlash.instantiate()
		add_sibling(flash)
		flash.position = fire_dir * 10.0
		flash.rotation = randf() * TAU
		
		# Spawn the bullet.
		var bullet = PlayerBullet.instantiate()
		holder.add_sibling(bullet)
		bullet.look_at(aim_dir)
		bullet.global_position = holder.global_position
		bullet.velocity = aim_dir.normalized() * bullet_speed
		bullet.life = 0.25
		_fire_cooldown = fire_cooldown_length
