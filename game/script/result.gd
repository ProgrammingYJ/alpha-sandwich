extends Node2D


func _ready() -> void:
	for i in range(len(Global.sauce)):
		var sau = preload("res://tscns/object.tscn").instantiate()
		sau.run = false
		sau.set_image(Global.sauce[i])
		add_child(sau)
		sau.position.y = 350
		sau.position.x = 450 + 100*i

	for i in range(len(Global.ingredient)):
		var ing = preload("res://tscns/object.tscn").instantiate()
		ing.run = false
		ing.set_image(Global.ingredient[i])
		add_child(ing)
		ing.position.y = 450
		ing.position.x = 450 + 100*i


func _on_button_button_down() -> void:
	get_tree().change_scene_to_file("res://tscns/opening.tscn")
