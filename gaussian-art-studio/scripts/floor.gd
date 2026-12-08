extends MeshInstance3D

const TEXTURE_WIDTH: int = 2048
const TEXTURE_HEIGHT: int = 2048

var paint_image: Image 
var paint_texture: ImageTexture

var texture_dirty: bool = false 
## apparently "dirty" means data has changed and needs to be updated

func _ready() ->void:
	_initialize_floor()
	
func _initialize_floor() -> void:
	paint_image = Image.create_empty(
		TEXTURE_WIDTH,
		TEXTURE_HEIGHT,
		false,
		Image.FORMAT_RGBA8
	)

	paint_image.fill(Color("#92908A"))
	paint_texture = ImageTexture.create_from_image(paint_image)
	
	var material := StandardMaterial3D.new()
	material.albedo_texture = paint_texture
	material.roughness = 1.0
	material_override = material
	
func floor_to_pixel(floor_point: Vector2) -> Vector2i:
	var floor_size: Vector2 = mesh.size

	var u := floor_point.x / floor_size.x + 0.5
	var v := floor_point.y / floor_size.y + 0.5
	
	return Vector2i(
		floori(u* TEXTURE_WIDTH),
		floori(v * TEXTURE_HEIGHT)
		
	)
	
func paint_dot(floor_point: Vector2, color: Color, radius: int = 2) -> void:
	var pixel := floor_to_pixel(floor_point)
	var bounds := Rect2i(0,0, TEXTURE_WIDTH, TEXTURE_HEIGHT)
	
	for y in range(-radius, radius + 1):
		for x in range(-radius, radius + 1):
			if x*x + y*y <= radius*radius:
				var p := pixel + Vector2i(x,y)
				if bounds.has_point(p):
					paint_image.set_pixelv(p, color)
					
	texture_dirty = true
func update_texture() -> void:
	paint_texture.update(paint_image)
	
func _process(_delta: float) -> void:
	if texture_dirty:
		update_texture()
		texture_dirty = false
		
func clear_floor() -> void:
	paint_image.fill(Color("#92908A"))
	texture_dirty = true
