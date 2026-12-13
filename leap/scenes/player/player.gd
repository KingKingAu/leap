extends RigidBody3D

signal platform_change

@export var generator: Node3D
@export var raycasts: Node3D
@export var centre_ray: RayCast3D

var power := 0.0

var current_platform: StaticBody3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	
	if Input.is_action_pressed("jump"):
		power = clamp(power + delta / 1.5, 0.0, 1.0)
	
	if Input.is_action_just_released("jump"):
		var distance = 7.5 * power
		var direction: Vector3
		
		var dir = generator.platforms[generator.platforms.keys()[-1]]
		if dir == -1:
			direction = Vector3(-1, 0, 0)
		elif dir == 1:
			direction = Vector3(1, 0, 0)
		else:
			direction = Vector3(0, 0, 1)
		
		var speed = sqrt(distance * -get_gravity().y)
		var launch_dir = (direction + Vector3.UP).normalized()
		var launch = speed * launch_dir
		
		apply_central_impulse(launch * mass)
		
		power = 0.0
	
	if centre_ray.is_colliding():
		axis_lock_angular_x = true
		axis_lock_angular_y = true
		axis_lock_angular_z = true
		
		if centre_ray.get_collider().is_in_group("platform"):
			if current_platform != centre_ray.get_collider():
				current_platform = centre_ray.get_collider()
				platform_change.emit()
	else:
		var number_of_collisions := 0
		
		for r in raycasts.get_children():
			if r.is_colliding():
				number_of_collisions += 1
		if number_of_collisions < 3:
			axis_lock_angular_x = false
			axis_lock_angular_y = false
			axis_lock_angular_z = false
	
	if rotation_degrees.x > 45.0 or rotation_degrees.x < -45.0 or rotation_degrees.z > 45.0 or rotation_degrees.z < -45.0:
		collision_mask = 0
