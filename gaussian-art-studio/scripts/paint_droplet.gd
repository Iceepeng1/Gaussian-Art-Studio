extends MeshInstance3D

var gravity: float = 9.8
var velocity: Vector3 = Vector3.ZERO

## place to land
var floor_surface: MeshInstance3D
var paint_color: Color

func _process(delta: float) -> void:
	velocity.y -= gravity * delta
	global_position += velocity * delta
	
	if global_position.y <= floor_surface.global_position.y:
		_land()
		
func _land() -> void:
	var floor_point := floor_surface.to_local(global_position)
	
	floor_surface.paint_dot(
		Vector2(floor_point.x, floor_point.z),
		paint_color
	)
	
	queue_free()
