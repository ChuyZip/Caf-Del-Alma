extends Node

signal petals_changed(new_amount: int)
signal night_changed(night_number: int)
signal decor_unlocked(decor_id: String)
signal extra_track_unlocked
signal game_completed
signal game_reset

const MAX_NIGHTS: int = 5
const CUSTOMERS_PER_NIGHT: int = 3

var current_night: int = 1

var petals: int = 10:
	set(value):
		petals = max(0, value)
		petals_changed.emit(petals)

var unlocked_decor: Dictionary = {
	"cat_calico": false,
	"lofi_radio": true,
	"marigold_lantern": false,
	"sakura_bonsai": false
}

var decor_costs: Dictionary = {
	"cat_calico": 25,
	"marigold_lantern": 30,
	"sakura_bonsai": 40
}

func reset_game() -> void:
	current_night = 1
	petals = 10
	unlocked_decor = {
		"cat_calico": false,
		"lofi_radio": true,
		"marigold_lantern": false,
		"sakura_bonsai": false
	}
	night_changed.emit(current_night)
	game_reset.emit()

func add_petals(amount: int) -> void:
	petals += amount

func is_decor_unlocked(decor_id: String) -> bool:
	return unlocked_decor.get(decor_id, false)

func get_decor_cost(decor_id: String) -> int:
	return int(decor_costs.get(decor_id, 999))

func buy_decor(decor_id: String) -> bool:
	if is_decor_unlocked(decor_id):
		return false
	var cost: int = get_decor_cost(decor_id)
	if petals < cost:
		return false
	petals -= cost
	unlocked_decor[decor_id] = true
	decor_unlocked.emit(decor_id)
	if decor_id == "sakura_bonsai":
		extra_track_unlocked.emit()
	return true

func advance_night() -> bool:
	if current_night >= MAX_NIGHTS:
		game_completed.emit()
		return false
	current_night += 1
	night_changed.emit(current_night)
	return true
