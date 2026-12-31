class_name RecipeBookUI
extends Control

@onready var close_button: Button = %CloseBookButton
@onready var entries_label: RichTextLabel = %RecipesRichText

func _ready() -> void:
	visible = false
	close_button.pressed.connect(hide)
	_populate_recipes()

func toggle_book() -> void:
	visible = not visible

func _populate_recipes() -> void:
	entries_label.text = (
		"[b][color=#ffb347]1. Abrazo de Noviembre[/color][/b]\n"
		+ "Pan de Muerto + Chocolate Caliente\n"
		+ "[i]Pista:[/i] Nostalgia familiar, recuerdos queridos y frío profundo.\n\n"
		+ "[b][color=#ffb347]2. Serenidad Nocturna[/color][/b]\n"
		+ "Mochi Suave + Café Espiritual\n"
		+ "[i]Pista:[/i] Mente acelerada que busca silencio y calma bajo la lluvia.\n\n"
		+ "[b][color=#ffb347]3. Dulce Refugio[/color][/b]\n"
		+ "Concha + Chocolate Caliente\n"
		+ "[i]Pista:[/i] Cansancio acumulado tras una jornada pesada.\n\n"
		+ "[b][color=#ffb347]4. Chispa del Camino[/color][/b]\n"
		+ "Taiyaki Crujiente + Café Espiritual\n"
		+ "[i]Pista:[/i] Viajeros con un largo trayecto antes del alba.\n\n"
		+ "[b][color=#ffb347]5. Recuerdo Dorado[/color][/b]\n"
		+ "Pan de Muerto + Café Espiritual\n"
		+ "[i]Pista:[/i] Espíritus antiguos que buscan claridad en sus memorias.\n\n"
		+ "[b][color=#ffb347]6. Nube Tibia[/color][/b]\n"
		+ "Mochi Suave + Chocolate Caliente\n"
		+ "[i]Pista:[/i] Visitantes tímidos o pequeños espíritus empapados.\n\n"
		+ "[b][color=#ffb347]7. La Elección del Anfitrión[/color][/b]\n"
		+ "Cualquier pan + cualquier bebida\n"
		+ "[i]Pista:[/i] Para quien llega con el alba: sirve lo que tú elegirías."
	)
