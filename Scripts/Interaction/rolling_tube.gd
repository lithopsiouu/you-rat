class_name RollingTube extends RigidBody3D
## A cylinder that rolls along one axis that can be entered by an NPC at either end.

var _held_character: CharacterBody3D ## Character "held" within tube.
var _character_state_machine: StateMachine ## [StateMachine] of the [param _held_character].
var _gim_cam: GimbalCamera ## [GimbalCamera] of the [b]player[/b].
var _char_inpt: PlayerInput ## Input of the player.
var inpt_vec3: Vector3 = Vector3.ZERO ## Input of the player as a [Vector3].
var right_vector: Vector3 = Vector3.RIGHT ## Vector that points to the [b]right[/b] of the tube.
var front_vector: Vector3 = Vector3.FORWARD ## Vector that points [b]forward[/b] to the tube.

signal character_entered ## Emitted when a [CharacterBody3D] has entered the [RollingTube].
signal character_exited ## Emitted when a [CharacterBody3D] has exited the [RollingTube].

@export_category("Settings")

@export_group("Connections")
@export var entrance: Interactable
@export var exit: Interactable
@export var dolly: Node3D ## Node3D that holds the [param _gim_cam]. Used to move the [b]camera[/b] along the [RollingTube].

@export_group("Rolling")
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var can_roll: bool = true ## If the [RollingTube] can move.
@export var force: float = 1.0 ## Speed of the [RollingTube].

@export_group("Exiting")
@export var exit_time: float = 0.2 ## Time it takes to "move" from the center to either end.
@export var exit_distance: float = 0.8 ## Amount to multiply exit distance by.
@export_range(0.0, 1.0, 0.01) var exit_direction_similarity: float = 0.9 ## Amount of input direction similarity to either exit direction to begin exiting.
var exit_timer: Timer ## Tracks time of exit.

var ends_distance: float = 0.0 ## Distance between [param entrance] and [exit] calculated at [method Node._ready].

func _ready() -> void:
	ends_distance = entrance.global_position.distance_to(exit.global_position)
	exit_timer = Timer.new()
	exit_timer.one_shot = true
	exit_timer.wait_time = exit_time
	add_child(exit_timer)
	
	
	entrance.interaction_completed.connect(_try_enter_body.bind(entrance))
	exit.interaction_completed.connect(_try_enter_body.bind(exit))
	
	exit_timer.timeout.connect(_visualize_exit)

func _try_enter_body(interactor: Interactor, area: Interactable) -> void:
	_held_character = interactor.owner
	_gim_cam = _held_character.find_child("GimbalCamera")
	
	if _held_character != null:
		_char_inpt = _held_character.find_child("PlayerInput")
	
	if _gim_cam != null: _retarget_cam(dolly, true)
	
	_held_character.visible = false
	
	character_entered.emit(_held_character)
	
	if _try_get_state_machine():
		_character_state_machine.change_state("blocked")


# @hack implement better, make rolling more responsive
func _input(event: InputEvent) -> void:
	if _held_character:
		right_vector = Vector3.RIGHT.rotated(Vector3.UP, global_rotation.y)
		front_vector = Vector3.FORWARD.rotated(Vector3.UP, global_rotation.y)
		#print(front_vector)
		
		if _char_inpt:
			if _char_inpt.move_dir.length() > 0.0:
				inpt_vec3 = Vector3(_char_inpt.move_dir.x, 0.0, _char_inpt.move_dir.y)
				
				if abs(inpt_vec3.dot(front_vector)) > exit_direction_similarity:
					if exit_timer.time_left <= 0.0:
						# @todo add dolly zoom here
						exit_timer.start()
				
				elif abs(inpt_vec3.dot(right_vector)) > (1 - exit_direction_similarity):
					apply_impulse(right_vector * force * inpt_vec3)
			
			else:
				exit_timer.stop()
		
		if Input.is_action_just_pressed("return"):
			_exit_tube(exit)


func _get_input_dot_to_exit() -> float:
	return inpt_vec3.dot(front_vector)


func _get_input_dot_to_move() -> float:
	return inpt_vec3.dot(right_vector)


func _try_get_state_machine() -> bool:
	_character_state_machine = _held_character.find_child("StateMachine")
	
	return _character_state_machine != null


## Sets the [b]parent[/b] and [b]zoom extents[/b] of the [param _gim_cam].
func _retarget_cam(target: Node3D, tube_cam_extents: bool) -> void:
	_gim_cam.set_new_target(target, false)
	
	if tube_cam_extents:
		_gim_cam.set_zoom_extents("in_tube")
	else:
		_gim_cam.set_zoom_extents("default")


func _move_dolly() -> void:
	pass

func _visualize_exit() -> void:
	if _get_input_dot_to_exit() < 0.0:
		_exit_tube(entrance)
	else:
		_exit_tube(exit)


func _exit_tube(area: Interactable) -> void:
	var exit_dir: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, global_rotation.y) * exit_distance
	
	character_exited.emit(_held_character)
	if area.name == "TubeStart":
		_held_character.global_position = area.global_position - exit_dir
	else:
		_held_character.global_position = area.global_position + exit_dir
	
	_held_character.visible = true
	
	_retarget_cam(_held_character, false)
	_character_state_machine.change_state("Falling")
	_held_character.force_update_transform()
	
	_held_character = null
	_character_state_machine = null
	_char_inpt = null
