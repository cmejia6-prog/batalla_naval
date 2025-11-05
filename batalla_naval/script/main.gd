# scripts/MainMenu.gd
extends Control

func _ready():
	# Conectar señales de los botones (asegúrate de que los nombres coincidan)
	$VBoxContainer/PlayButton.pressed.connect(_on_play_pressed)
	$VBoxContainer/OptionButton.pressed.connect(_on_option_pressed)
	$VBoxContainer/InstructionButton.pressed.connect(_on_instruction_pressed)
	$VBoxContainer/ExitButton.pressed.connect(_on_exit_pressed)

	# Reproducir música si existe el nodo
	if has_node("Music"):
		$Music.play()


# --- FUNCIONES DE BOTONES ---

# Inicia la partida
func _on_play_pressed():
	get_tree().change_scene_to_file("res://scenes/Game.tscn")

# Abre el menú de opciones
func _on_option_pressed():
	get_tree().change_scene_to_file("res://scenes/Options.tscn")

# Muestra las instrucciones
func _on_instruction_pressed():
	get_tree().change_scene_to_file("res://scenes/Instructions.tscn")

# Cierra el juego
func _on_exit_pressed():
	get_tree().quit()
