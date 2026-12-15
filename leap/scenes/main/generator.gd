extends Node3D

@export var main: Node3D
@export var platform: PackedScene

var platforms: Dictionary[Node3D, int]


func _ready() -> void:
	platforms.clear()
	generate()


func generate():
	var p = platform.instantiate()
	
	if platforms.is_empty():
		platforms.get_or_add(p, 0)
		add_child(p)
		return
	
	var possible_directions = [0]
	
	if platforms[platforms.keys()[-1]] == -1:
		possible_directions.append(-1)
		possible_directions.append(0)
	elif platforms[platforms.keys()[-1]] == 1:
		possible_directions.append(1)
		possible_directions.append(0)
	else:
		possible_directions.append(1)
		possible_directions.append(-1)
	
	var direction = possible_directions.pick_random()
	var distance = randf_range(2.5, 4.5)
	
	p.position = platforms.keys()[-1].position
	if direction == 0:
		p.position.z += distance
	else:
		p.position.x += distance * direction
	
	p.width = clamp(1.5 - main.score*0.025, 1.0, 1.5)
	
	platforms.get_or_add(p, direction)
	add_child(p)
