extends Enemy

func _physics_process(delta: float) -> void:
	_apply_contact_damage()
	
	# Move towards the player.
	var player: CharacterBody2D = get_tree().get_first_node_in_group("player")
	if player:
		var dvec := player.global_position - global_position
		velocity = dvec.normalized() * 80.0
		
		#if $Area2D.overlaps_body(player):
		#	player.take_damage(damage)
	
	move_and_slide()
