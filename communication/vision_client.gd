extends Resource
class_name vision_connection_client

@export var hostname :String = "":
	set(new_hostname):
		hostname = new_hostname
		_init()
@export var port :int = -1:
	set(new_port):
		port = new_port
		_init()
@export var host : robot_connection_host:
	set(new_host):
		host = new_host
		_init()
const ptype = preload("res://communication/connection_host.gd")
var peer :ptype.Peer = null

const proto = preload("res://protoc/gd_ocv.gd")
var callbacks : Dictionary[proto.ocv_gd.DataCase, Array]= {}

func on_disconnect():
	print("Connecting signals...")
	peer = host.connect_to_host(hostname, port)
	peer.disconnected.connect(on_disconnect)
	peer.packet_received.connect(on_packet)

func on_packet(packet_bytes: PackedByteArray):
	var packet = proto.ocv_gd.new()
	packet.from_bytes(packet_bytes)
	var callbacks = callbacks.get(packet.get_data_case())
	if callbacks != null:
		for callback in callbacks:
			callback.call_deferred(packet)
	else:
		print("Missing callback for data case %d" % packet.get_data_case())

func _init() -> void:
	if host != null && port != -1 && hostname != "":
		on_disconnect()

func register_callback(callback : Callable, type: proto.ocv_gd.DataCase):
	(callbacks.get_or_add(type, []) as Array[Callable]).push_back(callback)

func send_packet(packet: proto.gd_ocv):
	var packet_bytes = packet.to_bytes()
	host.send_packet(packet_bytes, peer)
