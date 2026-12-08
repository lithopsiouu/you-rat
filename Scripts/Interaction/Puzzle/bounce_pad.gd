class_name BouncePadPath extends Area3D

## An [Area3D] that moves a [CharacterBody3D] along a [Path3D] using .

@export_group("Connections")
@export var path_follow: PathFollow3D
var path: Path3D = null
@export_group("Settings")
@export var tween_trans: Tween.TransitionType = Tween.TRANS_SINE
@export var bounce_time: float = 1.0 ## Time in [b]seconds[/b] to bounce for.
@export_group("Use Arc Peak")
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var use_arc_peak: bool = true
@export_range(0.0, 1.0, 0.05) var arc_peak = 0.5 ## Part of the peak which is the slowest.
var bouncing: bool = false

func _ready() -> void:
	#collision_layer = 0
	#collision_mask = 5
	
	path = find_child("Path3D")
	if path:
		path_follow.reparent(path, false)
	else:
		printerr(self, "No path found!")
		process_mode = Node.PROCESS_MODE_DISABLED
	
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if bouncing:
		return
	else:
		_start_bounce(body)

func _start_bounce(body: Node3D) -> void:
	bouncing = true
	
	body.reparent(path_follow)
	body.reset_physics_interpolation()
	
	var tween = create_tween()
	
	if use_arc_peak:
		tween.tween_property(path_follow, "progress_ratio", arc_peak, bounce_time * arc_peak).set_ease(
			Tween.EASE_OUT).set_trans(tween_trans)
		tween.tween_property(path_follow, "progress_ratio", 1, bounce_time * (1 - arc_peak)).set_ease(
			Tween.EASE_IN).set_trans(tween_trans)
	else:
		tween.tween_property(path_follow, "progress_ratio", 1, bounce_time).set_ease(
			Tween.EASE_OUT).set_trans(tween_trans)
	
	var sm: StateMachine = body.find_child("StateMachine")
	if sm: sm.change_state("blocked")
	
	tween.finished.connect(_end_bounce.bind(body, sm))

## Reparent the body to the scene root
func _end_bounce(body: CharacterBody3D, state_machine: StateMachine) -> void:
	bouncing = false
	body.reparent(owner)
	
	if state_machine:
		if body.is_on_floor():
			state_machine.change_state("idle")
		else:
			state_machine.change_state("falling")
	
	path_follow.progress_ratio = 0
