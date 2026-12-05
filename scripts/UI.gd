extends RefCounted

const IVORY = Color(0.92, 0.9, 0.82)
const CRIMSON = Color(0.62, 0.08, 0.08)

static var _theme = null

static func font():
	var f = SystemFont.new()
	f.font_names = PackedStringArray(["Georgia", "Palatino", "Times New Roman", "Noto Serif", "DejaVu Serif", "serif"])
	return f

static func sbox(bg, border = CRIMSON, bw = 1, pad = 14):
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(3)
	s.content_margin_left = pad
	s.content_margin_right = pad
	s.content_margin_top = pad * 0.6
	s.content_margin_bottom = pad * 0.6
	return s

static func theme():
	if _theme: return _theme
	var t = Theme.new()
	t.default_font = font()
	t.default_font_size = 22
	t.set_color("font_color", "Label", IVORY)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		t.set_color(c, "Button", IVORY)
	t.set_stylebox("normal", "Button", sbox(Color(0.05, 0.03, 0.03, 0.88), Color(0.35, 0.06, 0.06)))
	t.set_stylebox("hover", "Button", sbox(Color(0.14, 0.04, 0.04, 0.95), CRIMSON))
	t.set_stylebox("pressed", "Button", sbox(Color(0.3, 0.05, 0.05, 1.0), Color(0.9, 0.2, 0.2)))
	t.set_stylebox("focus", "Button", sbox(Color(0.05, 0.03, 0.03, 0.0), Color(0, 0, 0, 0)))
	t.set_stylebox("panel", "PanelContainer", sbox(Color(0.03, 0.02, 0.02, 0.94), CRIMSON, 2, 22))
	t.set_stylebox("panel", "Panel", sbox(Color(0.03, 0.02, 0.02, 0.94), CRIMSON, 2, 22))
	t.set_color("font_color", "CheckBox", IVORY)
	t.set_color("font_color", "OptionButton", IVORY)
	_theme = t
	return t

static func button(text, cb = null, w = 320):
	var b = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(w, 54)
	if cb: b.pressed.connect(cb)
	b.pressed.connect(func(): Sfx.play("click", -4))
	return b

static func settings_panel(on_close):
	var pc = PanelContainer.new()
	pc.theme = theme()
	var vb = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	pc.add_child(vb)
	var title = Label.new()
	title.text = "SETTINGS"
	title.add_theme_font_size_override("font_size", 30)
	vb.add_child(title)
	var sc = ScrollContainer.new()
	sc.custom_minimum_size = Vector2(760, 380)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)
	var list = VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 10)
	sc.add_child(list)
	var S = Game.settings
	var sliders = [["Master volume", "master", 0.0, 1.0], ["Ambience", "ambience", 0.0, 1.0], ["Effects", "sfx", 0.0, 1.0], ["Music", "music", 0.0, 1.0], ["Look sensitivity", "sensitivity", 0.1, 1.0], ["Brightness", "brightness", 0.6, 1.6], ["Touch control opacity", "ctl_opacity", 0.2, 1.0], ["Touch control size", "ctl_size", 0.7, 1.4]]
	for s in sliders:
		var row = HBoxContainer.new()
		var l = Label.new()
		l.text = s[0]
		l.custom_minimum_size = Vector2(300, 0)
		row.add_child(l)
		var sl = HSlider.new()
		sl.min_value = s[2]
		sl.max_value = s[3]
		sl.step = 0.01
		sl.value = S[s[1]]
		sl.custom_minimum_size = Vector2(380, 40)
		sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var key = s[1]
		sl.value_changed.connect(func(v):
			Game.settings[key] = v
			Game.apply_settings())
		row.add_child(sl)
		list.add_child(row)
	var checks = [["Invert look (Y)", "invert"], ["Camera shake / head bob", "shake"], ["Subtitles", "subtitles"], ["Left-handed layout", "lefty"]]
	for c in checks:
		var cb = CheckBox.new()
		cb.text = c[0]
		cb.button_pressed = S[c[1]]
		var key = c[1]
		cb.toggled.connect(func(v):
			Game.settings[key] = v
			Game.apply_settings())
		list.add_child(cb)
	var opts = [["Graphics quality", "quality", ["Low", "Medium", "High"]], ["Subtitle size", "sub_size", ["Small", "Normal", "Large"]]]
	for o in opts:
		var row = HBoxContainer.new()
		var l = Label.new()
		l.text = o[0]
		l.custom_minimum_size = Vector2(300, 0)
		row.add_child(l)
		var ob = OptionButton.new()
		for n in o[2]: ob.add_item(n)
		ob.selected = S[o[1]]
		var key = o[1]
		ob.item_selected.connect(func(i):
			Game.settings[key] = i
			Game.apply_settings())
		row.add_child(ob)
		list.add_child(row)
	var back = button("Back", on_close, 200)
	vb.add_child(back)
	return pc
