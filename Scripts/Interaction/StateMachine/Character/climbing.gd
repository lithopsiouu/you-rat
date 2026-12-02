class_name Climbing extends State

## State for climbing.

@export var body: CharacterBody3D
@export var input: PlayerInput
@export var climb_detector: ClimbDetector

@export var climb_speed: float = 1.1

var wall_normal: Vector3
var can_climb: bool = false

func enter() -> void:
	_check_climb_area(climb_detector.target_climbing_area)
	
	if climb_detector.target_climbing_area:
		wall_normal = climb_detector.target_climbing_area.global_basis.x.normalized()
		body.up_direction = wall_normal
	
	climb_detector.target_climbing_area_changed.connect(_check_climb_area)


func _check_climb_area(area: Area3D) -> void:
	if area == null:
		_stop_climbing()
	else:
		can_climb = true


func update(_delta: float) -> void:
	if can_climb:
		move(input.move_dir)

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("return"):
		_stop_climbing()


## Sets [RigidBody3D.velocity] to [param dir] times [param speed].
func move(dir: Vector2) -> void:
	var move_vel: Vector3 = Vector3(dir.x, 0.0, dir.y) * climb_speed
	
	if body.is_on_floor() == false:
		move_vel = Vector3(0, -4.0, 0)
	
	var angle = wall_normal.angle_to(Vector3.UP)
	var axis = Vector3.UP.cross(wall_normal).normalized()
	move_vel = move_vel.rotated(axis, angle)
	
	
	body.velocity = move_vel
	
	body.move_and_slide()


func _stop_climbing() -> void:
	if body.up_direction != Vector3.UP:
		body.up_direction = Vector3.UP
		body.move_and_slide()
	
	can_climb = false
	
	if body.is_on_floor():
		
		if input.move_dir.length() > 0.0:
			state_machine.change_state("walking")
			
		else:
			state_machine.change_state("idle")
			
	else:
		state_machine.change_state("falling")

func exit() -> void:
	body.up_direction = Vector3.UP
