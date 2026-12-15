extends Node3D

@export var visuals: CSGCombiner3D
var world_node: WorldEnvironment
var rand: int

var width := 1.5

var scale_y := 1.0

var colours := [
	Color("f2f2f2ff"),
	Color("6b8d51ff"),
	Color("5d82a8ff"),
	Color("617658ff"),
	Color("8f434dff"),
	Color("5a4375ff"),
]

var bg_colours := [
	Color("e1e1e0ff"),
	Color("a9c78aff"),
	Color("a1bfe0ff"),
	Color("a4b591ff"),
	Color("d58a91ff"),
	Color("b193c8ff"),
]

func _ready() -> void:
	
	var mesh = visuals.get_child(0)
	
	mesh.size = Vector3(width, 0.5, width)
	
	var mat := StandardMaterial3D.new()
	
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
	mesh.material = mat
	
	rand = randi_range(0, len(colours) - 1)
	world_node = get_parent().main.world_env
	
	mat.albedo_color = colours[rand]
	mat.albedo_color.a = 0
	
	var tween := create_tween().set_trans(Tween.TRANS_QUINT)
	tween.tween_property(mat, "albedo_color", colours[rand], 0.5)
	

func _process(_delta: float) -> void:
	visuals.scale.y = scale_y

func _on_visible_on_screen_notifier_3d_screen_exited() -> void:
	get_parent().platforms.erase(self)
	queue_free()
