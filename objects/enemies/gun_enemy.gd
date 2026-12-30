extends Enemy

const SHOOT_COOLDOWN_LENGTH: float = 0.6
const BasicBullet := preload("res://objects/bullets/basic_bullet.tscn")

var _shoot_cooldown := SHOOT_COOLDOWN_LENGTH
var _ang_offset := 0.0
var _move_dir: Vector2
var _move_timer := 0.0

@export var bullets_per_shot: int = 7
@export var bullet_damage: int = 1


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if not player.alive: return
	
	# Movement.
	var dir_to_player: Vector2 = player.global_position - global_position
	if dir_to_player: dir_to_player = dir_to_player.normalized()
	var dist_to_player := dir_to_player.length()
	
	# Every second, change move direction randomly.
	_move_timer -= delta
	if _move_timer <= delta:
		_move_timer += 1.0
		
		while true:
			_move_dir = Vector2.RIGHT.rotated((PI/2.0) * randi_range(0, 3))
			
			# If far away enough from the player, make sure that the movement
			# moves towards the player instead of away.
			# 1. Allow any random direction if close enough to the player.
			if dist_to_player < 240.0:
				break
			# 2. (Given that the enemy is far enough away from the player),
			#    allow this direction only if it faces towards the player.
			if _move_dir.dot(dir_to_player) > 0.0:
				break
		
	move_velocity = _move_dir * 64.0
	
	# Fire ring of bullets every once in a while.
	if _shoot_cooldown <= 0.0:
		_shoot_cooldown = SHOOT_COOLDOWN_LENGTH
		
		for i in range(0, bullets_per_shot):
			var ang := i * TAU / bullets_per_shot + _ang_offset
			_shoot_bullet(Vector2.RIGHT.rotated(ang) * 140.0)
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
	
	super._physics_process(delta)


func _shoot_bullet(vel: Vector2) -> void:
	var bullet: Bullet = BasicBullet.instantiate()
	bullet.look_at(vel)
	add_sibling(bullet)
	bullet.damage = bullet_damage
	bullet.collision_radius = 3.0
	bullet.global_position = global_position
	bullet.velocity = vel
