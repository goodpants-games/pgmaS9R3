class_name Bullet
extends CharacterBody2D
## Base class for a bullet.
## 
## Each bullet should have one child [CollisionShape2D] named "Collision". This
## node will be cloned for a code-constructed Area2D used for detecting
## collision with other bodies.

var is_player_bullet := false

## Damage performed to the player on contact.
@export var damage: int = 1
## Seconds that remain until the bullet disappears.
@export var life: float = 1.0
## Velocity damping multiplier.
@export var damping: float = 1.0

var collision_radius: float:
	get:
		return _col_shape.radius
	set(v):
		_col_shape.radius = v

var _area_2d: Area2D
var _col_shape: CircleShape2D


func _init() -> void:
	collision_layer = 4 # "Projectile" layer
	collision_mask = 1 # "Main" layer


## Call when the [Node2D] is ready. This sets up the node for entity contact
## detection.
func _ready() -> void:
	add_to_group("projectiles")
	
	# Create Area2D+CollisionShape2D used for entity detection.
	var col_shape: CollisionShape2D = $Collision
	_col_shape = col_shape.shape
	var shape_node := CollisionShape2D.new()
	shape_node.shape = _col_shape
	
	_area_2d = Area2D.new()
	_area_2d.collision_layer = 0
	_area_2d.collision_mask = 6 # "Actor" | "Projectile" layers
	
	add_child(_area_2d)
	_area_2d.add_child(shape_node)
	_area_2d.body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:	
	life -= delta
	if life <= 0.0:
		queue_free()
	
	if move_and_collide(velocity * delta):
		queue_free()
	velocity *= pow(damping, delta * 60.0)


func _on_body_entered(body: Node2D) -> void:
	if is_queued_for_deletion() or body.is_queued_for_deletion(): return
	if body == self: return
	
	if body.is_in_group("projectiles"):
		# Destroy each other if it hit a player projectile.
		if body.is_player_bullet:
			queue_free()
			body.queue_free()
	else:
		if body.is_in_group("player") != is_player_bullet:
			if body.has_method("on_projectile_contact"):
				body.on_projectile_contact(self)
