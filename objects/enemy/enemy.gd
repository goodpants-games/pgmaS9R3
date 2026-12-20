extends CharacterBody2D


func _physics_process(delta: float) -> void:
	# Move towards the player.
	var player: CharacterBody2D = get_tree().get_first_node_in_group("player")
	if player:
		var dvec := player.global_position - global_position
		velocity = dvec.normalized() * 80.0
	
	move_and_slide()
	

func on_projectile_contact(proj: Node2D) -> void:
	queue_free()
	proj.queue_free()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.queue_free()
