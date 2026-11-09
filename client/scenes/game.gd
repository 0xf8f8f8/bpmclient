extends Control
var note = preload("res://client/gameElements/note.tscn")
var dasfgljdshgjkhi =0
var NOTE_SPEED = 1000
var hold = preload("res://client/gameElements/receptor_hold.svg")
var unhold = preload("res://client/gameElements/receptor.svg")
func _ready() -> void:
	#$Timer.timeout.connect(createNotes)
	pass
const DIFFS = {
	350: 25,
	300: 45,
	200: 65,
	100: 75,
	50: 100,
}

func updateRecept(event: InputEvent):
	if event.is_action_pressed("gameCol0Key"):
		$GameArea/Receptors/Left.texture = hold
	if event.is_action_pressed("gameCol1Key"):
		$GameArea/Receptors/Down.texture = hold
	if event.is_action_pressed("gameCol2Key"):
		$GameArea/Receptors/Up.texture = hold
	if event.is_action_pressed("gameCol3Key"):
		$GameArea/Receptors/Right.texture = hold
	if event.is_action_released("gameCol0Key"):
		$GameArea/Receptors/Left.texture = unhold
	if event.is_action_released("gameCol1Key"):
		$GameArea/Receptors/Down.texture = unhold
	if event.is_action_released("gameCol2Key"):
		$GameArea/Receptors/Up.texture = unhold
	if event.is_action_released("gameCol3Key"):
		$GameArea/Receptors/Right.texture = unhold
func _input(event: InputEvent) -> void:
	updateRecept(event)
	var columns = {
		"gameCol0Key": $GameArea/NoteArea/L,
		"gameCol1Key": $GameArea/NoteArea/D,
		"gameCol2Key": $GameArea/NoteArea/U,
		"gameCol3Key": $GameArea/NoteArea/R,
	}
	for action in columns:
		if event.is_action_pressed(action):
			handle(columns[action])
			break 
func handle(note_column: Node) -> void:
	if note_column.get_child_count() == 0:
		return
	var i = note_column.get_child(0)
	var hit_y = $GameArea/HitArea.position.y
	if i.position.y + i.size.y > hit_y:
		var distance = abs(i.position.y - hit_y)
		print(distance, "Note: ", i)
		var score_text = "para el orto"
		for score in [350, 300, 200, 100, 50]:
			if distance <= DIFFS[score]:
				score_text = str(score)
				break
		print(score_text)
		$Label.text = score_text
		i.queue_free()
func _process(delta: float) -> void:
	nextFrame(delta)
	await get_tree().process_frame
func newNote(where):
	var notee = note.instantiate()
	var inx = $GameArea/NoteArea.get_node(where.get_path()).get_index()
	var rotate = 90 * inx
	if inx == 1:
		rotate = 270
	elif inx == 2:
		rotate = 90
	elif inx == 3:
		rotate = 180
	where.add_child(notee)
	notee.pivot_offset = notee.size / 2
	notee.rotation_degrees = rotate
	notee.position.y = 0 - notee.size.y
func nextFrame(delta: float) -> void:
	for c in $GameArea/NoteArea.get_children():
		for note in c.get_children():
			note.position.y += NOTE_SPEED * delta
			if note.position.y > self.size.y:
				note.queue_free()
func createNotes():
	if dasfgljdshgjkhi == 0:
		newNote($GameArea/NoteArea/R)
		newNote($GameArea/NoteArea/U)
		dasfgljdshgjkhi = 1
	else:
		newNote($GameArea/NoteArea/D)
		newNote($GameArea/NoteArea/L)
		dasfgljdshgjkhi = 0
