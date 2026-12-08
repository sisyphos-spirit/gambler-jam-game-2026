extends CanvasLayer

enum estado {IDLE, SPINNING, STOPPING}

# Eventos
signal watering_finished

# Referencias de escena
@onready var button: Button = $Control/Button
@onready var tapa: TextureRect = $Control/Panel/Tapa
@onready var barra_segura: ProgressBar = $Control/HBoxContainer/NormalWaterBar
@onready var barra_maxima: ProgressBar = $Control/HBoxContainer/OverflowWaterBar

# Variables generales
@export var spin_speed: float = 400
@export var friction: float = 250
@export var max_safe_water: int = 10
@export var sector_water: Array[int] = [8, 7, 6, 5, 4, 3, 2, 1]
var estado_actual: estado = estado.IDLE
var current_speed: float = 0
var current_water: int = 0

# Se ejecuta al iniciarse el nodo en la escena
func _ready() -> void:
	button.pressed.connect(cambiar_estado)

# Se ejecuta en cada frame del juego
func _process(delta: float) -> void:
	if estado_actual == estado.SPINNING:
		tapa.rotation_degrees += current_speed * delta
	elif estado_actual == estado.STOPPING:
		tapa.rotation_degrees += current_speed * delta
		current_speed = move_toward(current_speed, 0.0, friction * delta)
		if current_speed == 0.0:
			estado_actual = estado.IDLE
			aplicar_resultado()

func cambiar_estado() -> void:
	if estado_actual == estado.IDLE:
		estado_actual = estado.SPINNING
		current_speed = spin_speed
	elif estado_actual == estado.SPINNING:
		estado_actual = estado.STOPPING

func aplicar_resultado() -> void:
	var angle: float = fposmod(tapa.rotation_degrees, 360.0)
	var sector_resultado: int = angle / 45.0
	var resultado: int = clampi(sector_resultado, 0, 7)

	current_water += sector_water[resultado]
	barra_segura.value = min(current_water, max_safe_water)
	barra_maxima.value = max(0, current_water - max_safe_water)

	watering_finished.emit()
	if current_water > max_safe_water:
		print("CRANKED TO 11!")
