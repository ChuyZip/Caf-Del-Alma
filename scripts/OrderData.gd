class_name OrderData
extends Resource

enum BreadType {
	PAN_DE_MUERTO,
	CONCHA,
	MOCHI,
	TAIYAKI
}

enum DrinkType {
	CHOCOLATE_CALIENTE,
	CAFE_ESPIRITUAL
}

@export var order_id: String = ""
@export var menu_name: String = ""
@export var visitor_name: String = ""
@export var visitor_id: String = "kitsune_courier"
@export var night_number: int = 1
@export var bread: BreadType = BreadType.PAN_DE_MUERTO
@export var drink: DrinkType = DrinkType.CHOCOLATE_CALIENTE
@export var petal_reward: int = 15

@export_multiline var recipe_hint: String = ""
@export_multiline var greeting_clue: String = ""
@export_multiline var perfect_reaction: String = ""
@export_multiline var okay_reaction: String = ""
