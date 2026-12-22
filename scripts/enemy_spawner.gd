extends Node2D

const BasicEnemy := preload("res://objects/enemies/basic_enemy.tscn")

const SPAWN_COOLDOWN_LENGTH: float = 1

@export var enabled: bool = true
var _spawn_cooldown := SPAWN_COOLDOWN_LENGTH

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not enabled: return
	
	_spawn_cooldown -= delta
	if _spawn_cooldown <= 0.0:
		_spawn_cooldown = SPAWN_COOLDOWN_LENGTH
		var player := get_tree().get_first_node_in_group("player")
		if not player: return
		
		# Spawn the new enemy at some distance away from the player.
		var spawn_dist := randf_range(16 * 20, 16 * 30)
		var spawn_ang := randf() * TAU
		
		var spawn_offset := Vector2(
				cos(spawn_ang) * spawn_dist,
				sin(spawn_ang) * spawn_dist)
		
		var enemy: Node2D = BasicEnemy.instantiate()
		add_sibling(enemy)
		enemy.global_position = player.global_position + spawn_offset
