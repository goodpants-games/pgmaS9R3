extends Bullet

var delta_radius: float
var delta_arc_length: float
var speed: float
var origin: Vector2
var angle: float

var _radius := 0.0

func _physics_process(delta: float) -> void:
	if delta != 0.0:
		_radius += delta_radius * delta
		angle += delta_arc_length / _radius * delta
		
		var new_position := (Vector2(cos(angle) * _radius, sin(angle) * _radius)
				+ origin)
		velocity = (new_position - global_position) / delta
	
	super._physics_process(delta)
