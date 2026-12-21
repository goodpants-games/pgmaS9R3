extends Control

var healthbar_scale_target: float = 1.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var screen_scale = ProjectSettings.get_setting("display/window/stretch/scale")
	var screen_width = ProjectSettings.get_setting("display/window/size/viewport_width")
	var screen_height = ProjectSettings.get_setting("display/window/size/viewport_height")
	set_deferred("size", Vector2(screen_width, screen_height))
	# scale = Vector2(1, 1) / screen_scale


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var player: CharacterBody2D = get_tree().get_first_node_in_group("player")
	
	if player:
		# Calculate healthbar scale target
		healthbar_scale_target = float(player.health) / float(player.max_health)
	else:
		healthbar_scale_target = 0
	
	# Set healthbar scale.
	healthbar_scale_target = lerpf($Control/HealthFront.scale.x, healthbar_scale_target, 15 * delta)
	$Control/HealthFront.scale = Vector2(healthbar_scale_target, 1)
	
