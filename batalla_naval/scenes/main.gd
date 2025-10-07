
extends Node2D

# Tamaño de la cuadrícula
const GRID_SIZE = 5

# Referencias a los nodos de la escena
@onready var player_grid = $PlayerGrid
@onready var enemy_grid = $EnemyGrid

func _ready():
	_setup_grids()


# --- CONFIGURACIÓN DE LAS CUADRÍCULAS ---
func _setup_grids():
	# Limpia las cuadrículas por si ya tenían contenido
	player_grid.clear()
	enemy_grid.clear()

	# Crea las celdas (botones) para ambas cuadrículas
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			# Crea celdas para el jugador
			var player_cell = preload("res://scenes/Cell.tscn").instantiate()
			player_cell.connect("cell_clicked", self, "_on_player_cell_clicked")
			player_grid.add_child(player_cell)

			# Crea celdas para el enemigo
			var enemy_cell = preload("res://scenes/Cell.tscn").instantiate()
			enemy_cell.connect("cell_clicked", self, "_on_enemy_cell_clicked")
			enemy_grid.add_child(enemy_cell)

	# Coloca barcos aleatoriamente
	_place_random_ships(player_grid, 5)
	_place_random_ships(enemy_grid, 5)


# --- COLOCAR BARCOS EN POSICIONES ALEATORIAS ---
func _place_random_ships(grid, count):
	var random = RandomNumberGenerator.new()
	random.randomize()

	var cells = grid.get_children()
	for i in range(count):
		var idx = random.randi_range(0, cells.size() - 1)
		cells[idx].has_ship = true


# --- EVENTOS DE CELDAS ---
func _on_player_cell_clicked(cell):
	if cell.has_ship:
		cell.text = "🚢"
		cell.disabled = true
	else:
		cell.text = "❌"
		cell.disabled = true


func _on_enemy_cell_clicked(cell):
	if cell.has_ship:
		cell.text = "💥"
		cell.disabled = true
	else:
		cell.text = "🌊"
		cell.disabled = true
