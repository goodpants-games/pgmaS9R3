extends Enemy

func _physics_process(delta: float) -> void:
	# Move towards the player.
	var player: CharacterBody2D = get_tree().get_first_node_in_group("player")
	if player.alive:
		var dvec := player.global_position - global_position
		move_velocity = dvec.normalized() * 80.0
		
		#if $Area2D.overlaps_body(player):
		#	player.take_damage(damage)
	
	super._physics_process(delta)
