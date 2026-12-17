extends CharacterBody2D

const JUMP_VELOCITY = -1800.0
const JUMP_LOCK_SECONDS = 2.0

var jump_lock_left := 0.0
var lock_icon: Sprite2D


func _ready() -> void:
	position.y = 500


func block_jump(peel: Sprite2D) -> void:
	jump_lock_left = JUMP_LOCK_SECONDS
	if not lock_icon:
		lock_icon = peel.duplicate()
		lock_icon.scale *= 0.5
		lock_icon.position = Vector2(0, -80)
		add_child(lock_icon)
	lock_icon.show()


func _physics_process(delta: float) -> void:
	if jump_lock_left > 0.0:
		jump_lock_left = maxf(0.0, jump_lock_left - delta)
		lock_icon.visible = jump_lock_left > 0.0
		queue_redraw()
	velocity.y += 7000 * delta
	if jump_lock_left <= 0.0 and is_on_floor() and Input.is_action_just_pressed("ui_accept"):
		velocity.y = JUMP_VELOCITY
	move_and_slide()


func _draw() -> void:
	if jump_lock_left > 0.0:
		draw_rect(Rect2(-20, -60, 40 * jump_lock_left / JUMP_LOCK_SECONDS, 4), Color("#ffda44"))
