extends Enemy

const SHOOT_COOLDOWN_LENGTH: float = 2.0
const HURT_SHOOT_COOLDOWN_LENGTH: float = 2.0
const COMFORTABLE_DISTANCE_TO_PLAYER: float = 70.0
const TRIGGERING_DISTANCE_TO_PLAYER: float = 120.0
const MOVE_SPEED: float = 80.0
const ShotgunBullet := preload("res://objects/bullets/shotgun_bullet.tscn")

var _shoot_cooldown := SHOOT_COOLDOWN_LENGTH
var _hurt_shoot := false
var _hurt_shoot_cooldown := 0.0

@export var bullets_per_shot: int = 12
@export var bullet_damage: int = 1

func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if not player.alive: return
	
	# Move slowly but surely to player.
	var player_dvec: Vector2 = player.global_position - global_position
	var dir_to_player := player_dvec
	
	if player_dvec:
		dir_to_player = player_dvec.normalized()
		var dist_to_player := player_dvec.length()
		
		if dist_to_player <= TRIGGERING_DISTANCE_TO_PLAYER:
			_shoot_cooldown -= delta
		else:
			_shoot_cooldown = SHOOT_COOLDOWN_LENGTH
		
		if dist_to_player >= COMFORTABLE_DISTANCE_TO_PLAYER:
			move_velocity = player_dvec.normalized() * MOVE_SPEED
		else:
			move_velocity = Vector2.ZERO
	
	# Handle signal to shoot when damaged.
	var force_shoot := false
	_hurt_shoot_cooldown -= delta
	if _hurt_shoot and _hurt_shoot_cooldown <= 0.0:
		_hurt_shoot = false
		_hurt_shoot_cooldown = HURT_SHOOT_COOLDOWN_LENGTH
		force_shoot = true
	
	# Fire spread of bullets at player
	if _shoot_cooldown <= 0.0 or force_shoot:
		_shoot_cooldown = SHOOT_COOLDOWN_LENGTH
		
		for i in range(0, bullets_per_shot):
			var ang := randfn(0.0, deg_to_rad(15.0))
			var spd := randf_range(450.0, 600.0)
			_shoot_bullet(dir_to_player.rotated(ang) * spd)
	
	super._physics_process(delta)


func take_damage(dmg: int, hit_dir: Vector2) -> int:
	_hurt_shoot = true
	return super.take_damage(dmg, hit_dir)


func _shoot_bullet(vel: Vector2) -> void:
	var bullet = ShotgunBullet.instantiate()
	bullet.look_at(vel)
	add_sibling(bullet)
	bullet.life = 1.5
	bullet.damage = bullet_damage
	bullet.collision_radius = 3.0
	bullet.global_position = global_position
	bullet.velocity = vel
	bullet.damping = 0.90
