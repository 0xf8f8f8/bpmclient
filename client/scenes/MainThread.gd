extends Control
var tweenBg
var tweenSlide
var tweenBgParallax
var tweenPreGame
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Game.process_mode =Node.PROCESS_MODE_DISABLED 
	Global.originalPositionViewport = 220
	$Intro.backTo.connect(moveBackgroundToSongSelection)
	if Global.bpmQuality < 2:
		for blur in get_tree().get_nodes_in_group("Blur"):
			blur.material = null
		for blur in get_tree().get_nodes_in_group("FadeBlur"):
			blur.material = null
	get_window().size_changed.connect(refreshSize)
	AudioManager.fxPlaySlide.connect(func(): AudioManager.playFx.emit("slideOptionMenu"))
	AudioManager.fxPlayEnter.connect(func(): AudioManager.playFx.emit("enterOption"))
	Global.enterSongSelection.connect(moveBackgroundToSongSelection)
	Global.exitSongSelection.connect(moveBackgroundToMain)
	$bg/bg.pivot_offset = $bg/bg.size / 2
	$bg/bg.scale = Vector2(1.5,1.5)
	Global.moveBgParralax.connect(MoveBgParallax)
	$bg/SongInformation.modulate.a = 0
	$SongSelector.changeSelection.connect(loadSong.bind(false))
	$SongSelector.selectionEnded.connect(startGame)
	loadSong(true)
	$VolumeMeter.volumeChange.connect(specificFunBczIDontKnowWhyVolumeLevelFromVolumeMeterDoesntUpdateCorrectlyAndTakesAnCachedVersionOfIt)
	$SongSelector.modulate.a = 0
	$SongSelector/SongContainer.offset_transform_position.x= $SongSelector.size.x + $SongSelector/SongContainer.size.x
	$SongSelector/BottomPanel.offset_transform_position.y = $SongSelector/BottomPanel.size.y
	Global.enterSettings.connect(slideToRight)
	Global.exitSettings.connect(ResetSlide)
	AudioManager.playFx.connect(playSound)
	Global.backScreen.connect(_manageBack)
func MoveBgParallax(mult):
	if !Global.lockParralax:
		$bg/bg.pivot_offset = $bg/bg.size / 2
		$bg/bg.scale = Vector2(1.5,1.5)
		if tweenBgParallax:
			tweenBgParallax.kill()
		tweenBgParallax = self.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).set_parallel()
		tweenBgParallax.tween_property($bg/bg, "position:y", ($bg/bg.size.y / 2 - $bg/bg.size.y / 2) - mult * 12, 1)
func checkForIntro():
	if $Intro.visible:
		var aa = $bg.get_theme_stylebox("panel")
		tweenBg.tween_property(aa, "skew", Vector2(0.3, 0), 0.7)
		tweenBg.tween_property($TopPanel, "position:y", 0, 0.8)
		tweenBg.tween_property($Intro/ColorRect, "material:shader_parameter/blur_amount", 0.0, 0.3)
		tweenBg.tween_property($Intro/ColorRect, "material:shader_parameter/mix_amount", 0.0, 0.3)
		tweenBg.tween_property($Intro/VBoxContainer, "modulate:a", 0, 0.3)
		#$Intro/ColorRect.visible = false
		$Intro/befGame.stop()
		await tweenBg.finished
		$Intro.visible = false
		
	
func moveBackgroundToSongSelection():
	if !$Intro.visible:
		$SongSelector.hideDiffs()
	if Global.currentScreen == "befGame":
		Global.currentScreen = "songSelection"
		$SongSelector.showDiffs()
	if tweenBg:
		tweenBg.kill()
	tweenBg = self.create_tween().set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT).set_parallel()
	$bg.pivot_offset = $bg.size / 2
	tweenBg.tween_method(
	func(value): AudioServer.get_bus_effect(0, 1).cutoff_hz = value,
	AudioServer.get_bus_effect(0, 1).cutoff_hz,
	20500,
	0.7
	)
	tweenBg.tween_property($bg, "scale", Vector2(0.8,0.8), 0.7)
	tweenBg.tween_property($TopPanel, "position:y", 0, 0.8)
	tweenBg.tween_property($bg, "position:x", $bg/SongInformation.size.x / 1.5* - 1, 0.7)
	tweenBg.tween_property($SubViewport/BottomBlur, "position:y", $SubViewport.size.y - $SubViewport/BottomBlur.size.y, 0.9)
	tweenBg.tween_property($bg/SongInformation, "modulate:a", 1, 0.8)
	tweenBg.tween_property($Main, "modulate:a", 0, 0.7)
	tweenBg.tween_property($SongSelector, "modulate:a", 1, 0.7)
	tweenBg.tween_property($SongSelector/SongContainer, "offset_transform_position:x",0, 0.7)
	tweenBg.tween_property($SongSelector/BottomPanel, "offset_transform_position:y",0, 0.7)
	checkForIntro()
		
func specificFunBczIDontKnowWhyVolumeLevelFromVolumeMeterDoesntUpdateCorrectlyAndTakesAnCachedVersionOfIt():
	var a = $VolumeMeter.volumeLevel
	AudioManager.generalVolume = a
	AudioManager.updateVol("general")
func moveBackgroundToMain():
	$SongSelector.isInDiffSel = false
	Global.currentScreen = "main"
	if tweenBg:
		tweenBg.kill()
	tweenBg = self.create_tween().set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT).set_parallel()
	$bg.pivot_offset = $bg.size / 2
	tweenBg.tween_property($bg, "scale", Vector2(1,1), 0.7)
	tweenBg.tween_property($bg, "position:x", Global.originalPositionViewport, 0.7)
	tweenBg.tween_property($SubViewport/BottomBlur, "position:y", $SubViewport.size.y + $SubViewport/BottomBlur.size.y, 0.8)
	tweenBg.tween_property($bg/SongInformation, "modulate:a", 0, 0.3)
	tweenBg.tween_property($Main, "modulate:a", 1, 0.7)
	checkForIntro()
	tweenBg.tween_property($SongSelector, "modulate:a", 0, 0.7)
	tweenBg.tween_property($SongSelector/SongContainer, "offset_transform_position:x",$SongSelector.size.x + $SongSelector/SongContainer.size.x, 0.7)
	tweenBg.tween_property($SongSelector/BottomPanel, "offset_transform_position:y",$SongSelector/BottomPanel.size.y  , 0.7)
func updateMetadataBg(songTitle, songArtist, songMapper, textureBg):
	$bg/SongInformation/VBoxContainer/songArtist.text = songArtist
	$bg/SongInformation/VBoxContainer/SongTitle.text = songTitle
	$SubViewport/bg2.texture = textureBg
func loadSong(fromStart:=true):
	await get_tree().process_frame 
	var pathSong = $SongSelector.currentSelection.path + "/song.ogg"
	if FileAccess.file_exists(pathSong):
		var loadedSong = AudioStreamOggVorbis.load_from_file(pathSong)
		if !$music.stream == loadedSong:
			$music.stream = loadedSong
			$music.play()
			if !fromStart:
				$music.play(loadedSong.get_length() / 2) 

func playSound(soundname):
	match soundname:
		"slideOptionMenu":
			$fx.stream = AudioManager.slideSound
		"sliderChanged":
			$fx.stream = AudioManager.sliderSoundChange
		"enterOption":
			$fx.stream = AudioManager.enterSound
	$fx.play()

func slideToRight():
	if tweenSlide:
		tweenSlide.kill()
	tweenSlide = self.create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT).set_parallel()
	tweenSlide.tween_property(self, "offset_transform_position:x", 500, 0.6).set_delay(0.05)
	
func ResetSlide():
	if tweenSlide:
		tweenSlide.kill()
	tweenSlide = self.create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT).set_parallel()
	tweenSlide.tween_property(self, "offset_transform_position:x", 0, .6)

func _manageBack():
	if Global.currentScreen == "songSelection":
		Global.exitSongSelection.emit()
		Global.lockParralax = false

func refreshSize():
	$SubViewport.size = get_window().size
	$bg/bg.pivot_offset = $bg/bg.size / 2
	$bg/bg.scale = Vector2(1.5,1.5)
	$bg.pivot_offset = $bg.size / 2
	if tweenBg:
		tweenBg.kill()
	tweenBg = self.create_tween().set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT).set_parallel()
	if Global.currentScreen == "songSelection":
		$SubViewport/BottomBlur.size.y = $SubViewport.size.y / 2
		$SubViewport/BottomBlur.position.y = $SubViewport.size.y - $SubViewport/BottomBlur.size.y
		tweenBg.tween_property($bg, "position:x", $bg/SongInformation.size.x / 1.5* - 1, 0.1)
		tweenBg.tween_property($bg, "scale", Vector2(0.8,0.8), 0.1)


func startGame():
	Global.currentScreen = "befGame"
	await get_tree().process_frame
	if tweenBg:
		tweenBg.kill()
	tweenBg = self.create_tween().set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT).set_parallel()
	tweenBg.tween_property($SongSelector, "modulate:a", 0, 0.7)
	tweenBg.tween_property($bg/SongInformation, "modulate:a", 0, 0.3)
	tweenBg.tween_property($SongSelector/SongContainer, "offset_transform_position:x",$SongSelector.size.x, 0.7)
	tweenBg.tween_property($SongSelector/BottomPanel, "offset_transform_position:y",$SongSelector/BottomPanel.size.y  , 0.7)
	tweenBg.tween_method(
		func(value): AudioServer.get_bus_effect(0, 1).cutoff_hz = value,
		AudioServer.get_bus_effect(0, 1).cutoff_hz,
		800,
		0.7
		)
	tweenBg.tween_property($SubViewport/BottomBlur, "position:y", $SubViewport.size.y + $SubViewport/BottomBlur.size.y, 0.8)
	var aa = $bg.get_theme_stylebox("panel")
	tweenBg.tween_property(aa, "skew", Vector2(0, 0), 0.7)
	tweenBg.tween_property($bg, "scale", Vector2(1,1), 0.7)
	tweenBg.tween_property($bg, "size", get_viewport_rect().size, 0.7)
	tweenBg.tween_property($bg, "position", Vector2.ZERO, 0.7)
	tweenBg.tween_property($Main, "modulate:a", 0, 0.7)
	tweenBg.tween_property($TopPanel, "position:y", $TopPanel.size.y * -1, 0.4)
	$Intro/VBoxContainer.modulate.a = 0.0
	tweenBg.tween_property($Intro/ColorRect, "material:shader_parameter/blur_amount", 3.0, 0.6)
	tweenBg.tween_property($Intro/ColorRect, "material:shader_parameter/mix_amount", 0.7, 0.6)
	tweenBg.tween_property($Intro/VBoxContainer, "modulate:a", 1, 0.6).set_delay(0.2)
	$Intro/befGame.start()
	$Intro.visible = true
	await $Intro/befGame.timeout
	Global.currentScreen = "Game"
	$Game.process_mode =Node.PROCESS_MODE_ALWAYS
	$Intro.visible = false
	$Game.visible = true
