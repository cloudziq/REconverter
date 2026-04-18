extends Node

signal finished


@onready var anim  : Tween
@onready var anim2 : Tween





func anim_on_start(image, icon, label, label2, BG) -> void:
	label2.text       = ""
	image.modulate.a  = 0
	image.visible     = false
	if anim: anim.kill()
	anim = get_tree().create_tween().set_parallel()
	anim.tween_property(label, "modulate:a",  0, .4)
	anim.tween_property(BG,    "modulate:a", .8, .6)
	anim.tween_property(icon,  "modulate:a",  0, .6)
	await get_tree().create_timer(.62).timeout
	finished.emit()




func anim_image_show(image, label, next_delay, basename, sound) -> void:
	image.visible = true
	if anim2: anim2.kill()
	anim2 = get_tree().create_tween()
	anim2.tween_property(image, "modulate:a", 1, next_delay).set_ease(Tween.EASE_IN)

	label.text  = "processing:  %s" % [basename]
	sound.pitch_scale  = randf_range(.8, 1.4)
	sound.play()
	await get_tree().create_timer(next_delay +.1).timeout
	finished.emit()




func anim_image_hide(image, next_delay, everything_count, drop_count) -> void:
	if everything_count == drop_count:
		next_delay  = 4
	anim2 = get_tree().create_tween()
	anim2.tween_property(image, "modulate:a", 0, next_delay).set_ease(Tween.EASE_OUT)
	if everything_count != drop_count:
		await get_tree().create_timer(next_delay+.024).timeout
	else:
		await get_tree().create_timer(.1).timeout
	finished.emit()




func anim_on_end(count, drop_count, label, label2, BG, icon, sound) -> void:
	anim  = get_tree().create_tween().set_parallel()
	anim.tween_property(label, "modulate:a", 1, 1)
	anim.tween_property(BG,    "modulate:a", 0, 3.2)
	anim.tween_property(icon,  "modulate:a", 1, 2.8).set_delay(1.6)

	label2.text = "%d/%d FILES CONVERTED" % [count, drop_count]
	sound.pitch_scale = randf_range(1.82, 2.06)
	sound.play()
	finished.emit()
