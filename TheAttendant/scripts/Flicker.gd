extends OmniLight3D

var base = 1.0
var forced = 0.0
var ambient = 0.0
var power_group = false
var dead = false
var _t = 0.0
var _next = 3.0
var _burst = 0.0

func _ready():
	base = light_energy
	_next = randf_range(2.0, 9.0)

func set_base(e):
	base = e
	light_energy = e

func _process(delta):
	if not is_visible_in_tree(): return
	if forced > 0.0:
		forced -= delta
		light_energy = base * (1.0 if randf() < 0.35 else 0.0)
		if forced <= 0.0: light_energy = base
		return
	if ambient <= 0.0 or dead: return
	_t += delta
	if _burst > 0.0:
		_burst -= delta
		light_energy = base * (1.0 if randf() < 0.45 else 0.08)
		if _burst <= 0.0: light_energy = base
	elif _t > _next:
		_t = 0.0
		_next = randf_range(3.0, 12.0) / ambient
		_burst = randf_range(0.1, 0.5)
