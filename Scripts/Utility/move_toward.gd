class_name MoveToward extends Component

@export var towards_node: Node3D ## Node to follow.
@export var move_speed: float = 1.0 ## Speed that the [param target] moves at.
@export var follow_rotation: bool = false ## Match the rotation of [param target] to [param towards_node].
@export var rotation_speed: float = 5.0 ## Speed that the camera rotates on the y axis at.

var arm: SpringArm3D

func _ready() -> void:
	_is_target_null(target)
	_is_target_null(towards_node)

func _process(delta: float) -> void:
	target.global_position = target.global_position.lerp(towards_node.global_position, delta * move_speed)
	
	if follow_rotation:
		if rotation_speed > 0.0:
			var from_quat = Quaternion(target.transform.basis)
			var to_quat = Quaternion(towards_node.transform.basis)
			var rotated_quat = from_quat.slerp(to_quat, delta * move_speed)
			
			target.quaternion = Basis(rotated_quat).get_rotation_quaternion()
			
			#target.rotation = target.rotation.slerp(towards_node.global_rotation, delta * rotation_speed)
		else:
			target.rotation = towards_node.global_rotation
		
