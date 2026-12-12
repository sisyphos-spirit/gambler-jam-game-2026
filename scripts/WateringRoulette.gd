class_name WateringRoulette extends CanvasLayer

enum estado {IDLE, SPINNING, STOPPING, FINISHED}

# Eventos
signal watering_finished
signal spin_the_wheel

# Referencias de escena
@onready var button: Button = $Control/Button
@onready var tapa: TextureRect = $Control/Panel/Tapa
@onready var barra_segura: ProgressBar = $Control/HBoxContainer/NormalWaterBar
@onready var barra_maxima: ProgressBar = $Control/HBoxContainer/OverflowWaterBar
@onready var plant_sprite: AnimatedSprite2D = $Control/PlantSprite

# Variables globales
@export var spin_speed: float = 400
@export var friction: float = 250
@export var max_safe_water: int = 10
@export var sector_water: Array[int] = [8, 7, 6, 5, 4, 3, 2, 1]
var estado_actual: estado = estado.IDLE
var current_speed: float = 0
var current_water: int = 0
var target_plant: Plant = null

var current_ammo: int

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

func open_for_plant(plant: Plant) -> void:
	barra_maxima.visible = false
	
	target_plant = plant
	max_safe_water = target_plant.plant_data.max_safe_water
	current_water = target_plant.current_water

	plant_sprite.sprite_frames = target_plant.plant_data.sprite_frames
	plant_sprite.play("idle")

	barra_segura.max_value = max_safe_water
	barra_segura.value = min(current_water, max_safe_water)
	barra_maxima.value = max(0, current_water - max_safe_water)

	estado_actual = estado.IDLE
	current_speed = 0.0
	visible = true
	get_tree().paused = true

func close() -> void:
	target_plant = null

func cambiar_estado() -> void:
	if estado_actual == estado.IDLE:
		estado_actual = estado.SPINNING
		spin_the_wheel.emit()
		current_speed = spin_speed

	elif estado_actual == estado.SPINNING:
		estado_actual = estado.STOPPING

func aplicar_resultado() -> void:
	# Calculo el agua que cae
	var angle: float = fposmod(tapa.rotation_degrees + 38, 360.0)
	var sector_resultado: int = angle / 45.0
	var resultado: int = clampi(sector_resultado, 0, 7)

	# Aplico el resultado aqui y en el script de la planta
	target_plant.water_plant(sector_water[resultado])
	current_water += sector_water[resultado]
	barra_segura.value = min(current_water, max_safe_water)
	barra_maxima.value = max(0, current_water - max_safe_water)
	
	if current_water > max_safe_water:
		print("CRANKED TO 11!")
		barra_maxima.visible = true
		estado_actual = estado.FINISHED

		plant_sprite.play("dying")
		await plant_sprite.animation_finished
		plant_sprite.play("dead")
		await get_tree().create_timer(0.6).timeout
		visible = false
		get_tree().paused = false
		watering_finished.emit()
	elif current_ammo <= 0:
		estado_actual = estado.FINISHED
		await get_tree().create_timer(0.5).timeout
		visible = false
		get_tree().paused = false
		watering_finished.emit()

func _on_ammo_changed(ammo: int) -> void:
	current_ammo = ammo
