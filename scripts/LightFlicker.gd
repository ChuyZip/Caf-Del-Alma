extends Node2D
## Oscilación suave de todas las PointLight2D hijas.

@export var amount: float = 0.14

var _lights: Array[PointLight2D] = []
var _base: Array[float] = []
var _time: float = 0.0

func _ready() -> void:
	for child: Node in get_children():
		if child is PointLight2D:
			_lights.append(child as PointLight2D)
			_base.append((child as PointLight2D).energy)

func _process(delta: float) -> void:
	_time += delta
	for i: int in _lights.size():
		var wave: float = sin(_time * 2.3 + i * 1.7) * 0.65 + sin(_time * 6.1 + i * 3.1) * 0.35
		_lights[i].energy = _base[i] * (1.0 + wave * amount)
