extends CharacterBody2D


func _ready() -> void:
	pass


func _physics_process(delta: float) -> void:
	if move_and_collide(velocity * delta):
		queue_free()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if not is_queued_for_deletion():
		if body.has_method("on_projectile_contact"):
			body.on_projectile_contact(self)
