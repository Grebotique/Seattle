extends CollisionShape3D
class_name robot_wheel

var rigid_parent : RigidBody3D = null
var last_position : Vector3
@onready var wheel_radius : float = (shape as CylinderShape3D).radius
var accumulated_rotation :float = 0

func set_torque(torque: float):
	var torque_position : Vector3 = global_position + global_basis.x * wheel_radius
	var force_value : Vector3= global_basis.z * torque / wheel_radius;
	rigid_parent.apply_force(force_value, torque_position - rigid_parent.global_position)
	#print("Applying %s at %s" % [force_value, torque_position])

func _ready() -> void:
	var parent = get_parent()
	while parent && parent is not PhysicsBody3D:
		parent = parent.get_parent()
	rigid_parent = parent
	last_position = global_position

func _process(_delta: float) -> void:
	var delta_position := global_position - last_position
	var delta_linear = delta_position.dot(global_basis.z)
	var delta_rotation = delta_linear / (wheel_radius)
	accumulated_rotation += delta_rotation
	last_position = global_position
	$wheel.rotate_y(delta_rotation)
