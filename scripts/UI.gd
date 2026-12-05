extends RefCounted

const IVORY = Color(0.93, 0.9, 0.8)
const CRIMSON = Color(0.72, 0.1, 0.1)
const DARK = Color(0.035, 0.03, 0.03)

static var _theme = null
static var _font = null
static var _head = null

# Body font: Work Sans Bold (heavy, easy to read on a phone)
static func font():
	if _font == null: _font = load("res://fonts/WorkSans-Bold.ttf")
	return _font

# Heading font: Big Shoulders Bold (tall, heavy, industrial)
static func head():
	if _head == null: _head = load("res://fonts/BigShoulders-Bold.ttf")
	return _head

# Hard-edged box, no rounded corners
static func sbox(bg, border = CRIMSON, bw = 3, pad = 16):
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(0)
	s.content_margin_left = pad
	s.content_margin_right = pad
	s.content_margin_top = pad * 0.6
	s.content_margin_bottom = pad * 0.6
	return s

# Button with a thick red bar on the left, like a stamped label
static func bbox(bg, bar):
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = bar
	s.border_width_left = 10
	s.border_width_top = 2
	s.border_width_right = 2
	s.border_width_bottom = 2
	s.set_corner_radius_all(0)
	s.content_margin_left = 22
	s.content_margin_right = 18
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s

static func theme():
	if _theme: return _theme
	var t = Theme.new()
	t.default_font = font()
	t.default_font_size = 30
	t.set_font("font", "Button", head())
	t.set_font_size("font_size", "Button", 40)
	t.set_font("font", "CheckBox", font())
	t.set_font_size("font_size", "CheckBox", 28)
	t.set_color("font_color", "Label", IVORY)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(c, "Button", IVORY)
	t.set_stylebox("normal", "Button", bbox(Color(0.07, 0.05, 0.05, 1.0), Color(0.4, 0.07, 0.07)))
	t.set_stylebox("hover", "Button", bbox(Color(0.16, 0.05, 0.05, 1.0), CRIMSON))
	t.set_stylebox("pressed", "Button", bbox(Color(0.35, 0.06, 0.06, 1.0), Color(0.95, 0.25, 0.2)))
	t.set_stylebox("focus", "Button", bbox(Color(0.16, 0.05, 0.05, 1.0), CRIMSON))
	t.set_stylebox("panel", "PanelContainer", sbox(Color(0.03, 0.025, 0.025, 0.97), CRIMSON, 4, 26))
	t.set_stylebox("panel", "Panel", sbox(Color(0.03, 0.025, 0.025, 0.97), CRIMSON, 4, 26))
	t.set_color("font_color", "CheckBox", IVORY)
	t.set_color("font_color", "OptionButton", IVORY)
	t.set_font_size("font_size", "OptionButton", 28)
	t.set_font("font", "OptionButton", font())
	t.set_constant("separation", "VBoxContainer", 10)
	t.set_font("font", "PopupMenu", font())
	t.set_font_size("font_size", "PopupMenu", 28)
	t.set_font("font", "ItemList", font())
	t.set_font_size("font_size", "ItemList", 28)
	t.set_color("font_color", "ItemList", IVORY)
	t.set_font("font", "TabContainer", head())
	t.set_font_size("font_size", "TabContainer", 34)
	t.set_color("font_selected_color", "TabContainer", IVORY)
	t.set_color("font_unselected_color", "TabContainer", Color(0.6, 0.55, 0.5))
	t.set_constant("minimum_grab_thickness", "HSlider", 40)
	var sl = StyleBoxFlat.new()
	sl.bg_color = Color(0.2, 0.18, 0.16)
	sl.set_corner_radius_all(0)
	sl.content_margin_top = 8
	sl.content_margin_bottom = 8
	t.set_stylebox("slider", "HSlider", sl)
	var fill = StyleBoxFlat.new()
	fill.bg_color = CRIMSON
	fill.set_corner_radius_all(0)
	fill.content_margin_top = 8
	fill.content_margin_bottom = 8
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill)
	t.set_icon("grabber", "HSlider", _knob(34))
	t.set_icon("grabber_highlight", "HSlider", _knob(34))
	_theme = t
	return t

static func _knob(sz):
	var img = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	img.fill(IVORY)
	return ImageTexture.create_from_image(img)

static func button(text, cb = null, w = 420):
	var b = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(w, 80)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	if cb: b.pressed.connect(cb)
	b.pressed.connect(func(): Sfx.play("click", -4))
	return b

static func label(text, size = 30, color = IVORY, heading = false):
	var l = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if heading: l.add_theme_font_override("font", head())
	return l

# Square touch button used in the game and in the layout editor
static func touch_button(text, px):
	var p = Panel.new()
	var s = StyleBoxFlat.new()
	s.bg_color = Color(0.05, 0.035, 0.035, 1.0)
	s.border_color = Color(0.8, 0.18, 0.15)
	s.set_border_width_all(4)
	s.set_corner_radius_all(0)
	p.add_theme_stylebox_override("panel", s)
	p.size = Vector2(px, px)
	p.custom_minimum_size = Vector2(px, px)
	var l = Label.new()
	l.text = text
	l.add_theme_font_override("font", head())
	l.add_theme_font_size_override("font_size", int(px * 0.34))
	l.add_theme_color_override("font_color", IVORY)
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(l)
	return p

# ------------------------------------------------------------------ settings
static func settings_panel(on_close, on_controls = null):
	var vs = Engine.get_main_loop().root.get_visible_rect().size
	var pc = PanelContainer.new()
	pc.theme = theme()
	var vb = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	pc.add_child(vb)
	vb.add_child(label("SETTINGS", 54, CRIMSON, true))
	var sc = ScrollContainer.new()
	var pw = min(vs.x - 80.0, 900.0)
	sc.custom_minimum_size = Vector2(pw, vs.y - 300.0)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)
	var list = VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 14)
	sc.add_child(list)
	var S = Game.settings
	var lw = pw * 0.42
	var sliders = [["Master volume", "master", 0.0, 1.0], ["Ambience", "ambience", 0.0, 1.0], ["Effects", "sfx", 0.0, 1.0], ["Music", "music", 0.0, 1.0], ["Look sensitivity", "sensitivity", 0.1, 1.0], ["Brightness", "brightness", 0.6, 1.6]]
	for s in sliders:
		var row = HBoxContainer.new()
		row.add_child(_row_label(s[0], lw))
		var sl = HSlider.new()
		sl.min_value = s[2]
		sl.max_value = s[3]
		sl.step = 0.01
		sl.value = S[s[1]]
		sl.custom_minimum_size = Vector2(pw * 0.5, 56)
		sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var key = s[1]
		sl.value_changed.connect(func(v):
			Game.settings[key] = v
			Game.apply_settings())
		row.add_child(sl)
		list.add_child(row)
	var opts = [["Graphics", "quality", ["Low (fastest)", "Medium", "High"]], ["Subtitle size", "sub_size", ["Small", "Normal", "Large"]]]
	for o in opts:
		var row = HBoxContainer.new()
		row.add_child(_row_label(o[0], lw))
		var ob = OptionButton.new()
		ob.custom_minimum_size = Vector2(pw * 0.5, 64)
		for n in o[2]: ob.add_item(n)
		ob.selected = S[o[1]]
		var key = o[1]
		ob.item_selected.connect(func(i):
			Game.settings[key] = i
			Game.apply_settings())
		row.add_child(ob)
		list.add_child(row)
	var checks = [["Invert look (Y)", "invert"], ["Camera shake and head bob", "shake"], ["Subtitles", "subtitles"]]
	for c in checks:
		var cb = CheckBox.new()
		cb.text = c[0]
		cb.button_pressed = S[c[1]]
		cb.custom_minimum_size = Vector2(0, 60)
		var key = c[1]
		cb.toggled.connect(func(v):
			Game.settings[key] = v
			Game.apply_settings())
		list.add_child(cb)
	if on_controls:
		list.add_child(button("Controls...", on_controls, 420))
	var back = button("Back", on_close, 300)
	vb.add_child(back)
	return pc

static func _row_label(text, w):
	var l = label(text, 28)
	l.custom_minimum_size = Vector2(w, 0)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return l

# ------------------------------------------------------------------ controls screen
# Returns a full-screen Control. host = node to add it to (needs to be in the tree for key capture)
static func controls_screen(on_close):
	var Ctl = load("res://scripts/Controls.gd")
	var c = Control.new()
	c.set_script(Ctl)
	c.theme = theme()
	c.on_close = on_close
	return c
