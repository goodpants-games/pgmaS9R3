extends Camera2D

var _aim_offset := Vector2(0.0, 0.0)
var _cam_origin := Vector2(0.0, 0.0)


func _ready() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player:
		_cam_origin = round(player.global_position)


func _physics_process(_delta: float) -> void:
	var player = get_tree().get_first_node_in_group("player")
	if not player: return
	
	_cam_origin += (player.global_position - _cam_origin) * 0.15
	#_cam_origin = _player.global_position
	
	var desired_offset: Vector2 = player.aim_dir * 40.0
	_aim_offset += (desired_offset - _aim_offset) * 0.1
	global_position = _cam_origin + round(_aim_offset)
