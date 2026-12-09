extends CanvasLayer
signal backTo
func _input(event: InputEvent) -> void:
	if Global.currentScreen == "befGame":
		if event.is_action_pressed("ui_cancel"):
			backTo.emit()
