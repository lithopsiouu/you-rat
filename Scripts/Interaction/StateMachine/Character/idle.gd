class_name Idle extends State

## Idle state.

@export_subgroup("Connections")
@export var body: CharacterBody3D
@export var input: PlayerInput
@export var climb_detector: ClimbDetector ## Node that detects climbable areas.

func enter() -> void:
	check_valid_node(body)
	check_valid_node(input)
	check_valid_node(climb_detector)
	
	climb_detector.target_climbing_area_changed.connect(_start_climbing) # @todo change to connect if input pressed


func _start_climbing(_area: Area3D) -> void:
	if body.velocity.y > climb_detector.max_climbable_fall_velocity:
		state_machine.change_state("climbing")


func physics_update(_delta: float) -> void:
	if input.jumping_pressed:
		state_machine.change_state("jumping")
		
	elif abs(input.move_dir.length()) > 0.0:
		state_machine.change_state("Walking")
	
	elif body.is_on_floor() == false:
		state_machine.change_state("falling")
