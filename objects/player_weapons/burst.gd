extends PlayerWeapon


func get_fire_mode() -> int:
	return PlayerWeapon.FIRE_MODE_MANUAL


func can_fire() -> bool:
	return true


func fire(aim_dir: Vector2) -> void:
	var owner: Node2D = get_parent()
	aim_dir = aim_dir.normalized()
	
	var hit_area := BurstArea.new()
	hit_area.direction = aim_dir
	owner.add_sibling(hit_area)
	hit_area.global_position = (owner.global_position 
			+ aim_dir * hit_area.INITIAL_RADIUS)


class BurstArea extends Area2D:
	const INITIAL_RADIUS: float = 16 * 3
	
	var direction: Vector2
	
	var _shape: CircleShape2D
	var _circle_mesh: Circle2D
	var _dissipate_vel := 0.0
	var _did_damage := false
	var _time := 0.0
	
	
	func _ready() -> void:
		collision_layer = 0
		collision_mask = 2|4 # Actor & Projectile layers
		monitorable = false
		
		_shape = CircleShape2D.new()
		_shape.radius = INITIAL_RADIUS
		
		var col_shape := CollisionShape2D.new()
		col_shape.shape = _shape
		add_child(col_shape)
		
		_circle_mesh = Circle2D.new()
		_circle_mesh.modulate = Color.RED
		_circle_mesh.radius = _shape.radius
		add_child(_circle_mesh)
	
	
	func _physics_process(dt: float) -> void:
		if not _did_damage:
			for body in get_overlapping_bodies():
				if body.is_in_group("player"): continue
				
				if (body.is_in_group("projectiles")
						and not body.is_player_bullet):
					body.queue_free()
				elif body.has_method("take_damage"):
					body.take_damage(1, direction * 3.0)
			
			_did_damage = true
		
		var new_radius := _shape.radius - _dissipate_vel * dt
		_dissipate_vel += 1200.0 * dt
		if new_radius <= 1.0:
			queue_free()
		
		_shape.radius = new_radius
		_circle_mesh.radius = _shape.radius
		_circle_mesh.modulate = (
				Color.RED if fmod(_time, 10.0) >= 5.0
				else Color.YELLOW)
		
		global_position += 24.0 * direction * dt
		_time += dt * 60
