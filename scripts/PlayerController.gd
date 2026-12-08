extends CharacterBody2D

# Referencias de escena
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

# Variables generales
@export var speed: float = 130
var last_direction: String = "down"


func _physics_process(_delta: float) -> void:
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	
	move_and_slide()
	update_animation(direction)

func update_animation(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		animated_sprite_2d.play("idle_" + last_direction)
	else:
		if direction.x > 0:
			last_direction = "right"
		elif direction.x < 0:
			last_direction = "left"
		if direction.y > 0:
			last_direction = "down"
		elif direction.y < 0:
			last_direction = "up"
		animated_sprite_2d.play("walk_" + last_direction)
