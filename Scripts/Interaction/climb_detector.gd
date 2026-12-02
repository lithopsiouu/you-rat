class_name ClimbDetector extends Area3D

@export var max_climbable_fall_velocity: float = -5.0 ## Maximum [code]y[/code] velocity that a [CharacterBody3D] can still climb at.
var climb_areas: Array[Area3D]
var target_climbing_area: Area3D

signal target_climbing_area_changed(new_area: Area3D) ## Emitted when entering/exiting areas on the [b]Climbable[/b] collision layer.

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	area_entered.connect(_climb_area_entered)
	area_exited.connect(_climb_area_exited)

func _climb_area_entered(area: Area3D) -> void:
	climb_areas.append(area)
	_update_target_climbing_area()


func _climb_area_exited(area: Area3D) -> void:
	climb_areas.erase(area)
	_update_target_climbing_area()

func _update_target_climbing_area() -> void:
	if climb_areas.size() > 0:
		target_climbing_area = climb_areas[0]
	else:
		target_climbing_area = null
	
	target_climbing_area_changed.emit(target_climbing_area)
