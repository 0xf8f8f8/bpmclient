extends Control
var note = preload("res://client/gameElements/note.tscn")
var dasfgljdshgjkhi =0
var NOTE_SPEED = 1000
var hold = preload("res://client/gameElements/defaultSkin/receptor_hold.svg")
var unhold = preload("res://client/gameElements/defaultSkin/receptor.svg")
func _ready() -> void:
	$Timer.timeout.connect(createNotes)
	pass
const DIFFS = {
	350: 25,
	300: 45,
	200: 65,
	100: 75,
	50: 100,
}
@onready var DIFFSTexture = {
	350: preload("res://client/gameElements/judgements/x.svg"),
	300: preload("res://client/gameElements/judgements/perfect.svg"),
	200: preload("res://client/gameElements/judgements/great.svg"),
	100: preload("res://client/gameElements/judgements/good.svg"),
	50: preload("res://client/gameElements/judgements/bad.svg"),
}
func updateRecept(event: InputEvent):
	if event.is_action_pressed("gameCol0Key"):
		$c/GameArea/Receptors/Left.texture = hold
	if event.is_action_pressed("gameCol1Key"):
		$c/GameArea/Receptors/Down.texture = hold
	if event.is_action_pressed("gameCol2Key"):
		$c/GameArea/Receptors/Up.texture = hold
	if event.is_action_pressed("gameCol3Key"):
		$c/GameArea/Receptors/Right.texture = hold
	if event.is_action_released("gameCol0Key"):
		$c/GameArea/Receptors/Left.texture = unhold
	if event.is_action_released("gameCol1Key"):
		$c/GameArea/Receptors/Down.texture = unhold
	if event.is_action_released("gameCol2Key"):
		$c/GameArea/Receptors/Up.texture = unhold
	if event.is_action_released("gameCol3Key"):
		$c/GameArea/Receptors/Right.texture = unhold
func _input(event: InputEvent) -> void:
	if Global.currentScreen == "Game":
		updateRecept(event)
		var columns = {
			"gameCol0Key": $c/GameArea/NoteArea/L,
			"gameCol1Key": $c/GameArea/NoteArea/D,
			"gameCol2Key": $c/GameArea/NoteArea/U,
			"gameCol3Key": $c/GameArea/NoteArea/R,
		}
		for action in columns:
			if event.is_action_pressed(action):
				handle(columns[action])
				break 
func handle(note_column: Node) -> void:
	if note_column.get_child_count() == 0:
		return
	var i = note_column.get_child(0)
	var hit_y = $c/GameArea/HitArea.position.y
	if i.position.y + i.size.y > hit_y:
		var distance = abs(i.position.y - hit_y)
		print(distance, "Note: ", i)
		var score_text = "miss"
		for score in [350, 300, 200, 100, 50]:
			if distance <= DIFFS[score]:
				$m/judgement.texture = DIFFSTexture[score]
				manageCombo("add")
				break
		if distance > DIFFS[50]:
			manageCombo("miss")
		print(score_text)
		i.queue_free()
func _process(delta: float) -> void:
	if !Global.currentScreen == "gamePause":
		nextFrame(delta)
	await get_tree().process_frame
func newNote(where):
	var noteIns = note.instantiate()
	var notee = noteIns.get_node("TextureRect")
	var inx = $c/GameArea/NoteArea.get_node(where.get_path()).get_index()
	var rotate = 90 * inx
	if inx == 1:
		rotate = 270
	elif inx == 2:
		rotate = 90
	elif inx == 3:
		rotate = 180
	where.add_child(noteIns)
	notee.pivot_offset = notee.size / 2
	notee.rotation_degrees = rotate
	noteIns.position.y = 0 - noteIns.size.y
func nextFrame(delta: float) -> void:
	for c in $c/GameArea/NoteArea.get_children():
		for notee in c.get_children():
			notee.position.y += NOTE_SPEED * delta
			if notee.position.y > self.size.y:
				notee.queue_free()
				manageCombo("miss")
func createNotes():
	if dasfgljdshgjkhi == 0:
		newNote($c/GameArea/NoteArea/R)
		newNote($c/GameArea/NoteArea/U)
		dasfgljdshgjkhi = 1
	else:
		newNote($c/GameArea/NoteArea/D)
		newNote($c/GameArea/NoteArea/L)
		dasfgljdshgjkhi = 0


func manageCombo(type):
	match type:
		"add":
			Game.gameCombo += 1
		"miss":
			Game.gameCombo = 0 
	$m/combo.text = str(Game.gameCombo)
