extends Control

const FONT_PATH = "res://assets/fonts/Poppins-Bold.ttf"

const BG_MAIN_MENU = "res://assets/backgrounds/bg_main_menu.png"
const BG_SUNGAI = "res://assets/backgrounds/bg_gameplay.png"
const BG_TAMAN = "res://assets/backgrounds/bg_tamankota.png"
const BG_PANTAI = "res://assets/backgrounds/bg_pantai.png"

var bold_font: Font


func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	if ResourceLoader.exists(FONT_PATH):
		bold_font = load(FONT_PATH) as Font
	else:
		push_error("Font Poppins tidak ditemukan: " + FONT_PATH)

	create_background()
	create_overlay()
	create_title()
	create_location_cards()
	create_back_button()


func create_background():
	var bg = TextureRect.new()
	bg.name = "Background"
	bg.texture = load(BG_MAIN_MENU)

	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE

	add_child(bg)
	move_child(bg, 0)


func create_overlay():
	var overlay = ColorRect.new()
	overlay.color = Color(0.02, 0.10, 0.16, 0.48)

	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE

	add_child(overlay)


func create_title():
	var title = Label.new()
	title.text = "PILIH TEMPAT"

	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	title.anchor_left = 0.5
	title.anchor_right = 0.5
	title.anchor_top = 0.0
	title.anchor_bottom = 0.0

	title.offset_left = -350
	title.offset_right = 350
	title.offset_top = 35
	title.offset_bottom = 100

	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", Color.WHITE)

	if bold_font:
		title.add_theme_font_override("font", bold_font)

	add_child(title)

	var subtitle = Label.new()
	subtitle.text = "Pilih lokasi yang ingin kamu bersihkan!"

	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	subtitle.anchor_left = 0.5
	subtitle.anchor_right = 0.5
	subtitle.anchor_top = 0.0
	subtitle.anchor_bottom = 0.0

	subtitle.offset_left = -350
	subtitle.offset_right = 350
	subtitle.offset_top = 105
	subtitle.offset_bottom = 145

	subtitle.add_theme_font_size_override("font_size", 19)
	subtitle.add_theme_color_override("font_color", Color.WHITE)

	if bold_font:
		subtitle.add_theme_font_override("font", bold_font)

	add_child(subtitle)


func create_location_cards():
	var container = HBoxContainer.new()

	container.anchor_left = 0.5
	container.anchor_right = 0.5
	container.anchor_top = 0.5
	container.anchor_bottom = 0.5

	container.offset_left = -510
	container.offset_right = 510
	container.offset_top = -105
	container.offset_bottom = 175

	container.add_theme_constant_override("separation", 25)
	container.alignment = BoxContainer.ALIGNMENT_CENTER

	add_child(container)

	container.add_child(create_location_card(
		"SUNGAI DESA",
		"Bersihkan sungai dari sampah!",
		"sungai",
		"res://assets/backgrounds/bg_gameplay.png"
	))

	container.add_child(create_location_card(
		"TAMAN KOTA",
		"Jaga taman tetap bersih!",
		"taman",
		"res://assets/backgrounds/bg_tamankota.png"
	))

	container.add_child(create_location_card(
		"PANTAI",
		"Selamatkan pantai dari sampah!",
		"pantai",
		"res://assets/backgrounds/bg_pantai.png"
	))


func create_location_card(
	title_text: String,
	description_text: String,
	location_id: String,
	image_path: String
) -> Button:

	var card = Button.new()

	card.custom_minimum_size = Vector2(310, 260)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.text = ""

	var normal = StyleBoxFlat.new()
	normal.bg_color = Color(0.92, 0.97, 1.0, 1)
	normal.set_corner_radius_all(20)
	normal.set_border_width_all(4)
	normal.border_color = Color(0.10, 0.42, 0.68)

	var hover = normal.duplicate()
	hover.border_color = Color(1.0, 0.82, 0.20)
	hover.bg_color = Color.WHITE

	var pressed = normal.duplicate()
	pressed.bg_color = Color(0.80, 0.91, 1.0)

	card.add_theme_stylebox_override("normal", normal)
	card.add_theme_stylebox_override("hover", hover)
	card.add_theme_stylebox_override("pressed", pressed)
	card.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	var preview = TextureRect.new()
	preview.texture = load(image_path)

	if preview.texture == null:
		push_error("Background tidak ditemukan: " + image_path)

	preview.anchor_left = 0
	preview.anchor_right = 1
	preview.anchor_top = 0
	preview.anchor_bottom = 1

	preview.offset_left = 5
	preview.offset_right = -5
	preview.offset_top = 5
	preview.offset_bottom = -55

	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE

	card.add_child(preview)

	var name_label = Label.new()
	name_label.text = title_text

	name_label.anchor_left = 0
	name_label.anchor_right = 1
	name_label.anchor_top = 1
	name_label.anchor_bottom = 1

	name_label.offset_left = 5
	name_label.offset_right = -5
	name_label.offset_top = -53
	name_label.offset_bottom = -25

	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	name_label.add_theme_font_size_override("font_size", 22)
	name_label.add_theme_color_override(
		"font_color",
		Color(0.04, 0.25, 0.43)
	)

	if bold_font:
		name_label.add_theme_font_override("font", bold_font)

	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	card.add_child(name_label)

	var description = Label.new()
	description.text = description_text

	description.anchor_left = 0
	description.anchor_right = 1
	description.anchor_top = 1
	description.anchor_bottom = 1

	description.offset_left = 5
	description.offset_right = -5
	description.offset_top = -25
	description.offset_bottom = -5

	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	description.add_theme_font_size_override("font_size", 12)
	description.add_theme_color_override(
		"font_color",
		Color(0.20, 0.35, 0.45)
	)

	description.mouse_filter = Control.MOUSE_FILTER_IGNORE

	card.add_child(description)

	card.pressed.connect(
		func(): select_location(location_id)
	)

	return card


func select_location(location_id: String):
	get_tree().set_meta("waste_warriors_location", location_id)

	var target_scene = "res://gameplay.tscn"

	if location_id == "taman":
		target_scene = "res://gameplay2.tscn"

	elif location_id == "pantai":
		target_scene = "res://gameplay3.tscn"

	get_tree().change_scene_to_file(target_scene)


func create_back_button():
	var back = Button.new()

	back.text = "KEMBALI KE MENU UTAMA"

	back.anchor_left = 0.5
	back.anchor_right = 0.5
	back.anchor_top = 1.0
	back.anchor_bottom = 1.0

	back.offset_left = -180
	back.offset_right = 180
	back.offset_top = -75
	back.offset_bottom = -20

	back.add_theme_font_size_override("font_size", 17)
	back.add_theme_color_override("font_color", Color.WHITE)
	back.add_theme_color_override("font_hover_color", Color.YELLOW)

	if bold_font:
		back.add_theme_font_override("font", bold_font)

	var normal = StyleBoxFlat.new()
	normal.bg_color = Color("#168B43")
	normal.border_color = Color("#FFD928")
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(15)

	var hover = StyleBoxFlat.new()
	hover.bg_color = Color("#25B95D")
	hover.border_color = Color("#FFD928")
	hover.set_border_width_all(3)
	hover.set_corner_radius_all(15)

	var pressed = StyleBoxFlat.new()
	pressed.bg_color = Color("#116B35")
	pressed.border_color = Color("#FFD928")
	pressed.set_border_width_all(3)
	pressed.set_corner_radius_all(15)

	back.add_theme_stylebox_override("normal", normal)
	back.add_theme_stylebox_override("hover", hover)
	back.add_theme_stylebox_override("pressed", pressed)

	back.pressed.connect(
		func(): get_tree().change_scene_to_file("res://MainMenu.tscn")
	)

	add_child(back)
