extends Control
var tweenBg
var tweenBgParallax
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	AudioManager.fxPlaySlide.connect(slide)
	get_tree().root.size_changed.connect(reportWindowSizeToViewport)
	Global.enterSongSelection.connect(moveBackgroundToSongSelection)
	Global.exitSongSelection.connect(moveBackgroundToMain)
	$bg/bg.pivot_offset = $bg/bg.size / 2
	$bg/bg.scale = Vector2(1.5,1.5)
	Global.moveBgParralax.connect(MoveBgParallax)
	$bg/SongInformation.modulate.a = 0
	$SongSelector.changeSelection.connect(loadSong.bind(false))
	loadSong(true)
	$VolumeMeter.volumeChange.connect(updateVol)
	$SongSelector.modulate.a = 0
	$SongSelector/SongContainer.offset_transform_position.x= $SongSelector.size.x + $SongSelector/SongContainer.size.x
	$SongSelector/BottomPanel.offset_transform_position.y = $SongSelector/BottomPanel.size.y
	
func MoveBgParallax(mult):
	if !Global.lockParralax:
		$bg/bg.pivot_offset = $bg/bg.size / 2
		$bg/bg.scale = Vector2(1.5,1.5)
		if tweenBgParallax:
			tweenBgParallax.kill()
		tweenBgParallax = self.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).set_parallel()
		tweenBgParallax.tween_property($bg/bg, "position:y", ($bg/bg.size.y / 2 - $bg/bg.size.y / 2) - mult * 12, 1)

func reportWindowSizeToViewport():
	$SubViewport.size = get_window().size
	$bg/bg.pivot_offset = $bg/bg.size / 2
	$bg/bg.scale = Vector2(1.5,1.5)

func moveBackgroundToSongSelection():
	Global.currentScreen = "songSelection"
	if $bg.scale.x == 1.0:
		Global.originalPositionViewport = $bg.position.x
	if tweenBg:
		tweenBg.kill()
	tweenBg = self.create_tween().set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT).set_parallel()
	$bg.pivot_offset = $bg.size / 2
	tweenBg.tween_property($bg, "scale", Vector2(0.8,0.8), 0.7)
	tweenBg.tween_property($bg, "position:x", $bg.size.x / 5 - $bg.size.x / 2, 0.7)
	tweenBg.tween_property($SubViewport/BottomBlur, "position:y", $SubViewport.size.y - $SubViewport/BottomBlur.size.y, 0.9)
	tweenBg.tween_property($bg/SongInformation, "modulate:a", 1, 0.8)
	tweenBg.tween_property($Main, "modulate:a", 0, 0.7)
	tweenBg.tween_property($SongSelector, "modulate:a", 1, 0.7)
	tweenBg.tween_property($SongSelector/SongContainer, "offset_transform_position:x",0, 0.7)
	tweenBg.tween_property($SongSelector/BottomPanel, "offset_transform_position:y",0, 0.7)

func moveBackgroundToMain():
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
func updateVol():
	var vol = float($VolumeMeter.volumeLevel / 100.0)
	var bus_idx = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(bus_idx, linear_to_db(vol))

func slide():
	$fx.stream = AudioManager.slideSound
	$fx.play()
