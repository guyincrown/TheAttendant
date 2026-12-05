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
	var lw = min(vs.x * 0.5, 620.0)
	var logo = TextureRect.new()
	logo.texture = load("res://ui/title_logo.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	logo.position = Vector2(24, 8)
	logo.size = Vector2(lw, lw * 520.0 / 940.0)
	root.add_child(logo)
	menu = VBoxContainer.new()
	menu.add_theme_constant_override("separation", 8)
	menu.position = Vector2(60, logo.size.y + 28)
	root.add_child(menu)
	if Game.has_save():
		menu.add_child(UI.button("Continue", func(): _start(true), 300))
	menu.add_child(UI.button("New Game", func(): _start(false), 300))
	menu.add_child(UI.button("Settings", _settings, 300))
	menu.add_child(UI.button("Credits", func(): _credits(false), 300))
	if not OS.has_feature("mobile"):
		menu.add_child(UI.button("Quit", func(): get_tree().quit(), 300))
	var v = Label.new()
	v.text = "Episode 1  -  v1.0"
	v.modulate.a = 0.5
	v.position = Vector2(24, vs.y - 34)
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
	var vs = get_viewport().get_visible_rect().size
	var bgc = ColorRect.new()
	bgc.color = Color(0, 0, 0, 1)
	bgc.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(bgc)
	var p = UI.settings_panel(_show_menu)
	p.position = vs / 2.0 - Vector2(400, 260)
	root.add_child(p)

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
	l.add_theme_font_size_override("font_size", 30)
	var head = "THANK YOU FOR PLAYING\n\n" if ending else ""
	l.text = head + "THE ATTENDANT\nEPISODE 1\n\nA game by GuyInCrown\n\nStory, design and code\nbuilt with Claude (Anthropic)\n\nMade with Godot Engine 4\n(MIT licence - godotengine.org)\n\nTextures, sounds and models are\nprocedurally generated in code.\n\nSomeone is always watching...\n\nEpisode 2 - soon."
	root.add_child(l)
	var tw = create_tween()
	tw.tween_property(l, "position:y", -l.get_minimum_size().y - 100.0, 26.0 if ending else 18.0)
	tw.tween_callback(_show_menu)
	var skip = UI.button("Skip", _show_menu, 160)
	skip.position = Vector2(vs.x - 190, vs.y - 80)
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
	l.text = "Entering Vesper Hollow...\n\n" + HINTS[randi() % HINTS.size()]
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(vs.x, 120)
	l.position = Vector2(0, vs.y * 0.38)
	loading.add_child(l)
	bar = ProgressBar.new()
	bar.size = Vector2(vs.x * 0.5, 12)
	bar.position = Vector2(vs.x * 0.25, vs.y * 0.62)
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
