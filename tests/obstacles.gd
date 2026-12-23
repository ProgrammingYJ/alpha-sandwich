extends SceneTree

var main
var failures := 0


func _initialize() -> void:
	create_timer(20.0).timeout.connect(func(): quit(1))
	_run.call_deferred()


func _hit(tag: String, kind := "obstacle") -> void:
	var obj = load("res://tscns/object.tscn").instantiate()
	obj.type = kind
	obj.set_image(tag)
	obj.run = false
	main.add_child(obj)
	main._hit(obj)


func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)


func _state(label: String, lives: int, slots: int, tags: Array) -> void:
	_check(main.heart_num == lives, label + " 생명 수")
	_check(main.selection_num == slots, label + " 재료 칸 수")
	_check(main.selected.map(func(obj): return obj.tag) == tags, label + " 선택한 재료")
	var spreads := []
	for child in main.get_node("CharacterBody2D").get_children():
		if child.has_meta("tag") and not child.is_queued_for_deletion():
			spreads.append(child.get_meta("tag"))
	_check(spreads == tags, label + " 식빵 위 재료")


func _run() -> void:
	main = load("res://tscns/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	main.get_node("spawntimer").stop()
	_menu()
	_hit("nutella", "sauce")
	_hit("cheeze", "ingredient")
	_hit("ham", "ingredient")
	_state("시작", 3, 4, ["nutella", "cheeze", "ham"])

	_hit("mouse")
	_state("치즈를 가진 경우", 3, 4, ["nutella", "ham"])
	_hit("mouse")
	_state("치즈가 없는 경우", 2, 4, ["nutella", "ham"])
	_check(main.ingredients.count("cheeze") == 1, "치즈 재등장 목록 중복 또는 누락")

	_hit("crow")
	_state("햄을 가진 경우", 2, 4, ["nutella"])
	_hit("crow")
	_state("햄이 없는 경우", 2, 4, ["nutella"])
	_check(main.ingredients.count("ham") == 1, "햄 재등장 목록 중복 또는 누락")

	_hit("banana")
	_state("바나나 껍질", 2, 4, ["nutella"])
	var bread = main.get_node("CharacterBody2D")
	_check(is_equal_approx(bread.jump_lock_left, 2.0), "점프 제한 시간")
	_hit("hammer")
	_state("망치", 2, 3, ["nutella"])
	_hit("trashcan")
	_state("기존 쓰레기통", 1, 3, ["nutella"])

	await _frames(10)
	await _jump()
	_check(bread.is_on_floor(), "제한 중 점프 차단")
	await _frames(115)
	_check(bread.jump_lock_left <= 0.0, "점프 제한 해제")
	await _jump()
	_check(bread.velocity.y < 0, "제한 해제 후 점프 가능")
	await _frames(40)
	await _flight()
	print("장애물 테스트 실패 %d건" % failures)
	quit(1 if failures else 0)


func _menu() -> void:
	var menu = main.sauces + main.ingredients
	menu.sort()
	_check(menu == ["banana_slice", "cheeze", "corn", "cream", "ham", "ketchup", "lettuce",
		"mayonezu", "nutella", "peanut", "strawberry", "tomato"], "재료 메뉴 12종")
	for tag in menu:
		var obj = load("res://tscns/object.tscn").instantiate()
		obj.set_image(tag)
		_check(obj.get_node("Sprite2D").texture != null and obj.spread_image != null, tag + " 이미지")
		obj.free()


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _jump() -> void:
	Input.action_press("ui_accept")
	await _frames(2)
	Input.action_release("ui_accept")


func _launch(tag: String):
	var obj = load("res://tscns/object.tscn").instantiate()
	obj.type = "obstacle"
	obj.position = Vector2(1200, 500)
	obj.speed = 1200
	obj.set_image(tag)
	obj.hit.connect(main._hit)
	main.add_child(obj)
	return obj


func _flight() -> void:
	_hit("ham", "ingredient")
	var crow = _launch("crow")
	await _frames(29)
	_check(crow.position.y == 500, "까마귀 첫 높이")
	await _frames(1)
	_check(crow.position.y == 300, "0.5초 후 위로 이동")
	await _frames(30)
	_check(crow.position.y == 500, "1초 후 아래로 이동")
	await _frames(25)
	_state("까마귀와 충돌", 1, 3, ["nutella"])

	var hammer = _launch("hammer")
	await _frames(41)
	_check(hammer.position.x == 1200 and not hammer.get_node("Sprite2D").visible, "망치 예고")
	await _frames(3)
	_check(hammer.position.x < 1200 and hammer.get_node("Sprite2D").visible, "예고 후 발사")
	await _frames(35)
	await _jump()
	await _frames(35)
	_state("망치 회피", 1, 3, ["nutella"])

	_hit("tomato", "ingredient")
	_launch("hammer")
	await _frames(102)
	_check(current_scene.scene_file_path == "res://tscns/result.tscn", "마지막 빈칸 소멸 후 결과 화면")
	var global = root.get_node("Global")
	_check(global.sauce == ["nutella"] and global.ingredient == ["tomato"], "결과 재료 보존")
