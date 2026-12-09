class_name Bouncing extends State

## State for bouncing

@export_subgroup("Connections")
@export var body: CharacterBody3D
@export var input: PlayerInput
@export var rotator: RotateToVelocity ## Node that rotates the [param body] to velocity.
@export var coyote: CoyoteTime ## Node that tracks coyote time after leaving the ground.

@export_subgroup("Falling Settings")
@export var move_influence: float = 0.0 ## Speed at which the player moves in the air.
var start_move_influence: float ## Move influence the [State] begins with.
@export var influence_return_speed: float = 1.1 ## Determines how quickly [param move_influence] returns to the value of the [Falling] [State].
@export var gravity_power: float = 12 ## Multiplies speed of when gravity takes effect

var _can_jump: bool = false ## Value that determines ability to jump in the air.
var _jump_pressed: bool = false ## Value changing to match [signal PlayerInput.jumping].

func _ready() -> void:
	start_move_influence = move_influence

func enter() -> void:
	check_valid_node(body)
	check_valid_node(input)
	check_valid_node(rotator)
	check_valid_node(coyote, true)
	
	input.jumping.connect(_set_jump_pressed)
	if coyote != null:
		coyote.coyote_changed.connect(_set_can_jump)
	
	move_influence = start_move_influence
	
	Input.start_joy_vibration(0, 0.3, 0.6, 0.1)

func physics_update(_delta: float) -> void:
	var move_dir = input.move_dir
		
	if body.is_on_floor():
		Input.start_joy_vibration(0, 0.3, 0.3, 0.1)
		
		if _get_is_moving(move_dir):
			state_machine.change_state("Walking")
			
		else:
			state_machine.change_state("Idle")
		
	else:
		move(move_dir, _delta)
		rotator.rotate(_delta)
	


func _get_is_moving(dir: Vector2) -> bool:
	return abs(dir.length()) > 0.0


## Sets [member RigidBody3D.velocity] to [param dir] times [param speed] plus [code]gravity[/code].
func move(dir: Vector2, _delta: float) -> void:
	
	var falling: Falling = state_machine.find_child("Falling")
	if falling:
		move_influence = move_toward(move_influence, falling.move_influence, _delta * influence_return_speed)
	var move_vel: Vector3 = Vector3(dir.x, 0.0, dir.y) * move_influence
	var force: Vector3 = move_vel + body.get_gravity()
	
	body.velocity = _move_vector(body.velocity, force, _delta)
	
	body.move_and_slide()

## Called when [param coyote] emits [signal CoyoteTime.coyote_changed].
func _set_can_jump(value: bool) -> void:
	_can_jump = value

## Called when [param input] emits [signal PlayerInput.jumping].
func _set_jump_pressed(value: bool) -> void:
	_jump_pressed = value

## Returns [param current] moved by [param speed] to [param target].
func _move_vector(current: Vector3, target: Vector3, speed: float) -> Vector3:
	var moved_vel: Vector3 = Vector3.ZERO
	
	moved_vel.x = move_toward(current.x, target.x, speed)
	moved_vel.y = move_toward(current.y, target.y, speed * gravity_power)
	moved_vel.z = move_toward(current.z, target.z, speed)
	
	return moved_vel
