extends Camera2D

var _player: Node2D


func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")


func _physics_process(delta: float) -> void:
	global_position = _player.global_position
