class_name CoroUtil
extends Object

## Coroutine helper method to wait a specified number of seconds and returns the
## time elapsed. Specifying 0.0 for [param time] guarantees that it will wait
## exactly one frame.
static func wait(this: Node, time: float = 0.0,
		process_in_physics: bool = false) -> float:
	var tree := this.get_tree()
	var dt_accum := 0.0
	
	while time >= 0.0:
		var dt: float
		if process_in_physics:
			await tree.physics_frame
			dt = this.get_physics_process_delta_time()
		else:
			await tree.process_frame
			dt = this.get_process_delta_time()
		time -= dt
		dt_accum += dt
	
	return dt_accum
