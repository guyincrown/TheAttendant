extends CanvasLayer

signal restart_requested
signal menu_requested

const UI = preload("res://scripts/UI.gd")

var joy = Vector2.ZERO
var look_acc = Vector2.ZERO
var sprint_held = false
var crouch_on = false
var pressed = {}
var player = null
var fear = 0.0
var cutscene = false
var menu_open = false
var joy_idx = -1
var look_idx = -1
var joy_origin = Vector2.ZERO
var btn_touch = {}
var btns = {}
var blocked = false
var root = null
var joy_base = null
var joy_knob = null
var prompt = null
var objective = null
var sub = null
var sub_panel = null
var toast = null
var fade = null
var card = null
var vignette = null
var stam = null
var lb_top = null
var lb_bot = null
var hide_ov = null
var note_panel = null
var note_title = null
var note_body = null
var inv_panel = null
var inv_items = null
var inv_notes = null
var inv_desc = null
var pause_panel = null
var pause_box = null
var death_lbl = null
var _sub_tween = null
var _toast_tween = null
var _obj_tween = null
var controls = []
var _ctl_root = null
var ctl_screen = null
var note_scroll = null
var inv_tabs = null
var centers = []
var joy_center = Vector2(150, 400)
var look_t0 = 0
var look_p0 = Vector2.ZERO
var look_moved = 0.0
var item_bar = null

func _ready():
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = UI.theme()
	add_child(root)
	_build()
	get_viewport().size_changed.connect(_layout)
	Game.subtitle.connect(_on_sub)
	Game.notify.connect(_on_toast)
	Game.objective_changed.connect(_on_obj)
	Game.show_note.connect(show_note)
	Game.settings_changed.connect(_layout)
	_layout()
	_on_obj(Game.objective)

func _circle(sz, alpha, border = Color(0.75, 0.18, 0.15, 0.95)):
	var p = Panel.new()
	var s = StyleBoxFlat.new()
	s.bg_color = Color(0.04, 0.03, 0.03, alpha)
	s.border_color = border
	s.set_border_width_all(4)
	s.set_corner_radius_all(0)
	p.add_theme_stylebox_override("panel", s)
	p.size = Vector2(sz, sz)
	p.custom_minimum_size = Vector2(sz, sz)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p

func _lbl(text, size = 30, color = UI.IVORY, heading = false, outline = true):
	var l = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if heading: l.add_theme_font_override("font", UI.head())
	if outline:
		l.add_theme_constant_override("outline_size", 8)
		l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _rect(color):
	var r = ColorRect.new()
	r.color = color
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

func _build():
	# vignette
	var g = Gradient.new()
	g.offsets = PackedFloat32Array([0.45, 1.0])
	g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.9)])
	var gt = GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 256
	gt.height = 256
	vignette = TextureRect.new()
	vignette.texture = gt
	vignette.stretch_mode = TextureRect.STRETCH_SCALE
	vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vignette.modulate.a = 0.55
	root.add_child(vignette)
	# hiding overlay
	hide_ov = Control.new()
	hide_ov.set_anchors_preset(Control.PRESET_FULL_RECT)
	hide_ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide_ov.visible = false
	root.add_child(hide_ov)
	var bt = _rect(Color.BLACK)
	bt.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bt.anchor_bottom = 0.42
	hide_ov.add_child(bt)
	var bb = _rect(Color.BLACK)
	bb.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bb.anchor_top = 0.58
	hide_ov.add_child(bb)
	for i in range(9):
		var bar = _rect(Color.BLACK)
		bar.anchor_left = 0.05 + i * 0.115
		bar.anchor_right = 0.05 + i * 0.115 + 0.012
		bar.anchor_top = 0.42
		bar.anchor_bottom = 0.58
		hide_ov.add_child(bar)
	# touch controls
	_ctl_root = Control.new()
	_ctl_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ctl_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_ctl_root)
	joy_base = _circle(210, 0.3)
	joy_knob = _circle(88, 0.75)
	_ctl_root.add_child(joy_base)
	_ctl_root.add_child(joy_knob)
	for n in Game.TOUCH_DEF.keys():
		var b = UI.touch_button(Game.TOUCH_DEF[n][0], Game.TOUCH_DEF[n][1])
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ctl_root.add_child(b)
		btns[n] = b
	# stamina
	stam = _rect(Color(0.8, 0.75, 0.6, 0.6))
	stam.size = Vector2(200, 4)
	root.add_child(stam)
	# text elements
	prompt = _lbl("", 38)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(prompt)
	var dot = _rect(Color(1, 1, 1, 0.5))
	dot.size = Vector2(4, 4)
	dot.name = "dot"
	root.add_child(dot)
	objective = _lbl("", 28, Color(0.92, 0.86, 0.62))
	objective.position = Vector2(30, 24)
	objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(objective)
	toast = _lbl("", 36, Color(0.97, 0.92, 0.7))
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast.modulate.a = 0.0
	root.add_child(toast)
	sub_panel = PanelContainer.new()
	sub_panel.add_theme_stylebox_override("panel", UI.sbox(Color(0, 0, 0, 0.78), Color(0, 0, 0, 0), 0, 16))
	sub_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sub = _lbl("", 32, UI.IVORY, false, false)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub_panel.add_child(sub)
	sub_panel.modulate.a = 0.0
	root.add_child(sub_panel)
	# letterbox
	lb_top = _rect(Color.BLACK)
	lb_bot = _rect(Color.BLACK)
	root.add_child(lb_top)
	root.add_child(lb_bot)
	# card + fade + death
	card = _lbl("", 68, UI.IVORY, true)
	card.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.modulate.a = 0.0
	root.add_child(card)
	fade = _rect(Color.BLACK)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.color.a = 0.0
	root.add_child(fade)
	death_lbl = _lbl("", 96, Color(0.75, 0.1, 0.1), true)
	death_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	death_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	death_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	death_lbl.modulate.a = 0.0
	root.add_child(death_lbl)
	_build_panels()
	item_bar = HBoxContainer.new()
	item_bar.add_theme_constant_override("separation", 8)
	item_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(item_bar)
	Game.items_changed.connect(_refresh_items)
	_refresh_items()

func _slot_w():
	var vs = get_viewport().get_visible_rect().size
	var n = max(1, Game.inventory.size())
	return clamp(vs.x * 0.5 / n - 8.0, 84.0, 132.0)

func _refresh_items():
	if item_bar == null: return
	for c in item_bar.get_children():
		item_bar.remove_child(c)
		c.queue_free()
	var w = _slot_w()
	for id in Game.inventory:
		var b = Button.new()
		b.text = Game.ITEMS[id][0].get_slice(",", 0).to_upper()
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.custom_minimum_size = Vector2(w, 100)
		b.add_theme_font_override("font", UI.head())
		b.add_theme_font_size_override("font_size", 28)
		for st in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(st, UI.sbox(Color(0.06, 0.045, 0.04, 0.95), Color(0.8, 0.6, 0.2), 3, 6))
		var iid = id
		b.pressed.connect(func(): Game.notify.emit(Game.ITEMS[iid][0] + ": " + Game.ITEMS[iid][1]))
		item_bar.add_child(b)
	_place_items()

func _place_items():
	if item_bar == null: return
	var vs = get_viewport().get_visible_rect().size
	var n = item_bar.get_child_count()
	var w = _slot_w()
	for c in item_bar.get_children(): c.custom_minimum_size.x = w
	var total = n * (w + 8.0) - 8.0
	item_bar.size = Vector2(max(total, 1.0), 100)
	item_bar.position = Vector2((vs.x - total) / 2.0, vs.y - 124.0)

func _centered(panel):
	var cc = CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cc.add_child(panel)
	root.add_child(cc)
	centers.append(cc)

func _build_panels():
	# note
	note_panel = PanelContainer.new()
	note_panel.visible = false
	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	note_panel.add_child(v)
	note_title = _lbl("", 44, Color(0.85, 0.2, 0.18), true, false)
	note_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(note_title)
	note_scroll = ScrollContainer.new()
	note_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(note_scroll)
	note_body = _lbl("", 30, UI.IVORY, false, false)
	note_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	note_body.mouse_filter = Control.MOUSE_FILTER_PASS
	note_scroll.add_child(note_body)
	v.add_child(UI.button("Close", close_note, 300))
	_centered(note_panel)
	# inventory
	inv_panel = PanelContainer.new()
	inv_panel.visible = false
	var iv = VBoxContainer.new()
	inv_panel.add_child(iv)
	iv.add_child(_lbl("ITEMS AND NOTES", 44, Color(0.85, 0.2, 0.18), true, false))
	var hb = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 16)
	iv.add_child(hb)
	var tabs = TabContainer.new()
	inv_items = ItemList.new()
	inv_items.name = "Items"
	inv_notes = ItemList.new()
	inv_notes.name = "Notes"
	tabs.add_child(inv_items)
	tabs.add_child(inv_notes)
	hb.add_child(tabs)
	inv_tabs = tabs
	inv_desc = _lbl("", 28, UI.IVORY, false, false)
	inv_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inv_desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(inv_desc)
	inv_items.item_selected.connect(func(i):
		var id = inv_items.get_item_metadata(i)
		inv_desc.text = Game.ITEMS[id][0] + "\n\n" + Game.ITEMS[id][1])
	inv_notes.item_selected.connect(func(i):
		var id = inv_notes.get_item_metadata(i)
		inv_desc.text = Game.NOTES[id][0] + "\n\n" + Game.NOTES[id][1])
	iv.add_child(UI.button("Close", close_inventory, 300))
	_centered(inv_panel)
	# pause
	pause_panel = PanelContainer.new()
	pause_panel.visible = false
	pause_box = VBoxContainer.new()
	pause_box.add_theme_constant_override("separation", 10)
	pause_panel.add_child(pause_box)
	_centered(pause_panel)

func _fill_pause():
	for c in pause_box.get_children(): c.queue_free()
	pause_box.add_child(_lbl("PAUSED", 56, Color(0.85, 0.2, 0.18), true, false))
	pause_box.add_child(UI.button("Resume", close_pause, 560))
	pause_box.add_child(UI.button("Settings", _open_settings, 560))
	pause_box.add_child(UI.button("Controls", _open_controls, 560))
	pause_box.add_child(UI.button("Restart from checkpoint", _pause_restart, 560))
	pause_box.add_child(UI.button("Quit to main menu", _pause_quit, 560))

func _pause_restart():
	close_pause()
	restart_requested.emit()

func _pause_quit():
	close_pause()
	menu_requested.emit()

func _open_settings():
	for c in pause_box.get_children(): c.queue_free()
	pause_box.add_child(UI.settings_panel(_fill_pause, _open_controls))

func _open_controls():
	if ctl_screen != null and is_instance_valid(ctl_screen): return
	ctl_screen = UI.controls_screen(_fill_pause)
	root.add_child(ctl_screen)

# ------------------------------------------------------------ layout
func _layout():
	var vs = get_viewport().get_visible_rect().size
	var S = Game.settings.ctl_size
	var a = Game.settings.ctl_opacity
	for n in btns.keys():
		var b = btns[n]
		var px = Game.TOUCH_DEF[n][1] * S
		b.scale = Vector2.ONE
		b.size = Vector2(px, px)
		b.custom_minimum_size = Vector2(px, px)
		var p = Game.touch_pos(n)
		var c = Vector2(p.x * vs.x, p.y * vs.y)
		b.position = Vector2(clamp(c.x - px / 2.0, 0.0, vs.x - px), clamp(c.y - px / 2.0, 0.0, vs.y - px))
		b.modulate.a = a
		var lb = b.get_child(0)
		lb.add_theme_font_size_override("font_size", int(px * 0.34))
	if crouch_on: btns["crouch"].modulate.a = 1.0
	var jpx = Game.JOY_DEF[1] * S
	var jp = Game.touch_pos("joy")
	joy_center = Vector2(clamp(jp.x * vs.x, jpx / 2.0, vs.x - jpx / 2.0), clamp(jp.y * vs.y, jpx / 2.0, vs.y - jpx / 2.0))
	joy_base.scale = Vector2.ONE
	joy_base.size = Vector2(jpx, jpx)
	joy_base.custom_minimum_size = Vector2(jpx, jpx)
	joy_base.position = joy_center - joy_base.size / 2.0
	joy_knob.size = Vector2(jpx * 0.42, jpx * 0.42)
	joy_knob.custom_minimum_size = joy_knob.size
	if joy_idx == -1: joy_knob.position = joy_center - joy_knob.size / 2.0
	joy_base.modulate.a = a
	joy_knob.modulate.a = a
	joy_base.visible = not cutscene
	joy_knob.visible = not cutscene
	_place_items()
	prompt.size = Vector2(vs.x, 50)
	prompt.position = Vector2(0, vs.y * 0.55)
	root.get_node("dot").position = vs / 2.0 - Vector2(3, 3)
	toast.size = Vector2(vs.x, 50)
	toast.position = Vector2(0, vs.y * 0.3)
	objective.custom_minimum_size = Vector2(vs.x * 0.5, 0)
	objective.size = Vector2(vs.x * 0.5, 40)
	var fs = [26, 32, 40][Game.settings.sub_size]
	sub.add_theme_font_size_override("font_size", fs)
	var sw = min(vs.x * 0.8, 1100.0)
	sub_panel.custom_minimum_size = Vector2(sw, 0)
	sub_panel.size = Vector2(sw, 50)
	sub_panel.position = Vector2((vs.x - sw) / 2.0, vs.y * 0.7)
	stam.position = Vector2(vs.x / 2.0 - 100, vs.y - 24)
	var lh = vs.y * 0.12
	lb_top.size = Vector2(vs.x, lh)
	lb_bot.size = Vector2(vs.x, lh)
	lb_bot.position = Vector2(0, vs.y - lh)
	card.size = vs
	card.position = Vector2.ZERO
	var pw = min(vs.x * 0.85, 1000.0)
	note_scroll.custom_minimum_size = Vector2(pw, vs.y * 0.4)
	inv_tabs.custom_minimum_size = Vector2(vs.x * 0.34, vs.y * 0.5)
	inv_desc.custom_minimum_size = Vector2(vs.x * 0.42, vs.y * 0.5)
	if not cutscene:
		lb_top.visible = false
		lb_bot.visible = false

# ------------------------------------------------------------ API
func consume(n):
	if pressed.get(n, false):
		pressed[n] = false
		return true
	return false

func take_look():
	var l = look_acc
	look_acc = Vector2.ZERO
	return l

func set_prompt(t):
	prompt.text = t
	root.get_node("dot").modulate.a = 1.0 if t != "" else 0.4

func set_hiding(b):
	hide_ov.visible = b

func set_cutscene(b):
	cutscene = b
	_ctl_root.visible = not b
	if item_bar != null: item_bar.visible = not b
	prompt.visible = not b
	root.get_node("dot").visible = not b
	lb_top.visible = b
	lb_bot.visible = b
	_update_block()

func _update_block():
	blocked = cutscene or menu_open
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if (menu_open or cutscene) else Input.MOUSE_MODE_CAPTURED

func fade_to(a, t = 0.8):
	var tw = create_tween()
	tw.tween_property(fade, "color:a", a, t)
	return tw

func show_card(text, hold = 3.0):
	card.text = text
	var tw = create_tween()
	tw.tween_property(card, "modulate:a", 1.0, 1.0)
	tw.tween_interval(hold)
	tw.tween_property(card, "modulate:a", 0.0, 1.0)
	return tw

func show_death(text):
	death_lbl.text = text
	var tw = create_tween()
	tw.tween_property(death_lbl, "modulate:a", 1.0, 0.8)
	return tw

func hide_death():
	death_lbl.modulate.a = 0.0

func _on_sub(text, secs):
	if not Game.settings.subtitles: return
	sub.text = text
	if _sub_tween: _sub_tween.kill()
	_sub_tween = create_tween()
	_sub_tween.tween_property(sub_panel, "modulate:a", 1.0, 0.25)
	_sub_tween.tween_interval(secs)
	_sub_tween.tween_property(sub_panel, "modulate:a", 0.0, 0.6)

func _on_toast(text):
	toast.text = text
	if _toast_tween: _toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_property(toast, "modulate:a", 1.0, 0.15)
	_toast_tween.tween_interval(2.4)
	_toast_tween.tween_property(toast, "modulate:a", 0.0, 0.6)

func _on_obj(text):
	objective.text = ("OBJECTIVE\n" + text) if text != "" else ""
	objective.modulate.a = 1.0
	if _obj_tween: _obj_tween.kill()
	_obj_tween = create_tween()
	_obj_tween.tween_interval(7.0)
	_obj_tween.tween_property(objective, "modulate:a", 0.0, 1.5)

func show_note(id):
	if menu_open: return
	note_title.text = Game.NOTES[id][0]
	note_body.text = Game.NOTES[id][1]
	note_scroll.scroll_vertical = 0
	note_panel.visible = true
	menu_open = true
	_update_block()
	Sfx.play("click")

func close_note():
	note_panel.visible = false
	menu_open = false
	_update_block()

func open_inventory():
	if menu_open: return
	inv_items.clear()
	for id in Game.inventory:
		inv_items.add_item(Game.ITEMS[id][0])
		inv_items.set_item_metadata(inv_items.item_count - 1, id)
	inv_notes.clear()
	for id in Game.reads:
		inv_notes.add_item(Game.NOTES[id][0])
		inv_notes.set_item_metadata(inv_notes.item_count - 1, id)
	inv_desc.text = "Current objective:\n" + Game.objective
	inv_panel.visible = true
	menu_open = true
	_update_block()

func close_inventory():
	inv_panel.visible = false
	menu_open = false
	_update_block()

func open_pause():
	if menu_open or cutscene: return
	_fill_pause()
	pause_panel.visible = true
	menu_open = true
	get_tree().paused = true
	_update_block()

func close_pause():
	pause_panel.visible = false
	menu_open = false
	get_tree().paused = false
	_update_block()

# ------------------------------------------------------------ input
func _unhandled_key_input(e):
	if not e.pressed or e.echo: return
	if ctl_screen != null and is_instance_valid(ctl_screen): return
	var k = e.keycode
	if k == Game.key("interact"):
		pressed["interact"] = true
	elif k == Game.key("light"):
		pressed["light"] = true
	elif k == Game.key("items") or k == KEY_I:
		if inv_panel.visible: close_inventory()
		else: open_inventory()
	elif k == Game.key("pause") or k == KEY_ESCAPE or k == KEY_P:
		if pause_panel.visible: close_pause()
		elif note_panel.visible: close_note()
		elif inv_panel.visible: close_inventory()
		else: open_pause()

func _input(e):
	if blocked: return
	if e is InputEventScreenTouch:
		if e.pressed: _down(e.index, e.position)
		else: _up(e.index)
	elif e is InputEventScreenDrag:
		_move(e.index, e.position, e.relative)

func _btn_at(p):
	for k in btns.keys():
		var b = btns[k]
		var r = Rect2(b.global_position, b.size)
		if r.grow(10).has_point(p): return k
	return ""

func _down(idx, pos):
	if item_bar != null and item_bar.get_child_count() > 0 and item_bar.get_global_rect().grow(6).has_point(pos):
		return
	var k = _btn_at(pos)
	if k != "":
		btn_touch[idx] = k
		match k:
			"interact": pressed["interact"] = true
			"light": pressed["light"] = true
			"crouch":
				crouch_on = not crouch_on
				btns["crouch"].modulate.a = 1.0 if crouch_on else Game.settings.ctl_opacity
			"inv": open_inventory()
			"pause": open_pause()
		return
	var vs = get_viewport().get_visible_rect().size
	# the half of the screen that holds the stick controls walking, the other half looks
	var left_side = (pos.x < vs.x * 0.5) == (joy_center.x < vs.x * 0.5)
	if left_side and joy_idx == -1:
		joy_idx = idx
		joy_origin = joy_center
		_move(idx, pos, Vector2.ZERO)
	elif (not left_side) and look_idx == -1:
		look_idx = idx
		look_t0 = Time.get_ticks_msec()
		look_p0 = pos
		look_moved = 0.0

func _move(idx, pos, rel):
	if idx == joy_idx:
		var rad = joy_base.size.x * 0.5
		var v = (pos - joy_origin) / rad
		if v.length() > 1.0: v = v.normalized()
		joy = v if v.length() > 0.15 else Vector2.ZERO
		# pushing the stick all the way out makes you run
		sprint_held = v.length() > 0.97
		joy_knob.position = joy_origin + v * rad * 0.6 - joy_knob.size / 2.0
	elif idx == look_idx:
		look_acc += rel
		look_moved += rel.length()

func _up(idx):
	if idx == joy_idx:
		joy_idx = -1
		joy = Vector2.ZERO
		sprint_held = false
		joy_knob.position = joy_center - joy_knob.size / 2.0
	elif idx == look_idx:
		look_idx = -1
		# a quick tap on the right side uses whatever you are looking at
		if Time.get_ticks_msec() - look_t0 < 280 and look_moved < 25.0:
			pressed["interact"] = true
	if btn_touch.has(idx):
		btn_touch.erase(idx)

func _process(delta):
	if player:
		stam.size.x = 200.0 * player.stamina
		stam.visible = player.stamina < 0.98
	vignette.modulate.a = lerp(vignette.modulate.a, 0.5 + fear * 0.5, 4.0 * delta)
	if blocked and (joy != Vector2.ZERO or sprint_held):
		joy = Vector2.ZERO
		sprint_held = false
