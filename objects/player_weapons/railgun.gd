extends PlayerWeapon

const RAILGUN_RANGE := 2000.0
const DAMAGE := 5.0
const KNOCKBACK_FORCE := 6.0


func get_fire_mode() -> int:
	return PlayerWeapon.FIRE_MODE_MANUAL


func can_fire() -> bool:
	return true


func fire(aim_dir: Vector2) -> void:
	var owner: Node2D = get_parent()
	aim_dir = aim_dir.normalized()
	
	var shape := RectangleShape2D.new()
	shape.size = Vector2(RAILGUN_RANGE, 12.0)
	
	var shape_transform := (Transform2D.IDENTITY
			.translated(owner.global_position)
			.looking_at(owner.global_position + aim_dir * RAILGUN_RANGE / 2.0))
	
	var query_params := PhysicsShapeQueryParameters2D.new()
	query_params.collision_mask = 2 # Actors only.
	query_params.shape = shape
	query_params.transform = shape_transform
	
	var direct_space_state := get_world_2d().direct_space_state
	for contacts in direct_space_state.intersect_shape(query_params, 128):
		var enemy: Node2D = contacts.collider
		if enemy.is_in_group("player"): continue
		if enemy.has_method("take_damage"):
			enemy.take_damage(DAMAGE, aim_dir * KNOCKBACK_FORCE)
	
	var trail := RailgunTrail.new()
	owner.add_sibling(trail)
	trail.setup_trail(owner.global_position, aim_dir)


class RailgunTrail extends Node2D:
	const LIFETIME := 0.2
	const LINE_WIDTH := 18.0
	
	var _line: Line2D
	var _time := 0.0
	
	
	func _init() -> void:
		_line = Line2D.new()
		add_child(_line)
	
	
	func setup_trail(pos: Vector2, dir: Vector2) -> void:
		_line.modulate = Color.CYAN
		_line.width = LINE_WIDTH
		
		_line.clear_points()
		_line.add_point(Vector2.ZERO)
		_line.add_point(dir * RAILGUN_RANGE)
		
		global_position = pos
	
	
	func _physics_process(dt: float) -> void:
		_line.width = lerpf(LINE_WIDTH, 0.0, _time / LIFETIME)
		_time += dt
		if _time >= LIFETIME:
			queue_free()
