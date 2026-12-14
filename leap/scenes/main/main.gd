extends Node3D

var score := -1

@export var cam: Camera3D
@export var player: RigidBody3D
@export var generator: Node3D

@export var score_lab: Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	score = -1


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_player_platform_change() -> void:
	create_tween().tween_property(cam, "position", Vector3(-10, 10, -10) + player.current_platform.position, 1).set_trans(Tween.TRANS_QUINT)
	
	generator.generate()
	
	score += 1
	score_lab.text = str(score)


func _on_death_body_entered(body: Node3D) -> void:
	if body == player:
		player.die()
