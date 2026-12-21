extends Node2D

var lifetime: float = 3.0 / 60.0 # 8 framse


func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0: queue_free()
