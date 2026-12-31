class_name CustomerManager
extends Node

signal night_completed(night_number: int)
signal all_nights_finished
signal customer_arrived(order: OrderData)
signal order_evaluated(is_perfect: bool, petals_earned: int)

## Reparto fijo: 3 visitantes por noche; el Guardián del Alba solo cierra la noche 5.
const NIGHT_SCHEDULE: Array[Array] = [
	["abrazo_noviembre", "serenidad_nocturna", "dulce_refugio"],
	["chispa_camino", "nube_tibia", "abrazo_noviembre"],
	["serenidad_nocturna", "dulce_refugio", "nube_tibia"],
	["chispa_camino", "abrazo_noviembre", "serenidad_nocturna"],
	["nube_tibia", "dulce_refugio", "recuerdo_dorado"]
]

@export var all_orders: Array[OrderData] = []
@export var chars_per_second: float = 42.0

@onready var portrait_rect: TextureRect = %VisitorPortrait
@onready var visitor_name_label: Label = %VisitorNameLabel
@onready var dialogue_label: RichTextLabel = %DialogueLabel
@onready var next_button: Button = %NextCustomerButton
@onready var bell_sfx: AudioStreamPlayer = %BellSfxPlayer

var night_queue: Array[OrderData] = []
var current_index: int = 0
var active_order: OrderData
var awaiting_next: bool = false
var _typewriter_tween: Tween

func _ready() -> void:
	if all_orders.is_empty():
		_load_default_orders()
	next_button.visible = false
	next_button.pressed.connect(_on_next_pressed)

func _load_default_orders() -> void:
	var paths: Array[String] = [
		"res://resources/orders/01_abrazo_noviembre.tres",
		"res://resources/orders/02_serenidad_nocturna.tres",
		"res://resources/orders/03_dulce_refugio.tres",
		"res://resources/orders/04_chispa_camino.tres",
		"res://resources/orders/05_recuerdo_dorado.tres",
		"res://resources/orders/06_nube_tibia.tres"
	]
	for p in paths:
		if ResourceLoader.exists(p):
			var res: Resource = load(p)
			if res is OrderData:
				all_orders.append(res)

func start_night(night_number: int) -> void:
	night_queue.clear()
	current_index = 0
	awaiting_next = false
	next_button.visible = false

	if all_orders.is_empty():
		return

	var schedule: Array = NIGHT_SCHEDULE[clampi(night_number, 1, NIGHT_SCHEDULE.size()) - 1]
	for order_id: String in schedule:
		var order: OrderData = _find_order(order_id)
		if order != null:
			night_queue.append(order)
		else:
			push_error("Falta el pedido '%s' en resources/orders/" % order_id)

	_present_customer(0)

func _find_order(order_id: String) -> OrderData:
	for order: OrderData in all_orders:
		if order.order_id == order_id:
			return order
	return null

func _present_customer(index: int) -> void:
	if index >= night_queue.size():
		return
	current_index = index
	active_order = night_queue[index]
	awaiting_next = false
	next_button.visible = false

	visitor_name_label.text = active_order.visitor_name
	_set_expression("calm")
	_animate_entrance()
	_play_bell()
	_type_text(active_order.greeting_clue)
	customer_arrived.emit(active_order)

func evaluate_delivery(bread: OrderData.BreadType, drink: OrderData.DrinkType) -> void:
	if active_order == null or awaiting_next:
		return
	awaiting_next = true
	var is_perfect: bool = (bread == active_order.bread and drink == active_order.drink)
	# Sonríe solo si el pedido es el ideal; si no, se mantiene sereno.
	_set_expression("smile" if is_perfect else "calm")

	var earned: int = active_order.petal_reward if is_perfect else int(ceil(active_order.petal_reward * 0.5))
	GameManager.add_petals(earned)

	var reaction: String = active_order.perfect_reaction if is_perfect else active_order.okay_reaction
	_type_text(reaction + "
[color=#ffb347]+%d Pétalos de Cempasúchil[/color]" % earned)

	next_button.text = "Siguiente Visitante" if current_index + 1 < night_queue.size() else "Cerrar Café"
	next_button.visible = true
	order_evaluated.emit(is_perfect, earned)

func _on_next_pressed() -> void:
	if current_index + 1 < night_queue.size():
		_present_customer(current_index + 1)
	else:
		next_button.visible = false
		portrait_rect.modulate.a = 0.0
		visitor_name_label.text = "Cierre de Medianoche"
		_type_text("La lluvia amaina suavemente afuera. Es momento de preparar el café para la siguiente noche.")
		if GameManager.current_night >= GameManager.MAX_NIGHTS:
			all_nights_finished.emit()
		else:
			night_completed.emit(GameManager.current_night)

func _set_expression(mood: String) -> void:
	var specific_path: String = "res://assets/characters/%s_%s.png" % [active_order.visitor_id, mood]
	var fallback_path: String = "res://assets/characters/%s.png" % active_order.visitor_id
	if ResourceLoader.exists(specific_path):
		portrait_rect.texture = load(specific_path)
	elif ResourceLoader.exists(fallback_path):
		portrait_rect.texture = load(fallback_path)

func _animate_entrance() -> void:
	portrait_rect.modulate.a = 0.0
	var tween: Tween = create_tween()
	tween.tween_property(portrait_rect, "modulate:a", 1.0, 0.35)

func _type_text(full_text: String) -> void:
	if _typewriter_tween and _typewriter_tween.is_valid():
		_typewriter_tween.kill()
	dialogue_label.text = full_text
	dialogue_label.visible_ratio = 0.0
	var duration: float = clampf(float(full_text.length()) / chars_per_second, 0.35, 3.2)
	_typewriter_tween = create_tween()
	_typewriter_tween.tween_property(dialogue_label, "visible_ratio", 1.0, duration)

func _play_bell() -> void:
	if bell_sfx and bell_sfx.stream:
		bell_sfx.play()
