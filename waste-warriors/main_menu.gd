
extends Control

const FONT_PATH = "res://assets/fonts/Poppins-Bold.ttf"
const LOGO_PATH = "res://assets/logo/logo_waste_warriors.png"
const BACKGROUND_PATH = "res://assets/backgrounds/bg_main_menu.png"

var bold_font: Font


func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	if ResourceLoader.exists(FONT_PATH):
		bold_font = load(FONT_PATH) as Font
	else:
		push_error("Font Poppins tidak ditemukan: " + FONT_PATH)

	create_background()
	create_overlay()
	create_logo()
	create_buttons()
	create_quit_button()


func create_background():
	var bg = TextureRect.new()
	bg.name = "Background"
	bg.texture = load(BACKGROUND_PATH)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	move_child(bg, 0)


func create_overlay():
	var overlay = ColorRect.new()
	overlay.name = "Overlay"
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.02, 0.10, 0.04, 0.12)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)


func create_logo():
	if not ResourceLoader.exists(LOGO_PATH):
		push_error("Logo tidak ditemukan: " + LOGO_PATH)
		return

	var logo = TextureRect.new()
	logo.name = "Logo"
	logo.texture = load(LOGO_PATH)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	logo.anchor_left = 0.5
	logo.anchor_right = 0.5
	logo.anchor_top = 0.0
	logo.anchor_bottom = 0.0

	logo.offset_left = -310
	logo.offset_right = 310
	logo.offset_top = 15
	logo.offset_bottom = 325

	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(logo)


func create_buttons():
	create_menu_button("MULAI BERMAIN", 0.64, _on_play_pressed)
	create_menu_button("CARA BERMAIN", 0.79, _on_how_to_play_pressed)


func create_menu_button(button_text: String, position_y: float, callback: Callable):
	var button = Button.new()
	button.text = button_text
	add_child(button)

	button.anchor_left = 0.5
	button.anchor_right = 0.5
	button.anchor_top = position_y
	button.anchor_bottom = position_y

	button.offset_left = -175
	button.offset_right = 175
	button.offset_top = -32
	button.offset_bottom = 32

	button.add_theme_font_size_override("font_size", 25)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.YELLOW)

	if bold_font:
		button.add_theme_font_override("font", bold_font)

	button.add_theme_stylebox_override("normal", create_button_style(Color("#168B43")))
	button.add_theme_stylebox_override("hover", create_button_style(Color("#25B95D")))
	button.add_theme_stylebox_override("pressed", create_button_style(Color("#116B35")))

	button.pressed.connect(callback)




func create_quit_button():
	var button = Button.new()
	button.name = "QuitButton"
	button.text = ""
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 0.0
	button.anchor_bottom = 0.0

	button.offset_left = -72
	button.offset_right = -24
	button.offset_top = 24
	button.offset_bottom = 72

	var normal = StyleBoxFlat.new()
	normal.bg_color = Color("#168B43")
	normal.border_color = Color("#FFD928")
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(12)

	var hover = StyleBoxFlat.new()
	hover.bg_color = Color("#25B95D")
	hover.border_color = Color("#FFD928")
	hover.set_border_width_all(3)
	hover.set_corner_radius_all(12)

	var pressed = StyleBoxFlat.new()
	pressed.bg_color = Color("#116B35")
	pressed.border_color = Color("#FFD928")
	pressed.set_border_width_all(3)
	pressed.set_corner_radius_all(12)

	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)

	var icon = Label.new()
	icon.text = "⏻"
	icon.add_theme_font_size_override("font_size", 35)
	icon.add_theme_color_override("font_color", Color.WHITE)
	icon.add_theme_color_override("font_outline_color", Color.WHITE)
	icon.add_theme_constant_override("outline_size", 1)
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon.offset_left = 1
	icon.offset_right = 1
	icon.offset_top = -2
	icon.offset_bottom = -2
	icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE

	if bold_font:
		icon.add_theme_font_override("font", bold_font)

	button.add_child(icon)
	add_child(button)

	button.pressed.connect(_on_quit_pressed)


func create_button_style(button_color: Color) -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = button_color
	style.border_color = Color("#FFD928")
	style.set_border_width_all(4)
	style.set_corner_radius_all(18)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	return style


func _on_play_pressed():
	get_tree().change_scene_to_file("res://pilih_tempat.tscn")


func _on_how_to_play_pressed():
	get_tree().change_scene_to_file("res://how_to_play.tscn")


func _on_quit_pressed():
	get_tree().quit()
