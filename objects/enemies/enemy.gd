class_name Enemy
extends CharacterBody2D
## Base class for an enemy.
## 
## Each enemy should have one child [CollisionShape2D]
## named "Collision". This node will be cloned for a code-constructed Area2D
## used for detecting collision with other bodies.

## Triggered when the enemy dies (before it is queue-free'd).
signal died

## Damage the player takes when in contact with the enemy.
@export var contact_damage: int = 1
## The current health.
## [br]
## [b]Note:[/b] Always use [method take_damage] to decrease health, because the
## enemy won't register death if this field is modified directly.
@export var health: float = 1.0
## The force of the knockback applied when the enemy takes damage.
@export var knockback_force: float = 20.0
## The decay multiplier of the knockback velocity. The knockback velocity vector
## is multiplied by this scalar on every physics tick.
@export var knockback_decay: float = 0.95

## Velocity used for moving. This should be used for moving the enemy, instead
## of setting [member CharacterBody2D.velocity] directly, since that member is
## modified by internal enemy code for knock-back.
var move_velocity: Vector2

var _area_2d: Area2D
var _knockback_vel := Vector2(0.0, 0.0)

func _init() -> void:
	collision_layer = 2 # "Actor" layer
	collision_mask = 1 # "Main" layer


## Call when the [Node2D] is ready. This sets up the node for entity contact
## detection.
func _ready() -> void:
	# Create Area2D+CollisionShape2D used for entity detection.
	var shape_node := CollisionShape2D.new()
	shape_node.shape = $Collision.shape
	
	_area_2d = Area2D.new()
	_area_2d.collision_layer = 0
	_area_2d.collision_mask = 6 # "Actor" | "Projectile" layers
	
	add_child(_area_2d)
	_area_2d.add_child(shape_node)
	_area_2d.body_entered.connect(_on_body_entered)
	_area_2d.body_exited.connect(_on_body_exited)


func _physics_process(delta: float) -> void:
	velocity = move_velocity + _knockback_vel
	_knockback_vel *= pow(knockback_decay, delta * 60.0)
	#_knockback_vel *= knockback_decay
	move_and_slide()
	
	for body in _area_2d.get_overlapping_bodies():
		if body.is_in_group("player") and contact_damage != 0:
			body.take_damage(contact_damage)


## Decrease [member health] by the [param dmg], applying knockback in the
## direction and magnitude of [param hit_dir] (if its length is non-zero). If
## health hits 0, the enemy dies. Returns the new amount of health.
func take_damage(dmg: float, hit_dir: Vector2) -> int:
	if hit_dir:
		_knockback_vel += hit_dir * knockback_force
	health -= dmg
	if health <= 0.0:
		_die()
	return health


func on_projectile_contact(proj: Node2D) -> void:
	proj.queue_free()
	take_damage(1, proj.velocity.normalized())


## Called when the enemy is dead. The default operation is to trigger the
## [signal died] signal, and then call [method Node.queue_free].
func _die() -> void:
	died.emit()
	queue_free()


## Handler for when an actor or projectile begins to overlap with this one.
## The default operation is to call a method called
## [code]on_enemy_contact_begun[/code] on the contacted body, if it exists.
## [br][br]
## [b]Note:[/b] This may fire for its own body.
func _on_body_entered(body: Node2D) -> void:
	if body == self: return
	if body.has_method("on_enemy_contact_begun"):
		body.on_enemy_contact_begun(self)


## Handler for when an actor or projectile stops overlapping with this one.
## The default operation is to call a method called
## [code]on_enemy_contact_ended[/code] on the contacted body, if it exists.
## [br][br]
## [b]Note:[/b] This may fire for its own body.
func _on_body_exited(body: Node2D) -> void:
	if body == self: return
	if body.has_method("on_enemy_contact_ended"):
		body.on_enemy_contact_ended(self)
