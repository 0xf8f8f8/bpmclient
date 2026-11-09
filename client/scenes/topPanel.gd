extends Panel
var originalWinSize
var drag_offset: Vector2 = Vector2.ZERO
var is_dragging: bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$drag.button_down.connect(hold)
	$HBoxContainer/close.pressed.connect(closeWindow)
	$HBoxContainer/minimize.pressed.connect(minimizeWindow)
	$HBoxContainer/maximize.pressed.connect(maximizeWindow)
	$drag.button_up.connect(unhold)


func _process(delta: float) -> void:
	if is_dragging:
		var current_mouse_pos: Vector2 = DisplayServer.mouse_get_position()
		var window_pos: Vector2 = current_mouse_pos - drag_offset
		DisplayServer.window_set_position(window_pos)

func hold(): 
	is_dragging = true
	drag_offset = get_viewport().get_mouse_position()
	
func unhold(): 
	is_dragging = false
	drag_offset = Vector2.ZERO

func minimizeWindow():
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MINIMIZED)
	
func maximizeWindow():
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MAXIMIZED:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(originalWinSize)
	else:
		originalWinSize = DisplayServer.window_get_size()
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
	
func closeWindow():
	get_tree().quit()
