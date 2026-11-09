extends CanvasLayer
var volumeLevel = 100
var tween
var tweenHide
var muted = false
var befMuteVol = 100
signal volumeChange
func _ready() -> void:
	$Volume.offset_transform_position.x = 500
	$Volume.scale =  Vector2(0.9,0.9)
	$Volume/Timer.timeout.connect(hideVolumeMeter)
# Called when the node enters the scene tree for the first time.
func _input(event: InputEvent) -> void:
	if event.is_action_released("volumeSpecificUnhold"):
		if $Volume.visible and !muted:
			showVolumeMeter(false, false)
	if event.is_action_pressed("volumeUp"):
		if muted:
			muted = false
			volumeLevel = befMuteVol
		$Volume/Timer.stop()
		$Volume/Timer.start()
		if !Input.is_key_pressed(KEY_SHIFT):
			showVolumeMeter()
			if !volumeLevel +5 > 100:
				volumeLevel += 5
			else:
				volumeLevel = 100
		else:
			showVolumeMeter(true)
			if !volumeLevel +1 > 100:
				volumeLevel += 1
			else:
				volumeLevel = 100
	elif event.is_action_pressed("volumeDown"):
		if muted:
			muted = false
			volumeLevel = befMuteVol
		$Volume/Timer.stop()
		$Volume/Timer.start()
		if !Input.is_key_pressed(KEY_SHIFT):
			showVolumeMeter()
			if !volumeLevel - 5 < 0:
				volumeLevel -= 5
			else:
				volumeLevel = 0
		else:
			showVolumeMeter(true)
			if !volumeLevel - 1 < 0:
				volumeLevel -= 1
			else:
				volumeLevel = 0
	elif event.is_action_pressed("volumeMute"):
		print("Muted!")
		showVolumeMeter(false, true)
		$Volume/Timer.stop()
		$Volume/Timer.start()
		if !muted:
			muted = true
			befMuteVol = volumeLevel
			volumeLevel = 0
			showVolumeMeter(false, true)
		elif muted:
			muted = false
			volumeLevel = befMuteVol
			showVolumeMeter(false, false)
			
	if tween:
		tween.kill()
	tween = self.create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUINT).set_parallel()
	tween.tween_property($Volume/Progress, "material:shader_parameter/progress", float(volumeLevel) / 100.0, 0.3)
	if !muted:
		tween.tween_property($Volume/VBoxContainer/VolumeLevel, "text", str(volumeLevel) + "%", 0.2)
	volumeChange.emit()
	
func hideVolumeMeter():
	if !Input.is_key_pressed(KEY_ALT):
		$Volume.pivot_offset = $Volume.size / 2
		if tweenHide:
			tweenHide.kill()
		tweenHide = self.create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_QUINT).set_parallel(true)
		tweenHide.tween_property($Volume, "offset_transform_position:x", 500, 1.5)
		tweenHide.tween_property($Volume, "scale", Vector2(0.9,0.9), 1)
		$Volume/Timer.wait_time = 1.5
		await tweenHide.finished
		$Volume.visible = false
	else:
		$Volume/Timer.stop()
		$Volume/Timer.start(0.01)
func showVolumeMeter(isSpecific:= false, showMuted:= false):
	$Volume.visible = true
	$Volume.pivot_offset = $Volume.size / 2
	$Volume/VBoxContainer.pivot_offset = $Volume/VBoxContainer.size / 2
	$Volume/VolumeMutedIcon.pivot_offset = $Volume/VolumeMutedIcon.size / 2
	if tweenHide:
		tweenHide.kill()
	tweenHide = self.create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUINT).set_parallel()
	tweenHide.tween_property($Volume, "offset_transform_position:x", 0, 0.8)
	tweenHide.tween_property($Volume/VolumeMutedIcon, "scale", Vector2(0.4,0.4), 0.3)
	tweenHide.tween_property($Volume/VolumeMutedIcon, "modulate:a", 0, 0.3)
	
	if !isSpecific:
		if showMuted:
			tweenHide.tween_property($Volume, "scale", Vector2(0.9,0.9), 0.7)
			tweenHide.tween_property($Volume/Bg, "material:shader_parameter/mix_amount", 0.4, 0.3)
			tweenHide.tween_property($Volume/Progress, "material:shader_parameter/inner_bound", 0.3, 0.3)
			tweenHide.tween_property($Volume/Progress, "material:shader_parameter/inner_bound", 0.3, 0.3)
			tweenHide.tween_property($Volume/VolumeMutedIcon, "scale", Vector2(1.0,1.0), 0.3)
			tweenHide.tween_property($Volume/VolumeMutedIcon, "modulate:a", 1, 0.3)
			tweenHide.tween_property($Volume/VBoxContainer, "scale", Vector2(0.8,0.8), 0.3)
			tweenHide.tween_property($Volume/VBoxContainer, "modulate:a", 0, 0.3)
			
		else:
			tweenHide.tween_property($Volume, "scale", Vector2.ONE, 0.7)
			tweenHide.tween_property($Volume/Bg, "material:shader_parameter/mix_amount", 0.5, 0.3)
			tweenHide.tween_property($Volume/Progress, "material:shader_parameter/inner_bound", 0.4, 0.3)
			tweenHide.tween_property($Volume/VBoxContainer, "scale", Vector2(1,1), 0.3)
			tweenHide.tween_property($Volume/VBoxContainer, "modulate:a", 1, 0.3)
		tweenHide.tween_property($Volume/SpecificGlow, "modulate:a", 0.0, 0.3)
	else:
		tweenHide.tween_property($Volume, "scale", Vector2(1.2,1.2), 0.7)
		tweenHide.tween_property($Volume/Bg, "material:shader_parameter/mix_amount", 0.8, 0.3)
		tweenHide.tween_property($Volume/Progress, "material:shader_parameter/inner_bound", 0.35, 0.3)
		tweenHide.tween_property($Volume/VBoxContainer, "scale", Vector2(1,1), 0.3)
		tweenHide.tween_property($Volume/VBoxContainer, "modulate:a", 1, 0.3)
		tweenHide.tween_property($Volume/SpecificGlow, "modulate:a", 1.0, 0.3)
