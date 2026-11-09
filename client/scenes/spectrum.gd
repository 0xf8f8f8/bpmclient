extends Control
# Based on https://github.com/godotengine/godot-demo-projects/tree/4.2-31d1c0c/audio/spectrum
var VU_COUNT = 30
var FREQ_MAX = 11050.0
@onready var WIDTH = self.size.x
@onready var HEIGHT = self.size.y
var HEIGHT_SCALE = 8.0
var MIN_DB = 60
var ANIMATION_SPEED = 0.1
var spectrum
var min_values = []
var max_values = []
var color =  Color("ffffff3f")
func _draw():
	var w = WIDTH / VU_COUNT
	for i in range(VU_COUNT):
		var min_height = min_values[i]
		var max_height = max_values[i]
		var height = lerp(min_height, max_height, ANIMATION_SPEED)
		
		draw_rect(
				Rect2(w * i, HEIGHT - height, w - 2, height),
				color
		)

func _process(_delta):
	WIDTH = self.size.x
	HEIGHT = self.size.y
	var data = []
	var prev_hz = 0

	for i in range(1, VU_COUNT + 1):
		var hz = i * FREQ_MAX / VU_COUNT
		var magnitude = spectrum.get_magnitude_for_frequency_range(prev_hz, hz).length()
		var energy = clampf((MIN_DB + linear_to_db(magnitude)) / MIN_DB, 0, 1)
		var height = energy * HEIGHT * HEIGHT_SCALE
		data.append(height)
		prev_hz = hz

	for i in range(VU_COUNT):
		if data[i] > max_values[i]:
			max_values[i] = data[i]
		else:
			max_values[i] = lerp(max_values[i], data[i], ANIMATION_SPEED)
		if data[i] <= 0.0:
			min_values[i] = lerp(min_values[i], 0.0, ANIMATION_SPEED)
	# Sound plays back continuously, so the graph needs to be updated every frame.
	queue_redraw()

func _ready():
	spectrum = AudioServer.get_bus_effect_instance(0, 0)
	min_values.resize(VU_COUNT)
	max_values.resize(VU_COUNT)
	min_values.fill(0.0)
	max_values.fill(0.0)
