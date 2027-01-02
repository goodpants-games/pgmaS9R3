extends Node

signal new_wave

const EnemySpawn := preload("res://objects/enemies/enemy_spawn.tscn")
const SPAWN_COOLDOWN_LENGTH: float = 0.8
## The rectangular width of the playfield, minus an appropriate margin,
## multiplied by 2.
const PLAYFIELD_EXTENTS_X: int = 28 * 16
## The rectangular height of the playfield, minus an appropriate margin,
## multiplied by 2.
const PLAYFIELD_EXTENTS_Y: int = 28 * 16

# type: string
# 	This stores the name of the .tscn file (excluding the file extension) used
# 	for instantiating the enemy.
# frequency: int
# frequency_variance: int
# 	These properties determine how frequently an enemy type should spawn;
# 	that is, once an enemy of this type spawns, it should wait at least
#	`frequency + randf_range(-1, 1) * 2*frequency_variance` spawns before
#   spawning this one. (Its name is misleading then, in that it actually
#   represents the *inverse* of frequency, but whatever.)
# max_count: int
#	The maximum number of this enemy type allowed on the field.
# ?can_spawn_anywhere: bool
# 	If false or omitted, the enemy will be limited to spawning a certain
# 	distance away from the player (though still outside of the screen). If true,
# 	the enemy can spawn anywhere on the playfield.
#
# Also, the index that these entries appear in this list control their spawning
# priority. For example, if there are two spawners that want to spawn, the GM
# will activate the spawner with the lower index, and the other spawner will
# need to wait another turn before being activated.
const ENEMY_SPAWN_DB: Array[Dictionary] = [
	{
		type = "sniper_enemy",
		frequency = 30,
		frequency_variance = 10,
		max_count = 2,
		can_spawn_anywhere = true,
	},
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
	var player: Node2D = get_tree().get_first_node_in_group("player")
	
	# Spawn two spawners.
	for i in range(2):
		var spawner: Node2D = EnemySpawn.instantiate()
		
		# Determine new (random) position for this spawner.
		while true:
			var pos := Vector2(
					randf_range(-PLAYFIELD_EXTENTS_X, PLAYFIELD_EXTENTS_X),
					randf_range(-PLAYFIELD_EXTENTS_Y, PLAYFIELD_EXTENTS_Y))
			
			# Make sure spawner doesn't spawn too close to the player or another
			# spawner.
			if player and player.global_position.distance_to(pos) < 16 * 20:
				continue
			
			var i_hate_languages_that_dont_have_goto := false
			for other in spawners:
				if (other.global_position.distance_to(pos) < 16 * 40):
					i_hate_languages_that_dont_have_goto = true
					break
			if i_hate_languages_that_dont_have_goto: continue
			
			spawner.position = get_parent().to_local(pos)
			break
		
		add_child(spawner)
		spawners.push_back(spawner)
	
	# Continuously spawn enemies if there is at least one enemy spawn that still
	# exists.
	var spawn_cooldown := SPAWN_COOLDOWN_LENGTH
	while get_tree().get_first_node_in_group("enemy_spawn") != null:
		spawn_cooldown -= await CoroUtil.wait(self, 0, true)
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
			
			var can_spawn_anywhere: bool = \
					spawner.data.get("can_spawn_anywhere", false)
			var enemy: Enemy = spawner.prefab.instantiate()
			if not _place_enemy(enemy, not can_spawn_anywhere):
				enemy.free()
			else:
				spawner.count += 1
				
				var on_death := func ():
					spawner.count -= 1
				enemy.died.connect(on_death, CONNECT_ONE_SHOT)
			
			break


func _place_enemy(enemy: Enemy, spawn_near_player: bool) -> bool:
	const SPAWN_ATTEMPTS := 32
	
	var player := get_tree().get_first_node_in_group("player")
	if not player: return false
	
	# Try a certain number of times to spawn the new enemy at some position
	# without placing it inside a wall.
	for i in range(SPAWN_ATTEMPTS):
		var spawn_pos: Vector2
		
		if spawn_near_player:
			# Try to spawn the enemy somewhat near the edge of the screne.
			var spawn_dist := randf_range(16 * 15, 16 * 25)
			var spawn_ang := randf() * TAU
			
			var spawn_offset := Vector2(
					cos(spawn_ang) * spawn_dist,
					sin(spawn_ang) * spawn_dist)
			
			spawn_pos = player.global_position + spawn_offset
		
		else:
			print("off-screen spawn")
			# Spawn the enemy anywhere off-screen, as long as it's not
			# on-screen.
			while true:
				spawn_pos = Vector2(
					randf_range(-PLAYFIELD_EXTENTS_X, PLAYFIELD_EXTENTS_X),
					randf_range(-PLAYFIELD_EXTENTS_Y, PLAYFIELD_EXTENTS_Y))
				if spawn_pos.distance_to(player.global_position) > 16*20:
					break
		
		if _can_place_enemy(enemy, spawn_pos):
			enemy.position = get_parent().to_local(spawn_pos)
			add_sibling(enemy)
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

# Side tangent food for thought: how would you fetch a random position within
# some arbitrary shape? The shape of the spawn area for an enemy is a square
# (representing the playfield) with a circle (centered on the player) cut out of
# it.
#
# Well, you need a way to represent any coordinate within the shape with some
# tuple of values, with the range of each component in the tuple being
# contiguous. Let's say the coordinate tuple within any shape is (X, Y),
# where X ∈ [0, 1] and Y ∈ [0, 1].
#
# We will first evaluate how to map a Y coordinate in shape-space to world
# space, which will be represented as the function y'(n), where n is a Y
# coordinate in shape space. Let us consider an axis-aligned rectangle of a size
# small enough to contain the shape within it; let y0 be the top of this
# rectangle and y1 be the bottom. y'(n) will be defined as thus:
#
# 	y'(n) = y0 + y(y1 - y0).
#
# Now we will evaluate how to map a shape-space coordinate c to world space. We
# first analyze the areas of intersection between the shape and a horizontal
# line at y'(c.y). This should be a series of one or more horizontal lines. Let
# LINES(y) be the sequence of lines as described, ordered leftmost to rightmost.
# LX0(l) evaluates the X position of the leftmost point on line l.
#
#              { LX0(LINES(y)[i]) + x				if x < |LINES(y)[i]|
# 	m(x,y,i) = { m(x - LX0(LINES(y)[i+1]),y,i+1)	if x >= |LINES(y)[i]|
#
# 	w(c) = ( m(c.x * sum(i=1, |LINES(c.y)|, |LINES(c.y)[i]|), c.y, 1), y'(c.y) )
#
# w(c) is the function which evaluates the world space coordinate pair of a
# shape-space coordinate pair.
