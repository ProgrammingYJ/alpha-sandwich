extends Area2D

signal hit(obj)

const CROW_STEP = 0.5
const CROW_SPEED = 800.0
const HAMMER_WARNING = 0.7
const HAMMER_HEIGHT = 470.0

var speed = 500.0
var type
var tag
var run = true
var spread_image: Texture2D
var spread: Sprite2D
var flight_time := 0.0
var warning_left := 0.0
var crow_starts_high := false


func set_image(item: String) -> void:
	tag = item
	var sprite = $Sprite2D
	match item:
		"cheeze", "ham", "lettuce", "tomato", "banana_slice", "corn":
			sprite.texture = load("res://assets/ingredient/%s.png" % item)
			spread_image = sprite.texture
		"heart":
			sprite.texture = preload("res://assets/item/heart.png")
		"selection":
			sprite.texture = preload("res://assets/item/selctions.png")
		"trashcan":
			sprite.texture = preload("res://assets/obstacle/trashcan.png")
		"mouse":
			sprite.texture = preload("res://assets/obstacle/mouse.png")
			_fit_sprite(Rect2(291, 208, 999, 704), 80, 13)
		"crow":
			sprite.texture = preload("res://assets/obstacle/crow.png")
			_fit_sprite(Rect2(293, 65, 1033, 926), 98, -2)
			speed = CROW_SPEED
			position.y = 300 if crow_starts_high else 500
		"banana":
			sprite.texture = preload("res://assets/obstacle/banana_pills.png")
			_fit_sprite(Rect2(244, 291, 827, 703), 68, 15)
		"hammer":
			sprite.texture = preload("res://assets/obstacle/hammer.png")
			_fit_sprite(Rect2(366, 219, 605, 829), 100, 0)
			position.y = HAMMER_HEIGHT
			warning_left = HAMMER_WARNING
			sprite.hide()
		_:
			sprite.texture = load("res://assets/sauce/%s.png" % item)
			spread_image = load("res://assets/spread/spread_%s.png" % item)
			if item == "nutella":
				_fit_sprite(Rect2(298, 246, 715, 812), 84, -2)


# 새 그림의 투명 여백만 제외하고 원래 비율을 유지한다.
func _fit_sprite(region: Rect2, height: float, y: float) -> void:
	var sprite = $Sprite2D
	sprite.region_enabled = true
	sprite.region_rect = region
	sprite.position = Vector2(0, y)
	sprite.scale = Vector2.ONE * (height / region.size.y)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func _physics_process(delta: float) -> void:
	if not run:
		return
	if warning_left > 0.0:
		warning_left -= delta
		queue_redraw()
		if warning_left > 0.000001:
			return
		delta = maxf(0.0, -warning_left)
		warning_left = 0.0
		$Sprite2D.show()
	flight_time += delta
	position.x -= delta * speed
	match tag:
		"crow":
			# 0.5초마다 즉시 높이를 바꾼다. 중간 높이에서는 충돌하지 않는다.
			var step = floori((flight_time + 0.000001) / CROW_STEP)
			var high = crow_starts_high != (step % 2 == 1)
			position.y = 300 if high else 500
		"hammer":
			$Sprite2D.rotation -= TAU * 1.5 * delta


func _draw() -> void:
	if warning_left <= 0.0:
		return
	# 망치가 날아올 높이에 느낌표와 망치 모양으로 예고한다.
	var color := Color("#ffcc32") if warning_left > 0.35 else Color("#ff6250")
	draw_rect(Rect2(-151, -38, 26, 51), Color("#261e22"))
	draw_rect(Rect2(-145, -32, 14, 39), color)
	draw_rect(Rect2(-151, 14, 26, 25), Color("#261e22"))
	draw_rect(Rect2(-145, 20, 14, 13), color)
	draw_texture_rect_region($Sprite2D.texture, Rect2(-116, -35, 51, 70), $Sprite2D.region_rect)


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	if run:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if run and warning_left <= 0.0 and body is CharacterBody2D:
		run = false
		hit.emit(self)
