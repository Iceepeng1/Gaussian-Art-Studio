extends Node

@onready var camera: Camera3D = $"../Camera3D"
@onready var canvas: MeshInstance3D = $"../PaintCanvas"

@onready var floor_surface: MeshInstance3D = $"../Floor"

## add text for distribution type
@onready var comparison_label: RichTextLabel = $"../UI/ComparisonLabel"

## Varible for using the math in the other script
var generator := GaussianGenerator.new()

### varibles for the paint spray
var spray_sigma: float = 0.15
var particles_per_burst: int = 200
var builtin_color: Color = Color.BLUE
var box_muller_color: Color = Color.GREEN
var dot_radius: int = 3

## contiuous spray

var spray_interval: float = 0.05
var spray_elapsed: float = 0.0

## type of random to use
var use_box_muller: bool = true

## droplets
const DROPLET_SCENE = preload("res://scenes/paint_droplet.tscn")

const MAX_DROPLETS: int = 200

var floor_velocity_mean := Vector2(0.0, 3.0)
var floor_velocity_sigma: float = 1.2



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
	var left_pressed := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var right_pressed := Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	
	if get_viewport().gui_get_hovered_control() != null:
		spray_elapsed = spray_interval
		return
		
	if left_pressed or right_pressed:
		spray_elapsed += delta
		
		if spray_elapsed >= spray_interval:
			var aim = screen_to_canvas(
				get_viewport().get_mouse_position()
			)
			if aim != null:
				if left_pressed:
					spray(aim, use_box_muller)
				else:
					spray(aim, not use_box_muller)
			
			spray_elapsed = 0.0
	
	else:
		spray_elapsed = spray_interval
			
### for the spray paint
func spray(aim_position: Vector2, use_custom: bool) -> void:
	
	comparison_label.hide()
	var paint_color: Color
	
	if use_custom:
		paint_color = box_muller_color
	else:
		paint_color = builtin_color
		
	for i in range(particles_per_burst):
		var offset: Vector2
		
		if use_custom:
			offset = generator.generate_box_muller(
				Vector2.ZERO, 
				spray_sigma
			)
		else:
			offset = generator.generate_builtin(
				Vector2.ZERO,
				spray_sigma
		
			)
			
		var paint_position := aim_position + offset 
	
		if canvas.contains_point(paint_position):
			canvas.paint_dot(paint_position, paint_color, dot_radius)
		else: 
			var world_position := canvas.to_global(
				Vector3(paint_position.x, paint_position.y, 0.0)
			)
			spawn_droplet(world_position, paint_color, use_custom
			)
	canvas.update_texture()
	
	
func compare_generators() -> void:
	canvas.clear_canvas()

	var builtin_samples: Array[Vector2] = []
	var box_muller_samples: Array[Vector2] = []
	var max_extent: float = 0.001

	for i in range(particles_per_burst):
		var builtin_offset := generator.generate_builtin(
			Vector2.ZERO, spray_sigma
		)
		var box_muller_offset := generator.generate_box_muller(
			Vector2.ZERO, spray_sigma
		)

		builtin_samples.append(builtin_offset)
		box_muller_samples.append(box_muller_offset)

		max_extent = maxf(max_extent, absf(builtin_offset.x))
		max_extent = maxf(max_extent, absf(builtin_offset.y))
		max_extent = maxf(max_extent, absf(box_muller_offset.x))
		max_extent = maxf(max_extent, absf(box_muller_offset.y))

	var display_scale := minf(1.0, 0.65 / max_extent)

	var builtin_center := Vector2(-0.75, 0.0)
	var box_muller_center := Vector2(0.75, 0.0)

	for i in range(particles_per_burst):
		canvas.paint_dot(
			builtin_center + builtin_samples[i] * display_scale,
			Color.BLUE,
			dot_radius
		)

		canvas.paint_dot(
			box_muller_center + box_muller_samples[i] * display_scale,
			Color.GREEN,
			dot_radius
		)

	canvas.update_texture()
	comparison_label.text = (
		"[center][b]Gaussian Distribution Comparison[/b]\n"
		+ "[color=blue]Built-in Gaussian[/color]"
		+ "     |     "
		+ "[color=green]Box-Muller Transform[/color]\n"
		+ "Samples per generator: %d" % particles_per_burst
		+ "     |     Spread: %.2f" % spray_sigma
		+ "     |     Display scale: %.2f" % display_scale
		+ "[/center]"
	)
	comparison_label.show()
	
func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and not event.echo:
			if event.keycode == KEY_C:
				compare_generators()
				
func spawn_droplet(
	world_point: Vector3,
	color: Color,
	use_custom: bool
) -> void:
	if get_child_count() >= MAX_DROPLETS:
		return
	var droplet = DROPLET_SCENE.instantiate()
	
	var canvas_point := canvas.to_local(world_point)
	var half_width: float = canvas.mesh.size.x / 2.0
	
	var side_distance := maxf(
		absf(canvas_point.x) - half_width,
		0.0
	)
	
	var side_factor := clampf(side_distance / 0.5, 0.0, 1.0)
	
	var velocity_mean := Vector2(
		0.0,
		lerpf(floor_velocity_mean.y, 
		-2.0, side_factor)
		
	)
	var horizontal_velocity: Vector2
	
	if use_custom:
		horizontal_velocity = generator.generate_box_muller(
			velocity_mean, 
			floor_velocity_sigma
		)
	else:
		horizontal_velocity = generator.generate_builtin(
			velocity_mean,
			floor_velocity_sigma
		)
	droplet.floor_surface = floor_surface
	droplet.paint_color = color
	
	droplet.velocity = Vector3(
		horizontal_velocity.x,
		0.0,
		horizontal_velocity.y
	)
	
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	droplet.material_override = material
	
	add_child(droplet)
	droplet.global_position = world_point
	
func clear_droplets() -> void:
	for droplet in get_children():
		droplet.queue_free()
