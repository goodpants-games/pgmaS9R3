extends Node2D

const BasicEnemy := preload("res://objects/enemies/basic_enemy.tscn")

const SPAWN_COOLDOWN_LENGTH: float = 0.5

@export var enabled: bool = true
var _spawn_cooldown := SPAWN_COOLDOWN_LENGTH


func _physics_process(delta: float) -> void:
	if not enabled: return
	
	# Exit function if all enemy spawns were destroyed.
	var enemy_spawn: Node2D = get_tree().get_first_node_in_group("enemy_spawn")
	if enemy_spawn == null:
		return
	
	_spawn_cooldown -= delta
	if _spawn_cooldown <= 0.0:
		_spawn_cooldown = SPAWN_COOLDOWN_LENGTH
		_spawn_enemy()


func _spawn_enemy() -> void:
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
		
		var enemy: Node2D = BasicEnemy.instantiate()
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
	var space_state := get_world_2d().direct_space_state
	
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
