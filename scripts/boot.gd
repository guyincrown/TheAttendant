extends Control

const WORLD_SCENE := preload("res://scenes/world.tscn")
var page: Control
var overlay: ColorRect
var title_label: Label
var loading_tween: Tween
var in_game := false
var paused_game := false
var settings_open := false
var loading := false

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    process_mode = Node.PROCESS_MODE_ALWAYS
    _show_main_menu()

func _input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE and in_game and not loading:
        if settings_open:
            _close_settings()
        else:
            _toggle_pause()

func _clear_page() -> void:
    if page and is_instance_valid(page): page.queue_free()
    page = Control.new()
    page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(page)

func _make_background(parent: Control) -> void:
    var bg := ColorRect.new()
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    bg.color = Color(0.012,0.016,0.019,1)
    parent.add_child(bg)
    var shade := ColorRect.new()
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.color = Color(0.025,0.029,0.031,0.48)
    parent.add_child(shade)

func _label(parent: Control, text_value: String, size: int, color := Color(0.88,0.85,0.78)) -> Label:
    var l := Label.new()
    l.text = text_value
    l.add_theme_font_size_override("font_size", size)
    l.add_theme_color_override("font_color", color)
    l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    parent.add_child(l)
    return l

func _button(parent: Control, text_value: String, callback: Callable, width := 300) -> Button:
    var b := Button.new()
    b.text = text_value
    b.custom_minimum_size = Vector2(width, 48)
    b.add_theme_font_size_override("font_size", 17)
    b.add_theme_color_override("font_color", Color(0.91,0.89,0.83))
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color(0.075,0.083,0.086,0.96)
    normal.border_color = Color(0.36,0.31,0.23,0.9)
    normal.set_border_width_all(1)
    normal.set_corner_radius_all(2)
    normal.content_margin_left = 18
    normal.content_margin_right = 18
    b.add_theme_stylebox_override("normal", normal)
    var hover := normal.duplicate()
    hover.bg_color = Color(0.13,0.14,0.14,1)
    b.add_theme_stylebox_override("hover", hover)
    b.pressed.connect(callback)
    parent.add_child(b)
    return b

func _show_main_menu() -> void:
    in_game = false
    get_tree().paused = false
    _clear_page()
    _make_background(page)
    var center := VBoxContainer.new()
    center.set_anchors_preset(Control.PRESET_CENTER)
    center.position = Vector2(-190,-235)
    center.size = Vector2(380,470)
    center.add_theme_constant_override("separation", 13)
    page.add_child(center)
    var spacer := Control.new(); spacer.custom_minimum_size.y = 18; center.add_child(spacer)
    var title := _label(center,"THE ATTENDANT",38,Color(0.82,0.78,0.68))
    title.add_theme_font_size_override("font_size",38)
    var sub := _label(center,"SOMEONE IS STILL ON DUTY",11,Color(0.48,0.49,0.47))
    sub.add_theme_color_override("font_color",Color(0.55,0.52,0.45))
    var gap := Control.new(); gap.custom_minimum_size.y = 24; center.add_child(gap)
    _button(center,"CONTINUE",func(): _start_game(),300)
    _button(center,"NEW GAME",func(): _start_game(),300)
    _button(center,"SETTINGS",func(): _show_settings(false),300)
    _button(center,"CREDITS",func(): _show_credits(),300)
    var foot := _label(center,"EPISODE 01  ·  THE CLOSED WARD",11,Color(0.42,0.43,0.41))
    foot.add_theme_color_override("font_color",Color(0.42,0.43,0.41))

func _show_credits() -> void:
    _clear_page(); _make_background(page)
    var box := VBoxContainer.new(); box.set_anchors_preset(Control.PRESET_CENTER); box.position=Vector2(-220,-130); box.size=Vector2(440,260); box.add_theme_constant_override("separation",18); page.add_child(box)
    _label(box,"CREDITS",28,Color(0.82,0.78,0.68))
    _label(box,"THE ATTENDANT\nAn original independent horror project\n\nA story told in episodes.",16)
    _button(box,"BACK",func(): _show_main_menu())

func _start_game() -> void:
    if loading: return
    loading = true
    _show_loading()
    await get_tree().create_timer(1.7).timeout
    var world := WORLD_SCENE.instantiate()
    add_child(world)
    world.name = "Episode01"
    page.queue_free(); page = null
    in_game = true; loading = false
    _make_pause_layer()

func _show_loading() -> void:
    _clear_page(); _make_background(page)
    var box := VBoxContainer.new(); box.set_anchors_preset(Control.PRESET_CENTER); box.position=Vector2(-220,-55); box.size=Vector2(440,110); box.add_theme_constant_override("separation",18); page.add_child(box)
    var l := _label(box,"THE ATTENDANT",25,Color(0.82,0.78,0.68))
    _label(box,"THE BUILDING IS NEVER COMPLETELY EMPTY",10,Color(0.48,0.47,0.43))
    var bar := ProgressBar.new(); bar.custom_minimum_size=Vector2(360,5); bar.max_value=100; bar.value=0; bar.show_percentage=false; box.add_child(bar)
    var tw := create_tween(); tw.tween_property(bar,"value",100.0,1.55).set_trans(Tween.TRANS_SINE)
    var dots := _label(box,"LOADING",10,Color(0.58,0.55,0.48))
    var pulse := create_tween().set_loops(); pulse.tween_property(dots,"modulate:a",0.25,0.45); pulse.tween_property(dots,"modulate:a",1.0,0.45)

func _make_pause_layer() -> void:
    overlay = ColorRect.new(); overlay.name="PauseOverlay"; overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); overlay.color=Color(0.008,0.011,0.014,0.88); overlay.visible=false; overlay.process_mode=Node.PROCESS_MODE_ALWAYS; add_child(overlay)

func _toggle_pause() -> void:
    paused_game = not paused_game
    get_tree().paused = paused_game
    overlay.visible = paused_game
    if paused_game: _build_pause_contents()
    else: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if not OS.has_feature("mobile") else Input.MOUSE_MODE_VISIBLE

func _build_pause_contents() -> void:
    for child in overlay.get_children(): child.queue_free()
    var box := VBoxContainer.new(); box.set_anchors_preset(Control.PRESET_CENTER); box.position=Vector2(-180,-165); box.size=Vector2(360,330); box.add_theme_constant_override("separation",12); overlay.add_child(box)
    _label(box,"PAUSED",29,Color(0.82,0.78,0.68))
    _button(box,"RESUME",func(): _toggle_pause())
    _button(box,"SETTINGS",func(): _show_settings(true))
    _button(box,"MAIN MENU",func(): _return_to_menu())

func _show_settings(from_pause: bool) -> void:
    settings_open = true
    var was_paused := from_pause
    if not from_pause: get_tree().paused = false
    _clear_page(); _make_background(page)
    var scroll := ScrollContainer.new(); scroll.set_anchors_preset(Control.PRESET_CENTER); scroll.position=Vector2(-250,-320); scroll.size=Vector2(500,640); page.add_child(scroll)
    var box := VBoxContainer.new(); box.custom_minimum_size.x=470; box.add_theme_constant_override("separation",10); scroll.add_child(box)
    _label(box,"SETTINGS",28,Color(0.82,0.78,0.68))
    _add_slider(box,"LOOK SENSITIVITY",0.001,0.008,GameSettings.look_sensitivity,func(v): GameSettings.look_sensitivity=v)
    _add_slider(box,"MASTER VOLUME",0,1,GameSettings.master_volume,func(v): GameSettings.master_volume=v; GameSettings.save_settings())
    _add_slider(box,"CONTROL SIZE",0.7,1.5,GameSettings.ui_scale,func(v): GameSettings.ui_scale=v)
    _add_slider(box,"CONTROL OPACITY",0.25,1,GameSettings.control_opacity,func(v): GameSettings.control_opacity=v)
    var quality := OptionButton.new(); quality.add_item("LOW GRAPHICS"); quality.add_item("BALANCED GRAPHICS"); quality.add_item("HIGH GRAPHICS"); quality.selected=GameSettings.graphics_quality; quality.item_selected.connect(func(i): GameSettings.graphics_quality=i); box.add_child(quality)
    var sub := CheckButton.new(); sub.text="SUBTITLES"; sub.button_pressed=GameSettings.subtitles; sub.toggled.connect(func(v): GameSettings.subtitles=v); box.add_child(sub)
    var customize := CheckButton.new(); customize.text="CUSTOMIZE TOUCH CONTROLS (DRAG BUTTONS IN GAME)"; customize.button_pressed=GameSettings.customize_controls; customize.toggled.connect(func(v): GameSettings.customize_controls=v); box.add_child(customize)
    _button(box,"RESET CONTROL LAYOUT",func(): GameSettings.control_positions.clear(); GameSettings.save_settings())
    _button(box,"SAVE SETTINGS",func():
        GameSettings.save_settings(); settings_open=false
        if was_paused: _show_pause_again()
        elif in_game: page.queue_free(); page=null
        else: _show_main_menu()
    )
    _button(box,"BACK",func():
        settings_open=false
        if was_paused: _show_pause_again()
        elif in_game: page.queue_free(); page=null
        else: _show_main_menu()
    )

func _add_slider(parent: VBoxContainer, caption: String, minimum: float, maximum: float, initial: float, changed: Callable) -> void:
    var label := Label.new(); label.text=caption; label.add_theme_color_override("font_color",Color(0.77,0.73,0.65)); parent.add_child(label)
    var slider := HSlider.new(); slider.min_value=minimum; slider.max_value=maximum; slider.step=0.001; slider.value=initial; slider.custom_minimum_size.x=440; slider.value_changed.connect(changed); parent.add_child(slider)

func _show_pause_again() -> void:
    if page: page.queue_free(); page=null
    overlay.visible=true; paused_game=true; get_tree().paused=true; _build_pause_contents()

func _close_settings() -> void:
    settings_open=false
    if in_game: page.queue_free(); page=null; _show_pause_again()
    else: _show_main_menu()

func _return_to_menu() -> void:
    get_tree().paused=false
    var world=get_node_or_null("Episode01")
    if world: world.queue_free()
    overlay.visible=false; in_game=false; paused_game=false; _show_main_menu()
