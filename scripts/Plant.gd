class_name Plant extends StaticBody2D

# Referencias de escena
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var pormpt_icon: Sprite2D = $PromptIcon
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

# Variables globales
enum PlantState {ALIVE, DEAD, HARVESTED}

@export var plant_data: PlantData
var current_water: int = 0
var state: PlantState = PlantState.ALIVE

# Se ejecuta al iniciarse el nodo en la escena
func _ready() -> void:
	if (plant_data == null): return

	animated_sprite.sprite_frames = plant_data.sprite_frames
	animated_sprite.play("idle")

func change_icon_visibility(show_icon: bool) -> void:
	if (!can_interact()):
		pormpt_icon.visible = false
		return

	if state == PlantState.ALIVE:
		pormpt_icon.texture = plant_data.watering_icon
	else:
		pormpt_icon.texture = plant_data.skull_icon

	pormpt_icon.visible = show_icon

func water_plant(water: int) -> void:
	current_water += water
	if (current_water > plant_data.max_safe_water):
		pormpt_icon.texture = plant_data.skull_icon
		state = PlantState.DEAD

		#collision_shape.set_deferred("disabled", true) YA NO ES NECESARIO DESACTIVAR LA COLISIÓN

		animated_sprite.play("dead")

func harvest_soul() -> PhantomPlant:
	state = PlantState.HARVESTED
	pormpt_icon.visible = false
	
	var phantom: PhantomPlant = plant_data.phantom_plant.instantiate()
	phantom.global_position = global_position
	get_parent().add_child(phantom)

	return phantom
	

func can_interact() -> bool:
	return (state != PlantState.HARVESTED)
