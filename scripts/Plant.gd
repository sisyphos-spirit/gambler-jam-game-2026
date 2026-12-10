@tool class_name Plant extends StaticBody2D

# Referencias de escena
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var pormpt_icon: Sprite2D = $PromptIcon

# Variables globales
@export var plant_data: PlantData
var current_water: int = 0
var is_dead: bool = false

# Se ejecuta al iniciarse el nodo en la escena
func _ready() -> void:
	if (plant_data == null): return

	animated_sprite.sprite_frames = plant_data.sprite_frames
	animated_sprite.play("idle")

func change_icon_visibility(show_icon: bool) -> void:
	if (is_dead): return

	pormpt_icon.visible = show_icon

func water_plant(water: int) -> void:
	current_water += water
	if (current_water > plant_data.max_safe_water):
		pormpt_icon.visible = false
		is_dead = true
		animated_sprite.play("dying")
		await animated_sprite.animation_finished
		animated_sprite.play("dead")
