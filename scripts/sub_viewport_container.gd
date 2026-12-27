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

func zoom_camera(amount: float):
	camera.position.z = clamp(camera.position.z + amount, min_zoom, max_zoom)
#---------------------------------------------------------------------------------------------------------------#
@onready var crystal_mesh: MeshInstance3D = $SubViewport/FramePane3D/Cube

# Cold, murky ice colors (Start / Bad track)
var ice_core = Color("#182f40")
var ice_edge = Color("#808bc3")

# Comforting smoky lilac colors (Good track)
var lilac_core = Color("#2e2638")
var lilac_edge = Color("#c0b3d9")

var positive_fragments: int = 0
var total_needed: float = 7.0 # 7 out of 13 positive fragments = full lilac

func _ready():
	# Start the frame as cold blue ice
	apply_crystal_color(0.0)

# Call this function whenever the player places a fragment!
func add_fragment(is_positive: bool):
	if is_positive:
		positive_fragments += 1
	
	# Calculate progress from 0.0 to 1.0
	var target_progress = clamp(positive_fragments / total_needed, 0.0, 1.0)
	
	# Smoothly "thaw" the crystal over 1 second
	var tween = create_tween()
	var current_progress = clamp((positive_fragments - (1 if is_positive else 0)) / total_needed, 0.0, 1.0)
	tween.tween_method(apply_crystal_color, current_progress, target_progress, 1.0)

func apply_crystal_color(progress: float):
	var mat = crystal_mesh.material_override as ShaderMaterial
	if mat:
		mat.set_shader_parameter("core_color", ice_core.lerp(lilac_core, progress))
		mat.set_shader_parameter("edge_color", ice_edge.lerp(lilac_edge, progress))
