extends CanvasLayer
var tweenScroll: Tween
var tween: Tween
var lastMenu
var tweeenscale: Tween
var contextualMenuOpen = false
var tweenUpdateVol: Tween
@onready var contextualMenuOption = preload("res://client/UIComponents/contextMenu/option.tscn")
@onready var contextualMenu = $Panel/Control/contextmenu
@onready var generalVolumeSlider = $Panel/Control/SmoothScrollContainer/Control/VBoxContainer/VBoxContainer2/genVol
@onready var fxVolumeSlider = $Panel/Control/SmoothScrollContainer/Control/VBoxContainer/HBoxContainer5/VBoxContainer2/fxVol
@onready var musicVolumeSlider = $Panel/Control/SmoothScrollContainer/Control/VBoxContainer/HBoxContainer4/VBoxContainer2/musicVol
@onready var fxLabelVol = $Panel/Control/SmoothScrollContainer/Control/VBoxContainer/HBoxContainer5/VBoxContainer2/HBoxContainer4/Label2
@onready var musicLabelVol = $Panel/Control/SmoothScrollContainer/Control/VBoxContainer/HBoxContainer4/VBoxContainer2/HBoxContainer4/Label2
@onready var generalLabelVol = $Panel/Control/SmoothScrollContainer/Control/VBoxContainer/VBoxContainer2/HBoxContainer4/Label2
@onready var scaleSlider = $Panel/Control/SmoothScrollContainer/Control/VBoxContainer/VBoxContainer/HSlider
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Panel.position.x = 0 - $Panel.size.x
	$Panel/Control/contextmenu.visible = false
	$Panel/Control/contextmenu.focus_exited.connect(hideContextualMenu)
	scaleSlider.value_changed.connect(updateUIScale)
	$Panel/Control/SmoothScrollContainer/Control/VBoxContainer/VBoxContainer5/Label.text = "bpm client v" + Global.clientReleaseStr
	self.visible = false
	AudioManager.channelVolChange.connect(refresh)
	$Panel/Panel/VBoxContainer/settings/hitbox.pressed.connect(scrollTo.bind($Panel/Panel/VBoxContainer/settings))
	$Panel/Panel/VBoxContainer/display/hitbox.pressed.connect(scrollTo.bind($Panel/Panel/VBoxContainer/display))
	$Panel/Panel/VBoxContainer/gameplay/hitbox.pressed.connect(scrollTo.bind($Panel/Panel/VBoxContainer/gameplay))
	$Panel/Panel/VBoxContainer/sound/hitbox.pressed.connect(scrollTo.bind($Panel/Panel/VBoxContainer/sound))
	$Panel/Panel/VBoxContainer/about/hitbox.pressed.connect(scrollTo.bind($Panel/Panel/VBoxContainer/about))
	$Panel/back/hitbox.pressed.connect(func(): Global.exitSettings.emit())
	Global.enterSettings.connect(selfOpen)
	Global.exitSettings.connect(selfClose)
	$ColorRect/hitbox.pressed.connect(func(): Global.exitSettings.emit())
	generalVolumeSlider.value_changed.connect(reportVol.bind("general"))
	fxVolumeSlider.value_changed.connect(reportVol.bind("fx"))
	musicVolumeSlider.value_changed.connect(reportVol.bind("music"))
	generalVolumeSlider.mouse_entered.connect(refresh)
	fxVolumeSlider.mouse_entered.connect(refresh)
	musicVolumeSlider.mouse_entered.connect(refresh)
	$Panel/Control/SmoothScrollContainer/Control/VBoxContainer/HBoxContainer/Label2/Button.pressed.connect(func(): openContextualMenu("language", $Panel/Control/SmoothScrollContainer/Control/VBoxContainer/HBoxContainer/Label2/Button.global_position.y, $Panel/Control/SmoothScrollContainer/Control/VBoxContainer/HBoxContainer/Label2.text))
func scrollTo(setting):
	var scrollName = setting.name
	if tweenScroll:
		tweenScroll.kill()
	tweenScroll = self.create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	tweenScroll.tween_property($Panel/Control/SmoothScrollContainer, "scroll_vertical", $Panel/Control/SmoothScrollContainer/Control/VBoxContainer.get_node(str(scrollName)).position.y, 0.6 )
func selfOpen():
	refresh()
	$ColorRect/hitbox.disabled = false
	lastMenu = Global.currentScreen
	Global.currentScreen = "settings"
	self.visible = true
	if tween:
		tween.kill()
	tween = self.create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART).set_parallel()
	
	tween.tween_property($Panel, "position:x", 0, 0.5).set_delay(0.1)
	tween.tween_property($ColorRect, "material:shader_parameter/mix_amount", 0.8, 0.5)
	tween.tween_property($ColorRect, "material:shader_parameter/blur_amount", 2, 0.5)
	tween.tween_method(
		func(value): AudioServer.get_bus_effect(0, 1).cutoff_hz = value,
		AudioServer.get_bus_effect(0, 1).cutoff_hz,
		1500,
		0.7
	)
func selfClose():
	hideContextualMenu()
	$ColorRect/hitbox.disabled = true
	Global.currentScreen = lastMenu
	if tween:
		tween.kill()
	tween = self.create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART).set_parallel()
	tween.tween_property($Panel, "position:x", 0 - $Panel.size.x, 0.5)
	tween.tween_property($ColorRect, "material:shader_parameter/mix_amount", 0.0, 0.4)
	tween.tween_property($ColorRect, "material:shader_parameter/blur_amount", 0.0, 0.4)
	tween.tween_method(
		func(value): AudioServer.get_bus_effect(0, 1).cutoff_hz = value,
		AudioServer.get_bus_effect(0, 1).cutoff_hz,
		20500,
		0.7
	)
	await tween.finished
	self.visible = false
	
func reportVol(volume: float, type:= "general"):
	
	if tweenUpdateVol:
		tweenUpdateVol.kill()
	tweenUpdateVol = self.create_tween().set_parallel().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	match type:
		"general":
			tweenUpdateVol.tween_property(generalLabelVol, "text", str(int(volume)) + "%", 0.15)
			AudioManager.generalVolume = int(volume)
			AudioManager.updateVol("general")
			AudioManager.channelVolChange.emit()
			
		"fx":
			tweenUpdateVol.tween_property(fxLabelVol, "text", str(int(volume)) + "%", 0.15)
			AudioManager.fxVolume = int(volume)
			AudioManager.updateVol("fx")
		"music":
			tweenUpdateVol.tween_property(musicLabelVol, "text", str(int(volume)) + "%", 0.15)
			AudioManager.musicVolume = int(volume)
			AudioManager.updateVol("music")
	if int(volume) % 2 == 0:
				AudioManager.playFx.emit("sliderChanged")
func refresh():
	generalVolumeSlider.value = AudioManager.generalVolume
	fxVolumeSlider.value = AudioManager.fxVolume
	musicVolumeSlider.value = AudioManager.musicVolume
	musicLabelVol.text = str(int(AudioManager.musicVolume)) + "%"
	fxLabelVol.text = str(int(AudioManager.fxVolume)) + "%"
	generalLabelVol.text = str(int(AudioManager.generalVolume)) + "%"

func updateUIScale(value):
	if tweeenscale:
		tweeenscale.kill()
	tweeenscale = self.create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT).set_parallel()
	tweeenscale.tween_property(get_tree().root, "content_scale_factor", value, 0.6)

func openContextualMenu(type, selfPosition, selectedOption):
	if contextualMenuOpen:
		hideContextualMenu()
		return
	$Panel/Control/SmoothScrollContainer.allow_vertical_scroll = false
	contextualMenuOpen = true
	for i in $Panel/Control/contextmenu/SmoothScrollContainer/VBoxContainer.get_children():
		i.queue_free()
	$Panel/Control/contextmenu.position.y = selfPosition + $Panel/Control/SmoothScrollContainer.pos.y
	$Panel/Control/contextmenu.size.y = 0
	$Panel/Control/contextmenu.visible = true
	$Panel/Control/contextmenu.grab_focus()
	match type:
		"language":
			for lang in Global.currentLangSupport.keys():
				var new = contextualMenuOption.instantiate()
				if Global.currentLangSupport.get(lang) == selectedOption:
					new.modulate = Color("63ff1b")
				new.text = Global.currentLangSupport.get(lang)
				$Panel/Control/contextmenu/SmoothScrollContainer/VBoxContainer.add_child(new)
				$Panel/Control/contextmenu.size.y += new.size.y + 3
func hideContextualMenu():
	$Panel/Control/SmoothScrollContainer.allow_vertical_scroll = true
	contextualMenuOpen = false
	$Panel/Control/contextmenu.visible = false
