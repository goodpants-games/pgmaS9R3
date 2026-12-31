extends Enemy

enum {
	STATE_IDLE,
	STATE_WINDUP,
	STATE_FLEE
}

const IDLE_STATE_LENGTH: float = 2.0
const WINDUP_LENGTH: float = 0.8
const FLEE_DISTANCE: float = 130.0

var _line: Line2D
var _state: int
var _state_timer: float = 0.0

var _seizure_tick: int = 0


func _ready() -> void:
	super._ready()
	
	_line = Line2D.new()
	_line.default_color = Color.RED
	_line.width = 3
	_line.z_as_relative = false
	_line.z_index = -10
	_line.clear_points()
	_line.add_point(Vector2.ZERO)
	_line.add_point(Vector2.ZERO)
	add_child.call_deferred(_line)
	
	_state = STATE_IDLE


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if not (player and player.alive): return
	
	var player_dvec: Vector2 = player.global_position - global_position
	var dir_to_player := player_dvec.normalized()
	var dist_to_player := player_dvec.length()
	_line.visible = false
	
	if dist_to_player <= FLEE_DISTANCE:
		_state = STATE_FLEE
		_state_timer = 0.0
	
	match _state:
		STATE_IDLE:
			_state_timer += delta
			if _state_timer >= IDLE_STATE_LENGTH:
				_state = STATE_WINDUP
				_state_timer = 0.0
				_seizure_tick = 0
		
		STATE_WINDUP:
			_line.set_point_position(1, dir_to_player * 2000.0)
			
			_seizure_tick = (_seizure_tick + 1) % 4
			_line.visible = _seizure_tick < 2
			
			_state_timer += delta
			_line.width = 2.0 * _state_timer / WINDUP_LENGTH
			if _state_timer >= WINDUP_LENGTH:
				_fire_laser(dir_to_player)
				_state = STATE_IDLE
				_state_timer = 0.0
		
		STATE_FLEE:
			if is_on_floor() or is_on_ceiling():
				move_velocity.x += -dir_to_player.x * 2.0
			if is_on_wall():
				move_velocity.y += -dir_to_player.y * 2.0
			else:
				move_velocity += -dir_to_player * 2.0
			
			if dist_to_player > FLEE_DISTANCE:
				_state = STATE_IDLE
				_state_timer = 0
	
	move_velocity *= 0.99
	
	super._physics_process(delta)


func _fire_laser(dir: Vector2) -> void:
	dir = dir.normalized()
	
	var player := get_tree().get_first_node_in_group("player")
	if not player: return
	
	# Create mesh node for visual representation of the fired laser.
	var laser := Laser.new()
	add_sibling(laser)
	laser.global_position = global_position
	laser.rotation = dir.angle()
	laser.velocity = dir * 3000.0


class Laser extends Node2D:
	var velocity: Vector2
	var _life := 1.0
	
	var _segment_shape: SegmentShape2D
	var _did_hit_player := false
	
	
	func _ready() -> void:
		var mesh_inst := MeshInstance2D.new()
		add_child(mesh_inst)
		var qmesh := QuadMesh.new()
		qmesh.size = Vector2(50.0, 6.0)
		mesh_inst.mesh = qmesh
		mesh_inst.modulate = Color.RED
		
		_segment_shape = SegmentShape2D.new()
	
	
	func _physics_process(delta: float) -> void:
		var old_pos := global_position
		global_position += velocity * delta
		
		if not _did_hit_player:
			# Perform a segment intersection between the old and new position to
			# determine if it touched the player.
			_segment_shape.a = old_pos
			_segment_shape.b = global_position
			var direct_space_state := get_world_2d().direct_space_state
			var query_params := PhysicsShapeQueryParameters2D.new()
			query_params.collision_mask = 2
			query_params.shape = _segment_shape
			
			for contact in direct_space_state.intersect_shape(query_params):
				var plr: Node2D = contact.collider
				if plr.is_in_group("player"):
					plr.take_damage(1)
					_did_hit_player = true
					break
		
		# Everything must come to an end.
		_life -= delta
		if _life <= 0.0:
			queue_free()
