extends Button
var tween
var scaleFinal = 1.1
@export var mult = 1.0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.mouse_entered.connect(hover)
	self.mouse_exited.connect(unhover)
	scaleFinal *= mult
func hover():
	self.pivot_offset = size / 2
	if tween:
		tween.kill()
	tween = create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT).set_parallel()
	self.offset_transform_enabled = true
	tween.tween_property(self, "offset_transform_scale", Vector2(1.1,1.1), 0.4)
	tween.tween_property(self, "modulate:a", 2.0, 0.4)

	
func unhover():
	self.pivot_offset = size / 2
	if tween:
		tween.kill()
	tween = create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT).set_parallel()
	self.offset_transform_enabled = true
	tween.tween_property(self, "offset_transform_scale", Vector2(1,1), 0.4)
	tween.tween_property(self, "modulate:a", 1.0, 0.4)
