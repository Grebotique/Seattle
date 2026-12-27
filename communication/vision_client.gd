extends connection_client
class_name vision_connection_client

const proto = preload("res://protoc/gd_ocv.gd")
var callbacks : Dictionary[proto.ocv_gd.DataCase, Array]= {}

func on_packet(packet_bytes: PackedByteArray):
	var packet = proto.ocv_gd.new()
	packet.from_bytes(packet_bytes)
	var callback_case = callbacks.get(packet.get_data_case())
	if callback_case != null:
		for callback in callback_case:
			callback.call_deferred(packet)
	else:
		print("Missing callback for data case %d" % packet.get_data_case())

func register_callback(callback : Callable, type: proto.ocv_gd.DataCase):
	(callbacks.get_or_add(type, []) as Array[Callable]).push_back(callback)

func send_packet(packet: proto.gd_ocv):
	var packet_bytes = packet.to_bytes()
	host.send_packet(packet_bytes, peer)
