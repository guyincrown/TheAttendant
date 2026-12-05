extends Control

# Controls screen: rebind keyboard keys, resize buttons, and drag the touch buttons
# anywhere you like. Used from the main menu and from the pause menu.

const UI = preload("res://scripts/UI.gd")

var on_close = null
var capture_action = ""
var key_btns = {}
var handles = {}
var drag_name = ""
var drag_off = Vector2.ZERO
var editor = null
var holder = null

func _ready():
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_main()

func _vs():
	return get_viewport().get_visible_rect().size

func _clear():
	for c in get_children(): c.queue_free()
	key_btns = {}
	handles = {}
	editor = null

func _build_main():
	_clear()
	var vs = _vs()
	var bg = ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var cc = CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(cc)
	var pc = PanelContainer.new()
	cc.add_child(pc)
	var vb = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	pc.add_child(vb)
	vb.add_child(UI.label("CONTROLS", 54, UI.CRIMSON, true))
	var pw = min(vs.x - 80.0, 900.0)
	var sc = ScrollContainer.new()
	sc.custom_minimum_size = Vector2(pw, vs.y - 300.0)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)
	var list = VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 14)
	sc.add_child(list)
	# ---- touch
	list.add_child(UI.label("TOUCH", 40, UI.CRIMSON, true))
	list.add_child(UI.button("Move buttons around...", _open_editor, 520))
	list.add_child(_slider_row("Button size", "ctl_size", 0.6, 1.5, pw))
	list.add_child(_slider_row("Button opacity", "ctl_opacity", 0.2, 1.0, pw))
	var lefty = CheckBox.new()
	lefty.text = "Left-handed (mirror layout)"
	lefty.button_pressed = Game.settings.lefty
	lefty.custom_minimum_size = Vector2(0, 60)
	lefty.toggled.connect(func(v):
		Game.settings.lefty = v
		Game.apply_settings())
	list.add_child(lefty)
	# ---- keyboard
	list.add_child(UI.label("KEYBOARD", 40, UI.CRIMSON, true))
	for a in Game.DEFAULT_KEYS.keys():
		var row = HBoxContainer.new()
		var l = UI.label(Game.KEY_LABELS[a], 28)
		l.custom_minimum_size = Vector2(pw * 0.5, 0)
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(l)
		var b = UI.button(Game.key_name(a), null, pw * 0.4)
		b.custom_minimum_size = Vector2(pw * 0.4, 64)
		var act = a
		b.pressed.connect(func(): _begin_capture(act))
		key_btns[a] = b
		row.add_child(b)
		list.add_child(row)
	list.add_child(UI.label("Esc always pauses.", 24, Color(0.6, 0.56, 0.5)))
	list.add_child(UI.button("Reset all controls", _reset_all, 520))
	vb.add_child(UI.button("Back", _close, 300))

func _reset_all():
	Game.reset_controls()
	_build_main()

func _ed_reset():
	Game.settings.ctl_pos = {}
	Game.settings.ctl_size = 1.0
	Game.apply_settings()
	_place_handles()

func _ed_smaller():
	Game.settings.ctl_size = max(0.6, Game.settings.ctl_size - 0.1)
	Game.apply_settings()
	_place_handles()

func _ed_bigger():
	Game.settings.ctl_size = min(1.5, Game.settings.ctl_size + 0.1)
	Game.apply_settings()
	_place_handles()

func _slider_row(text, key, lo, hi, pw):
	var row = HBoxContainer.new()
	var l = UI.label(text, 28)
	l.custom_minimum_size = Vector2(pw * 0.42, 0)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(l)
	var sl = HSlider.new()
	sl.min_value = lo
	sl.max_value = hi
	sl.step = 0.01
	sl.value = Game.settings[key]
	sl.custom_minimum_size = Vector2(pw * 0.5, 56)
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sl.value_changed.connect(func(v):
		Game.settings[key] = v
		Game.apply_settings()
		if editor != null: _place_handles())
	row.add_child(sl)
	return row

func _close():
	if on_close: on_close.call()
	queue_free()

# ---------------------------------------------------------------- keyboard rebinding
func _begin_capture(action):
	capture_action = action
	for a in key_btns.keys():
		key_btns[a].text = "Press a key..." if a == action else Game.key_name(a)

func _input(e):
	if capture_action == "": return
	if e is InputEventKey and e.pressed and not e.echo:
		get_viewport().set_input_as_handled()
		if e.keycode == KEY_ESCAPE and capture_action != "pause":
			capture_action = ""
		else:
			Game.set_key(capture_action, e.keycode)
			capture_action = ""
		for a in key_btns.keys():
			key_btns[a].text = Game.key_name(a)

# ---------------------------------------------------------------- touch layout editor
func _open_editor():
	_clear()
	var vs = _vs()
	var bg = ColorRect.new()
	bg.color = Color(0.02, 0.015, 0.015, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	editor = Control.new()
	editor.set_anchors_preset(Control.PRESET_FULL_RECT)
	editor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(editor)
	var hint = UI.label("DRAG THE BUTTONS WHERE YOU WANT THEM", 40, UI.IVORY, true)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.set_anchors_preset(Control.PRESET_TOP_WIDE)
	hint.position.y = 20
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hint)
	var hint2 = UI.label("Walk: touch the left side.  Look: drag the right side.\nTap the right side to use things.  Push the stick to the edge to run.", 24, Color(0.65, 0.6, 0.55))
	hint2.position = Vector2(40, vs.y * 0.42)
	hint2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hint2)
	var bar = HBoxContainer.new()
	bar.add_theme_constant_override("separation", 16)
	bar.position = Vector2(vs.x * 0.5 - 330, vs.y - 110)
	add_child(bar)
	bar.add_child(UI.button("Reset", _ed_reset, 300))
	bar.add_child(UI.button("Smaller", _ed_smaller, 300))
	bar.add_child(UI.button("Bigger", _ed_bigger, 300))
	var done = UI.button("Done", _build_main, 300)
	done.position = Vector2(vs.x - 340, 20)
	add_child(done)
	_place_handles()

func _place_handles():
	if editor == null: return
	for c in editor.get_children(): c.queue_free()
	handles = {}
	var vs = _vs()
	var S = Game.settings.ctl_size
	var defs = Game.touch_list()
	for n in defs.keys():
		var d = defs[n]
		var h = UI.touch_button(d[0], d[1] * S)
		var p = Game.touch_pos(n)
		h.position = Vector2(p.x * vs.x, p.y * vs.y) - h.size / 2.0
		h.mouse_filter = Control.MOUSE_FILTER_STOP
		h.modulate.a = max(0.6, Game.settings.ctl_opacity)
		var nm = n
		h.gui_input.connect(func(e): _handle_input(e, nm, h))
		editor.add_child(h)
		handles[n] = h

func _handle_input(e, nm, h):
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			drag_name = nm
			drag_off = editor.get_local_mouse_position() - h.position
		elif drag_name == nm:
			drag_name = ""
			var vs = _vs()
			var c = h.position + h.size / 2.0
			Game.set_touch_pos(nm, c.x / vs.x, c.y / vs.y)
			Game.apply_settings()
	elif e is InputEventMouseMotion and drag_name == nm:
		var vs = _vs()
		var pos = editor.get_local_mouse_position() - drag_off
		pos.x = clamp(pos.x, 0.0, vs.x - h.size.x)
		pos.y = clamp(pos.y, 0.0, vs.y - h.size.y)
		h.position = pos
