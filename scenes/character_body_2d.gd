extends CharacterBody2D

func _ready() -> void:
	velocity = Vector2(-300,0)

func _process(delta: float) -> void:
	move_and_slide()
