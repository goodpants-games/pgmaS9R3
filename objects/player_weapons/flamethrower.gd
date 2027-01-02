extends PlayerWeapon

const COOLDOWN_LENGTH := 0.05

var _cooldown: float = 0.0


func _physics_process(delta: float) -> void:
	_cooldown = move_toward(_cooldown, 0.0, delta)


func get_fire_mode() -> int:
	return PlayerWeapon.FIRE_MODE_AUTOMATIC


func can_fire() -> bool:
	return true


func fire(aim_dir: Vector2) -> void:
	var owner: Node2D = get_parent()
	
	if _cooldown <= 0.0:
		_cooldown = COOLDOWN_LENGTH
		aim_dir = aim_dir.normalized()
		
		var flame := Flame.new()
		owner.add_sibling(flame)
		flame.global_position = owner.global_position
		flame.spew_towards(aim_dir.rotated(randf_range(-1.0, 1.0)
				* deg_to_rad(15)))


class Flame extends Area2D:
	var velocity: Vector2
	
	var _life: float
	
	func _ready() -> void:
		collision_layer = 0
		collision_mask = 2 # Actor layer
		monitorable = false
		
		var shape := CircleShape2D.new()
		shape.radius = 10.0
		
		var col_shape := CollisionShape2D.new()
		col_shape.shape = shape
		add_child(col_shape)
		
		var mesh := QuadMesh.new()
		mesh.size = Vector2(12.0, 12.0)
		
		var mesh_inst := MeshInstance2D.new()
		mesh_inst.mesh = mesh
		mesh_inst.modulate = Color.RED
		add_child(mesh_inst)
		
		body_entered.connect(_on_body_entered)
		_life = randf_range(0.5, 0.8)
	
	
	func _physics_process(dt: float) -> void:
		global_position += velocity * dt
		_life -= dt
		if _life <= 0.0:
			queue_free()
	
	
	func spew_towards(dir: Vector2) -> void:
		velocity = dir * 230.0
	
	
	func _on_body_entered(body: Node2D) -> void:
		if body.is_in_group("player"): return
		if body.has_method("take_damage"):
			body.take_damage(0.5, velocity.normalized())
			_life -= 0.1
