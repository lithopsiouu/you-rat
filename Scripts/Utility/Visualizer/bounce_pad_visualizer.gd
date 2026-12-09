@tool
class_name BouncePadVisualizer extends Node3D

@export var parent_node: BouncePadVelocity
var ray3d: RayCast3D
var ray_dir: Vector3
var power: int

func _ready() -> void:
	if Engine.is_editor_hint() == false:
		queue_free()

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		if is_instance_valid(parent_node):
			ray_dir = parent_node.bounce_direction
			power = roundi(parent_node.bounce_strength)
			update_shape()

func update_shape() -> void:
	if get_child_count() < 1:
		ray3d = RayCast3D.new()
		ray3d.debug_shape_custom_color = Color.DARK_RED - Color(0,0,0,0.5)
		add_child(ray3d)
		ray3d.owner = get_tree().edited_scene_root
	
	if not is_instance_valid(ray3d):
		ray3d = get_child(0)
	
	#if is_instance_valid(ray3d):
	if parent_node.rotate_direction_to_pad:
		ray3d.rotation_degrees = Vector3.ZERO
	else:
		ray3d.global_rotation_degrees = Vector3.ZERO
	ray3d.target_position = ray_dir/2
	ray3d.debug_shape_thickness = power
