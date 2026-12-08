extends CanvasLayer

@onready var spray_controller = $"../SprayController"
@onready var controls = $ControlPanel/Controls

@onready var generator_selector: OptionButton = controls.get_node("GeneratorSelector")
@onready var spread_label: Label = controls.get_node("SpreadLabel")
@onready var spread_slider: HSlider = controls.get_node("SpreadSlider")
@onready var sample_label: Label = controls.get_node("SampleLabel")
@onready var sample_slider: HSlider = controls.get_node("SampleSlider")
@onready var paint_color: ColorPickerButton = controls.get_node("PaintColor")
@onready var clear_button: Button = controls.get_node("ClearButton")
@onready var compare_button: Button = controls.get_node("CompareButton")

func _ready() -> void:
	generator_selector.select(1)
	_on_generator_changed(1)
	
	generator_selector.item_selected.connect(_on_generator_changed)
	spread_slider.value_changed.connect(_on_spread_changed)
	sample_slider.value_changed.connect(_on_samples_changed)
	paint_color.color_changed.connect(_on_color_changed)
	clear_button.pressed.connect(_on_clear_pressed)
	compare_button.pressed.connect(_on_compare_pressed)
	
func _on_generator_changed(index: int) -> void:
	spray_controller.use_box_muller = (index == 1)
	
	if spray_controller.use_box_muller:
		paint_color.color = spray_controller.box_muller_color
		
	else:
		paint_color.color = spray_controller.builtin_color
	
func _on_spread_changed(value: float) -> void:
	spray_controller.spray_sigma = value
	spread_label.text = "Spread: %.2f" % value
	
func _on_samples_changed(value: float) -> void:
	spray_controller.particles_per_burst = int(value)
	sample_label.text = "Samples: %d" % int(value)
	
func _on_color_changed(color: Color) -> void:
	if spray_controller.use_box_muller:
		spray_controller.box_muller_color = color
	else:
		spray_controller.builtin_color = color
	
func _on_clear_pressed() -> void:
	
	spray_controller.clear_droplets()
	spray_controller.comparison_label.hide()
	spray_controller.canvas.clear_canvas()
	spray_controller.floor_surface.clear_floor()
	
	
func _on_compare_pressed() -> void:
	spray_controller.compare_generators()
	
