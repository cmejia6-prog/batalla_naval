# res://script/game.gd
extends Node2D

@onready var board_player = $BoardPlayer
@onready var board_enemy  = $BoardEnemy
@onready var turn_label   = $HUD/TurnLabel
@onready var coins_label  = $HUD/CoinsLabel

var player_turn: bool = true
var coins: int = 10

# -------------------------------------------------
# Al iniciar el juego
# -------------------------------------------------
func _ready() -> void:
	# Verificar que existan los nodos
	if not is_instance_valid(board_player):
		push_error("❌ No se encontró el nodo BoardPlayer.")
		return
	if not is_instance_valid(board_enemy):
		push_error("❌ No se encontró el nodo BoardEnemy.")
		return

	# Conectar señales
	if board_enemy.has_signal("cell_selected"):
		board_enemy.connect("cell_selected", Callable(self, "_on_enemy_cell_selected"))
	if board_player.has_signal("cell_selected"):
		board_player.connect("cell_selected", Callable(self, "_on_player_cell_selected"))

	_update_hud()
	print("🎮 Juego iniciado. Turno del jugador.")

# -------------------------------------------------
# Cuando el jugador hace clic en una celda enemiga
# -------------------------------------------------
func _on_enemy_cell_selected(board_name: String, pos: Vector2i) -> void:
	if not player_turn:
		print("⏳ No es tu turno.")
		return

	if not board_enemy.has_method("has_ship_at") or not board_enemy.has_method("mark_cell"):
		push_error("❌ El tablero enemigo no tiene los métodos esperados.")
		return

	# Determinar si hay barco en la posición
	var hit: bool = board_enemy.has_ship_at(pos)

	# Marcar la celda (tocado / agua)
	board_enemy.mark_cell(pos, hit)

	if hit:
		print("Jugador: ¡Tocado en ", pos, "!")
	else:
		print("Jugador: Agua en ", pos, ".")

	# Cambiar turno
	player_turn = false
	_update_turn_label()

	# Esperar un segundo antes del turno enemigo
	await get_tree().create_timer(1.0).timeout
	_enemy_turn()

# -------------------------------------------------
# Turno del enemigo (IA básica)
# -------------------------------------------------
func _enemy_turn() -> void:
	var rng = RandomNumberGenerator.new()
	rng.randomize()

	var tries = 0
	var max_tries = 200
	while tries < max_tries:
		var x = rng.randi_range(0, 9)
		var y = rng.randi_range(0, 9)
		var pos = Vector2i(x, y)

		var idx = y * 10 + x
		var safe_cell = null

		# Verificar que el tablero del jugador tenga celdas
		if "cells" in board_player and idx >= 0 and idx < board_player.cells.size():
			safe_cell = board_player.cells[idx]
			if safe_cell and safe_cell.disabled:
				tries += 1
				continue

		# Determinar si hay un barco y marcar la celda
		var hit = board_player.has_ship_at(pos)
		board_player.mark_cell(pos, hit)

		if hit:
			print("Enemigo: tocado en ", pos)
		else:
			print("Enemigo: falló en ", pos)
		break

	# Cambiar turno de nuevo al jugador
	player_turn = true
	_update_turn_label()

# -------------------------------------------------
# Cuando el tablero del jugador sea clickeado (futuro modo PvP)
# -------------------------------------------------
func _on_player_cell_selected(board_name: String, pos: Vector2i) -> void:
	print("📍 Clic en tablero del jugador (sin efecto en modo 1 jugador).")

# -------------------------------------------------
# Actualizar los textos del HUD
# -------------------------------------------------
func _update_hud() -> void:
	if is_instance_valid(coins_label):
		coins_label.text = "Monedas: %d" % coins
	_update_turn_label()

func _update_turn_label() -> void:
	if is_instance_valid(turn_label):
		if player_turn:
			turn_label.text = "Turno: Jugador"
		else:
			turn_label.text = "Turno: Enemigo"
