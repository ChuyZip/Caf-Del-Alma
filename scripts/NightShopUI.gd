class_name NightShopUI
extends Control

signal continue_to_next_night

@onready var summary_label: Label = %NightSummaryLabel
@onready var petals_label: Label = %ShopPetalsLabel
@onready var cat_btn: Button = %BuyCatButton
@onready var lantern_btn: Button = %BuyLanternButton
@onready var bonsai_btn: Button = %BuyBonsaiButton
@onready var next_night_btn: Button = %StartNextNightButton

func _ready() -> void:
	visible = false
	cat_btn.pressed.connect(func() -> void: _try_buy("cat_calico"))
	lantern_btn.pressed.connect(func() -> void: _try_buy("marigold_lantern"))
	bonsai_btn.pressed.connect(func() -> void: _try_buy("sakura_bonsai"))
	next_night_btn.pressed.connect(_on_continue_pressed)
	GameManager.petals_changed.connect(func(_p: int) -> void: refresh_ui())

func open_shop(is_final_night: bool = false) -> void:
	visible = true
	if is_final_night:
		summary_label.text = "¡Completaste las 5 Noches en Café del Alma!"
		next_night_btn.text = "Jugar de Nuevo"
	else:
		summary_label.text = "Fin de la Noche %d — Mejoras del Café" % GameManager.current_night
		next_night_btn.text = "Abrir Noche %d" % (GameManager.current_night + 1)
	refresh_ui()

func refresh_ui() -> void:
	petals_label.text = "Pétalos disponibles: %d" % GameManager.petals
	_update_item_button(cat_btn, "cat_calico", "Gato Calicó Dormido")
	_update_item_button(lantern_btn, "marigold_lantern", "Farol de Cempasúchil")
	_update_item_button(bonsai_btn, "sakura_bonsai", "Bonsái de Cerezo + Pista Radio")

func _update_item_button(btn: Button, decor_id: String, label_text: String) -> void:
	if GameManager.is_decor_unlocked(decor_id):
		btn.text = label_text + " [Colocado]"
		btn.disabled = true
	else:
		var cost: int = GameManager.get_decor_cost(decor_id)
		btn.text = "%s (%d Pétalos)" % [label_text, cost]
		btn.disabled = GameManager.petals < cost

func _try_buy(decor_id: String) -> void:
	if GameManager.buy_decor(decor_id):
		refresh_ui()

func _on_continue_pressed() -> void:
	visible = false
	continue_to_next_night.emit()
