# REprint_converter     Dziq 2026

extends Control

signal anim_on_start
signal anim_image_show
signal anim_image_hide
signal anim_on_end

@onready var label   = $Label
@onready var label2  = $Label2
@onready var BG      = $BG2
@onready var image   = $Image
@onready var special = $Special_Effects
@onready var icon    = $drop_icon

@onready var sound_convert   := AudioStreamPlayer.new()
@onready var sound_finished  := AudioStreamPlayer.new()
@onready var pixels          := AudioStreamPlayer.new()

var is_alpha   :  int
var is_sticker :  int

var version  := 1.0


#var next_delay       : float
#var everything_count : int
#var drop_count       : int





func _ready():
	get_window().files_dropped.connect(_on_files_dropped)

	$VersionNum.text  = "v"+str(version)
	#label.text        = "DROP IMAGES HERE"
	label2.text       = ""

	BG.modulate.a     = 0.0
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

	emit_signal("anim_on_start", image, icon, label, label2, BG)
	await special.finished

	for file in files:
		everything_count += 1
		var ext   = file.get_extension().to_lower()

		if ext in ["png", "jpg", "jpeg", "bmp", "tga"]:
			count += 1
			image.texture  = ImageTexture.create_from_image(Image.load_from_file(file))
			basename       = file.get_file().get_basename()

			emit_signal("anim_image_show", image, label2, next_delay, basename, sound_convert)
			await special.finished

			convert_to_cfg(file)

			emit_signal("anim_image_hide", image, next_delay, everything_count, drop_count)
			await special.finished

	emit_signal("anim_on_end", count, drop_count, label, label2, BG, icon, sound_finished)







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
