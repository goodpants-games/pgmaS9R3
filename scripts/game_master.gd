extends Node

signal new_wave

const BasicEnemy := preload("res://objects/enemies/basic_enemy.tscn")
const GunEnemy := preload("res://objects/enemies/gun_enemy.tscn")
const ShotgunEnemy := preload("res://objects/enemies/shotgun_enemy.tscn")
const EnemySpawn := preload("res://objects/enemies/enemy_spawn.tscn")

const SPAWN_COOLDOWN_LENGTH: float = 0.8

@export var enabled: bool = true
## The current wave number, starting from 1.
var wave_number: int = 1

# The spawn pool holds the queue of enemy types to spawn. This list is sifted
# through when spawning enemies using the [member _spawn_pool_idx] variable,
# and reshuffles the list when it reaches the end. This is done so that a
# predictable distribution of enemy types are guaranteed.
var _spawn_pool: Array[PackedScene]
var _spawn_pool_idx := 0


func _ready():
	if enabled:
		_spawn_pool = []
		for i in range(30):
			_spawn_pool.push_back(BasicEnemy)
		for i in range(20):
			_spawn_pool.push_back(GunEnemy)
		for i in range(5):
			_spawn_pool.push_back(ShotgunEnemy)
		_spawn_pool.shuffle()
		
		while true:
			print("new wave!")
			new_wave.emit(wave_number)
			await _wave_program()
			
			wave_number += 1


func _wave_program() -> void:
	var spawners: Array[Node2D] = []
	
	# Spawn two spawners.
	for i in range(2):
		var spawner: Node2D = EnemySpawn.instantiate()
		spawner.position = Vector2(
				randf_range(-28*16, 28*16),
				randf_range(-28*16, 28*16))
		add_child(spawner)
		spawners.push_back(spawner)
	
	# Continuously spawn enemies if there is at least one enemy spawn that still
	# exists.
	var spawn_cooldown := SPAWN_COOLDOWN_LENGTH
	while get_tree().get_first_node_in_group("enemy_spawn") != null:
		await get_tree().physics_frame
		spawn_cooldown -= get_physics_process_delta_time()
		if spawn_cooldown <= 0.0:
			spawn_cooldown += SPAWN_COOLDOWN_LENGTH
			_spawn_enemy(_spawn_pool[_spawn_pool_idx])
			
			_spawn_pool_idx += 1
			if _spawn_pool_idx >= _spawn_pool.size():
				_spawn_pool_idx = 0
				_spawn_pool.shuffle()
	
	print("wave ended")
	
	# End the wave program after a certain amonut of time passes.
	await get_tree().create_timer(10.0, false, true).timeout


func _spawn_enemy(clazz: PackedScene) -> void:
	const SPAWN_ATTEMPTS := 32
	
	var player := get_tree().get_first_node_in_group("player")
	if not player: return
	
	# Try a certain number of times to spawn the new enemy at some distance
	# away from the player without placing it inside a wall.
	for i in range(SPAWN_ATTEMPTS):
		var spawn_dist := randf_range(16 * 20, 16 * 30)
		var spawn_ang := randf() * TAU
		
		var spawn_offset := Vector2(
				cos(spawn_ang) * spawn_dist,
				sin(spawn_ang) * spawn_dist)
		
		var enemy: Node2D = clazz.instantiate()
		var spawn_pos: Vector2 = player.global_position + spawn_offset
		if _can_place_enemy(enemy, spawn_pos):
			add_sibling(enemy)
			enemy.global_position = spawn_pos 
			return
	
	push_error("could not spawn enemy after %s attempts!" % SPAWN_ATTEMPTS)


## Attempt to place a [CharacterBody2D] at the specified position. Returns true
## if successful; returns false if that area overlaps with collision geometry.
func _can_place_enemy(enemy: CharacterBody2D, spawn_pos: Vector2) -> bool:
	var body_transform := enemy.global_transform
	body_transform.origin = spawn_pos
	
	var body_rid := enemy.get_rid()
	var space_state := get_viewport().find_world_2d().direct_space_state
	
	# Check for an overlap for each shape.
	for shape_idx in range(PhysicsServer2D.body_get_shape_count(body_rid)):
		var shape_rid := PhysicsServer2D.body_get_shape(body_rid, shape_idx)
		var shape_transform := PhysicsServer2D.body_get_shape_transform(
				body_rid, shape_idx)
		
		var params := PhysicsShapeQueryParameters2D.new()
		params.shape_rid = shape_rid
		params.collision_mask = enemy.collision_mask
		params.margin = enemy.safe_margin
		params.transform = body_transform * shape_transform
		var contacts := space_state.intersect_shape(params, 1)
		
		if contacts.size() != 0:
			return false
	
	return true
