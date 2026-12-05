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

func _circle(sz, alpha, border = Color(0.7, 0.2, 0.2, 0.9)):
	var p = Panel.new()
	var s = StyleBoxFlat.new()
	s.bg_color = Color(0.04, 0.03, 0.03, alpha)
	s.border_color = border
	s.set_border_width_all(3)
	s.set_corner_radius_all(int(sz / 2))
	p.add_theme_stylebox_override("panel", s)
	p.size = Vector2(sz, sz)
	p.custom_minimum_size = Vector2(sz, sz)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p

func _lbl(text, size = 22, color = UI.IVORY):
	var l = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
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
	joy_base = _circle(190, 0.35)
	joy_knob = _circle(84, 0.6)
	_ctl_root.add_child(joy_base)
	_ctl_root.add_child(joy_knob)
	for n in [["interact", "USE", 76], ["sprint", "RUN", 56], ["crouch", "DUCK", 52], ["light", "LIGHT", 52], ["inv", "ITEMS", 40], ["pause", "II", 34]]:
		var b = _circle(n[2] * 2, 0.45)
		var l = _lbl(n[1], 18 if n[2] > 45 else 14)
		l.set_anchors_preset(Control.PRESET_FULL_RECT)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		b.add_child(l)
		_ctl_root.add_child(b)
		btns[n[0]] = b
	# stamina
	stam = _rect(Color(0.8, 0.75, 0.6, 0.6))
	stam.size = Vector2(200, 4)
	root.add_child(stam)
	# text elements
	prompt = _lbl("", 26)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(prompt)
	var dot = _rect(Color(1, 1, 1, 0.5))
	dot.size = Vector2(4, 4)
	dot.name = "dot"
	root.add_child(dot)
	objective = _lbl("", 20, Color(0.85, 0.8, 0.65))
	objective.position = Vector2(30, 24)
	root.add_child(objective)
	toast = _lbl("", 24, Color(0.95, 0.9, 0.7))
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast.modulate.a = 0.0
	root.add_child(toast)
	sub_panel = PanelContainer.new()
	sub_panel.add_theme_stylebox_override("panel", UI.sbox(Color(0, 0, 0, 0.6), Color(0, 0, 0, 0), 0, 12))
	sub_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sub = _lbl("", 24)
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
	card = _lbl("", 40)
	card.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.modulate.a = 0.0
	root.add_child(card)
	fade = _rect(Color.BLACK)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.color.a = 0.0
	root.add_child(fade)
	death_lbl = _lbl("", 54, Color(0.7, 0.08, 0.08))
	death_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	death_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	death_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	death_lbl.modulate.a = 0.0
	root.add_child(death_lbl)
	_build_panels()

func _build_panels():
	# note
	note_panel = PanelContainer.new()
	note_panel.visible = false
	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	note_panel.add_child(v)
	note_title = _lbl("", 28, Color(0.8, 0.2, 0.2))
	v.add_child(note_title)
	note_body = _lbl("", 24)
	note_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note_body.custom_minimum_size = Vector2(620, 0)
	note_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(note_body)
	v.add_child(UI.button("Close", close_note, 200))
	root.add_child(note_panel)
	# inventory
	inv_panel = PanelContainer.new()
	inv_panel.visible = false
	var iv = VBoxContainer.new()
	inv_panel.add_child(iv)
	iv.add_child(_lbl("ITEMS & NOTES", 28, Color(0.8, 0.2, 0.2)))
	var hb = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	iv.add_child(hb)
	var tabs = TabContainer.new()
	tabs.custom_minimum_size = Vector2(330, 280)
	inv_items = ItemList.new()
	inv_items.name = "Items"
	inv_notes = ItemList.new()
	inv_notes.name = "Notes"
	tabs.add_child(inv_items)
	tabs.add_child(inv_notes)
	hb.add_child(tabs)
	inv_desc = _lbl("", 21)
	inv_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inv_desc.custom_minimum_size = Vector2(380, 280)
	inv_desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(inv_desc)
	inv_items.item_selected.connect(func(i):
		var id = inv_items.get_item_metadata(i)
		inv_desc.text = Game.ITEMS[id][0] + "\n\n" + Game.ITEMS[id][1])
	inv_notes.item_selected.connect(func(i):
		var id = inv_notes.get_item_metadata(i)
		inv_desc.text = Game.NOTES[id][0] + "\n\n" + Game.NOTES[id][1])
	iv.add_child(UI.button("Close", close_inventory, 200))
	root.add_child(inv_panel)
	# pause
	pause_panel = PanelContainer.new()
	pause_panel.visible = false
	pause_box = VBoxContainer.new()
	pause_box.add_theme_constant_override("separation", 10)
	pause_panel.add_child(pause_box)
	root.add_child(pause_panel)

func _fill_pause():
	for c in pause_box.get_children(): c.queue_free()
	pause_box.add_child(_lbl("PAUSED", 32, Color(0.8, 0.2, 0.2)))
	pause_box.add_child(UI.button("Resume", close_pause))
	pause_box.add_child(UI.button("Settings", _open_settings))
	pause_box.add_child(UI.button("Restart from checkpoint", func():
		close_pause()
		restart_requested.emit()))
	pause_box.add_child(UI.button("Quit to main menu", func():
		close_pause()
		menu_requested.emit()))

func _open_settings():
	for c in pause_box.get_children(): c.queue_free()
	pause_box.add_child(UI.settings_panel(_fill_pause))

# ------------------------------------------------------------ layout
func _layout():
	var vs = get_viewport().get_visible_rect().size
	var S = Game.settings.ctl_size
	var a = Game.settings.ctl_opacity
	var lefty = Game.settings.lefty
	for b in btns.values(): b.modulate.a = a
	joy_base.modulate.a = a
	joy_knob.modulate.a = a
	var mx = (func(x): return (vs.x - x) if lefty else x)
	var place = func(name, cx, cy):
		var b = btns[name]
		b.scale = Vector2(S, S)
		b.pivot_offset = b.size / 2.0
		b.position = Vector2(mx.call(cx) - b.size.x / 2.0, cy - b.size.y / 2.0)
	place.call("interact", vs.x - 150 * S, vs.y - 150 * S)
	place.call("sprint", vs.x - 300 * S, vs.y - 100 * S)
	place.call("crouch", vs.x - 110 * S, vs.y - 310 * S)
	place.call("light", vs.x - 270 * S, vs.y - 250 * S)
	place.call("inv", vs.x - 150 * S, 55)
	place.call("pause", vs.x - 60 * S, 55)
	joy_base.visible = false
	joy_knob.visible = false
	joy_base.scale = Vector2(S, S)
	joy_base.pivot_offset = joy_base.size / 2.0
	prompt.size = Vector2(vs.x, 40)
	prompt.position = Vector2(0, vs.y * 0.62)
	root.get_node("dot").position = vs / 2.0 - Vector2(2, 2)
	toast.size = Vector2(vs.x, 40)
	toast.position = Vector2(0, 80)
	var fs = [20, 24, 30][Game.settings.sub_size]
	sub.add_theme_font_size_override("font_size", fs)
	sub_panel.custom_minimum_size = Vector2(min(vs.x * 0.7, 900), 0)
	sub_panel.size = Vector2(min(vs.x * 0.7, 900), 50)
	sub_panel.position = Vector2((vs.x - sub_panel.size.x) / 2.0, vs.y - 140)
	stam.position = Vector2(vs.x / 2.0 - 100, vs.y - 24)
	var lh = vs.y * 0.12
	lb_top.size = Vector2(vs.x, lh)
	lb_bot.size = Vector2(vs.x, lh)
	lb_bot.position = Vector2(0, vs.y - lh)
	card.size = vs
	card.position = Vector2.ZERO
	for p in [note_panel, inv_panel, pause_panel]:
		p.position = vs / 2.0 - Vector2(380, 230)
		p.size = Vector2(760, 40)
	if not cutscene: lb_top.visible = false; lb_bot.visible = false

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
	match e.keycode:
		KEY_E: pressed["interact"] = true
		KEY_F: pressed["light"] = true
		KEY_TAB, KEY_I:
			if inv_panel.visible: close_inventory()
			else: open_inventory()
		KEY_ESCAPE, KEY_P:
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
		var r = Rect2(b.global_position, b.size * b.scale)
		if r.grow(14).has_point(p): return k
	return ""

func _down(idx, pos):
	var k = _btn_at(pos)
	if k != "":
		btn_touch[idx] = k
		match k:
			"interact": pressed["interact"] = true
			"light": pressed["light"] = true
			"crouch":
				crouch_on = not crouch_on
				btns["crouch"].modulate.a = 1.0 if crouch_on else Game.settings.ctl_opacity
			"sprint": sprint_held = true
			"inv": open_inventory()
			"pause": open_pause()
		return
	var vs = get_viewport().get_visible_rect().size
	var left_side = pos.x < vs.x * 0.45
	if Game.settings.lefty: left_side = pos.x > vs.x * 0.55
	if left_side and joy_idx == -1:
		joy_idx = idx
		joy_origin = pos
		var S = Game.settings.ctl_size
		joy_base.visible = true
		joy_knob.visible = true
		joy_base.position = pos - joy_base.size / 2.0
		joy_knob.position = pos - joy_knob.size / 2.0
	elif (not left_side) and look_idx == -1:
		look_idx = idx

func _move(idx, pos, rel):
	if idx == joy_idx:
		var S = Game.settings.ctl_size
		var rad = 80.0 * S
		var v = (pos - joy_origin) / rad
		if v.length() > 1.0: v = v.normalized()
		joy = v if v.length() > 0.12 else Vector2.ZERO
		joy_knob.position = joy_origin + v * rad - joy_knob.size / 2.0
	elif idx == look_idx:
		look_acc += rel

func _up(idx):
	if idx == joy_idx:
		joy_idx = -1
		joy = Vector2.ZERO
		joy_base.visible = false
		joy_knob.visible = false
	elif idx == look_idx:
		look_idx = -1
	if btn_touch.has(idx):
		if btn_touch[idx] == "sprint": sprint_held = false
		btn_touch.erase(idx)

func _process(delta):
	if player:
		stam.size.x = 200.0 * player.stamina
		stam.visible = player.stamina < 0.98
	vignette.modulate.a = lerp(vignette.modulate.a, 0.5 + fear * 0.5, 4.0 * delta)
	if blocked and (joy != Vector2.ZERO or sprint_held):
		joy = Vector2.ZERO
		sprint_held = false
