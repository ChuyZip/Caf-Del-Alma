class_name CounterStation
extends Control

signal bread_selected(bread: OrderData.BreadType)
signal drink_selected(drink: OrderData.DrinkType)
signal order_served(bread: OrderData.BreadType, drink: OrderData.DrinkType)

@export var bread_textures: Dictionary = {}
@export var drink_textures: Dictionary = {}

@onready var plate_sprite: TextureRect = %PlateSprite
@onready var cup_sprite: TextureRect = %CupSprite
@onready var steam_particles: GPUParticles2D = %ServeSteamParticles
@onready var serve_button: Button = %ServeButton
@onready var clear_button: Button = %ClearButton
@onready var cup_sfx: AudioStreamPlayer = %CupSfxPlayer
@onready var serve_sfx: AudioStreamPlayer = %ServeSfxPlayer

var selected_bread: int = -1
var selected_drink: int = -1
var is_locked: bool = false

func _ready() -> void:
	_load_default_textures()
	clear_tray()
	serve_button.pressed.connect(_on_serve_pressed)
	clear_button.pressed.connect(clear_tray)

func _load_default_textures() -> void:
	var bread_paths: Dictionary = {
		OrderData.BreadType.PAN_DE_MUERTO: "res://assets/food/pan_de_muerto.png",
		OrderData.BreadType.CONCHA: "res://assets/food/concha.png",
		OrderData.BreadType.MOCHI: "res://assets/food/mochi.png",
		OrderData.BreadType.TAIYAKI: "res://assets/food/taiyaki.png"
	}
	for key in bread_paths:
		if not bread_textures.has(key) and ResourceLoader.exists(bread_paths[key]):
			bread_textures[key] = load(bread_paths[key])

	var drink_paths: Dictionary = {
		OrderData.DrinkType.CHOCOLATE_CALIENTE: "res://assets/food/chocolate_caliente.png",
		OrderData.DrinkType.CAFE_ESPIRITUAL: "res://assets/food/cafe_espiritual.png"
	}
	for key in drink_paths:
		if not drink_textures.has(key) and ResourceLoader.exists(drink_paths[key]):
			drink_textures[key] = load(drink_paths[key])

func select_bread_by_id(bread_id: int) -> void:
	if is_locked:
		return
	select_bread(bread_id as OrderData.BreadType)

func select_drink_by_id(drink_id: int) -> void:
	if is_locked:
		return
	select_drink(drink_id as OrderData.DrinkType)

func select_bread(bread_type: OrderData.BreadType) -> void:
	selected_bread = bread_type
	if bread_textures.has(bread_type):
		plate_sprite.texture = bread_textures[bread_type]
	plate_sprite.visible = true
	_animate_pop(plate_sprite)
	_play_cup_sfx()
	bread_selected.emit(bread_type)
	_update_buttons()

func select_drink(drink_type: OrderData.DrinkType) -> void:
	selected_drink = drink_type
	if drink_textures.has(drink_type):
		cup_sprite.texture = drink_textures[drink_type]
	cup_sprite.visible = true
	_animate_pop(cup_sprite)
	_play_cup_sfx()
	drink_selected.emit(drink_type)
	_update_buttons()

func clear_tray() -> void:
	selected_bread = -1
	selected_drink = -1
	plate_sprite.visible = false
	cup_sprite.visible = false
	_update_buttons()

func set_station_locked(locked: bool) -> void:
	is_locked = locked
	_update_buttons()

func _update_buttons() -> void:
	var ready_to_serve: bool = (selected_bread != -1 and selected_drink != -1)
	serve_button.disabled = is_locked or not ready_to_serve
	clear_button.disabled = is_locked or (selected_bread == -1 and selected_drink == -1)

func _on_serve_pressed() -> void:
	if is_locked or selected_bread == -1 or selected_drink == -1:
		return
	var served_bread: OrderData.BreadType = selected_bread as OrderData.BreadType
	var served_drink: OrderData.DrinkType = selected_drink as OrderData.DrinkType
	if steam_particles:
		steam_particles.restart()
		steam_particles.emitting = true
	if serve_sfx.stream:
		serve_sfx.play()
	order_served.emit(served_bread, served_drink)
	clear_tray()

func _animate_pop(target: Control) -> void:
	target.pivot_offset = target.size * 0.5
	target.scale = Vector2(0.8, 0.8)
	var tween: Tween = create_tween()
	tween.tween_property(target, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _play_cup_sfx() -> void:
	if cup_sfx and cup_sfx.stream:
		cup_sfx.pitch_scale = randf_range(0.95, 1.06)
		cup_sfx.play()
