extends CharacterBody2D

@export var damage: int = 25

func _physics_process(delta: float) -> void:
	# Move towards the player.
	var player: CharacterBody2D = get_tree().get_first_node_in_group("player")
	if player:
		var dvec := player.global_position - global_position
		velocity = dvec.normalized() * 80.0
		
		if $Area2D.overlaps_body(player):
			player.take_damage(damage)
	
	move_and_slide()

func on_projectile_contact(proj: Node2D) -> void:
	queue_free()
	proj.queue_free()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		pass # i moved this up to physics process so the player takes constant damage
