extends CanvasLayer
var tweenPause: Tween
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if Global.currentScreen == "Game":
			pauseGame()
		elif Global.currentScreen == "gamePause":
			unpauseGame()
func pauseGame():
	$VBoxContainer3.modulate.a = 0.0
	Global.currentScreen = "gamePause"
	self.visible = true
	if tweenPause:
		tweenPause.kill()
	tweenPause = self.create_tween().set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT).set_parallel()
	tweenPause.tween_property($VBoxContainer3, "modulate:a", 1.0, 0.4)
	tweenPause.tween_property($bg, "material:shader_parameter/mix_amount", 0.8, 0.4)
	tweenPause.tween_property($bg, "material:shader_parameter/blur_amount", 3.5, 0.4)
	tweenPause.tween_property($TopPanel, "position:y", 0, 0.4)
func unpauseGame():
	if tweenPause:
		tweenPause.kill()
	tweenPause = self.create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT).set_parallel()
	tweenPause.tween_property($VBoxContainer3, "modulate:a", 0.0, 0.4)
	tweenPause.tween_property($bg, "material:shader_parameter/mix_amount", 0.0, 0.4)
	tweenPause.tween_property($TopPanel, "position:y", 0 - $TopPanel.size.y, 0.4)
	tweenPause.tween_property($bg, "material:shader_parameter/blur_amount", 0.0, 0.4)
	await tweenPause.finished
	self.visible = false
	Global.currentScreen = "Game"
func updatePauseSel(direction):
	pass
