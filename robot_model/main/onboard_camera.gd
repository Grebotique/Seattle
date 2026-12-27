extends Camera3D

var viewport :RID
@export var use_window = true
@onready var window := $Window
@export var opencv_connection : vision_connection_client = null
@export var camera_index :int = 1
@export var CanvasSize:Vector2i = Vector2i(1280, 800):
	set(newSize):
		CanvasSize = newSize
		if window:
			window.size = newSize
var save_pictures_to_disk = false

func _ready() -> void:
	if use_window:
		viewport = window.get_viewport_rid()
	else:
		viewport = RenderingServer.viewport_create()
		RenderingServer.viewport_set_size(viewport, 720, 480)
		#RenderingServer.viewport_set_scenario(viewport, )
		window.hide()
	RenderingServer.viewport_attach_camera(viewport, get_camera_rid())
	if save_pictures_to_disk:
		DirAccess.open("user://").make_dir("onboard")
	if opencv_connection.get_state() == ENetPacketPeer.PeerState.STATE_CONNECTED:
		_on_connection()
	opencv_connection.peer.connected.connect(_on_connection)

func _process(delta: float) -> void:
	if 0:
		var numdraws = RenderingServer.viewport_get_render_info(viewport, 
			RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, 
			RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
		print("Viewport had %d draws" % numdraws)
	var texture_rid = RenderingServer.viewport_get_texture(viewport)
	var texture := RenderingServer.texture_2d_get(texture_rid)
	if save_pictures_to_disk:
		texture.save_png("user://onboard/%d.png" % Engine.get_frames_drawn())
	elif opencv_connection.get_state() == ENetPacketPeer.PeerState.STATE_CONNECTED:
		var buffer = texture.save_jpg_to_buffer()
		opencv_connection.host.send_packet(buffer, opencv_connection.peer, camera_index, ENetPacketPeer.FLAG_RELIABLE)

func _on_connection():
	print("Requesting camera object creation on OpenCV with size ", CanvasSize)
	var message = opencv_connection.proto.gd_ocv.new()
	var camsim = message.new_camera_from_simulation()
	camsim.set_vfov(deg_to_rad(fov))
	camsim.set_width(CanvasSize.x)
	camsim.set_height(CanvasSize.y)
	camsim.set_source_name(name)
	camsim.set_channel(camera_index)
	opencv_connection.send_packet(message)

func _on_window_close_requested() -> void:
	get_tree().quit()
