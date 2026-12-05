extends Node

var cache = {}

func mat(name, tint = Color.WHITE, scale = 0.25, rough = 0.85, metal = 0.0, nstr = 1.0):
	var key = "%s_%s_%s_%s_%s" % [name, tint.to_html(), scale, rough, metal]
	if cache.has(key): return cache[key]
	var m = StandardMaterial3D.new()
	m.albedo_texture = load("res://textures/%s_a.png" % name)
	m.albedo_color = tint
	m.roughness = rough
	m.metallic = metal
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(scale, scale, scale)
	var np = "res://textures/%s_n.png" % name
	if ResourceLoader.exists(np):
		m.normal_enabled = true
		m.normal_texture = load(np)
		m.normal_scale = nstr
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	cache[key] = m
	return m

# Cheap UV-mapped copy of a triplanar material. Used for the big batched meshes
# (walls, floors, ceilings). Triplanar costs 3x the texture reads on a phone GPU.
func to_uv(src):
	var key = "uv_%d" % src.get_instance_id()
	if cache.has(key): return cache[key]
	if src.albedo_texture == null:
		cache[key] = src
		return src
	var m = src.duplicate()
	var sc = src.uv1_scale.x
	m.uv1_triplanar = false
	m.uv1_world_triplanar = false
	m.uv1_scale = Vector3(sc, sc, 1.0)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	cache[key] = m
	return m

func flat(color, rough = 0.9, metal = 0.0, emit = -1.0):
	var key = "flat_%s_%s_%s_%s" % [color.to_html(), rough, metal, emit]
	if cache.has(key): return cache[key]
	var m = StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	if emit > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = emit
	cache[key] = m
	return m

func glow(color, energy = 2.0):
	var key = "glow_%s_%s" % [color.to_html(), energy]
	if cache.has(key): return cache[key]
	var m = StandardMaterial3D.new()
	m.albedo_color = color
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	cache[key] = m
	return m
