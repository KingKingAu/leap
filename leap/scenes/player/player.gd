extends RigidBody3D

signal platform_change
signal out_of_bounds

@export var main: Node3D
@export var generator: Node3D
@export var raycasts: Array[RayCast3D]
@export var centre_ray: RayCast3D

@export var cam: Camera3D
@export var visuals: Node3D
@export var z: Sprite3D
@export var x: Sprite3D
@export var shadow: MeshInstance3D
var shadow_poses := [Vector3(-.165, 0, -.05), Vector3(-.2, 0, -.1), Vector3(-.15, 0, .25)]
# corresponds to facing -1 0 or 1 (so the first item is actually the 0)
var flip_tween: Tween
var current_sprite: Sprite3D

@export var dust: CPUParticles3D

@export var y_level_when_on_ground: float

@export var charge: AudioStreamPlayer
var charge_pitch_rand_shift: float
@export var jump: AudioStreamPlayer
@export var land: AudioStreamPlayer
@export var death_sound: AudioStreamPlayer

var power := 0.0

var current_platform: Node3D

var shift_pos = Vector3.ZERO

var dying := false
var falling := false

func _ready() -> void:
	power = 0.0
	current_platform = null
	shift_pos = Vector3.ZERO
	dying = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if Input.is_action_pressed("jump") and centre_ray.is_colliding() and main.score_lab.visible:
		power = clamp(power + delta / 1.5, 0.0, 1.0)
		visuals.scale.y = clamp(1.0 - power/2.0, 0.5, 1.0)
		current_platform.scale_y = visuals.scale.y
		y_level_when_on_ground = position.y
		charge.pitch_scale = 0.9 + (power * 0.8) + charge_pitch_rand_shift
		
		if !charge.playing:
			charge.play()
	
	if Input.is_action_just_released("jump") and centre_ray.is_colliding():
		charge.stop()
		charge_pitch_rand_shift = randf_range(-.2, .2)
		
		jump.pitch_scale = randf_range(.95, 1.05)
		jump.play()
		
		visuals.scale.y = 1.0
		current_platform.scale_y = visuals.scale.y
	
		shift_pos = Vector3.ZERO
		var distance = 6.0 * power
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
		
		linear_velocity = Vector3.ZERO
		apply_central_impulse(launch * mass)
		
		# flip sprite
		if power >= 0.15:
			var gravity_y = -get_gravity().y * gravity_scale
			var airtime = (2.0 * launch.y) / gravity_y
			var flip_duration = max(airtime - .05, .2)
			var target_angle
			
			if direction.z > 0 or direction.x < 0:
				target_angle = 360.0
			else:
				target_angle = -360.0
			
			if flip_tween:
				flip_tween.kill()
			current_sprite.rotation_degrees.z = 0.0
			flip_tween = create_tween().set_trans(Tween.TRANS_SINE)
			flip_tween.tween_property(current_sprite, "rotation_degrees:z", target_angle, flip_duration)
		
		power = 0.0
	
	if centre_ray.is_colliding() and !falling:
		
		z.no_depth_test = true
		x.no_depth_test = true
		
		axis_lock_angular_x = true
		axis_lock_angular_y = true
		axis_lock_angular_z = true
		
		var platform = centre_ray.get_collider().get_parent()
		
		if platform.is_in_group("platform"):
			if current_platform != platform:
				
				linear_velocity /= 1.2
				rotation_degrees = Vector3.ZERO
				angular_velocity = Vector3.ZERO
				
				current_platform = platform
				platform_change.emit()
				
				var env = current_platform.world_node.environment
				create_tween().set_trans(Tween.TRANS_QUINT).tween_property(env, "background_color", current_platform.bg_colours[current_platform.rand], 0.5)
				
				var vis_rotdeg: Vector3
				
				if generator.platforms[generator.platforms.keys()[-1]] == -1:
					vis_rotdeg = Vector3(0, -90, 0)
					shift_pos.z = current_platform.position.z - position.z
					z.visible = false
					x.visible = true
					x.flip_h = false
				elif generator.platforms[generator.platforms.keys()[-1]] == 1:
					vis_rotdeg = Vector3(0, 90, 0)
					shift_pos.z = current_platform.position.z - position.z
					z.visible = false
					x.visible = true
					x.flip_h = true
				else:
					vis_rotdeg = Vector3.ZERO
					shift_pos.x = current_platform.position.x - position.x
					z.visible = true
					x.visible = false
				var t = create_tween().set_trans(Tween.TRANS_QUINT).set_parallel()
				t.tween_property(visuals, "rotation_degrees", vis_rotdeg, 0.5)
	else:
		
		z.no_depth_test = false
		x.no_depth_test = false
		
		var number_of_collisions := 0
		
		for r in raycasts:
			if r.is_colliding():
				number_of_collisions += 1
		if number_of_collisions < 4:
			axis_lock_angular_x = false
			axis_lock_angular_y = false
			axis_lock_angular_z = false
		else:
			if !falling:
				axis_lock_angular_x = true
				axis_lock_angular_y = true
				axis_lock_angular_z = true
				rotation_degrees = Vector3.ZERO
				angular_velocity = Vector3.ZERO
	
	if rotation_degrees.x > 45.0 or rotation_degrees.x < -45.0 or rotation_degrees.z > 45.0 or rotation_degrees.z < -45.0:
		if !dying:
			die() #kills player if they trip and fall but still land on the platform
	
	# handling sprite3d rotations and facings
	var shadow_offset: Vector3
	if x.visible:
		current_sprite = x
		shadow_offset = shadow_poses[1]
		if x.flip_h:
			shadow_offset = shadow_poses[-1]
	elif z.visible:
		current_sprite = z
		shadow_offset = shadow_poses[0]
	if current_sprite and !dying and !falling:
		current_sprite.look_at(cam.global_position, Vector3.UP)
		current_sprite.rotation.z = rotation.z
	if shadow_offset:
		var ground_y: float
		if centre_ray.is_colliding():
			ground_y = centre_ray.get_collision_point().y
		else:
			ground_y = global_position.y
		shadow.global_position = Vector3(global_position.x, ground_y + 0.01, global_position.z) + shadow_offset
		shadow.global_rotation = Vector3.ZERO
	
	if position.y < y_level_when_on_ground:
		current_sprite.rotation.z = rotation.z

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	var phys_delta := state.step
	var speed  := 10.0
	
	if shift_pos.length() > 0.01:
		var move: Vector3 = shift_pos * speed * phys_delta
		state.transform.origin += move
		shift_pos -= move
	else:
		shift_pos = Vector3.ZERO

func die():
	dying = true
	collision_mask = 0
	centre_ray.collision_mask = 0

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			Input.action_press("jump")
		else:
			Input.action_release("jump")


func _on_visible_on_screen_notifier_3d_screen_exited() -> void:
	out_of_bounds.emit()
	death_sound.pitch_scale = randf_range(.5, .75)
	death_sound.play()
	if !dying:
		die()
	

func _on_body_entered(body: Node) -> void:
	falling = false
	dust.global_position = global_position
	dust.restart()
	
	land.pitch_scale = randf_range(.5, .75)
	land.play()
	

func _on_body_exited(body: Node) -> void:
	falling = true
