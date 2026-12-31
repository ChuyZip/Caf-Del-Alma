class_name TypewriterLabel
extends RichTextLabel
## Máquina de escribir con micro-pausas en "," y "...". Respeta las etiquetas BBCode.

@export var chars_per_second: float = 45.0
@export var comma_pause: float = 0.18
@export var ellipsis_pause: float = 0.35

var _plain: String = ""
var _shown: int = 0
var _wait: float = 0.0

func _ready() -> void:
	set_process(false)

func type_text(bbcode: String) -> void:
	text = bbcode
	_plain = get_parsed_text()
	_shown = 0
	_wait = 0.0
	visible_characters = 0
	scroll_to_line(0)
	set_process(true)

func is_typing() -> bool:
	return is_processing()

func skip() -> void:
	visible_characters = -1
	set_process(false)

func _process(delta: float) -> void:
	_wait -= delta
	while _wait <= 0.0 and _shown < _plain.length():
		_wait += 1.0 / chars_per_second + _pause_after(_shown)
		_shown += 1
		visible_characters = _shown
	if _shown >= _plain.length():
		skip()

func _pause_after(i: int) -> float:
	var c: String = _plain[i]
	if c == ",":
		return comma_pause
	var next: String = _plain[i + 1] if i + 1 < _plain.length() else ""
	var closes_dots: bool = c == "." and i >= 2 and _plain.substr(i - 2, 3) == "..." and next != "."
	return ellipsis_pause if closes_dots or c == "…" else 0.0
