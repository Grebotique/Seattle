@tool
extends EditorScenePostImport

func count_dominant(object:Node, collision_types:Dictionary):
	if object is PhysicsBody3D:
		collision_types[object.get_class()] = 1 + collision_types.get_or_add(object.get_class(), 0) 
	for child in object.get_children(true):
		count_dominant(child, collision_types)

func reparent_children(old_parent: Node, new_parent: Node, add_transform: Transform3D):
	var added = old_parent.get_child_count()
	var before = new_parent.get_child_count()
	while old_parent.get_child_count():
		var child : Node3D = old_parent.get_child(0)
		var next_transform = add_transform * child.transform
		old_parent.remove_child(child)
		child.owner = null
		new_parent.add_child(child)
		child.owner = new_parent
		child.transform = next_transform
	var after = new_parent.get_child_count()
	print("Reparented children of %s(%d) to %s(%d): %d children now" % [old_parent, added, new_parent, before, after])

func remove_physics(object:Node):
	for child in object.get_children():
		remove_physics(child)
	if object is PhysicsBody3D:
		var parent = object.get_parent()
		print("Removing %s for %s" % [object, parent])
		parent.remove_child(object)
		reparent_children(object, parent, object.transform)

func _post_import(scene: Node) -> Object:
	print("Post import! %d children" % scene.get_child_count(true))
	var collisionTypes = {}
	count_dominant(scene, collisionTypes)
	print(collisionTypes)
	remove_physics(scene)
	var biggest_class = collisionTypes.keys()[0]
	for key in collisionTypes:
		if collisionTypes[key] > collisionTypes[biggest_class]:
			biggest_class = key
	var new_root :PhysicsBody3D = ClassDB.instantiate(biggest_class)
	new_root.name = biggest_class
	print(new_root)
	reparent_children(scene, new_root, Transform3D.IDENTITY)
	return new_root
