extends Node

signal copper_changed(new_amount: int)
signal night_changed(night_number: int)
signal decor_unlocked(decor_id: String)
signal extra_track_unlocked
signal state_replaced

const MAX_NIGHTS: int = 5
const CUSTOMERS_PER_NIGHT: int = 3
const START_COPPER: int = 10

var current_night: int = 1

var copper: int = START_COPPER:
	set(value):
		copper = maxi(0, value)
		copper_changed.emit(copper)

var unlocked_decor: Dictionary = _default_decor()

var decor_costs: Dictionary = {
	"cat_calico": 25,
	"marigold_lantern": 30,
	"sakura_bonsai": 40
}

func _default_decor() -> Dictionary:
	return {"cat_calico": false, "marigold_lantern": false, "sakura_bonsai": false}

func reset_game() -> void:
	apply_state(1, START_COPPER, [])

## Sustituye el progreso completo (nueva partida o carga).
func apply_state(night: int, coins: int, decor_ids: Array) -> void:
	current_night = clampi(night, 1, MAX_NIGHTS)
	unlocked_decor = _default_decor()
	for decor_id: Variant in decor_ids:
		if unlocked_decor.has(str(decor_id)):
			unlocked_decor[str(decor_id)] = true
	copper = coins
	night_changed.emit(current_night)
	state_replaced.emit()

func get_unlocked_ids() -> Array[String]:
	var ids: Array[String] = []
	for decor_id: String in unlocked_decor:
		if unlocked_decor[decor_id]:
			ids.append(decor_id)
	return ids

func add_copper(amount: int) -> void:
	copper += amount

func is_decor_unlocked(decor_id: String) -> bool:
	return unlocked_decor.get(decor_id, false)

func get_decor_cost(decor_id: String) -> int:
	return int(decor_costs.get(decor_id, 999))

func buy_decor(decor_id: String) -> bool:
	if is_decor_unlocked(decor_id):
		return false
	var cost: int = get_decor_cost(decor_id)
	if copper < cost:
		return false
	unlocked_decor[decor_id] = true
	copper -= cost
	decor_unlocked.emit(decor_id)
	if decor_id == "sakura_bonsai":
		extra_track_unlocked.emit()
	return true

func advance_night() -> bool:
	if current_night >= MAX_NIGHTS:
		return false
	current_night += 1
	night_changed.emit(current_night)
	return true
