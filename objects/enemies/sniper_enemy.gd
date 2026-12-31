extends Enemy

var _line: Line2D


func _ready() -> void:
	_line = Line2D.new()
	_line.default_color = Color.RED
	_line.width = 3
	_line.z_as_relative = false
	_line.z_index = -10
	add_child.call_deferred(_line)
	
	super._ready()

func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if not (player and player.alive): return
	
	var player_dvec: Vector2 = player.global_position - global_position
	var dir_to_player := player_dvec
	
	_line.clear_points()
	_line.add_point(Vector2.ZERO)
	_line.add_point(dir_to_player * 1000.0)
	
	super._physics_process(delta)
