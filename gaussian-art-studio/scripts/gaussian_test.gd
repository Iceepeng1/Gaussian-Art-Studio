extends Node

var generator := GaussianGenerator.new()
var sample_count: int = 10000


func _ready() -> void:
	print("gaussian test started")
	_test_generator("Built-in", generator.generate_builtin)
	_test_generator("Box-Muller", generator.generate_box_muller)


func _test_generator(
	label: String,
	generate: Callable
) -> void:
	var total := Vector2.ZERO
	var total_squared := Vector2.ZERO

	for i in range(sample_count):
		var sample: Vector2 = generate.call()

		total += sample
		total_squared += sample * sample

	var mean := total / sample_count
	var variance := total_squared / sample_count - mean * mean

	var deviation := Vector2(
		sqrt(variance.x),
		sqrt(variance.y)
	)

	print("--- ", label, " ---")
	print("Samples: ", sample_count)
	print("Mean: ", mean)
	print("Standard deviation: ", deviation)
