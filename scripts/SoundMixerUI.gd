class_name SoundMixerUI
extends VBoxContainer

const AudioLib = preload("res://scripts/AudioLibrary.gd")

@onready var lofi_slider: HSlider = %LofiSlider
@onready var rain_slider: HSlider = %RainSlider
@onready var oven_slider: HSlider = %OvenSlider
@onready var sfx_slider: HSlider = %SfxSlider
@onready var track_button: Button = %TrackSwitchButton

@export var lofi_tracks: Array[AudioStream] = []
var current_track_idx: int = 0
var lofi_player: AudioStreamPlayer

func _ready() -> void:
	_bind_slider(lofi_slider, "LoFi")
	_bind_slider(rain_slider, "Rain")
	_bind_slider(oven_slider, "Oven")
	_bind_slider(sfx_slider, "SFX")
	track_button.pressed.connect(_cycle_track)
	GameManager.extra_track_unlocked.connect(_update_track_label)
	GameManager.state_replaced.connect(_on_state_replaced)
	if lofi_tracks.is_empty():
		# La última pista de la lista es la que desbloquea el bonsái.
		lofi_tracks = [AudioLib.get_stream("lofi_01", true), AudioLib.get_stream("lofi_02", true)]
	_update_track_label()

## La escena principal entrega el reproductor de música.
func setup(player: AudioStreamPlayer) -> void:
	lofi_player = player
	_play_track(0)

func _bind_slider(slider: HSlider, bus_name: String) -> void:
	var bus_idx: int = AudioServer.get_bus_index(bus_name)
	if bus_idx == -1:
		return
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = db_to_linear(AudioServer.get_bus_volume_db(bus_idx))
	slider.value_changed.connect(func(val: float) -> void:
		if val <= 0.01:
			AudioServer.set_bus_mute(bus_idx, true)
		else:
			AudioServer.set_bus_mute(bus_idx, false)
			AudioServer.set_bus_volume_db(bus_idx, linear_to_db(val))
	)

func _cycle_track() -> void:
	_play_track((current_track_idx + 1) % _get_available_track_count())

func _play_track(index: int) -> void:
	current_track_idx = index
	if lofi_player != null and index < lofi_tracks.size() and lofi_tracks[index] != null:
		lofi_player.stream = lofi_tracks[index]
		lofi_player.play()
	_update_track_label()

func _get_available_track_count() -> int:
	if GameManager.is_decor_unlocked("sakura_bonsai"):
		return maxi(1, lofi_tracks.size())
	return maxi(1, lofi_tracks.size() - 1)

func _on_state_replaced() -> void:
	if current_track_idx >= _get_available_track_count():
		_play_track(0)
	else:
		_update_track_label()

func _update_track_label() -> void:
	track_button.text = "Pista %d" % (current_track_idx + 1)
	track_button.disabled = _get_available_track_count() <= 1
