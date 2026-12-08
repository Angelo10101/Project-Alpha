extends Node2D

@export var ray_count: int = 36
@export var max_range: float = 600.0
@export_flags_2d_physics var collision_mask: int = 1
@export var debug_draw: bool = true

# One entry per ray, same order every frame. Kept for the detection step later.
# {"direction": Vector2, "hit": bool, "position": Vector2 (global), "distance": float, "collider": Object}
var scan: Array[Dictionary] = []

func _physics_process(delta: float) -> void:
	_scan()
	if debug_draw:
		queue_redraw()

func _scan() -> void:
	var space := get_world_2d().direct_space_state
	var origin := global_position
	var owner_body := get_parent() as CollisionObject2D
	var exclude: Array[RID] = [] 
	if owner_body: 
		exclude.append(owner_body.get_rid())
	
	scan.clear()
	for i in ray_count:
		var dir := Vector2.RIGHT.rotated(TAU * i / ray_count)
		var query := PhysicsRayQueryParameters2D.create(origin, origin + dir * max_range, collision_mask, exclude)
		var result := space.intersect_ray(query)
		if result.is_empty():
			scan.append({"direction": dir, "hit": false, "position": origin + dir * max_range, "distance": max_range, "collider": null})
		else:
			scan.append({"direction": dir, "hit": true, "position": result.position, "distance": origin.distance_to(result.position), "collider": result.collider})

func _draw() -> void:
	if not debug_draw:
		return
	for r in scan:
		var end: Vector2 = to_local(r.position)
		draw_line(Vector2.ZERO, end, Color(0.2, 1.0, 0.4, 0.35) if r.hit else Color(1, 1, 1, 0.1))
		if r.hit:
			draw_circle(end, 3.0, Color.RED)
