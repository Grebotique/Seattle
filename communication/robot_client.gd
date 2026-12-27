extends connection_client
class_name robot_connection_client

const proto = preload("res://protoc/gd_esp.gd")
var callbacks : Dictionary[proto.gd_esp_packet.DataCase, Array]= {}

func on_packet(packet_bytes: PackedByteArray):
	var packet = proto.esp_gd_packet.new()
	packet.from_bytes(packet_bytes)
	var callback_case = callbacks.get(packet.get_data_case())
	if callback_case != null:
		for callback in callback_case:
			callback.call_deferred(packet)
	else:
		print("Missing callback for data case %d" % packet.get_data_case())

func register_callback(callback : Callable, type: proto.esp_gd_packet.DataCase):
	(callbacks.get_or_add(type, []) as Array[Callable]).push_back(callback)

func send_packet(packet: proto.gd_esp_packet):
	var packet_bytes = packet.to_bytes()
	host.send_packet(packet_bytes, peer)
