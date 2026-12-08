class_name GaussianGenerator
extends RefCounted

var rng := RandomNumberGenerator.new()

func _init() -> void:
	rng.randomize()
	

func generate_builtin(
	mean: Vector2 = Vector2.ZERO,
	sigma: float = 1.0
) -> Vector2:
	return Vector2(
			rng.randfn(mean.x, sigma),
			rng.randfn(mean.y, sigma)
			)
func generate_box_muller(
	mean: Vector2 = Vector2.ZERO,
	sigma: float = 1.0
	) -> Vector2:
		var u1: float = rng.randf()
		## prevent taking log of 0
		while u1<= 0.0:
			u1 = rng.randf()
			
		var u2: float = rng.randf()
		
		var radius: float = sqrt(-2.0 * log(u1))
		var theta: float = TAU * u2
		## TAU is godot's built in constant for 2pi in radians
		
		## convert polar coordinates into cartesian coordinates
		
		var z1: float = radius * cos(theta)
		var z2: float = radius * sin(theta)
		
		return mean + Vector2(z1, z2) * sigma
		## Sigma is the speet of the distribution (so this will be adjusted with pressure on the spray can)
