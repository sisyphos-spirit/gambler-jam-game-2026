extends Node2D


@onready var player: PlayerController = $Player
@onready var watering_roulette: WateringRoulette = $WateringRoulette

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player.interact_with_plant.connect(watering_roulette.open_for_plant)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
