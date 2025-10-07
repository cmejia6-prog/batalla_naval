
extends Button

# Cada celda representa una casilla del tablero.
# Puede tener un barco o estar vacía.

var has_ship: bool = false
var is_hit: bool = false

signal cell_clicked(cell: Button)

func _ready():
	# Conecta el evento 'pressed' al método interno
	pressed.connect(_on_cell_pressed)

func _on_cell_pressed() -> void:
	if is_hit:
		return  # Evita volver a disparar en la misma celda
	is_hit = true
	emit_signal("cell_clicked", self)

	if has_ship:
		text = "💥"   # Golpe
	else:
		text = "🌊"   # Agua
