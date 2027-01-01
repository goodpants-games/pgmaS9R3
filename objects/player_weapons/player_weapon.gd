@abstract
class_name PlayerWeapon
extends Node2D
## Base class for a player weapon.
##
## Should be a child of the owner.

enum {
	## Firing is performed by simply holding down the mouse button.
	## [method fire] should be called on every frame.
	FIRE_MODE_AUTOMATIC,
	## Firing is performed on mouse down. [method fire] is called on that
	## moment.
	FIRE_MODE_MANUAL,
}


## Self-explanatory lol. Returns [enum FIRE_MODE_AUTOMATIC] or
## [enum FIRE_MODE_MANUAL]
@abstract func get_fire_mode() -> int
## Self-explanatory lol. Should not account for automatic firing cooldown.
@abstract func can_fire() -> bool
## Self-explanatory lol. If [enum FIRE_MODE_AUTOMATIC], this is called on every
## [code]_physics_process[/code]; if [enum FIRE_MODE_MANUAL], called once on
## mouse down.
@abstract func fire(dir: Vector2) -> void
