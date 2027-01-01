@tool
class_name Circle2D
extends Node2D
## Class used to draw a circle in a 2D scene.

## The radius of the circle, in pixels.
@export var radius: float = 8.0:
	get:
		return radius
	set(v):
		radius = v
		queue_redraw()


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color.WHITE)
