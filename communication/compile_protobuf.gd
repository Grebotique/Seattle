@tool

extends EditorScript

var Parser = preload("res://addons/godobuf/parser.gd")
var Util = preload("res://addons/godobuf/godobuf_util.gd")

func find_proto(path: String) -> Array[String]:
	var dir = DirAccess.open(path)
	if dir == null:
		return Array([], TYPE_STRING, "", null)
	var protos : Array[String] = []
	for subdir in dir.get_directories():
		if subdir.to_lower() in ["build", "opencv", "seattle"]:
			continue
		protos.append_array(find_proto(path + "/" + subdir))
	for file in dir.get_files():
		if file.ends_with(".proto"):
			protos.append(path + "/" + file)
	return protos

func _run() -> void:
	var parent_path = ProjectSettings.globalize_path("res://../").simplify_path()
	var protos = find_proto(parent_path)
	print(protos)
	var parser = Parser.new()
	for proto in protos:
		var filename :String = Util.extract_filename(proto)
		var gdname = filename.substr(0, filename.find(".")) + ".gd"
		if parser.work(Util.extract_dir(proto), filename, \
			"res://protoc/" + gdname, "res://addons/godobuf/godobuf_core.gd"):
			print("Compiled %s to %s correctly" % [proto, gdname])
		else:
			printerr("Failed to compile %s" % proto)
