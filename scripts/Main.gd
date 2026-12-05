extends Node

const UI = preload("res://scripts/UI.gd")
const WorldS = preload("res://scripts/World.gd")

var ui = null
var root = null
var menu = null
var bg = null
var world = null
var loading = null
var bar = null
var flick_t = 0.0
var in_menu = true
var starting = false

const HINTS = [
	"Walk softly. It listens before it looks.",
	"Crouching makes you quieter. Running makes you loud.",
	"It has never opened a locker.",
	"Closed doors slow it down. Not by much.",
	"Notes are kept in your inventory. Read them again.",
]

func _ready():
	Engine.max_fps = 60
	ui = CanvasLayer.new()
	ui.layer = 20
	add_child(ui)
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	# IMPORTANT: this layer sits above the in-game HUD. It must not swallow touches,
	# otherwise the HUD (Close button, pause menu, touch controls) can never be pressed.
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = UI.theme()
	ui.add_child(root)
	_show_menu()

func _clear():
	for c in root.get_children(): c.queue_free()
	menu = null
	bg = null

func _show_menu():
	_clear()
	in_menu = true
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Sfx.stop_all()
	Sfx.loop("menu_drone", "amb_drone", "Music", -10.0)
	Sfx.loop("menu_wind", "amb_wind", "Ambience", -18.0)
	var vs = get_viewport().get_visible_rect().size
	var black = ColorRect.new()
	black.color = Color.BLACK
	black.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(black)
	bg = TextureRect.new()
	bg.texture = load("res://ui/menu_bg.png")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.anchor_left = 0.42
	bg.anchor_right = 1.0
	bg.anchor_top = 0.0
	bg.anchor_bottom = 1.0
	root.add_child(bg)
	var g = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.6])
	g.colors = PackedColorArray([Color(0, 0, 0, 1), Color(0, 0, 0, 0)])
	var gt = GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0.5)
	gt.fill_to = Vector2(1, 0.5)
	gt.width = 256
	gt.height = 8
	var fadeL = TextureRect.new()
	fadeL.texture = gt
	fadeL.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fadeL.stretch_mode = TextureRect.STRETCH_SCALE
	fadeL.anchor_left = 0.42
	fadeL.anchor_right = 0.75
	fadeL.anchor_bottom = 1.0
	root.add_child(fadeL)
	var lh = vs.y * 0.36
	var logo = TextureRect.new()
	logo.texture = load("res://ui/title_logo.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	logo.position = Vector2(24, 8)
	logo.size = Vector2(lh * 940.0 / 520.0, lh)
	root.add_child(logo)
	var names = []
	if Game.has_save(): names.append("Continue")
	names.append("New Game")
	names.append("Settings")
	names.append("Credits")
	var top = lh + vs.y * 0.05
	var n = names.size() + (0 if OS.has_feature("mobile") else 1)
	var bh = clamp((vs.y - top - 40.0) / n - 8.0, 56.0, 80.0)
	menu = VBoxContainer.new()
	menu.add_theme_constant_override("separation", 8)
	menu.position = Vector2(48, top)
	root.add_child(menu)
	if Game.has_save():
		menu.add_child(UI.button("Continue", func(): _start(true), 440))
	menu.add_child(UI.button("New Game", func(): _start(false), 440))
	menu.add_child(UI.button("Settings", _settings, 440))
	menu.add_child(UI.button("Credits", func(): _credits(false), 440))
	if not OS.has_feature("mobile"):
		menu.add_child(UI.button("Quit", func(): get_tree().quit(), 440))
	for b in menu.get_children(): b.custom_minimum_size.y = bh
	var v = Label.new()
	v.text = "Season 1  -  v1.2"
	v.add_theme_font_size_override("font_size", 24)
	v.modulate.a = 0.6
	v.position = Vector2(vs.x - 260, vs.y - 44)
	root.add_child(v)

func _process(delta):
	if in_menu and bg:
		flick_t -= delta
		if flick_t <= 0.0:
			flick_t = randf_range(0.05, 0.25)
			var k = 1.0 if randf() > 0.12 else randf_range(0.35, 0.7)
			bg.modulate = Color(k, k, k)

func _settings():
	_clear()
	var bgc = ColorRect.new()
	bgc.color = Color(0, 0, 0, 1)
	bgc.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(bgc)
	var cc = CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(cc)
	cc.add_child(UI.settings_panel(_show_menu, _controls))

func _controls():
	_clear()
	root.add_child(UI.controls_screen(_settings))

func _credits(ending):
	_clear()
	in_menu = false
	var vs = get_viewport().get_visible_rect().size
	var bgc = ColorRect.new()
	bgc.color = Color.BLACK
	bgc.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(bgc)
	var l = Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size = Vector2(min(vs.x * 0.8, 900), vs.y)
	l.position = Vector2((vs.x - l.size.x) / 2.0, vs.y)
	l.add_theme_font_size_override("font_size", 44)
	l.add_theme_font_override("font", UI.head())
	var head = "THANK YOU FOR PLAYING\n\n" if ending else ""
	l.text = head + "THE ATTENDANT\nSEASON 1\n\nA game by GuyInCrown\n\nStory, design and code\nbuilt with Claude (Anthropic)\n\nMade with Godot Engine 4\n(MIT licence - godotengine.org)\n\nFonts: Big Shoulders and Work Sans\n(SIL Open Font Licence)\n\nTextures, sounds and models are\nprocedurally generated.\n\nSomeone is always watching...\n\nSeason 2 - soon."
	root.add_child(l)
	var tw = create_tween()
	tw.tween_property(l, "position:y", -l.get_minimum_size().y - 100.0, 26.0 if ending else 18.0)
	tw.tween_callback(_show_menu)
	var skip = UI.button("Skip", _show_menu, 200)
	skip.position = Vector2(vs.x - 240, vs.y - 110)
	root.add_child(skip)

func _start(continue_save):
	if starting: return
	starting = true
	if continue_save and Game.load_game():
		pass
	else:
		Game.new_game()
	_run_world()

func _run_world():
	in_menu = false
	Sfx.stop_all()
	_clear()
	_show_loading()
	world = Node3D.new()
	world.set_script(WorldS)
	add_child(world)
	world.progress.connect(func(p): bar.value = p * 100.0)
	world.quit_to_menu.connect(_to_menu)
	world.restart_checkpoint.connect(_restart)
	world.finished_episode.connect(_finished)
	await world.setup()
	loading.queue_free()
	loading = null
	starting = false
	world.begin()

func _show_loading():
	var vs = get_viewport().get_visible_rect().size
	loading = Control.new()
	loading.set_anchors_preset(Control.PRESET_FULL_RECT)
	var c = ColorRect.new()
	c.color = Color.BLACK
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	loading.add_child(c)
	var l = Label.new()
	l.text = "ENTERING VESPER HOLLOW...\n\n" + HINTS[randi() % HINTS.size()]
	l.add_theme_font_size_override("font_size", 34)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size = Vector2(vs.x * 0.8, 160)
	l.position = Vector2(vs.x * 0.1, vs.y * 0.3)
	loading.add_child(l)
	bar = ProgressBar.new()
	bar.size = Vector2(vs.x * 0.5, 22)
	bar.position = Vector2(vs.x * 0.25, vs.y * 0.68)
	var bfill = StyleBoxFlat.new()
	bfill.bg_color = UI.CRIMSON
	bfill.set_corner_radius_all(0)
	var bback = StyleBoxFlat.new()
	bback.bg_color = Color(0.15, 0.13, 0.12)
	bback.set_corner_radius_all(0)
	bar.add_theme_stylebox_override("fill", bfill)
	bar.add_theme_stylebox_override("background", bback)
	bar.show_percentage = false
	bar.min_value = 0.0
	bar.max_value = 100.0
	loading.add_child(bar)
	ui.add_child(loading)

func _free_world():
	get_tree().paused = false
	Sfx.stop_all()
	if world:
		world.queue_free()
		world = null

func _restart():
	_free_world()
	await get_tree().process_frame
	await get_tree().process_frame
	if not Game.load_game():
		Game.new_game()
	starting = true
	_run_world()

func _to_menu():
	_free_world()
	starting = false
	_show_menu()

func _finished():
	_free_world()
	starting = false
	_credits(true)
