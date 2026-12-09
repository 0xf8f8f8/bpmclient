extends Control
var SelectionTween
var diffSelectionTween
var buttonTween
var currentSelection
var animationDiffSongsTween
var isInDiffSel = false
var selectionPanelSong = preload("res://client/UIComponents/SelectionPanelSong.tscn")
var selectionPanelDiff = preload("res://client/UIComponents/SelectionPanelDIff.tscn")
var typeOfAnim = 1
var diffSelected = 1
signal createDiffsEnd
signal changeSelection
signal selectionEnded
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.enterSongSelection.connect(updateSelection.bind(true))
	createSongs()
	Global.songSelected = randi_range(1, $SongContainer.get_child_count())
	ReorderSelectionYPadding()
	updateSelection(true)
	get_window().size_changed.connect(updateSelection.bind(true))
	$BottomPanel/Panel/hitbox.mouse_entered.connect(showLabelPlayButton)
	$BottomPanel/Panel/hitbox.mouse_exited.connect(hideLabelPlayButton)
	hideDiffs()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
func _input(event: InputEvent) -> void:
	if Global.currentScreen == "songSelection":
		if event.is_action_pressed("ui_up"):
			if !isInDiffSel:
				if !Global.songSelected <= 1:
					Global.songSelected -= 1
				else:
					Global.songSelected = $SongContainer.get_child_count()
			else:
				if !diffSelected <= 1:
					diffSelected -= 1
				else:
					diffSelected = $DiffContainer.get_child_count() 
			updateSelection()
			AudioManager.fxPlaySlide.emit()
		elif event.is_action_pressed("ui_down"):
			if !isInDiffSel:
				if !Global.songSelected >= $SongContainer.get_child_count():
					Global.songSelected += 1
				else:
					Global.songSelected = 1
			else:
				if !diffSelected >= $DiffContainer.get_child_count():
					diffSelected += 1
				else:
					diffSelected = 1
			updateSelection()
			AudioManager.fxPlaySlide.emit()
		elif event.is_action_pressed("ui_accept"):
			if !isInDiffSel:
				isInDiffSel = true
				createDiffs()
				showDiffs()
				updateSelection()
			else:
				selectionEnded.emit()
		if event.is_action_pressed("ui_cancel"):
			if !isInDiffSel:
				Global.exitSongSelection.emit()
				Global.lockParralax = false
			else:
				isInDiffSel = false
				hideDiffs()
				diffSelected = 1
				updateSelection(true)
		
func updateSelection(fixWindow:=false) -> void:
	await get_tree().process_frame
	var container = $SongContainer
	var selection = Global.songSelected
	if isInDiffSel:
		container = $DiffContainer
		selection = diffSelected
	if SelectionTween:
		SelectionTween.kill()
	var selected_index = selection - 1
	if selected_index < 0 or selected_index >= container.get_child_count():
		return
	currentSelection = container.get_child(selected_index) as Control
	var viewport_center_y := get_viewport_rect().size.y / 2.0
	var child_center_y = currentSelection.position.y + (currentSelection.size.y / 2.0)
	var target_y = viewport_center_y - child_center_y
	var target_x = get_viewport_rect().size.x - container.size.x + (39.5 * selection)
	var target_pos := Vector2(target_x, target_y)
	SelectionTween = create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT).set_parallel()
	SelectionTween.tween_property(container, "position", target_pos, 0.6)
	for child in container.get_children():
		child.get_node("MarginContainer").pivot_offset = child.get_node("MarginContainer").size / 2
		var a := Color(1.0, 1.0, 1.0, 1.0) if child == currentSelection else Color(0.158, 0.158, 0.158, 1.0)
		var aFade := 1.0 if child == currentSelection else 0.0
		SelectionTween.tween_property(child, "modulate", a, 0.5)
		SelectionTween.tween_property(child.get_node("fade"), "modulate:a", aFade, 0.5)
		SelectionTween.tween_property(child.get_node("fadePanel"), "offset_transform_position:x", 0, 0.5)
		SelectionTween.tween_property(child.get_node("fade"), "offset_transform_position:x", 0, 0.5)
		if child == currentSelection:
			if isInDiffSel:
				SelectionTween.tween_property(child, "offset_transform_position:x", -39.5* child.get_index() - 65, 0.5)
				SelectionTween.tween_property(child.get_node("DiffPanel"), "offset_transform_position:x", 0, 0.4)
				SelectionTween.tween_property(child.get_node("ModePanel"), "offset_transform_position:x", 0, 0.4)
				SelectionTween.tween_property(child.get_node("DiffPanel").get_node("HBoxContainer"), "modulate:a", 1.0, 0.3)
				SelectionTween.tween_property(child.get_node("ModePanel").get_node("HBoxContainer"), "modulate:a", 1.0, 0.3)
			else:
				get_parent().updateMetadataBg(child.title, child.artist, child.mapper, child.get_node("bg").texture)
				SelectionTween.tween_property(child, "offset_transform_position:x", -39.5 * child.get_index() - 65, 0.5)
				SelectionTween.tween_property(child.get_node("MarginContainer"), "scale", Vector2(1,1), 0.5)
		else:
			SelectionTween.tween_property(child, "offset_transform_position:x", -39.5 * child.get_index() - 50, 0.5)
			SelectionTween.tween_property(child.get_node("fadePanel"), "offset_transform_position:x", 10, 0.5)
			SelectionTween.tween_property(child.get_node("fade"), "offset_transform_position:x", 100, 0.5)
			SelectionTween.tween_property(child.get_node("MarginContainer"), "scale", Vector2.ONE, 0.5)
			if isInDiffSel:
				SelectionTween.tween_property(child.get_node("DiffPanel"), "offset_transform_position:x", -211, 0.3).set_trans(Tween.TRANS_CUBIC)
				SelectionTween.tween_property(child.get_node("ModePanel"), "offset_transform_position:x", -90, 0.3).set_trans(Tween.TRANS_CUBIC)
				SelectionTween.tween_property(child.get_node("DiffPanel").get_node("HBoxContainer"), "modulate:a", 0.0, 0.5)
				SelectionTween.tween_property(child.get_node("ModePanel").get_node("HBoxContainer"), "modulate:a", 0.0, 0.3)
	if !fixWindow:
		changeSelection.emit()
func ReorderSelectionYPadding():
	var i = 1
	var sel = $SongContainer
	if isInDiffSel: sel = $diffSelected
	for child in sel.get_children():
		child.offset_transform_enabled = true
		child.offset_transform_position.x = -39.5 * i
		i += 1


func createSongs():
	var dirFileSongs = "user://songs"
	var SongTitle
	var SongMapper
	var songBg
	var SongArtist
	for dir in DirAccess.open(dirFileSongs).get_directories():
		var currentSongFullDir = dirFileSongs.path_join(dir)
		if FileAccess.file_exists(currentSongFullDir + "/metadata.cfg"):
			var metadataFile = ConfigFile.new()
			metadataFile.load(currentSongFullDir + "/metadata.cfg")
			if metadataFile.has_section("Information"):
				SongTitle = metadataFile.get_value("Information", "songName")
				SongMapper = metadataFile.get_value("Information", "songMapper")
				SongArtist = metadataFile.get_value("Information", "songArtist")
			if metadataFile.has_section("Scene"):
				songBg = metadataFile.get_value("Scene", "songBgFilename")
			else:
				pass
		var newSel = selectionPanelSong.instantiate()
		newSel.get_node("MarginContainer").get_node("values").get_node("titleSong").text = SongTitle
		newSel.get_node("MarginContainer").get_node("values").get_node("artistSong").text = SongArtist
		newSel.title = SongTitle
		newSel.artist = SongArtist
		newSel.mapper = SongMapper
		newSel.path = currentSongFullDir
		if FileAccess.file_exists(currentSongFullDir + "/" + songBg):
			var image = Image.load_from_file(currentSongFullDir + "/" + songBg)
			var texture = ImageTexture.create_from_image(image)
			newSel.get_node("bg").texture = texture
		$SongContainer.add_child(newSel)

func createDiffs():
	var dirFileSongs = "user://songs"
	var DiffTitle
	var DiffMapper
	var diffBg
	for i in $DiffContainer.get_children():
		i.free()

	var diffs = DirAccess.open(currentSelection.path + "/")
	if DirAccess.get_open_error() == OK:
		for dir in diffs.get_directories():
			var diffPath = str(currentSelection.path).path_join(dir)
			var metadataFile = ConfigFile.new()
			metadataFile.load(diffPath + "/metadata.cfg")
			if metadataFile.has_section("Information"):
				DiffTitle = metadataFile.get_value("Information", "diffName")
				DiffMapper = metadataFile.get_value("Information", "diffMapper")
				diffBg = metadataFile.get_value("Scene", "diffBgFileLocation")
				var newSel = selectionPanelDiff.instantiate()
				#var fileBg = FileAccess.open(str(diffPath).path_join(diffBg), FileAccess.READ)
				#var tex = Image.load_from_file(str(diffPath).path_join(diffBg))
				newSel.get_node("MarginContainer").get_node("titleDiff").text = DiffTitle
				#newSel.get_node("bg").texture = tex
				$DiffContainer.add_child(newSel)
			else:
				pass
	createDiffsEnd.emit()
func showLabelPlayButton():
	if buttonTween:
		buttonTween.kill()
	buttonTween = self.create_tween().set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT).set_parallel()
	buttonTween.tween_property($BottomPanel/Panel, "offset_transform_position:x", -90, 0.4)
	buttonTween.tween_property($BottomPanel/Panel/glow, "modulate:a", 0.3, 2.0)
	buttonTween.tween_property($BottomPanel/Panel, "scale", Vector2(1.2,1.2), 0.4)
	$BottomPanel/Panel.pivot_offset.y = $BottomPanel/Panel.size.y

func hideLabelPlayButton():
	if buttonTween:
		buttonTween.kill()
	buttonTween = self.create_tween().set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT).set_parallel()
	buttonTween.tween_property($BottomPanel/Panel, "offset_transform_position:x", 0, 0.4)
	buttonTween.tween_property($BottomPanel/Panel, "scale", Vector2(1.0,1.0), 0.4)
	buttonTween.tween_property($BottomPanel/Panel/glow, "modulate:a", 0.1, 0.4)


func hideDiffs():
	match typeOfAnim:
		1:
			$SongContainer.pivot_offset = $SongContainer.size / 2
			if animationDiffSongsTween:
				animationDiffSongsTween.kill()
			animationDiffSongsTween = self.create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CIRC).set_parallel()
			animationDiffSongsTween.tween_property($SongContainer, "scale", Vector2.ONE, 0.3)
			animationDiffSongsTween.tween_property($SongContainer, "modulate:a", 1, 0.3)
			animationDiffSongsTween.tween_property($DiffContainer, "offset_transform_position:x", $DiffContainer.size.x + 200, 0.3)
		0:
			if animationDiffSongsTween:
				animationDiffSongsTween.kill()
			animationDiffSongsTween = self.create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CIRC).set_parallel()
			animationDiffSongsTween.tween_property($DiffContainer, "offset_transform_position:x", $DiffContainer.size.x + 200, 0.3)
			animationDiffSongsTween.tween_property($SongContainer, "offset_transform_position:x", 0, 0.3)

func showDiffs():
	match typeOfAnim:
		1:
			$SongContainer.pivot_offset = $SongContainer.size / 2
			if animationDiffSongsTween:
				animationDiffSongsTween.kill()
			animationDiffSongsTween = self.create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CIRC).set_parallel()
			animationDiffSongsTween.tween_property($SongContainer, "scale", Vector2(0.8,0.8), 0.3)
			animationDiffSongsTween.tween_property($SongContainer, "modulate:a", 0.3, 0.3)
			animationDiffSongsTween.tween_property($DiffContainer, "offset_transform_position:x", 0, 0.3)
		0:
			if animationDiffSongsTween:
				animationDiffSongsTween.kill()
			animationDiffSongsTween = self.create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CIRC).set_parallel()
			animationDiffSongsTween.tween_property($SongContainer, "offset_transform_position:x", $SongContainer.size.x + 200, 0.3)
			animationDiffSongsTween.tween_property($DiffContainer, "offset_transform_position:x", 0, 0.3)
