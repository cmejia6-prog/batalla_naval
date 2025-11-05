# res://scripts/Board.gd
extends Node2D
# Script para generar un tablero 10x10 usando una escena Cell.tscn

# Señal que se emitirá al juego principal cuando se haga clic en una celda
signal cell_selected(board_name : String, pos : Vector2i)

# Escena de la celda que usaremos para generar el tablero (arrastar o dejar preload)
@export var cell_scene : PackedScene = preload("res://scenes/cell.tscn")

# Constantes del tamaño del tablero
const GRID_W : int = 10
const GRID_H : int = 10

# Listas para guardar referencias a celdas y posiciones de barcos
var cells : Array = []
var ship_map : Dictionary = {}

func _ready() -> void:
	# Asegurarse de que el GridContainer tenga las columnas correctas
	if $Grid:
		$Grid.columns = GRID_W
	else:
		push_error("Board.gd: No se encontró el nodo 'Grid' como hijo del Board.")

	# Generar las celdas del tablero
	_generate_grid()

	# (Opcional) colocar barcos aleatorios para pruebas
	place_random_ships(5)

# ----------------------------------------------------------
# Generar tablero 10×10 con celdas clicables
# ----------------------------------------------------------
func _generate_grid() -> void:
	# Limpiar lista por si ya había contenido
	cells.clear()

	# Bucle doble para crear GRID_H filas y GRID_W columnas
	for y in range(GRID_H):
		for x in range(GRID_W):
			# Instanciar la escena de la celda
			var cell = cell_scene.instantiate()
			# Guardar la posición de la celda (coordenadas en la grilla)
			cell.grid_pos = Vector2i(x, y)
			# Conectar la señal 'clicked' del cell a este board
			cell.connect("clicked", Callable(self, "_on_cell_clicked"))
			# Añadir la celda al GridContainer para que se muestre en pantalla
			$Grid.add_child(cell)
			# Guardar referencia para accesos futuros
			cells.append(cell)

# ----------------------------------------------------------
# Cuando una celda emite clicked, re-emito al Game con el nombre del Board
# ----------------------------------------------------------
func _on_cell_clicked(pos : Vector2i) -> void:
	# 'name' es el nombre del nodo Board (ej. "player" o "enemy")
	emit_signal("cell_selected", name, pos)

# ----------------------------------------------------------
# Colocar barcos aleatoriamente (sólo para pruebas)
# ----------------------------------------------------------
func place_random_ships(count : int = 5) -> void:
	ship_map.clear()
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	var placed := 0
	while placed < count:
		var x := rng.randi_range(0, GRID_W - 1)
		var y := rng.randi_range(0, GRID_H - 1)
		var key := str(x) + "," + str(y)
		if not ship_map.has(key):
			ship_map[key] = true
			placed += 1

# ----------------------------------------------------------
# Consultar si hay barco en una posición
# ----------------------------------------------------------
func has_ship_at(pos : Vector2i) -> bool:
	return ship_map.has(str(pos.x) + "," + str(pos.y))

# ----------------------------------------------------------
# Marcar una celda visualmente como hit (true) o miss (false)
# ----------------------------------------------------------
func mark_cell(pos : Vector2i, hit : bool) -> void:
	var idx := pos.y * GRID_W + pos.x
	if idx >= 0 and idx < cells.size():
		var cell = cells[idx]
		if hit:
			# Llamamos al método del Cell para marcar hit
			if cell.has_method("mark_hit"):
				cell.mark_hit()
			# Si existía barco, lo removemos del mapa
			var key := str(pos.x) + "," + str(pos.y)
			if ship_map.has(key):
				ship_map.erase(key)
		else:
			# Marcar miss
			if cell.has_method("mark_miss"):
				cell.mark_miss()
