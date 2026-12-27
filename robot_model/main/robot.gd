extends RigidBody3D

@onready var wheels : Array[robot_wheel] = [$wheel0, $wheel1, $wheel2]

@export var rotation_torque : float = 0.2
@export var translation_torque : float = 1

func _physics_process(_delta: float) -> void:
	var move_input = Input.get_vector("right", "left", "forward", "back")
	var rotate_input = Input.get_axis("rotate_left", "rotate_right")
	var targets : Array[float]= []
	for wheelidx in wheels.size():
		var angle :float = (TAU * wheelidx) / wheels.size()
		var wheel := wheels[wheelidx]
		var wheel_vector = Vector2.from_angle(angle)
		var target = move_input.dot(wheel_vector) * translation_torque + rotate_input * rotation_torque
		wheel.set_torque(target)
		targets.push_back(target)
	#print("Targets : ", targets)
