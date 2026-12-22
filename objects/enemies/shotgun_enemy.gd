extends Enemy

const SHOOT_COOLDOWN_LENGTH: float = 1.5
const Bullet := preload("res://objects/bullets/basic_bullet.tscn")

var _shoot_cooldown := SHOOT_COOLDOWN_LENGTH
var _ang_offset := 0.0

@export var bullets_per_shot: int = 5
@export var bullet_damage: int = 1

func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if not player.alive: return
	
	# Move slowly but surely to player.
	var dir_to_player: Vector2 = player.global_position - global_position
	if dir_to_player: dir_to_player = dir_to_player.normalized()
	move_velocity = dir_to_player * 16.0
	
	# Fire spread of bullets at player
	if _shoot_cooldown <= 0.0:
		_shoot_cooldown = SHOOT_COOLDOWN_LENGTH
		
		for i in range(-bullets_per_shot/2, bullets_per_shot/2 + 1):
			var ang: float = i * (PI/3) / bullets_per_shot
			_shoot_bullet(dir_to_player.rotated(ang) * 300)
	
	_shoot_cooldown -= delta
	
	super._physics_process(delta)


func _shoot_bullet(vel: Vector2) -> void:
	var bullet = Bullet.instantiate()
	bullet.look_at(vel)
	add_sibling(bullet)
	bullet.life = 1.5
	bullet.damage = bullet_damage
	bullet.collision_radius = 3.0
	bullet.global_position = global_position
	bullet.velocity = vel
	
	# i mean... it works? this was the easiest way i could find to do this
	create_tween().tween_property(bullet, "velocity", Vector2.ZERO, bullet.life)
