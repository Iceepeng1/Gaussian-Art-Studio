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
