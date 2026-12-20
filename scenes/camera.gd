extends Camera2D

var _player: Node2D
var _aim_offset := Vector2(0.0, 0.0)
var _cam_origin := Vector2(0.0, 0.0)


func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	_cam_origin = round(_player.global_position)


func _physics_process(delta: float) -> void:
	_cam_origin += (_player.global_position - _cam_origin) * 0.15
	#_cam_origin = _player.global_position
	
	var desired_offset: Vector2 = _player.aim_dir * 30.0
	_aim_offset += (desired_offset - _aim_offset) * 0.1
	global_position = _cam_origin + round(_aim_offset)
