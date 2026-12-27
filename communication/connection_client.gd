extends Resource
class_name connection_client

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

func on_disconnect():
	if peer:
		peer.disconnected.disconnect(on_disconnect)
		peer.DNS_fail.disconnect(on_disconnect)
		peer.packet_received.disconnect(on_packet)
	print("Connecting signals...")
	peer = host.connect_to_host(hostname, port)
	peer.disconnected.connect(on_disconnect)
	peer.DNS_fail.connect(on_disconnect)
	peer.packet_received.connect(on_packet)

func on_packet(_packet_bytes: PackedByteArray):
	pass

func get_state() -> ENetPacketPeer.PeerState:
	if peer.connection:
		return peer.connection.get_state()
	return ENetPacketPeer.PeerState.STATE_DISCONNECTED

func _init() -> void:
	if host != null && port != -1 && hostname != "":
		on_disconnect()
