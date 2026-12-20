extends CharacterBody2D

## Internal enum used for specifying the current input method (keyboard or
## mouse).
enum {
	CONTROL_DEVICE_KBM,
	CONTROL_DEVICE_JOY
}

@export var player_speed: float = 100.0

var aim_dir := Vector2(1.0, 0.0)

var _control_mode: int = CONTROL_DEVICE_KBM
var _mouse_position: Vector2 = Vector2(0.0, 0.0)

var _dbg_line: Line2D

func _ready() -> void:
	_dbg_line = Line2D.new()
	_dbg_line.add_point(Vector2(0.0, 0.0))
	_dbg_line.add_point(Vector2(16.0, 0.0))
	_dbg_line.default_color = Color(1.0, 0.0, 0.0)
	_dbg_line.width = 1
	add_child(_dbg_line)


# Update the currently used control device (kbm or joypad) from the source of
# the latest input.
func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		_control_mode = CONTROL_DEVICE_JOY
	elif event is InputEventKey:
		_control_mode = CONTROL_DEVICE_KBM


# Update game physics and logic.
func _physics_process(delta: float) -> void:
	# Calculate the move direction.
	var move_vec := Input.get_vector(
			"move_left", "move_right",
			"move_up", "move_down")
	
	# Calculate the aim direction from the currently used control device.
	match _control_mode:
		CONTROL_DEVICE_KBM:
			var viewport := get_viewport()
			var mvec := (viewport.get_mouse_position()
					- viewport.get_visible_rect().get_center())
			if mvec:
				aim_dir = mvec.normalized()
			else:
				aim_dir = Vector2(0.0, 0.0)
		
		CONTROL_DEVICE_JOY:
			aim_dir = Input.get_vector(
					"aim_left", "aim_right", "aim_up", "aim_down")
	
	velocity = move_vec * player_speed
	move_and_slide()
	
	_dbg_line.clear_points()
	_dbg_line.add_point(Vector2(0.0, 0.0))
	_dbg_line.add_point(aim_dir * 16.0)
