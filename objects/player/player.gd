extends CharacterBody2D

# when the player gets damaged i want the camera to shake or something based on
# how much damage the player recieved
signal player_damaged(damage:int)

## Internal enum used for specifying the current input method (keyboard or
## mouse).
enum {
	CONTROL_DEVICE_KBM,
	CONTROL_DEVICE_JOY
}

@export var max_health: int = 5
@export var health: int = 5

@export var damage_cooldown_length: float = 0.8

@export_group("Movement")
@export var player_speed: float = 130.0
@export var boost_damping: float = 0.94
@export var boost_accel_factor: float = 0.16
@export var boost_collision_restitution: float = 0.7

var aim_dir := Vector2(1.0, 0.0)
var is_boosting := false
var alive: bool = true

var _fire_cooldown: float = 0.0
var _control_mode: int = CONTROL_DEVICE_KBM

var _damage_cooldown: float = 0.0
var _weapon: PlayerWeapon
var _alt_weapon: PlayerWeapon

var _hurt_sound := preload("res://assets/sounds/hurt.wav")
var _death_sound := preload("res://assets/sounds/death.wav")

@onready var _aim_indicator: MeshInstance2D = $"AimIndicator"


func _ready() -> void:
	_weapon = preload("res://objects/player_weapons/primary.gd").new()
	add_child(_weapon)
	
	_alt_weapon = preload("res://objects/player_weapons/flamethrower.gd").new()
	add_child(_alt_weapon)


# Update the currently used control device (kbm or joypad) from the source of
# the latest input.
func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		_control_mode = CONTROL_DEVICE_JOY
	elif event is InputEventKey:
		_control_mode = CONTROL_DEVICE_KBM


# Update game physics and logic.
func _physics_process(delta: float) -> void:
	# instead of deleting the player, just disable control of the player
	if alive == false:
		return
	
	# on death
	if health == 0:
		# Set state and play death sound
		alive = false
		_play_sound(_death_sound)
		
		# Emit death particles
		var death_particles = $DeathParticles
		death_particles.reparent(get_parent())
		death_particles.emitting = true
		
		# Hide player and disable collision
		visible = false
		$Collision.disabled = true
	
	# Calculate damage cooldown.
	_damage_cooldown = move_toward(_damage_cooldown, 0, delta)
		
	# Calculate the move direction.
	var move_vec := Input.get_vector(
			"move_left", "move_right",
			"move_up", "move_down")
	
	# Calculate the aim direction from the currently used control device.
	match _control_mode:
		CONTROL_DEVICE_KBM:
			var mvec := get_local_mouse_position() / 50.0
			if mvec.length_squared() > 1.0:
				aim_dir = mvec.normalized()
			else:
				aim_dir = mvec
		
		CONTROL_DEVICE_JOY:
			aim_dir = Input.get_vector(
					"aim_left", "aim_right", "aim_up", "aim_down")
	
	# Apply kinematics.
	if Input.is_action_pressed("boost"):
		is_boosting = true
		#velocity += move_vec * player_speed * boost_accel_factor
		#velocity *= boost_damping
		var accel := move_vec * player_speed * boost_accel_factor
		velocity = MathUtil.add_damp(velocity, accel, boost_damping, delta * 60)
	else:
		is_boosting = false
		velocity = move_vec * player_speed
	
	_move_and_slide_with_restitution(delta, boost_collision_restitution)
	
	# Pew pew pew
	if _alt_weapon and _is_fire_trigger_active(_alt_weapon, "fire2"):
		_alt_weapon.fire(aim_dir)
	elif _is_fire_trigger_active(_weapon, "fire"):
		_weapon.fire(aim_dir)
	
	# Update aim direction display.
	if aim_dir:
		_aim_indicator.position = aim_dir.normalized() * 16.0


func on_projectile_contact(proj: Node2D) -> void:
	proj.queue_free()
	take_damage(proj.damage)


## Decrease [member health] by the given amount. If health hits 0, the player
## dies.
func take_damage(amount:int) -> void:
	if _damage_cooldown > 0.0:
		return
	
	_damage_cooldown = damage_cooldown_length
	health = clampi(health - amount, 0, max_health)
	
	player_damaged.emit()
	_play_sound(_hurt_sound)
	
	# Temporarily slow down time.
	Engine.time_scale = 0.1
	var resume := func ():
		Engine.time_scale = 1.0
	var timer := get_tree().create_timer(0.5, true, false, true)
	timer.timeout.connect(resume, CONNECT_ONE_SHOT)


func _is_fire_trigger_active(weapon: PlayerWeapon, action_name: String) -> bool:
	if weapon.can_fire():
		match weapon.get_fire_mode():
			PlayerWeapon.FIRE_MODE_AUTOMATIC:
				return Input.is_action_pressed(action_name)
			PlayerWeapon.FIRE_MODE_MANUAL:
				return Input.is_action_just_pressed(action_name)
	
	return false


## Emulation of [method CharacterBody2D.move_and_slide] with configurable
## restitution.
func _move_and_slide_with_restitution(delta: float, rstn: float) -> bool:
	var had_collision := false
	var desired_pos := global_position + velocity * delta
	
	# Move until either the target is reached or velocity is zero.
	while not (MathUtil.vec_fuzzy_eq(global_position, desired_pos)
			or MathUtil.vec_fuzzy_eq(velocity, Vector2.ZERO)):
		var col_info := move_and_collide(desired_pos - global_position)
		if not col_info: break
		had_collision = true
		
		# If there was a collision, snap the target to the line tangent to the
		# surface. More precisely, calculate the point on the line tangent to
		# the surface that is closest to the desired position.
		var col_normal := col_info.get_normal()
		var col_tangent := Vector2(-col_normal.y, col_normal.x)
		var motion := desired_pos - global_position
		desired_pos = motion.dot(col_tangent) * col_tangent + global_position
		# Reflect velocity off surface.
		velocity = velocity + (col_normal * col_normal.dot(-velocity)
				* (1.0 + rstn))
		# Now, loop to try to move to the new desired position...
	
	return had_collision


func _play_sound(sound) -> void:
	var stream_player:AudioStreamPlayer = AudioStreamPlayer.new()
	stream_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_sibling(stream_player)
	stream_player.stream = sound
	stream_player.play()
	stream_player.connect("finished", stream_player.queue_free)
