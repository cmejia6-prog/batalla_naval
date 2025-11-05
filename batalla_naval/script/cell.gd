# res://script/cell.gd
extends Button
# Cada celda es un botón cuadrado clickeable dentro del tablero

# Señal que se enviará al Board cuando el jugador haga clic
signal clicked(pos : Vector2i)

# Posición de la celda dentro de la grilla (la define Board.gd)
var grid_pos : Vector2i = Vector2i.ZERO

# Colores básicos
var normal_color = Color(0.2, 0.5, 0.8)
var hit_color = Color(1, 0, 0)
var miss_color = Color(0.4, 0.4, 0.4)

func _ready() -> void:
	# Configurar apariencia inicial
	text = "" # sin texto
	disabled = false
	self_modulate = normal_color
	# Conectar el evento de clic
	connect("pressed", Callable(self, "_on_pressed"))

# ------------------------------
# Cuando se hace clic en la celda
# ------------------------------
func _on_pressed() -> void:
	if disabled:
		return
	# Emitimos al Board la señal con nuestra posición
	emit_signal("clicked", grid_pos)

# ------------------------------
# Cambiar color a "hit" (barco alcanzado)
# ------------------------------
func mark_hit() -> void:
	self_modulate = hit_color
	disabled = true

# ------------------------------
# Cambiar color a "miss" (agua)
# ------------------------------
func mark_miss() -> void:
	self_modulate = miss_color
	disabled = true
