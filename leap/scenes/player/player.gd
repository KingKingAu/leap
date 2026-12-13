extends RigidBody3D

signal platform_change

@export var generator: Node3D
@export var raycasts: Array[RayCast3D]
@export var centre_ray: RayCast3D

@export var visuals: Node3D

var power := 0.0

var current_platform: StaticBody3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	
	if Input.is_action_pressed("jump") and centre_ray.is_colliding():
		power = clamp(power + delta / 1.5, 0.0, 1.0)
		visuals.scale.y = clamp(1.0 - power/2.0, 0.5, 1.0)
	
	if Input.is_action_just_released("jump") and centre_ray.is_colliding():
		
		visuals.scale.y = 1.0
		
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
		
		rotation_degrees = Vector3.ZERO
		
		if centre_ray.get_collider().is_in_group("platform"):
			if current_platform != centre_ray.get_collider():
				current_platform = centre_ray.get_collider()
				platform_change.emit()
				
				var vis_rotdeg: Vector3
				var shift_pos := Vector3.ZERO
				
				if generator.platforms[generator.platforms.keys()[-1]] == -1:
					vis_rotdeg = Vector3(0, -90, 0)
					shift_pos.z = current_platform.position.z - position.z
				elif generator.platforms[generator.platforms.keys()[-1]] == 1:
					vis_rotdeg = Vector3(0, 90, 0)
					shift_pos.z = current_platform.position.z - position.z
				else:
					vis_rotdeg = Vector3.ZERO
					shift_pos.x = current_platform.position.x - position.x
				
				var t = create_tween().set_trans(Tween.TRANS_QUINT).set_parallel()
				collision_mask = 0
				centre_ray.collision_mask = 0
				freeze = true
				t.tween_property(visuals, "rotation_degrees", vis_rotdeg, 0.5)
				t.tween_property(self, "position", position + shift_pos, 0.5)
				await t.finished
				freeze = false
				collision_mask = 1
				centre_ray.collision_mask = 1
				
	
	else:
		var number_of_collisions := 0
		
		for r in raycasts:
			if r.is_colliding():
				number_of_collisions += 1
		if number_of_collisions < 3:
			axis_lock_angular_x = false
			axis_lock_angular_y = false
			axis_lock_angular_z = false
	
	if rotation_degrees.x > 45.0 or rotation_degrees.x < -45.0 or rotation_degrees.z > 45.0 or rotation_degrees.z < -45.0:
		collision_mask = 0
		centre_ray.collision_mask = 0

	

func die():
	print("die")
