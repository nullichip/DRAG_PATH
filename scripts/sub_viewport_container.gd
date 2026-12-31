extends SubViewportContainer

@onready var frame_3d = $SubViewport/FramePane3D
@onready var camera = $SubViewport/Camera3D

var is_dragging = false

# Zoom settings 
@export var zoom_speed: float = 0.3
@export var min_zoom: float = 1.5  # Closest the camera can get
@export var max_zoom: float = 6.0  # Farthest the camera can go

func _input(event):
	if event is InputEventMouseButton:
		# Left click to spin
		if event.button_index == MOUSE_BUTTON_LEFT:
			is_dragging = event.pressed
			if not is_dragging:
				stretch_shrink = 3

		# Scroll wheel to zoom in and out
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			zoom_camera(-zoom_speed)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			zoom_camera(zoom_speed)

	if event is InputEventMouseMotion and is_dragging:
		frame_3d.rotate_y(event.relative.x * 0.01)
		frame_3d.rotate_x(event.relative.y * 0.01)
		stretch_shrink = 3
		
	#Test to turn lilac
#	if event is InputEventMouseButton: 
#		if event.button_index == MOUSE_BUTTON_LEFT:
#			add_fragment(true)

func zoom_camera(amount: float):
	camera.position.z = clamp(camera.position.z + amount, min_zoom, max_zoom)
#---------------------------------------------------------------------------------------------------------------#
@onready var crystal_mesh: MeshInstance3D = $SubViewport/FramePane3D/Cube

# Cold, murky ice colors (Start / Bad track)
var ice_core = Color("#1c2838")
var ice_edge = Color("#8fb3d9")

# Comforting smoky lilac colors (Good track)
var lilac_core = Color("#2e2638")
var lilac_edge = Color("#c0b3d9")

var positive_fragments: int = 0
var total_placed: int = 0
var total_needed: float = 6.0 # 6 out of 9 positive fragments = full lilac

func _ready():
	# Start the frame as cold blue ice
	apply_crystal_color(0.0)

# Call this function whenever the player places a fragment!
func add_fragment(is_positive: bool):
	if total_placed >= 8:
		return
	total_placed += 1

	if is_positive and positive_fragments < int(total_needed):
		var old_progress = positive_fragments / total_needed
		positive_fragments += 1
		var new_progress = positive_fragments / total_needed
		
		var tween = create_tween()
		tween.tween_method(apply_crystal_color, old_progress, new_progress, 1.0)

func apply_crystal_color(progress: float):
	var mat = crystal_mesh.material_override as ShaderMaterial
	if mat:
		mat.set_shader_parameter("core_color", ice_core.lerp(lilac_core, progress))
		mat.set_shader_parameter("edge_color", ice_edge.lerp(lilac_edge, progress))
