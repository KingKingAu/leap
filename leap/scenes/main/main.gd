extends Node3D

var score := 0

@export var cam: Camera3D
@export var player: RigidBody3D
@export var generator: Node3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	score = 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_player_platform_change() -> void:
	create_tween().tween_property(cam, "position", Vector3(-10, 10, -10) + player.current_platform.position, 1).set_trans(Tween.TRANS_QUINT)
	
	generator.generate()
