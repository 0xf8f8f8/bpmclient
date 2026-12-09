extends Panel
var originalWinSize
var tweenExitButton
var showingExit = false
var drag_offset: Vector2 = Vector2.ZERO
var is_dragging: bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if Global.bpmQuality < 2:
		self.size.y = 60
	$drag.button_down.connect(hold)
	$HBoxContainer/close.pressed.connect(closeWindow)
	$HBoxContainer/minimize.pressed.connect(minimizeWindow)
	$HBoxContainer/maximize.pressed.connect(maximizeWindow)
	$drag.button_up.connect(unhold)
	$HBoxContainer/Button4.pressed.connect(func(): Global.enterSettings.emit())
	$Control/ColorRect/hitbox.pressed.connect(back)

func _process(delta: float) -> void:
	if is_dragging:
		var current_mouse_pos: Vector2 = DisplayServer.mouse_get_position()
		var window_pos: Vector2 = current_mouse_pos - drag_offset
		DisplayServer.window_set_position(window_pos)
	if Global.currentScreen != "main" and !showingExit:
		showExit()
	elif Global.currentScreen == "main" and showingExit:
		hideExit()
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

func back():
	Global.backScreen.emit()

func showExit():
	$Control/ColorRect/TextureRect.pivot_offset = $Control/ColorRect/TextureRect.size / 2
	$Control/ColorRect/TextureRect.visible = true
	showingExit = true
	if tweenExitButton:
		tweenExitButton.kill()
	tweenExitButton = self.create_tween().set_ease(Tween.EASE_IN_OUT).set_parallel().set_trans(Tween.TRANS_QUART)
	tweenExitButton.tween_property($Control/ColorRect, "size:x", 100, 0.15)
	tweenExitButton.tween_property($Control/ColorRect, "position:x", 90 - 100, 0.15)
	tweenExitButton.tween_property($Control/ColorRect/TextureRect, "scale", Vector2(1.8,1.8), 0.3).set_ease(Tween.EASE_OUT)
func hideExit():
	showingExit = false
	if tweenExitButton:
		tweenExitButton.kill()
	tweenExitButton = self.create_tween().set_ease(Tween.EASE_OUT).set_parallel()
	tweenExitButton.tween_property($Control/ColorRect, "size:x", 0.0, 0.15)
	tweenExitButton.tween_property($Control/ColorRect, "position:x", 90, 0.15)
	tweenExitButton.tween_property($Control/ColorRect/TextureRect, "scale", Vector2(1,1), 0.15)
	$Control/ColorRect/TextureRect.visible = false
