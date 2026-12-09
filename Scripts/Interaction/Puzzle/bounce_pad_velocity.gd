class_name BouncePadVelocity extends Area3D

## An [Area3D] that moves a [CharacterBody3D] by adding to its velocity.

@onready var direction_visualizer: RayCast3D = %DirectionVisualizer
@onready var pad: MeshInstance3D = %PadHead

@export_group("Settings")
@export var bounce_strength: float = 5.0 ## Strength of the bounce.
@export var bounce_direction: Vector3 = Vector3.UP: ## Direction the bounce happens in.
	set(dir):
		bounce_direction = dir.normalized()
@export var rotate_direction_to_pad: bool = true: ## Rotates the [param bounce_direction] to follow the pad's [b]rotation[/b].
	set(value):
		rotate_direction_to_pad = value
@export var bounce_cooldown: float = 0.6 ## Cooldown before another bounce can happen.
var bouncing: bool = false

func _ready() -> void:
	collision_layer = 0
	collision_mask = 16
	
	if rotate_direction_to_pad:
		bounce_direction = global_basis * Vector3.UP
	
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if bouncing:
		return
	else:
		_visualize_bounce()
		_start_bounce(body)


func _start_bounce(body: Node3D) -> void:
	bouncing = true
	
	if body is CharacterBody3D:
		var bounce: Vector3 = bounce_direction * bounce_strength
		body.velocity = bounce_direction * bounce_strength
		body.move_and_slide()
		
		var sm: StateMachine = body.find_child("StateMachine")
		if sm:
			sm.change_state("bouncing")
	
	await get_tree().create_timer(bounce_cooldown).timeout
	bouncing = false


func _visualize_bounce() -> void:
	pad.position.y = 0.15
	pad.scale = Vector3.ONE * 1.8
	
	var pos_tween: Tween = create_tween()
	
	pos_tween.tween_property(pad, "position:y", 0.05, bounce_cooldown).set_ease(
		Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	
	var scale_tween: Tween = create_tween()
	
	scale_tween.tween_property(pad, "scale", Vector3.ONE, bounce_cooldown).set_ease(
		Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
