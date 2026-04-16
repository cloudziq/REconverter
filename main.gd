# REprint_converter     Dziq 2026


extends Control

@onready var label   = $Label
@onready var label2  = $Label2
@onready var BG2     = $BG2
@onready var image   = $Image

@onready var sound_finished  := AudioStreamPlayer.new()
@onready var sound_convert   := AudioStreamPlayer.new()
@onready var pixels          := AudioStreamPlayer.new()

@onready var anim  : Tween
@onready var anim2 : Tween

var is_alpha   :  int
var is_sticker :  int

var version  := 1.0








func _ready():
	get_window().files_dropped.connect(_on_files_dropped)

	$VersionNum.text  = "v"+str(version)
	label.text        = "DRAG AND DROP IMAGES HERE"
	label2.text       = ""

	BG2.modulate.a    = 0.0
	image.visible     = false

	add_child(sound_finished)
	add_child(sound_convert)
	add_child(pixels)

	sound_convert.stream  = load("res://sound_convert.ogg")
	sound_convert.volume_db     -= 6
	sound_finished.stream = load("res://sound_finished.ogg")
	sound_finished.volume_db     -= 10
	pixels.stream         = load("res://pixels.ogg")
	pixels.volume_db     -= 38
	start_music()

	pixels.connect("finished", start_music)






func _on_files_dropped(files: PackedStringArray):
	var basename         :  String
	var count            := 0
	var everything_count := 0
	var drop_count       := files.size()
	var next_delay       := .1    #delay between each file

	label2.text       = ""

	image.modulate.a  = 0.0
	image.visible     = false

	if anim: anim.kill()
	anim = get_tree().create_tween().set_parallel()
	anim.tween_property(label, "modulate:a", .0, .36)
	anim.tween_property(BG2,   "modulate:a", .8, .60)
	await get_tree().create_timer(.62).timeout

	for file in files:
		everything_count += 1
		var ext   = file.get_extension().to_lower()
		#basename  = file.get_file().get_basename()

		if ext in ["png", "jpg", "jpeg", "bmp", "tga"]:
			count += 1
			label2.text      = "processing:  %s" % [basename]
			image.texture    = ImageTexture.create_from_image(Image.load_from_file(file))
			image.visible    = true

			if anim2: anim2.kill()
			anim2 = get_tree().create_tween()
			anim2.tween_property(image, "modulate:a", 1, next_delay).set_ease(Tween.EASE_IN)

			sound_convert.pitch_scale = randf_range(.8, 1.4)
			sound_convert.play()
			await get_tree().create_timer(next_delay+.024).timeout

			convert_to_cfg(file)

			if everything_count == drop_count:
				next_delay  = 4

			anim2 = get_tree().create_tween()
			anim2.tween_property(image, "modulate:a", 0, next_delay).set_ease(Tween.EASE_OUT)

			if everything_count != drop_count:
				await get_tree().create_timer(next_delay+.024).timeout

	label2.text = "%d/%d FILES CONVERTED" % [count, drop_count]
	sound_finished.pitch_scale = randf_range(1.82, 2.06)
	sound_finished.play()

	anim  = get_tree().create_tween().set_parallel()
	anim.tween_property(label, "modulate:a", 1, 1)
	anim.tween_property(BG2,   "modulate:a", 0, 3.2)








func convert_to_cfg(file: String) ->void:
	var pixel_color     : Color     #actual pixel
	var pixel_data      : String    #converted pixel to formated string
	var chunk           : int       #counter
	var big_chunk       : int       #counter

	var img             = Image.load_from_file(file)
	var detected_alpha  = img.detect_alpha()

	var width   = img.get_width()
	var height  = img.get_height()

	if detected_alpha == 0:
		is_alpha    = 0
		is_sticker  = 0
	if detected_alpha == 1:
		is_alpha    = 0
		is_sticker  = 1
	if detected_alpha == 2:
		is_alpha    = 1
		is_sticker  = 1

	big_chunk  = 0

	var output_path  = file.get_basename() + ".cfg"
	var output_file  = FileAccess.open(output_path, FileAccess.WRITE)

	output_file.store_line("//made with:  REprint_converter v"+str(version)+"   by Dziq 2026")
	output_file.store_line("\n\nxsize = %d  ;  ysize = %d  ;  is_alpha = %d  ; is_sticker = %d" % [width, height, is_alpha, is_sticker])
	output_file.store_line("\n\nimage_data = [")

	for y in range(height):
		if big_chunk == 0:
			output_file.store_string("[\n\t[[")
		else:
			output_file.store_string("\t[[")

		chunk      = 0
		big_chunk += 1

		for x in range(width):
			pixel_color  = img.get_pixel(x, y)

			if detected_alpha != 0:
				pixel_data = "(%.1f %.1f %.1f %.1f)" % [pixel_color.r, pixel_color.g, pixel_color.b, pixel_color.a]
			else:
				pixel_data = "(%.1f %.1f %.1f)" % [pixel_color.r, pixel_color.g, pixel_color.b]
			output_file.store_string(pixel_data)

			chunk += 1
			if chunk == 32 && x < width-1:
				chunk      = 0
				output_file.store_string("]  [")

		if big_chunk == 8 && y < height-1:
			big_chunk      = 0
			output_file.store_string("]]\n]\n")
		else:
			output_file.store_string("]]\n")


	output_file.store_line("]\n]")
	output_file.close()






func start_music() ->void:
	pixels.pitch_scale = randf_range(1.06, 1.20)
	pixels.play()






#func detect_features(img: Image, width: int, height: int) ->void:
	#var pixel_color     :  Color
	#var is_full_alpha   := 0
	#var is_sticker_temp := 0
	#var stop            := false
#
	#if ! img.detect_alpha() == 0:
		#print ("alpha")
#
		#for y in range(height):
			#for x in range(width):
				#pixel_color  = img.get_pixel(x, y)
				#if pixel_color.a > 0 && pixel_color.a < .9:
					#is_alpha              = 1
				#elif pixel_color.a == 0:
					#is_full_alpha         = 1
				#if pixel_color.a >= .9:
					#is_sticker_temp       = 1
				#if is_alpha && is_full_alpha && is_sticker_temp:
					#stop = true ; break
			#if stop:
				#break
				#print("BREAK")
#
			#if is_sticker_temp && (is_alpha || is_full_alpha):
				#is_sticker = 1
