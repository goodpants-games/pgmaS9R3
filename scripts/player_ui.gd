extends Control

@onready var health_point = $TemplateHealthPoint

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
	
	# Health points
	# please dont ask how this works cause i got lost in the sauce and just fiddled around with it until it did
	# its confusing because get_child_count() returns how many children there are, but the i index and get_child() index both start at 0
	# so if num_of_hit_points = 5, that would be indexes 0-4...
	var plr_health = player.health
	var plr_max_health = player.max_health
	var num_of_hit_points = $HealthPoints.get_child_count()
	
	for i in range(0, plr_max_health):
		# If point doesnt exist, create new point
		if i >= num_of_hit_points: # i starts at 0 and the get_child() first index position is also 0 so use >= instead of >
			var new_point = health_point.duplicate()
			new_point.visible = true
			$HealthPoints.add_child(new_point)
			
		var point = $HealthPoints.get_child(i)
		
		# Hide front rect if the points position is above player health
		point.get_child(0).visible = i < plr_health
	
	# Delete excess health points
	var total_health_points = $HealthPoints.get_child_count()
	if total_health_points >= plr_max_health:
		for i in range(plr_max_health, total_health_points):
			var due_for_execution = $HealthPoints.get_child(i)
			due_for_execution.queue_free()
