extends Control

const FONT_PATH = "res://assets/fonts/Poppins-Bold.ttf"
const BG_PATH = "res://assets/backgrounds/bg_main_menu.png"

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
	create_instruction_panel()
	create_back_button()


func apply_font(control: Control):
	if bold_font:
		control.add_theme_font_override("font", bold_font)


func create_background():
	var bg = TextureRect.new()
	bg.name = "Background"

	add_child(bg)
	move_child(bg, 0)

	bg.texture = load(BG_PATH)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE


func create_overlay():
	var overlay = ColorRect.new()

	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	overlay.color = Color(0.02, 0.12, 0.06, 0.30)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE


func create_title():
	var title = Label.new()

	title.text = "CARA BERMAIN"
	add_child(title)

	title.anchor_left = 0.5
	title.anchor_right = 0.5
	title.anchor_top = 0.0
	title.anchor_bottom = 0.0

	title.offset_left = -300
	title.offset_right = 300
	title.offset_top = 35
	title.offset_bottom = 110

	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color.WHITE)
	apply_font(title)


func create_instruction_panel():
	var panel = Panel.new()
	add_child(panel)

	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5

	panel.offset_left = -420
	panel.offset_right = 420
	panel.offset_top = -205
	panel.offset_bottom = 195

	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.02, 0.22, 0.10, 0.92)
	style.border_color = Color("#FFD928")
	style.set_border_width_all(4)
	style.set_corner_radius_all(24)

	panel.add_theme_stylebox_override("panel", style)

	var container = VBoxContainer.new()
	panel.add_child(container)

	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.offset_left = 30
	container.offset_right = -30
	container.offset_top = 24
	container.offset_bottom = -20

	container.add_theme_constant_override("separation", 13)

	var instructions = [
		"Pilih lokasi permainan: Sungai Desa, Taman Kota, atau Pantai.",
		"Perhatikan sampah yang tersebar di area permainan.",
		"Klik dan seret sampah untuk mengambilnya.",
		"Masukkan sampah ke tempat sampah sesuai kategorinya.",
		"Jawaban benar mendapat 10 poin, jawaban salah mengurangi 10 poin.",
		"Bersihkan seluruh sampah dan raih skor tertinggi!"
	]

	for instruction in instructions:
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		container.add_child(row)

		var marker = Label.new()
		marker.text = "◆"
		marker.custom_minimum_size = Vector2(20, 0)

		marker.add_theme_font_size_override("font_size", 14)
		marker.add_theme_color_override(
			"font_color",
			Color("#FFD928")
		)
		apply_font(marker)

		row.add_child(marker)

		var label = Label.new()
		label.text = instruction
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		label.add_theme_font_size_override("font_size", 17)
		label.add_theme_color_override("font_color", Color.WHITE)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

		apply_font(label)

		row.add_child(label)


func create_back_button():
	var button = Button.new()

	add_child(button)

	button.anchor_left = 0.5
	button.anchor_right = 0.5
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0

	button.offset_left = -220
	button.offset_right = 220
	button.offset_top = -95
	button.offset_bottom = -25

	button.add_theme_font_size_override("font_size", 20)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.YELLOW)

	apply_font(button)

	var normal = StyleBoxFlat.new()
	normal.bg_color = Color("#168B43")
	normal.border_color = Color("#FFD928")
	normal.set_border_width_all(4)
	normal.set_corner_radius_all(16)

	button.add_theme_stylebox_override("normal", normal)

	var hover = StyleBoxFlat.new()
	hover.bg_color = Color("#25B95D")
	hover.border_color = Color("#FFF176")
	hover.set_border_width_all(4)
	hover.set_corner_radius_all(16)

	button.add_theme_stylebox_override("hover", hover)

	var pressed = StyleBoxFlat.new()
	pressed.bg_color = Color("#116B35")
	pressed.border_color = Color("#FFD928")
	pressed.set_border_width_all(4)
	pressed.set_corner_radius_all(16)

	button.add_theme_stylebox_override("pressed", pressed)

	var current_scene = get_tree().current_scene

	if current_scene != self and current_scene.has_method("close_how_to_play"):
		button.text = "KEMBALI KE PERMAINAN"
	else:
		button.text = "KEMBALI KE MENU UTAMA"

	button.pressed.connect(_on_back_pressed)


func _on_back_pressed():
	var current_scene = get_tree().current_scene

	if current_scene != self and current_scene.has_method("close_how_to_play"):
		current_scene.close_how_to_play()
		return

	var possible_scenes = [
		"res://MainMenu.tscn",
		"res://main_menu.tscn"
	]

	for scene_path in possible_scenes:
		if ResourceLoader.exists(scene_path):
			get_tree().change_scene_to_file(scene_path)
			return

	push_error("Scene Main Menu tidak ditemukan.")
