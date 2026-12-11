@tool class_name Plant extends StaticBody2D

# Eventos
signal ready_to_follow(plant: Plant)

# Referencias de escena
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var pormpt_icon: Sprite2D = $PromptIcon
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

# Variables globales
@export var plant_data: PlantData
var current_water: int = 0
var is_dead: bool = false
var leader: PlayerController
var follow_slot: int
@export var follow_speed: float = 135.0
var is_following: bool = false

# Se ejecuta al iniciarse el nodo en la escena
func _ready() -> void:
	if (plant_data == null): return

	animated_sprite.sprite_frames = plant_data.sprite_frames
	animated_sprite.play("idle")

func _physics_process(delta: float) -> void:
	if (!is_following) or leader == null: return

	var target_position: Vector2 = leader.get_trail_position(follow_slot)
	if global_position.distance_to(target_position) > 1.5:
		global_position = global_position.move_toward(target_position, follow_speed * delta)
		

func change_icon_visibility(show_icon: bool) -> void:
	if (is_dead): return

	pormpt_icon.visible = show_icon

func water_plant(water: int) -> void:
	current_water += water
	if (current_water > plant_data.max_safe_water):
		pormpt_icon.visible = false
		is_dead = true

		collision_shape.set_deferred("disabled", true)

		#animated_sprite.play("dying")
		#await animated_sprite.animation_finished

		animated_sprite.play("dead")
		animated_sprite.play("rising")
		await animated_sprite.animation_finished
		animated_sprite.play("walk")

		ready_to_follow.emit(self)

func start_following(new_leader: PlayerController, slot: int) -> void:
	leader = new_leader
	follow_slot = slot
	is_following = true