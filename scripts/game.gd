extends Node2D
@export var enemy_scenes :Array[PackedScene] = []
@onready var player_spawn_pos = $PlayerSpawnPos
@onready var laser_container = $LaserContainer
@onready var enemy_spawn_timer: Timer = $EnemySpawnTimer
@onready var enemy_container: Node2D = $EnemyContainer
@onready var hud = $Menu/HUD
@onready var game_over_screen = $Menu/GameOverScreen
@onready var parallax_background: ParallaxBackground = $ParallaxBackground
@onready var laser_sound: AudioStreamPlayer2D = $Node/LaserSound
@onready var explode_sound: AudioStreamPlayer2D = $Node/ExplodeSound
@onready var hit_sound: AudioStreamPlayer2D = $Node/HitSound

var player = null
var score: = 0 :
	set(value):
		score = value
		hud.score = score
		
var high_score: = 0
var SCROLL_SPEED = 100

func _ready():
	var save_file = FileAccess.open('user://save.data',FileAccess.READ)
	if save_file != null:
		high_score = save_file.get_32()
	else:
		high_score = 0
		save_game()
		
	score = 0
	player = get_tree().get_first_node_in_group("player")
	assert(player != null)
	player.global_position = player_spawn_pos.global_position
	player.laser_shot.connect(_on_player_laser_shot)
	player.killed.connect(_on_player_killed)
	
func _process(delta):
	if Input.is_action_just_pressed("quit"):
		get_tree().quit()
	elif Input.is_action_just_pressed("reset"):
		get_tree().reload_current_scene()
	
	if enemy_spawn_timer.wait_time > 0.5:
		enemy_spawn_timer.wait_time -= delta * 0.005
	else: 
		enemy_spawn_timer.wait_time = 0.5
	
	parallax_background.scroll_offset.y += delta * SCROLL_SPEED
	if parallax_background.scroll_offset.y > 960:
		parallax_background.scroll_offset.y = 0

func _on_player_laser_shot(laser_scene, location):
	var laser = laser_scene.instantiate()
	laser_container.add_child(laser)
	laser.global_position = location
	laser_sound.play()

func _on_enemy_spawn_timer_timeout() -> void:
	var e = enemy_scenes.pick_random().instantiate()
	e.killed.connect(_on_enemy_killed)
	enemy_container.add_child(e)
	e.hit.connect(_on_enemy_hit)
	e.global_position = Vector2(randf_range(50,500) ,-50)
	
func _on_enemy_killed(points):
	hit_sound.play()
	score += points 
	if score > high_score:
		high_score = score
		
func _on_player_killed():
	explode_sound.play()
	game_over_screen.set_high_score(high_score)
	game_over_screen.set_score(score)
	save_game()
	await get_tree().create_timer(0.5).timeout
	game_over_screen.visible = true

func _on_enemy_hit():
	hit_sound.play()

func save_game():
	var save_file = FileAccess.open('user://save.data', FileAccess.WRITE)
	save_file.store_32(high_score)
