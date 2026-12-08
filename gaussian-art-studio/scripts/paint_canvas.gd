extends MeshInstance3D

const TEXTURE_WIDTH: int = 1200
const TEXTURE_HEIGHT: int = 800

var paint_image: Image
var paint_texture: ImageTexture


func _ready() -> void:
	_initialize_canvas()


func _initialize_canvas() -> void:
	paint_image = Image.create_empty(
		TEXTURE_WIDTH,
		TEXTURE_HEIGHT,
		false,
		Image.FORMAT_RGBA8
	)

	paint_image.fill(Color.WHITE)

	paint_texture = ImageTexture.create_from_image(paint_image)

	var material := StandardMaterial3D.new()
	material.albedo_texture = paint_texture
	material.roughness = 1.0

	material_override = material


func canvas_to_pixel(canvas_point: Vector2) -> Vector2i:
	var canvas_size: Vector2 = mesh.size

	var u := canvas_point.x / canvas_size.x + 0.5
	var v := 0.5 - canvas_point.y / canvas_size.y

	return Vector2i(
		floori(u * TEXTURE_WIDTH),
		floori(v * TEXTURE_HEIGHT)
	)


func paint_dot(
	canvas_point: Vector2,
	color: Color,
	radius: int = 3
) -> void:
	var pixel := canvas_to_pixel(canvas_point)
	var bounds := Rect2i(0, 0, TEXTURE_WIDTH, TEXTURE_HEIGHT)

	for y in range(-radius, radius + 1):
		for x in range(-radius, radius + 1):
			if x * x + y * y <= radius * radius:
				var p := pixel + Vector2i(x, y)

				if bounds.has_point(p):
					paint_image.set_pixelv(p, color)


func update_texture() -> void:
	paint_texture.update(paint_image)

func clear_canvas() -> void:
	paint_image.fill(Color.WHITE)
	update_texture()
	
### Check if paint hits the canvas

func contains_point(canvas_point: Vector2) -> bool:
	var half_size: Vector2 = mesh.size /2.0
	
	return(
		absf(canvas_point.x <= half_size.x
		and absf(canvas_point.y) <= half_size.y
		)
	)
	
