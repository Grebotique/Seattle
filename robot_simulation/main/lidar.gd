extends Node3D

@export var rotation_speed = 12 * TAU #rad/s
@export var sample_frequency = 4000 #sample/s
@export var maximum_range = 12 #meters
var angle = 0 #Angle at last loop
var last_sample_angle = 0 #Angle of the last sample taken
@onready var moving_part :Node3D = %moving_part
var last_physics_process_time :int = 0

class lidar_point:
	var angle_local:float
	var distance:float
	var intensity:float

signal on_lidar_data(point:Array[lidar_point])

func _physics_process(delta: float) -> void:
	var new_angle : float = angle + delta * rotation_speed
	var angle_per_point : float = rotation_speed / sample_frequency # rad/sample
	var num_samples_here : int = (new_angle - last_sample_angle) / angle_per_point
	var new_sample_angle = last_sample_angle + num_samples_here * angle_per_point
	var space := get_world_3d().direct_space_state
	var basis = global_basis
	var hit_points = []
	for i in num_samples_here:
		var angle :float = lerpf(last_sample_angle, new_sample_angle, (i+1.0)/(num_samples_here))
		var direction_local = Vector2.from_angle(angle)
		var direction3d_local = Vector3(direction_local.x, 0, direction_local.y)
		var direction_global = global_basis * direction3d_local
		var query = PhysicsRayQueryParameters3D.create(global_position, global_position + direction3d_local * maximum_range)
		var result = space.intersect_ray(query)
		var point = lidar_point.new()
		point.angle_local = angle
		point.intensity = 1
		if result:
			point.distance = global_position.distance_to(result.position)
		else:
			point.distance = maximum_range
		hit_points.push_back(point)
	on_lidar_data.emit(hit_points)
	last_sample_angle = fposmod(new_sample_angle, TAU)
	angle = fposmod(new_angle, TAU)
	last_physics_process_time = Time.get_ticks_usec()

func _process(delta: float) -> void:
	var dt = (Time.get_ticks_usec() - last_physics_process_time) / 1e6
	if moving_part:
		moving_part.rotation.y = angle + dt * rotation_speed
