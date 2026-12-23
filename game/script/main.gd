extends Node2D

const OBJECT = preload("res://tscns/object.tscn")
const SPAWN_X = 1200.0

var heart_num = 3
var selection_num = 4
var hearts = []
var slots = []
var items = ["heart", "selection", "selection"]
var sauces = ["cream", "ketchup", "mayonezu", "peanut", "strawberry", "nutella"]
var obstacles = ["mouse", "trashcan", "crow", "banana", "hammer"]
var ingredients = ["cheeze", "ham", "lettuce", "tomato", "banana_slice", "corn"]
var selected = []
var main_time = 0.0
var next_crow_high := false


func _ready() -> void:
	Global.ingredient = []
	Global.sauce = []
	$heart.hide()
	$item_selection.hide()
	_update_counters()


func _update_counters() -> void:
	while hearts.size() > heart_num:
		hearts.pop_back().queue_free()
	while hearts.size() < heart_num:
		var icon = $heart.duplicate()
		icon.show()
		icon.position.x = 100 + 100 * hearts.size()
		hearts.append(icon)
		add_child(icon)

	while slots.size() > selection_num:
		slots.pop_back().queue_free()
	while slots.size() < selection_num:
		var slot = $item_selection.duplicate()
		slot.show()
		slot.position.x = 1052 - 100 * slots.size()
		slots.append(slot)
		add_child(slot)


func _process(delta: float) -> void:
	main_time += delta
	_update_counters()
	if heart_num <= 0 or selected.size() >= selection_num:
		for obj in selected:
			if obj.type == "sauce":
				Global.sauce.append(obj.tag)
			else:
				Global.ingredient.append(obj.tag)
		get_tree().change_scene_to_file("res://tscns/result.tscn")
		return
	for i in selected.size():
		selected[i].position = Vector2(1052 - 100 * i, 100)


func _steal_ingredient(tag: String) -> bool:
	for obj in selected:
		if obj.tag == tag:
			selected.erase(obj)
			ingredients.append(tag)
			obj.spread.queue_free()
			obj.queue_free()
			return true
	return false


func _hit(obj) -> void:
	if obj.is_queued_for_deletion() or heart_num <= 0 or selected.size() >= selection_num:
		return
	match obj.type:
		"item":
			items.erase(obj.tag)
			if obj.tag == "heart":
				heart_num += 1
			else:
				selection_num += 1
			obj.queue_free()
		"obstacle":
			match obj.tag:
				"mouse":
					if not _steal_ingredient("cheeze"):
						heart_num -= 1
				"crow":
					_steal_ingredient("ham")
				"banana":
					$CharacterBody2D.block_jump(obj.get_node("Sprite2D"))
				"hammer":
					selection_num -= 1
				"trashcan":
					heart_num -= 1
			obj.queue_free()
		_:
			selected.append(obj)
			ingredients.erase(obj.tag)
			sauces.erase(obj.tag)
			obj.spread = Sprite2D.new()
			obj.spread.texture = obj.spread_image
			obj.spread.set_meta("tag", obj.tag)
			$CharacterBody2D.add_child(obj.spread)


func obstacle_spawn() -> void:
	var choices = {"obstacle": obstacles, "ingredient": ingredients, "sauce": sauces, "item": items}
	var kinds = choices.keys().filter(func(kind): return not choices[kind].is_empty())
	var kind = kinds.pick_random()
	var tag = choices[kind].pick_random()
	if kind == "item":
		items.erase(tag)

	var obj = OBJECT.instantiate()
	obj.type = kind
	obj.position = Vector2(SPAWN_X, 500)
	var normal_speed = 1200 * (maxf(1.0, main_time) ** 0.05)
	obj.speed = normal_speed
	if tag == "crow":
		obj.crow_starts_high = next_crow_high
		next_crow_high = not next_crow_high
	obj.set_image(tag)
	obj.hit.connect(_hit)
	add_child(obj)

	# 예고 시간이나 느린 비행 때문에 다음 물체가 동시에 도착하지 않도록 한다.
	var distance = SPAWN_X - $CharacterBody2D.position.x
	var extra_time = obj.warning_left + distance / obj.speed - distance / normal_speed
	$spawntimer.start(randf_range(1.0, 1.5) + extra_time)
