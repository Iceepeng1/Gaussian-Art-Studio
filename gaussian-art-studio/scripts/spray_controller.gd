extends Node

@onready var camera: Camera3D = $"../Camera3D"
@onready var canvas: MeshInstance3D = $"../PaintCanvas"

## Varible for using the math in the other script
var generator := GaussianGenerator.new()

### varibles for the paint spray
var spray_sigma: float = 0.15
var particles_per_burst: int = 200
var paint_color: Color = Color.BLUE
var dot_radius: int = 3

## contiuous spray

var spray_interval: float = 0.05
var spray_elapsed: float = 0.0



func screen_to_canvas(screen_position: Vector2) -> Variant:
	var ray_origin := camera.project_ray_origin(screen_position)
	var ray_direction := camera.project_ray_normal(screen_position)
	
	var canvas_plane := Plane(
		canvas.global_transform.basis.z.normalized(),
		canvas.global_position
		)
		
	var intersection = canvas_plane.intersects_ray(
		ray_origin,
		ray_direction
		)
			
	if intersection == null:
		return null
	var local_position := canvas.to_local(intersection)
		
	return Vector2(local_position.x, local_position.y)
		
		
func _process(delta: float) -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		spray_elapsed += delta
		
		if spray_elapsed >= spray_interval:
			var aim = screen_to_canvas(
				get_viewport().get_mouse_position()
			)
			
			if aim !=null:
				spray(aim)
			spray_elapsed = 0.0
	else:
		spray_elapsed = spray_interval
			
### for the spray paint
func spray(aim_position: Vector2) -> void:
	for i in range(particles_per_burst):
		var offset := generator.generate_box_muller(
			Vector2.ZERO,
			spray_sigma
		
		)
		var paint_position := aim_position + offset 
	
		canvas.paint_dot(
			paint_position, 
			paint_color,
			dot_radius
		
		)
	canvas.update_texture()
	
func compare_generators() -> void:
	canvas.clear_canvas()
	var builtin_center := Vector2(-0.75, 0.0)
	var box_muller_center := Vector2(0.75, 0.0)
	
	for i in range(particles_per_burst):
		var builtin_offset := generator.generate_builtin(
			Vector2.ZERO,
			spray_sigma
		)
		
		var box_muller_offset := generator.generate_box_muller(
			Vector2.ZERO,
			spray_sigma
		)
		canvas.paint_dot(
			builtin_center + builtin_offset,
			Color.BLUE,
			dot_radius
		)
		canvas.paint_dot(
			box_muller_center + box_muller_offset,
			Color.GREEN,
			dot_radius
		)
	canvas.update_texture()
	
func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and not event.echo:
			if event.keycode == KEY_C:
				compare_generators()
