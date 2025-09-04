class_name Player extends CharacterBody2D

signal laser_shot(laser_scene, location)
signal killed

@export var SPEED = 400
@export var rate_at_fire = 0.1
@onready var muzzle: Marker2D = $Muzzle

var shoot_cd := false
var laser_scene = preload('res://scenes/laser.tscn')

func _process(delta):
	if Input.is_action_pressed("shoot"):
		if !shoot_cd:
			shoot_cd = true
			shoot()
			await get_tree().create_timer(rate_at_fire).timeout
			shoot_cd = false
	elif Input.is_action_pressed("reset"):
		get_tree().reload_current_scene()

func _physics_process(delta: float) -> void :
	var direction = Vector2(Input.get_axis("move_left", "move_right"), Input.get_axis("move_up", "move_down"))
	velocity = direction * SPEED
	move_and_slide()
	global_position = global_position.clamp(Vector2.ZERO, get_viewport_rect().size)
	
func shoot():
	laser_shot.emit(laser_scene, muzzle.global_position)
	pass

func destroyed():
	killed.emit()
	queue_free()
