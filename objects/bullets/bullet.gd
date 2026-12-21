extends CharacterBody2D

var is_player_bullet := false
var collision_radius: float:
	get:
		return _col_shape.radius
	set(v):
		_col_shape.radius = v

var _col_shape: CircleShape2D

var damage: int = 1

var bullet_lifetime:float = 1.0
var _time_left: float = 0.0

func _init() -> void:
	add_to_group("projectiles")
	
	collision_layer = 4 # "Projectile" layer
	collision_mask = 1 # "Main" layer
	
	# Create CollisionShape2D used for level collision detection.
	var main_shape_node := CollisionShape2D.new()
	main_shape_node.shape = CircleShape2D.new()
	main_shape_node.shape.radius = 1.0
	add_child(main_shape_node)
	
	# Create Area2D+CollisionShape2D used for entity detection.
	_col_shape = CircleShape2D.new()
	_col_shape.radius = 1.0
	
	var shape_node := CollisionShape2D.new()
	shape_node.shape = _col_shape
	
	var a2d := Area2D.new()
	a2d.collision_layer = 0
	a2d.collision_mask = 6 # "Actor" | "Projectile" layers
	
	add_child(a2d)
	a2d.add_child(shape_node)
	a2d.body_entered.connect(_on_body_entered)
	
	_time_left = bullet_lifetime


func _physics_process(delta: float) -> void:	
	# Destroy on collision.
	if move_and_collide(velocity * delta):
		queue_free()
	
	# Bullet lifetime.
	_time_left = move_toward(_time_left, 0, delta)
	if _time_left <= 0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if is_queued_for_deletion(): return
	
	if body.is_in_group("projectiles"):
		# Destroy each other if it hit a player projectile.
		if body.is_player_bullet:
			queue_free()
			body.queue_free()
	else:
		if body.is_in_group("player") != is_player_bullet:
			if body.has_method("on_projectile_contact"):
				body.on_projectile_contact(self)
