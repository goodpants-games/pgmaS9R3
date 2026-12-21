extends CharacterBody2D

var is_player_bullet := false
var collision_radius: float:
	get:
		return _col_shape.radius
	set(v):
		_col_shape.radius = v

var _col_shape: CircleShape2D

func _init() -> void:
	add_to_group("projectiles")
	
	collision_layer = 4 # "Projectile" layer
	collision_mask = 1 # "Main" layer
	
	# Create collision shape resource.
	_col_shape = CircleShape2D.new()
	_col_shape.radius = 1.0
	
	# Create collision shapes and Area2D.
	var shape_node1 := CollisionShape2D.new()
	var shape_node2 := CollisionShape2D.new()
	shape_node1.shape = _col_shape
	shape_node2.shape = _col_shape
	
	var a2d := Area2D.new()
	a2d.collision_layer = 0
	a2d.collision_mask = 6 # "Actor" | "Projectile" layers
	
	add_child(shape_node1)
	add_child(a2d)
	a2d.add_child(shape_node2)
	
	a2d.body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if move_and_collide(velocity * delta):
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
