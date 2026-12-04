extends Node

const PATH := "user://the_attendant_settings.cfg"
var config := ConfigFile.new()
var look_sensitivity := 0.0032
var master_volume := 0.8
var effects_volume := 0.85
var ui_scale := 1.0
var control_opacity := 0.82
var graphics_quality := 1
var subtitles := true
var customize_controls := false
var control_positions: Dictionary = {}

func _ready() -> void:
    load_settings()

func load_settings() -> void:
    config.load(PATH)
    look_sensitivity = float(config.get_value("controls", "sensitivity", 0.0032))
    master_volume = float(config.get_value("audio", "master", 0.8))
    effects_volume = float(config.get_value("audio", "effects", 0.85))
    ui_scale = float(config.get_value("controls", "scale", 1.0))
    control_opacity = float(config.get_value("controls", "opacity", 0.82))
    graphics_quality = int(config.get_value("video", "quality", 1))
    subtitles = bool(config.get_value("accessibility", "subtitles", true))
    control_positions = config.get_value("controls", "positions", {})
    _apply_audio()

func save_settings() -> void:
    config.set_value("controls", "sensitivity", look_sensitivity)
    config.set_value("controls", "scale", ui_scale)
    config.set_value("controls", "opacity", control_opacity)
    config.set_value("controls", "positions", control_positions)
    config.set_value("audio", "master", master_volume)
    config.set_value("audio", "effects", effects_volume)
    config.set_value("video", "quality", graphics_quality)
    config.set_value("accessibility", "subtitles", subtitles)
    config.save(PATH)
    _apply_audio()

func _apply_audio() -> void:
    var bus := AudioServer.get_bus_index("Master")
    if bus >= 0:
        master_volume = clampf(master_volume, 0.0, 1.0)
        AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(master_volume, 0.0001)))
        AudioServer.set_bus_mute(bus, master_volume <= 0.0)

func reset_settings() -> void:
    look_sensitivity = 0.0032
    master_volume = 0.8
    effects_volume = 0.85
    ui_scale = 1.0
    control_opacity = 0.82
    graphics_quality = 1
    subtitles = true
    control_positions.clear()
    save_settings()
