class_name OptionsMenu
extends Control
## Menú de pausa: mezclador ambiental, guardado y salida. Se abre con el botón o con Esc.

signal save_requested
signal load_requested
signal new_game_requested

const SaveManager = preload("res://scripts/SaveManager.gd")

@onready var mixer: SoundMixerUI = %Mixer
@onready var resume_button: Button = %ResumeButton
@onready var save_button: Button = %SaveButton
@onready var load_button: Button = %LoadButton
@onready var new_button: Button = %NewGameButton
@onready var quit_button: Button = %QuitButton
@onready var status_label: Label = %StatusLabel

var _recipe_book: RecipeBookUI
var _confirm_new: bool = false

func _ready() -> void:
	visible = false
	quit_button.visible = not OS.has_feature("web")
	resume_button.pressed.connect(close)
	save_button.pressed.connect(func() -> void: save_requested.emit())
	load_button.pressed.connect(func() -> void: load_requested.emit())
	new_button.pressed.connect(_on_new_pressed)
	quit_button.pressed.connect(func() -> void: get_tree().quit())

func setup(music_player: AudioStreamPlayer, recipe_book: RecipeBookUI) -> void:
	_recipe_book = recipe_book
	mixer.setup(music_player)

func open() -> void:
	_reset_confirm()
	status_label.text = ""
	load_button.disabled = not SaveManager.has_save()
	visible = true
	get_tree().paused = true

func close() -> void:
	visible = false
	get_tree().paused = false

func show_status(message: String) -> void:
	status_label.text = message
	load_button.disabled = not SaveManager.has_save()

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if visible:
		close()
	elif _recipe_book != null and _recipe_book.visible:
		_recipe_book.hide()
	else:
		open()
	get_viewport().set_input_as_handled()

## Pide una segunda pulsación para no perder el progreso por accidente.
func _on_new_pressed() -> void:
	if not _confirm_new:
		_confirm_new = true
		new_button.text = "¿Seguro? Pulsa otra vez"
		return
	close()
	new_game_requested.emit()

func _reset_confirm() -> void:
	_confirm_new = false
	new_button.text = "Nueva Partida"
