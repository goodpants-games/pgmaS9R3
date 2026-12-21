extends "res://objects/bullets/bullet.gd"

const COLORS: Array[Color] = [
	Color.RED, Color.CYAN, Color.YELLOW, Color.GREEN
]

var _color_idx := 0
@onready var _mesh = $"MeshInstance2D"


func _init() -> void:
	super._init()
	is_player_bullet = true


func _ready() -> void:
	collision_radius = 4.0
	_mesh.modulate = Color.RED


func _physics_process(delta: float) -> void:
	_mesh.modulate = COLORS[int(_color_idx / 4.0) % len(COLORS)]
	_color_idx += 1
	
	super._physics_process(delta)
