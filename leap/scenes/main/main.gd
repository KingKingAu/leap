extends Node3D

static var skip_start_menu := false

var score := -1

@export var cam: Camera3D
@export var player: RigidBody3D
@export var generator: Node3D

@export var score_lab: Label
@export var menu: Control
@export var text: Label
@export var score_of_round: Label
@export var highscore_lab: Label
var highscore := 0
const SAVE_PATH := "user://highscore_lab.cfg"
@export var crown: TextureRect
@export var button: Button

@export var world_env: WorldEnvironment

@export var music: AudioStreamPlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	music.play(Autoload.music_progress)
	score = -1
	
	load_highscore_lab()
	highscore_lab.text = "Best: " + str(highscore)
	
	if !skip_start_menu:
		score_lab.hide()
		menu.show()
		button.grab_focus()
		await button.pressed
	
	text.text = "GAME OVER"
	button.text = "Retry"
	highscore_lab.show()
	score_of_round.show()
	menu.hide()
	score_lab.show()

func _on_player_platform_change() -> void:
	generator.generate()
	
	var average_plat_pos = (player.current_platform.position + generator.platforms.keys()[-1].position) / 2.0
	create_tween().tween_property(cam, "position", Vector3(-10, 10, -10) + average_plat_pos, 1).set_trans(Tween.TRANS_QUINT)
	
	score += 1
	score_lab.text = str(score)
	
	if score > 0:
		player.dust.show()
	

func _on_death_body_entered(body: Node3D) -> void:
	if body == player:
		if !player.dying:
			player.die()
		
		player.collision_mask = 1
		
		await player.out_of_bounds
		
		score_of_round.text = "Score: " + str(score)
		crown.hide()
		if score > highscore:
			highscore = score
			var config := ConfigFile.new()
			config.set_value("stats", "highscore", highscore)
			config.save(SAVE_PATH)
			crown.show()
		
		highscore_lab.text = "Best: " + str(highscore)
		
		var tween = create_tween().set_trans(Tween.TRANS_QUINT).set_parallel()
		score_lab.modulate.a = 1.0
		menu.modulate.a = 0.0
		menu.show()
		tween.tween_property(score_lab, "modulate:a", 0.0, 0.5)
		tween.tween_property(menu, "modulate:a", 1.0, 0.5)
		await tween.finished
		score_lab.hide()
		
		button.grab_focus()
		await button.pressed
		
		skip_start_menu = true
		
		Autoload.music_progress = music.get_playback_position()
		get_tree().reload_current_scene()

func load_highscore_lab():
	var config := ConfigFile.new()
	var err := config.load(SAVE_PATH)
	if err == OK:
		highscore = config.get_value("stats", "highscore", 0)
