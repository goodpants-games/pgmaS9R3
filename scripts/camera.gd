extends Camera2D

var _aim_offset := Vector2(0.0, 0.0)
var _cam_origin := Vector2(0.0, 0.0)


func _ready() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player:
		_cam_origin = round(player.global_position)


func _physics_process(delta: float) -> void:
	var player = get_tree().get_first_node_in_group("player")
	if not player: return
	
	# Delta-time converted to the number of 60 Hz ticks elapsed.
	var elapsed := delta * 60.0
	
	var target_pos: Vector2 = round(player.global_position)
	_cam_origin = MathUtil.geo_converge(_cam_origin, target_pos, 0.15, elapsed)
	
	var desired_offset: Vector2 = player.aim_dir * 40.0
	_aim_offset = MathUtil.geo_converge(_aim_offset, desired_offset, 0.1, elapsed)
	global_position = _cam_origin + round(_aim_offset)
