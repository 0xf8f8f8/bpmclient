extends Control
var tween: Tween
var tweenRotate: Tween
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.skipIntro.connect(kill)
	if Global.isRelease:
		Global.isInIntro = true
		get_tree().current_scene.set_process_input(false)
		self.visible = true
		var bg = get_parent().get_parent().get_node("bg")
		bg.position.x += 100
		bg.pivot_offset = bg.size / 2
		bg.scale = Vector2(0.8,0.8)
		$TextureRect.modulate.a = 0
		
		tween = self.create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT).set_parallel()
		#tween.tween_property($TextureRect, "modulate:a", 1.0, 0.5).set_delay(2)
		$TextureRect.pivot_offset = $TextureRect.size / 2
		$TextureRect.scale = Vector2(3,3)
		$Panel.pivot_offset = $Panel.size / 2
		tween.tween_property($Panel, "scale", Vector2(0.9,0.9), 0.4).set_delay(0.6)
		tween.tween_property($Panel, "modulate:a", 0, 0.4).set_delay(0.6)
		tween.tween_property($TextureRect, "scale", Vector2.ONE, 0.4)
		tween.tween_property(bg, "scale", Vector2.ONE, 0.8).set_delay(1)
		tween.tween_property($ColorRect, "material:shader_parameter/blur_amount", 0.0, 0.76).set_delay(1)
		tween.tween_property($ColorRect, "material:shader_parameter/mix_amount", 0.0, 0.8).set_delay(1)
		#tween.tween_property($TextureRect, "modulate:a", 0.0, 0.3).set_delay(.8)
		tween.tween_property(bg, "position:x", bg.position.x - 100, 1.2).set_delay(1)
		await tween.finished
		get_tree().current_scene.set_process_input(true)
		get_parent().visible = false
		Global.isInIntro = false
	else:
		self.visible = false
	

func _process(delta: float) -> void:
	$Panel/TextureRect2.rotation_degrees += -4
	

func kill():
	var bg = get_parent().get_parent().get_node("bg")
	self.visible = false
	bg.pivot_offset = bg.size / 2
	bg.scale = Vector2.ONE
	bg.position.x -= 100
	if tween:
		tween.kill()
	Global.isInIntro = false
