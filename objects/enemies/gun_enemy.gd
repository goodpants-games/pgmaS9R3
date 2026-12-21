extends CharacterBody2D

const SHOOT_COOLDOWN_LENGTH: float = 0.6
const Bullet := preload("res://objects/bullets/basic_bullet.tscn")

var _shoot_cooldown := SHOOT_COOLDOWN_LENGTH
var _ang_offset := 0.0

@export var bullets_per_shot: int = 10
@export var bullet_damage: int = 2

func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if not player: return
	
	# Move slowly but surely to player.
	var dir_to_player: Vector2 = player.global_position - global_position
	if dir_to_player: dir_to_player = dir_to_player.normalized()
	velocity = dir_to_player * 16.0
	
	# Fire ring of bullets every once in a while.
	if _shoot_cooldown <= 0.0:
		print("enemy shoot")
		_shoot_cooldown = SHOOT_COOLDOWN_LENGTH
		
		for i in range(0, bullets_per_shot):
			var ang := i * TAU / bullets_per_shot + _ang_offset
			_shoot_bullet(Vector2.RIGHT.rotated(ang) * 180.0)
		_ang_offset += deg_to_rad(15.0)
		
		#var aim_dir = player.global_position - global_position
		#if aim_dir: aim_dir = aim_dir.normalized()
		
		#var bullet = Bullet.instantiate()
		#bullet.look_at(aim_dir)
		#add_sibling(bullet)
		#bullet.collision_radius = 3.0
		#bullet.global_position = global_position
		#bullet.velocity = aim_dir * 400.0
	
	_shoot_cooldown -= delta
	
	move_and_slide()


func _shoot_bullet(vel: Vector2) -> void:
	var bullet = Bullet.instantiate()
	bullet.look_at(vel)
	add_sibling(bullet)
	bullet.damage = bullet_damage
	bullet.collision_radius = 3.0
	bullet.global_position = global_position
	bullet.velocity = vel

func on_projectile_contact(proj: Node2D) -> void:
	queue_free()
	proj.queue_free()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.queue_free()
