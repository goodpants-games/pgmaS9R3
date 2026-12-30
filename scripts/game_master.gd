extends Node

signal new_wave

const EnemySpawn := preload("res://objects/enemies/enemy_spawn.tscn")
const SPAWN_COOLDOWN_LENGTH: float = 0.8

# frequency: int
# frequency_variance: int
# 	These properties determine how frequently an enemy type should spawn;
# 	that is, once an enemy of this type spawns, it should wait at least
#	`frequency + randf_range(-1, 1) * 2*frequency_variance` spawns before
#   spawning this one. (Its name is misleading then, in that it actually
#   represents the *inverse* of frequency, but whatever.)
# max_count: int
#	The maximum number of this enemy type allowed on the field.
#
# Also, the index that these entries appear in this list control their spawning
# priority. For example, if there are two spawners that want to spawn, the GM
# will activate the spawner with the lower index, and the other spawner will
# need to wait another turn before being activated.
const ENEMY_SPAWN_DB: Array[Dictionary] = [
	{
		type = "shotgun_enemy",
		frequency = 25,
		frequency_variance = 4,
		max_count = 3,
	},
	{
		type = "gun_enemy",
		frequency = 13,
		frequency_variance = 3,
		max_count = 4,
	},
	{
		type = "basic_enemy",
		frequency = 1,
		frequency_variance = 0,
		max_count = 9999,
	},
]

@export var enabled: bool = true
## The current wave number, starting from 1.
var wave_number: int = 1

var _spawners: Array[Dictionary] = []

func _ready():
	if enabled:
		for spawn_data in ENEMY_SPAWN_DB:
			var spawner := {
				prefab = load("res://objects/enemies/" + spawn_data.type 
					+ ".tscn"),
				data = spawn_data,
				spawn_wait_timer = 0,
				count = 0,
			}
			_reset_spawner_wait_timer(spawner)
			_spawners.push_back(spawner)
		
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
			_spawn_tick()
	
	print("wave ended")
	
	# End the wave program after a certain amonut of time passes.
	await get_tree().create_timer(10.0, false, true).timeout


func _reset_spawner_wait_timer(spawner: Dictionary) -> void:
	var data: Dictionary = spawner.data
	spawner.spawn_wait_timer = (data.frequency
			+ randi_range(0, data.frequency_variance * 2)
			- data.frequency_variance)


func _spawn_tick() -> void:
	# Tick all spawner wait counters.
	for spawner in _spawners:
		if spawner.count < spawner.data.max_count:
			spawner.spawn_wait_timer = spawner.spawn_wait_timer - 1
	
	# Activate the eager spawner with the lowest index.
	for spawner in _spawners:
		if spawner.spawn_wait_timer <= 0:
			_reset_spawner_wait_timer(spawner)
			
			var enemy: Enemy = spawner.prefab.instantiate()
			if not _place_enemy(enemy):
				enemy.free()
			else:
				spawner.count += 1
				
				var on_death := func ():
					spawner.count -= 1
				enemy.died.connect(on_death, CONNECT_ONE_SHOT)
			
			break


func _place_enemy(enemy: Enemy) -> bool:
	const SPAWN_ATTEMPTS := 32
	
	var player := get_tree().get_first_node_in_group("player")
	if not player: return false
	
	# Try a certain number of times to spawn the new enemy at some distance
	# away from the player without placing it inside a wall.
	for i in range(SPAWN_ATTEMPTS):
		var spawn_dist := randf_range(16 * 20, 16 * 30)
		var spawn_ang := randf() * TAU
		
		var spawn_offset := Vector2(
				cos(spawn_ang) * spawn_dist,
				sin(spawn_ang) * spawn_dist)
		
		var spawn_pos: Vector2 = player.global_position + spawn_offset
		if _can_place_enemy(enemy, spawn_pos):
			add_sibling(enemy)
			enemy.global_position = spawn_pos 
			return true
	
	push_error("could not spawn enemy after %s attempts!" % SPAWN_ATTEMPTS)
	return false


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
