extends Node2D

const LOGO_PATHS = [
	"res://assets/logo/logo_waste_warriors.png",
	"res://assets/logo/logo_waste_warriors.webp",
	"res://assets/logo/logo_waste_warriors.jpg"
]

const BIN_DATA = [
	{
		"category": "Organik",
		"path": "res://assets/gambar sampah/Tempat Sampah/sampah organik.png",
		"pos": Vector2(240, 235)
	},
	{
		"category": "Anorganik",
		"path": "res://assets/gambar sampah/Tempat Sampah/sampah anorganik.png",
		"pos": Vector2(465, 235)
	},
	{
		"category": "Kertas",
		"path": "res://assets/gambar sampah/Tempat Sampah/sampah kertas.png",
		"pos": Vector2(690, 235)
	},
	{
		"category": "B3",
		"path": "res://assets/gambar sampah/Tempat Sampah/sampah B3.png",
		"pos": Vector2(915, 235)
	}
]

const WASTE_DATA = [
	{
		"path": "res://assets/gambar sampah/Sampah Organik/sisa apel.png",
		"category": "Organik",
		"pos": Vector2(90, 430)
	},
	{
		"path": "res://assets/gambar sampah/Sampah Anorganik/kaleng.png",
		"category": "Anorganik",
		"pos": Vector2(290, 430)
	},
	{
		"path": "res://assets/gambar sampah/Sampah B3/baterai.png",
		"category": "B3",
		"pos": Vector2(460, 445)
	},
	{
		"path": "res://assets/gambar sampah/Sampah B3/botol pestisida.png",
		"category": "B3",
		"pos": Vector2(680, 450)
	},
	{
		"path": "res://assets/gambar sampah/Sampah Organik/kulit pisang.png",
		"category": "Organik",
		"pos": Vector2(1010, 430)
	},
	{
		"path": "res://assets/gambar sampah/Sampah Kertas/kardus.png",
		"category": "Kertas",
		"pos": Vector2(300, 560)
	},
	{
		"path": "res://assets/gambar sampah/Sampah Anorganik/botol plastik.png",
		"category": "Anorganik",
		"pos": Vector2(520, 560)
	},
	{
		"path": "res://assets/gambar sampah/Sampah Kertas/koran.png",
		"category": "Kertas",
		"pos": Vector2(750, 560)
	},
	{
		"path": "res://assets/gambar sampah/Sampah Organik/tulang ikan.png",
		"category": "Organik",
		"pos": Vector2(900, 540)
	},
	{
		"path": "res://assets/gambar sampah/Sampah Anorganik/botol kaca.png",
		"category": "Anorganik",
		"pos": Vector2(1060, 560)
	}
]

var bins: Array[Sprite2D] = []
var waste_items: Array[Sprite2D] = []

var dragging_item: Sprite2D = null
var drag_offset := Vector2.ZERO

var correct_count := 0
var wrong_count := 0

var ui: Control
var info_label: Label
var poppins_bold: Font

var pause_overlay: ColorRect = null
var pause_status_label: Label = null
var how_to_play_instance: Control = null
var result_shown := false


func _ready():
	poppins_bold = load(
		"res://assets/fonts/Poppins-Bold.ttf"
	) as Font

	build_game()


func get_gameplay_background_path() -> String:
	return "res://assets/backgrounds/bg_gameplay.png"


func get_waste_data() -> Array:
	return WASTE_DATA


func apply_poppins(control: Control):
	if poppins_bold != null:
		control.add_theme_font_override("font", poppins_bold)


func build_game():

	var bg_layer = CanvasLayer.new()
	bg_layer.layer = -10
	add_child(bg_layer)

	var bg = TextureRect.new()
	bg.texture = load(get_gameplay_background_path())
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg_layer.add_child(bg)

	var ui_layer = CanvasLayer.new()
	ui_layer.layer = 10
	ui_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ui_layer)

	ui = Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(ui)

	create_logo()
	create_information()
	create_bins()
	create_waste()


func create_logo():
	var logo_texture: Texture2D = null

	for path in LOGO_PATHS:
		if ResourceLoader.exists(path):
			logo_texture = load(path) as Texture2D
			if logo_texture != null:
				break

	if logo_texture != null:
		var logo = Sprite2D.new()
		logo.texture = logo_texture
		logo.position = Vector2(105, 55)
		logo.z_index = 20

		var tex_size = logo_texture.get_size()
		var factor = min(320.0 / tex_size.x, 105.0 / tex_size.y)
		logo.scale = Vector2.ONE * factor

		add_child(logo)
	else:
		push_error("Logo tidak ditemukan. Periksa assets/logo.")


func find_logo(folder: String) -> String:

	var dir = DirAccess.open(folder)

	if dir == null:
		return ""

	dir.list_dir_begin()
	var file_name = dir.get_next()

	while file_name != "":
		if file_name != "." and file_name != "..":
			var full_path = folder.path_join(file_name)

			if dir.current_is_dir():
				var found = find_logo(full_path)

				if found != "":
					dir.list_dir_end()
					return found
			else:
				var lower = file_name.to_lower()

				if lower.contains("logo") and (
					lower.ends_with(".png")
					or lower.ends_with(".webp")
					or lower.ends_with(".jpg")
				):
					dir.list_dir_end()
					return full_path

		file_name = dir.get_next()

	dir.list_dir_end()
	return ""


func create_information():

	info_label = Label.new()
	info_label.text = "Sampah tersisa: " + str(get_waste_data().size())
	info_label.position = Vector2(900, 15)
	info_label.size = Vector2(230, 35)
	info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	info_label.add_theme_font_size_override("font_size", 20)
	info_label.add_theme_color_override("font_color", Color.WHITE)
	info_label.add_theme_color_override("font_outline_color", Color.BLACK)
	info_label.add_theme_constant_override("outline_size", 2)

	apply_poppins(info_label)
	ui.add_child(info_label)

	create_settings_button()


func create_settings_button():

	var button = Button.new()
	button.name = "SettingsButton"
	button.text = ""

	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 0.0
	button.anchor_bottom = 0.0

	button.offset_left = -78
	button.offset_right = -22
	button.offset_top = 58
	button.offset_bottom = 114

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
	icon.text = "⚙"
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	icon.add_theme_font_size_override("font_size", 30)
	icon.add_theme_color_override("font_color", Color.WHITE)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE

	button.add_child(icon)
	ui.add_child(button)

	button.pressed.connect(open_pause_menu)


func open_pause_menu():

	if pause_overlay != null or how_to_play_instance != null:
		return

	if result_shown:
		return

	if dragging_item != null:
		dragging_item.position = dragging_item.get_meta("original_pos")
		dragging_item.z_index = 5
		dragging_item = null

	get_tree().paused = true

	pause_overlay = ColorRect.new()
	pause_overlay.name = "PauseOverlay"
	pause_overlay.color = Color(0, 0, 0, 0.78)
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	ui.add_child(pause_overlay)

	var panel = Panel.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5

	panel.offset_left = -220
	panel.offset_right = 220
	panel.offset_top = -235
	panel.offset_bottom = 235

	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color("#173E2A")
	panel_style.border_color = Color("#FFD928")
	panel_style.set_border_width_all(3)
	panel_style.set_corner_radius_all(22)

	panel.add_theme_stylebox_override("panel", panel_style)
	pause_overlay.add_child(panel)

	var title = Label.new()
	title.text = "PERMAINAN DIJEDA"
	title.position = Vector2(0, 32)
	title.size = Vector2(440, 48)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color.WHITE)
	apply_poppins(title)
	panel.add_child(title)

	var subtitle = Label.new()
	subtitle.text = "Pilih tindakan selanjutnya"
	subtitle.position = Vector2(0, 78)
	subtitle.size = Vector2(440, 30)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 16)
	subtitle.add_theme_color_override("font_color", Color("#D5EBD8"))
	apply_poppins(subtitle)
	panel.add_child(subtitle)

	make_pause_button(panel, "LANJUTKAN", 125, resume_game)
	make_pause_button(panel, "GANTI TEMPAT", 185, change_location)
	make_pause_button(panel, "CARA BERMAIN", 245, open_how_to_play)
	make_pause_button(panel, "KEMBALI KE MENU UTAMA", 305, return_to_main_menu)

	pause_status_label = Label.new()
	pause_status_label.text = "Permainan sedang dijeda."
	pause_status_label.position = Vector2(10, 385)
	pause_status_label.size = Vector2(420, 35)
	pause_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pause_status_label.add_theme_font_size_override("font_size", 14)
	pause_status_label.add_theme_color_override("font_color", Color("#F5E9A8"))
	apply_poppins(pause_status_label)
	panel.add_child(pause_status_label)


func make_pause_button(
	parent: Control,
	button_text: String,
	y: float,
	action: Callable
):

	var button = Button.new()
	button.text = button_text
	button.position = Vector2(55, y)
	button.size = Vector2(330, 48)

	button.add_theme_font_size_override("font_size", 19)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.YELLOW)
	apply_poppins(button)

	var normal = StyleBoxFlat.new()
	normal.bg_color = Color("#168B43")
	normal.border_color = Color("#FFD928")
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(12)

	var hover = StyleBoxFlat.new()
	hover.bg_color = Color("#25B95D")
	hover.border_color = Color("#FFD928")
	hover.set_border_width_all(2)
	hover.set_corner_radius_all(12)

	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)

	parent.add_child(button)
	button.pressed.connect(action)


func resume_game():

	if pause_overlay != null:
		pause_overlay.queue_free()
		pause_overlay = null

	pause_status_label = null
	get_tree().paused = false


func change_location():

	var scene_path = "res://pilih_tempat.tscn"

	if ResourceLoader.exists(scene_path):
		get_tree().paused = false
		get_tree().change_scene_to_file(scene_path)
	else:
		if pause_status_label != null:
			pause_status_label.text = "HALAMAN PILIH TEMPAT TIDAK DITEMUKAN"


func open_how_to_play():

	if how_to_play_instance != null:
		return

	if pause_overlay != null:
		pause_overlay.queue_free()
		pause_overlay = null

	pause_status_label = null
	get_tree().paused = true

	if not ResourceLoader.exists("res://how_to_play.tscn"):
		push_error("Scene how_to_play.tscn tidak ditemukan.")
		open_pause_menu()
		return

	var scene = load("res://how_to_play.tscn") as PackedScene

	if scene == null:
		push_error("Gagal memuat halaman Cara Bermain.")
		open_pause_menu()
		return

	how_to_play_instance = scene.instantiate() as Control

	if how_to_play_instance == null:
		push_error("Root Cara Bermain harus berupa Control.")
		open_pause_menu()
		return

	how_to_play_instance.process_mode = Node.PROCESS_MODE_ALWAYS
	ui.add_child(how_to_play_instance)


func close_how_to_play():

	if how_to_play_instance != null:
		how_to_play_instance.queue_free()
		how_to_play_instance = null

	get_tree().paused = false


func return_to_main_menu():

	var possible_scenes = [
		"res://MainMenu.tscn",
		"res://main_menu.tscn"
	]

	for scene_path in possible_scenes:
		if ResourceLoader.exists(scene_path):
			get_tree().paused = false
			get_tree().change_scene_to_file(scene_path)
			return

	if pause_status_label != null:
		pause_status_label.text = "FILE MAIN MENU TIDAK DITEMUKAN"


func make_sprite(
	path: String,
	position: Vector2,
	max_size: Vector2
) -> Sprite2D:

	var texture = load(path) as Texture2D

	if texture == null:
		push_error("Gambar tidak ditemukan: " + path)
		return null

	var sprite = Sprite2D.new()
	sprite.texture = texture
	sprite.position = position

	var original_size = texture.get_size()
	var scale_x = max_size.x / original_size.x
	var scale_y = max_size.y / original_size.y
	var factor = min(scale_x, scale_y)

	sprite.scale = Vector2(factor, factor)

	return sprite


func create_bins():

	for data in BIN_DATA:

		var bin = make_sprite(
			data["path"],
			data["pos"],
			Vector2(175, 245)
		)

		if bin == null:
			continue

		bin.z_index = 2
		add_child(bin)
		bins.append(bin)

		var label = Label.new()
		label.text = data["category"]
		label.position = Vector2(data["pos"].x - 85, 92)
		label.size = Vector2(170, 42)

		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

		label.add_theme_font_size_override("font_size", 25)
		label.add_theme_color_override(
			"font_color",
			Color(0.65, 0.95, 0.05)
		)

		apply_poppins(label)
		ui.add_child(label)


func create_waste():

	for data in get_waste_data():

		var item = make_sprite(
			data["path"],
			data["pos"],
			Vector2(115, 115)
		)

		if item == null:
			continue

		item.z_index = 5
		item.set_meta("category", data["category"])
		item.set_meta("original_pos", data["pos"])

		add_child(item)
		waste_items.append(item)

	info_label.text = "Sampah tersisa: " + str(waste_items.size())


func _input(event):

	if get_tree().paused or result_shown:
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				start_drag()
			else:
				if dragging_item != null:
					finish_drag()

	if event is InputEventMouseMotion:
		if dragging_item != null:
			dragging_item.position = (
				get_global_mouse_position() - drag_offset
			)


func start_drag():

	var mouse = get_global_mouse_position()

	for i in range(waste_items.size() - 1, -1, -1):

		var item = waste_items[i]

		if item.get_rect().has_point(item.to_local(mouse)):
			dragging_item = item
			drag_offset = mouse - item.position
			item.z_index = 15
			return


func finish_drag():

	var mouse = get_global_mouse_position()

	for i in range(bins.size()):

		var bin = bins[i]

		if bin.get_rect().has_point(bin.to_local(mouse)):

			var selected_category = dragging_item.get_meta("category")
			var bin_category = BIN_DATA[i]["category"]

			if selected_category == bin_category:
				correct_count += 1
			else:
				wrong_count += 1

			waste_items.erase(dragging_item)
			dragging_item.queue_free()
			dragging_item = null

			info_label.text = (
				"Sampah tersisa: "
				+ str(waste_items.size())
			)

			if waste_items.is_empty():
				show_result()

			return

	dragging_item.position = dragging_item.get_meta("original_pos")
	dragging_item.z_index = 5
	dragging_item = null


func show_result():

	if result_shown:
		return

	result_shown = true

	var final_score = max(0, 100 - (wrong_count * 10))

	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.82)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	ui.add_child(overlay)

	var title = Label.new()
	title.text = "PERMAINAN SELESAI!"
	title.position = Vector2(0, 95)
	title.size = Vector2(1152, 60)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color.WHITE)
	apply_poppins(title)
	overlay.add_child(title)

	var detail = Label.new()
	detail.text = (
		"Jawaban benar: " + str(correct_count)
		+ "\nJawaban salah: " + str(wrong_count)
		+ "\n\nSKOR AKHIR: " + str(final_score)
	)
	detail.position = Vector2(0, 170)
	detail.size = Vector2(1152, 145)
	detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	detail.add_theme_font_size_override("font_size", 25)
	detail.add_theme_color_override("font_color", Color.WHITE)
	apply_poppins(detail)
	overlay.add_child(detail)

	make_button(
		overlay,
		"MAIN LAGI",
		345,
		func():
			get_tree().reload_current_scene()
	)

	make_button(
		overlay,
		"PINDAH TEMPAT",
		410,
		change_location
	)

	make_button(
		overlay,
		"KEMBALI KE MENU UTAMA",
		475,
		return_to_main_menu
	)


func make_button(
	parent: Control,
	text_button: String,
	y: float,
	action: Callable
):

	var button = Button.new()
	button.text = text_button

	var button_width = 400.0
	var button_height = 54.0

	button.position = Vector2(
		(1152.0 - button_width) / 2.0,
		y
	)

	button.size = Vector2(
		button_width,
		button_height
	)

	if text_button.length() > 18:
		button.add_theme_font_size_override("font_size", 17)
	else:
		button.add_theme_font_size_override("font_size", 19)

	button.add_theme_color_override(
		"font_color",
		Color.WHITE
	)

	button.add_theme_color_override(
		"font_hover_color",
		Color("#FFF2A6")
	)

	button.add_theme_color_override(
		"font_pressed_color",
		Color.WHITE
	)

	apply_poppins(button)

	var normal = StyleBoxFlat.new()
	normal.bg_color = Color("#168B43")
	normal.border_color = Color("#FFD928")
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(14)
	normal.content_margin_left = 15
	normal.content_margin_right = 15
	normal.content_margin_top = 8
	normal.content_margin_bottom = 8

	var hover = StyleBoxFlat.new()
	hover.bg_color = Color("#25B95D")
	hover.border_color = Color("#FFE66D")
	hover.set_border_width_all(2)
	hover.set_corner_radius_all(14)

	var pressed = StyleBoxFlat.new()
	pressed.bg_color = Color("#116B35")
	pressed.border_color = Color("#FFD928")
	pressed.set_border_width_all(2)
	pressed.set_corner_radius_all(14)

	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", normal)

	parent.add_child(button)
	button.pressed.connect(action)


func show_message(message: String):

	var label = Label.new()
	label.text = message
	label.position = Vector2(0, 550)
	label.size = Vector2(1152, 40)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color.WHITE)

	apply_poppins(label)
	ui.add_child(label)
