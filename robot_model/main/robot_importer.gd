@tool
extends EditorScenePostImport

var collision_merger = preload("res://assets/collision_merge.gd")
var change_table :Dictionary[String, Resource] = {"wheel": preload("res://robot_model/main/wheel.tscn")}

func iterate(object: Node3D):
	for key in change_table:
		if key in object.name.to_lower():
			var transform_before := object.transform
			var parent = object.get_parent()
			parent.remove_child(object)
			var replacement : Node3D = change_table[key].instantiate()
			parent.add_child(replacement)
			replacement.name = object.name
			replacement.transform = transform_before
			replacement.owner = parent
			object.owner = null
			return
	for child in object.get_children():
		iterate(child)

func _post_import(scene: Node) -> Object:
	var collmerge = collision_merger.new()
	var scene2 = collmerge._post_import(scene)
	iterate(scene2)
	return scene2
