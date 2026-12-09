extends Node
signal fxPlaySlide
signal fxPlayEnter
signal fxPlayExit
signal pauseMusic
signal playMusic
signal playNext
signal playPrev
signal channelVolChange
signal playFx
var slideSound = preload("res://client/audio/ui/slideOption.ogg")
var sliderSoundChange = preload("res://client/audio/ui/sliderChangeSound.ogg")
var enterSound = preload("res://client/audio/ui/enterOption.ogg")
var generalVolume = 100
var fxVolume = 100
var musicVolume = 100
func updateVol(type:= "general"):
	match type:
		"general":
			var vol = float(generalVolume / 100.0)
			var bus_idx = AudioServer.get_bus_index("Master")
			AudioServer.set_bus_volume_db(bus_idx, linear_to_db(vol))
		"fx":
			var vol = float(fxVolume / 100.0)
			var bus_idx = AudioServer.get_bus_index("fx")
			AudioServer.set_bus_volume_db(bus_idx, linear_to_db(vol))
		"music":
			var vol = float(musicVolume / 100.0)
			var bus_idx = AudioServer.get_bus_index("music")
			AudioServer.set_bus_volume_db(bus_idx, linear_to_db(vol))
	
