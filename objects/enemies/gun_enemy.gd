extends CharacterBody2D

const SHOOT_COOLDOWN_LENGTH: float = 0.3
const Bullet := preload("res://objects/bullets/basic_bullet.tscn")

var _shoot_cooldown := SHOOT_COOLDOWN_LENGTH


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if not player: return
	
	if _shoot_cooldown <= 0.0:
		print("enemy shoot")
		_shoot_cooldown = SHOOT_COOLDOWN_LENGTH
		
		var aim_dir = player.global_position - global_position
		if aim_dir: aim_dir = aim_dir.normalized()
		
		var bullet = Bullet.instantiate()
		bullet.look_at(aim_dir)
		add_sibling(bullet)
		bullet.collision_radius = 3.0
		bullet.global_position = global_position
		bullet.velocity = aim_dir * 400.0
	
	_shoot_cooldown -= delta


func on_projectile_contact(proj: Node2D) -> void:
	queue_free()
	proj.queue_free()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.queue_free()
