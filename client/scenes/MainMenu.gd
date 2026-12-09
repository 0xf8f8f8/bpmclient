extends Control
var menuSelection = 0
var tweenSelection
var tweenTransition
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.exitSongSelection.connect(resetPositionExitSongSelector)
	# haii
	updateSelection()
	pass
	Global.enterSongSelection.connect(TransitionToSelectSong)
	
func _input(event: InputEvent) -> void:
	if Global.currentScreen == "main":
		if event.is_action_pressed("ui_up"):
			if !menuSelection <= 0:
				menuSelection -= 1
				updateSelection()
				AudioManager.fxPlaySlide.emit()
		elif event.is_action_pressed("ui_down"):
			if !menuSelection >= 5:
				menuSelection += 1
				updateSelection()
				AudioManager.fxPlaySlide.emit()
		elif event.is_action_pressed("ui_accept"):
			if Global.isInIntro:
				Global.skipIntro.emit()
				await get_tree().process_frame
			if menuSelection == 0:
				Global.enterSongSelection.emit()
				Global.lockParralax = true
				AudioManager.fxPlayEnter.emit()
			if menuSelection == 4:
				Global.enterSettings.emit()
				AudioManager.fxPlayEnter.emit()
func updateSelection():
	Global.moveBgParralax.emit(menuSelection)
	if tweenSelection:
		tweenSelection.kill()
	var currentSelection = $LeftPanel/MarginContainer/menuoptons.get_children().get(menuSelection)
	tweenSelection = self.create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT).set_parallel()
	for child in $LeftPanel/MarginContainer/menuoptons.get_children():
		child.modulate = Color("ffffff5e")
		child.offset_transform_enabled = true
		tweenSelection.tween_property(child, "offset_transform_position:x", 0, 0.4)
	currentSelection.modulate = Color("63ff1b")
	tweenSelection.tween_property(currentSelection, "offset_transform_position:x", 10, 0.4)
	
func TransitionToSelectSong():
	Global.currentScreen = "songSelection"
	if tweenTransition:
		tweenTransition.kill()
	tweenTransition = self.create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT).set_parallel()
	tweenTransition.tween_property($LeftPanel, "position:x", 0 - $LeftPanel.size.x, 0.8)
	tweenTransition.tween_property($bg2, "position:x", 0 - $bg2.size.x, 0.8)
	tweenTransition.tween_property($bg2, "modulate:a", 0, 0.5)

func resetPositionExitSongSelector():
	if tweenTransition:
		tweenTransition.kill()
	tweenTransition = self.create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT).set_parallel()
	tweenTransition.tween_property($LeftPanel, "position:x", 0, 0.7)
	tweenTransition.tween_property($bg2, "position:x", 0, 0.3)
	tweenTransition.tween_property($bg2, "modulate:a", 1, 0.5).set_delay(0.3)
