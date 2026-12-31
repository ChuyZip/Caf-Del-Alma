class_name MainCafeController
extends Node2D

const AudioLib = preload("res://scripts/AudioLibrary.gd")
const SaveManager = preload("res://scripts/SaveManager.gd")

@onready var customer_manager: CustomerManager = %CustomerManager
@onready var counter_station: CounterStation = %CounterStation
@onready var recipe_book: RecipeBookUI = %RecipeBook
@onready var night_shop: NightShopUI = %NightShop

@onready var options_menu: OptionsMenu = %OptionsMenu
@onready var hud_label: Label = %HudLabel
@onready var open_book_button: Button = %OpenBookButton
@onready var options_button: Button = %OptionsButton
@onready var dialogue_panel: PanelContainer = %DialoguePanel
@onready var dialogue_label: TypewriterLabel = %DialogueLabel

@onready var cat_sprite: Sprite2D = %CatCalicoSprite
@onready var lantern_sprite: Sprite2D = %MarigoldLanternSprite
@onready var lantern_light: PointLight2D = %ExtraLanternLight
@onready var bonsai_sprite: Sprite2D = %SakuraBonsaiSprite

var _is_final_night_done: bool = false

func _ready() -> void:
	counter_station.order_served.connect(_on_order_served)
	customer_manager.customer_arrived.connect(_on_customer_arrived)
	customer_manager.order_evaluated.connect(_on_order_evaluated)
	customer_manager.night_completed.connect(_on_night_completed)
	customer_manager.all_nights_finished.connect(_on_all_nights_finished)

	open_book_button.pressed.connect(recipe_book.toggle_book)
	options_button.pressed.connect(options_menu.open)
	options_menu.save_requested.connect(_save_game)
	options_menu.load_requested.connect(_load_game)
	options_menu.new_game_requested.connect(_new_game)
	options_menu.setup(%LofiPlayer, recipe_book)
	night_shop.continue_to_next_night.connect(_on_continue_next_night)
	dialogue_panel.gui_input.connect(_on_dialogue_input)

	GameManager.copper_changed.connect(_update_hud)
	GameManager.night_changed.connect(_update_hud)
	GameManager.decor_unlocked.connect(func(_id: String) -> void: _sync_decor())

	_bind_station_buttons()
	_sync_decor()
	_update_hud(0)
	_setup_audio()
	# La primera noche arranca aquí, con las señales y los sonidos ya listos.
	customer_manager.start_night(GameManager.current_night)

func _setup_audio() -> void:
	(%BellSfxPlayer as AudioStreamPlayer).stream = AudioLib.get_stream("bell")
	(%CupSfxPlayer as AudioStreamPlayer).stream = AudioLib.get_stream("cup")
	(%ServeSfxPlayer as AudioStreamPlayer).stream = AudioLib.get_stream("serve")
	_start_loop(%RainLoopPlayer, "rain_loop")
	_start_loop(%OvenLoopPlayer, "oven_loop")

func _start_loop(player: AudioStreamPlayer, id: String) -> void:
	player.stream = AudioLib.get_stream(id, true)
	player.play()

func _bind_station_buttons() -> void:
	%BtnPanMuerto.pressed.connect(func() -> void: counter_station.select_bread_by_id(OrderData.BreadType.PAN_DE_MUERTO))
	%BtnConcha.pressed.connect(func() -> void: counter_station.select_bread_by_id(OrderData.BreadType.CONCHA))
	%BtnMochi.pressed.connect(func() -> void: counter_station.select_bread_by_id(OrderData.BreadType.MOCHI))
	%BtnTaiyaki.pressed.connect(func() -> void: counter_station.select_bread_by_id(OrderData.BreadType.TAIYAKI))
	%BtnChocolate.pressed.connect(func() -> void: counter_station.select_drink_by_id(OrderData.DrinkType.CHOCOLATE_CALIENTE))
	%BtnCafeEspiritual.pressed.connect(func() -> void: counter_station.select_drink_by_id(OrderData.DrinkType.CAFE_ESPIRITUAL))

func _on_customer_arrived(_order: OrderData) -> void:
	counter_station.clear_tray()
	counter_station.set_station_locked(false)

func _on_order_served(bread: OrderData.BreadType, drink: OrderData.DrinkType) -> void:
	customer_manager.evaluate_delivery(bread, drink)

func _on_order_evaluated(_is_perfect: bool, _coins: int) -> void:
	counter_station.set_station_locked(true)

func _on_night_completed(_night: int) -> void:
	counter_station.set_station_locked(true)
	_is_final_night_done = false
	night_shop.open_shop(false)

func _on_all_nights_finished() -> void:
	counter_station.set_station_locked(true)
	_is_final_night_done = true
	night_shop.open_shop(true)

func _on_continue_next_night() -> void:
	if _is_final_night_done:
		_new_game()
	elif GameManager.advance_night():
		customer_manager.start_night(GameManager.current_night)

func _new_game() -> void:
	GameManager.reset_game()
	_restart_from(0)

func _save_game() -> void:
	var ok: bool = SaveManager.write(GameManager.current_night, customer_manager.get_save_index(),
			GameManager.copper, GameManager.get_unlocked_ids())
	options_menu.show_status("Partida guardada." if ok else "No se pudo guardar.")

func _load_game() -> void:
	var data: Dictionary = SaveManager.read()
	if data.is_empty():
		options_menu.show_status("El archivo de guardado está dañado.")
		return
	GameManager.apply_state(int(data["night"]), int(data["copper"]), data["decor"])
	_restart_from(int(data["customer_index"]))
	options_menu.close()

func _restart_from(customer_index: int) -> void:
	night_shop.visible = false
	recipe_book.hide()
	counter_station.clear_tray()
	_sync_decor()
	customer_manager.start_night(GameManager.current_night, customer_index)

## Un clic en el diálogo completa el texto.
func _on_dialogue_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and dialogue_label.is_typing():
		dialogue_label.skip()

func _sync_decor() -> void:
	cat_sprite.visible = GameManager.is_decor_unlocked("cat_calico")
	var has_lantern: bool = GameManager.is_decor_unlocked("marigold_lantern")
	lantern_sprite.visible = has_lantern
	lantern_light.visible = has_lantern
	bonsai_sprite.visible = GameManager.is_decor_unlocked("sakura_bonsai")

func _update_hud(_val: int) -> void:
	hud_label.text = "Noche %d / %d   |   Cobre: %d" % [GameManager.current_night, GameManager.MAX_NIGHTS, GameManager.copper]
