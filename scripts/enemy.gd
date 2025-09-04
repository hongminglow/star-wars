class_name Enemy extends Area2D
@export var SPEED = 150
@export var hp = 1
@export var points = 100

signal killed(points)
signal hit

func _physics_process(delta: float) -> void:
	global_position.y += SPEED * delta

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()

func destroyed():
	queue_free()
	
func take_damage(amount):
	hp -= amount
	if hp <= 0:
		killed.emit(points)
		destroyed()
	else:
		hit.emit()

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.destroyed() 
