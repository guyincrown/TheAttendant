extends Node3D

signal progress(p)

const InterS = preload("res://scripts/Interactable.gd")
const FlickS = preload("res://scripts/Flicker.gd")
const UI = preload("res://scripts/UI.gd")

const WT = 0.3
const DW = 1.6
const DH = 2.5
const BY = -4.4

const RD = [
	["FP", 0, -10, 12, 10, 0.0, 3.4, "court", "Entrance Courtyard"],
	["RC", 0, 0, 12, 10, 0.0, 3.2, "reception", "Reception"],
	["CC", 12, 3, 28, 4, 0.0, 3.2, "corridor", "Central Corridor"],
	["AO", 12, -9, 10, 12, 0.0, 3.2, "office", "Admissions Office"],
	["SL", 22, -9, 10, 12, 0.0, 3.2, "lounge", "Staff Lounge"],
	["DP", 32, -9, 8, 12, 0.0, 3.2, "dispensary", "Dispensary"],
	["RA", 12, 7, 14, 12, 0.0, 3.2, "archive", "Records Archive"],
	["KT", 26, 7, 14, 12, 0.0, 3.2, "kitchen", "Kitchen"],
	["EH", 40, -9, 4, 48, 0.0, 3.2, "corridor", "East Hall"],
	["P1", 44, -9, 10, 9, 0.0, 3.2, "ward", "Ward 1"],
	["P2", 44, 0, 10, 9, 0.0, 3.2, "ward", "Ward 2"],
	["P3", 44, 9, 10, 9, 0.0, 3.2, "ward", "Ward 3"],
	["CH", 44, 21, 18, 18, 0.0, 5.0, "chapel", "Chapel"],
	["AT", 12, 19, 28, 20, 0.0, 6.0, "atrium", "Atrium"],
	["DM", 0, 10, 12, 14, 0.0, 3.2, "dorm", "Dormitory"],
	["LD", 0, 24, 12, 15, 0.0, 3.2, "laundry", "Laundry"],
	["ST", -12, 10, 12, 14, 0.0, 3.2, "stair", "Service Stair"],
	["SB", -20, 10, 8, 14, -4.4, 3.2, "sub", "Sub-level Landing"],
	["BC", -52, 15, 32, 4, -4.4, 3.2, "tunnel", "Maintenance Tunnel"],
	["BR", -40, 1, 14, 14, -4.4, 3.6, "boiler", "Boiler Room"],
	["GN", -52, 1, 12, 14, -4.4, 3.2, "generator", "Generator Room"],
	["CS", -40, 19, 14, 14, -4.4, 3.2, "cold", "Cold Storage"],
	["FC", -52, 19, 12, 14, -4.4, 3.2, "flooded", "Flooded Corridor"],
	["SG", -76, 8, 24, 20, -4.4, 6.0, "gallery", "The Sealed Gallery"],
]

const DD = [
	["gate", 6, 0, "z", 0.0, "", "FP", "RC", "", ""],
	["d_rc_cc", 12, 5, "x", 0.0, "admissions_key", "RC", "CC", "", ""],
	["d_cc_ao", 17, 3, "z", 0.0, "", "CC", "AO", "ADMISSIONS", "+z"],
	["d_cc_sl", 27, 3, "z", 0.0, "", "CC", "SL", "STAFF LOUNGE", "+z"],
	["d_cc_dp", 36, 3, "z", 0.0, "", "CC", "DP", "DISPENSARY", "+z"],
	["d_cc_ra", 19, 7, "z", 0.0, "records_key", "CC", "RA", "RECORDS", "-z"],
	["d_cc_kt", 33, 7, "z", 0.0, "", "CC", "KT", "KITCHEN", "-z"],
	["d_cc_eh", 40, 5, "x", 0.0, "", "CC", "EH", "EAST HALL", "-x"],
	["d_ra_at", 19, 19, "z", 0.0, "", "RA", "AT", "", ""],
	["d_kt_at", 33, 19, "z", 0.0, "", "KT", "AT", "", ""],
	["d_at_eh", 40, 30, "x", 0.0, "", "AT", "EH", "", ""],
	["d_eh_p1", 44, -4.5, "x", 0.0, "", "EH", "P1", "WARD 1", "-x"],
	["d_eh_p2", 44, 4.5, "x", 0.0, "", "EH", "P2", "WARD 2", "-x"],
	["d_eh_p3", 44, 13.5, "x", 0.0, "", "EH", "P3", "WARD 3", "-x"],
	["d_eh_ch", 44, 30, "x", 0.0, "", "EH", "CH", "CHAPEL", "-x"],
	["d_rc_dm", 6, 10, "z", 0.0, "", "RC", "DM", "DORMITORY", "-z"],
	["d_dm_ld", 6, 24, "z", 0.0, "", "DM", "LD", "LAUNDRY", "-z"],
	["d_dm_at", 12, 21.5, "x", 0.0, "", "DM", "AT", "", ""],
	["d_ld_at", 12, 31, "x", 0.0, "", "LD", "AT", "", ""],
	["d_dm_st", 0, 17, "x", 0.0, "sublevel_key", "DM", "ST", "SERVICE STAIR", "+x"],
	["d_st_sb", -12, 17, "x", -4.4, "", "ST", "SB", "", ""],
	["d_sb_bc", -20, 17, "x", -4.4, "", "SB", "BC", "", ""],
	["d_bc_br", -33, 15, "z", -4.4, "", "BC", "BR", "BOILER ROOM", "+z"],
	["d_bc_gn", -46, 15, "z", -4.4, "", "BC", "GN", "GENERATOR", "+z"],
	["d_bc_cs", -33, 19, "z", -4.4, "", "BC", "CS", "COLD STORAGE", "-z"],
	["d_bc_fc", -46, 19, "z", -4.4, "", "BC", "FC", "", ""],
	["d_bc_sg", -52, 17, "x", -4.4, "power", "BC", "SG", "SEALED WARD", "+x"],
]

# wall key, dado, floor key, ceiling key, light color, energy, ambient flicker, basement(power)
const STY = {
	"court": ["conc_d", false, "fconc", "", Color(0.45, 0.55, 0.8), 0.9, 0.0, false],
	"reception": ["wall", true, "ftile", "ceil", Color(1.0, 0.86, 0.62), 1.3, 0.2, false],
	"corridor": ["wall", true, "ftile", "ceil", Color(0.88, 1.0, 0.92), 1.1, 0.5, false],
	"office": ["wall", true, "fwood", "ceil", Color(1, 0.85, 0.6), 1.2, 0.1, false],
	"lounge": ["wall", true, "flino", "ceil", Color(1, 0.88, 0.7), 1.1, 0.2, false],
	"dispensary": ["wtile", false, "ftile", "ceil", Color(0.85, 0.95, 1), 1.2, 0.4, false],
	"archive": ["wall", true, "fwood", "ceil", Color(1, 0.82, 0.55), 1.0, 0.6, false],
	"kitchen": ["wtile", false, "ftile", "ceil", Color(0.85, 0.95, 1), 1.2, 0.3, false],
	"ward": ["wall", true, "flino", "ceil", Color(0.8, 0.92, 1), 1.0, 0.4, false],
	"chapel": ["wall", false, "fwood", "ceil", Color(1, 0.7, 0.4), 1.3, 0.2, false],
	"atrium": ["wall", true, "ftile", "ceil", Color(0.7, 0.8, 1), 2.4, 0.15, false],
	"dorm": ["wall", true, "fwood", "ceil", Color(1, 0.85, 0.65), 1.0, 0.4, false],
	"laundry": ["wtile", false, "fconc", "ceil", Color(0.85, 0.95, 1), 1.1, 0.4, false],
	"stair": ["conc", false, "fconc", "ceil", Color(1, 0.75, 0.5), 1.2, 0.5, false],
	"sub": ["conc_d", false, "fconc", "conc", Color(1, 0.7, 0.4), 1.0, 0.4, true],
	"tunnel": ["conc_d", false, "fconc", "conc", Color(1, 0.7, 0.4), 0.9, 0.7, true],
	"boiler": ["conc_d", false, "fconc", "conc", Color(1, 0.6, 0.35), 1.1, 0.5, true],
	"generator": ["conc_d", false, "fconc", "conc", Color(1, 0.65, 0.4), 1.0, 0.5, true],
	"cold": ["wtile", false, "fconc", "conc", Color(0.75, 0.9, 1), 0.9, 0.5, true],
	"flooded": ["conc_d", false, "fconc", "conc", Color(0.7, 0.85, 1), 0.8, 0.6, true],
	"gallery": ["wall", false, "ftile", "ceil", Color(0.9, 0.95, 1), 1.6, 0.4, true],
}

const FACES = [
	[Vector3(0, 0, 1), [Vector3(-1, -1, 1), Vector3(-1, 1, 1), Vector3(1, 1, 1), Vector3(1, -1, 1)]],
	[Vector3(0, 0, -1), [Vector3(1, -1, -1), Vector3(1, 1, -1), Vector3(-1, 1, -1), Vector3(-1, -1, -1)]],
	[Vector3(1, 0, 0), [Vector3(1, -1, 1), Vector3(1, 1, 1), Vector3(1, 1, -1), Vector3(1, -1, -1)]],
	[Vector3(-1, 0, 0), [Vector3(-1, -1, -1), Vector3(-1, 1, -1), Vector3(-1, 1, 1), Vector3(-1, -1, 1)]],
	[Vector3(0, 1, 0), [Vector3(-1, 1, 1), Vector3(-1, 1, -1), Vector3(1, 1, -1), Vector3(1, 1, 1)]],
	[Vector3(0, -1, 0), [Vector3(-1, -1, -1), Vector3(-1, -1, 1), Vector3(1, -1, 1), Vector3(1, -1, -1)]],
]

var M = {}
var rooms = {}
var room_list = []
var door_defs = []
var doors = {}
var graph = AStar3D.new()
var room_center_id = {}
var room_pts = {}
var door_pt = {}
var adj = {}
var lights = {}
var hide_spots = []
var B = {}
var rng = RandomNumberGenerator.new()
var _root = null
var _wb = null
var _pb = null
var _r = null
var _fy = 0.0
var _vis = {}

func build_async():
	rng.seed = 1987
	_mats()
	for a in RD:
		room_list.append({"id": a[0], "x": a[1], "z": a[2], "w": a[3], "d": a[4], "y": a[5], "h": a[6], "kind": a[7], "name": a[8]})
	for a in DD:
		door_defs.append({"id": a[0], "x": a[1], "z": a[2], "ax": a[3], "y": a[4], "key": a[5], "a": a[6], "b": a[7], "sign": a[8], "sf": a[9]})
		for p in [a[6], a[7]]:
			if not adj.has(p): adj[p] = []
		adj[a[6]].append(a[7])
		adj[a[7]].append(a[6])
	var n = room_list.size()
	for i in n:
		_build_room(room_list[i])
		progress.emit(float(i + 1) / float(n + 2))
		await get_tree().process_frame
	for d in door_defs:
		_build_door(d)
	_build_doorframes()
	progress.emit(0.97)
	await get_tree().process_frame
	_build_graph()
	set_power(Game.flag("power_on"))
	progress.emit(1.0)

func _mats():
	M["wall"] = Tex.mat("plaster", Color(0.82, 0.78, 0.64), 0.25, 0.95)
	M["dado"] = Tex.mat("plaster", Color(0.26, 0.36, 0.3), 0.25, 0.55)
	M["conc"] = Tex.mat("concrete", Color(0.7, 0.7, 0.7), 0.3, 0.95)
	M["conc_d"] = Tex.mat("concrete", Color(0.45, 0.46, 0.47), 0.3, 0.95)
	M["wtile"] = Tex.mat("tile_wall", Color(0.9, 0.92, 0.88), 0.5, 0.35)
	M["trim"] = Tex.mat("wood_dark", Color(0.3, 0.22, 0.16), 0.6, 0.6)
	M["ftile"] = Tex.mat("tile_floor", Color(0.75, 0.75, 0.68), 0.5, 0.3)
	M["fwood"] = Tex.mat("wood_floor", Color(0.7, 0.6, 0.5), 0.25, 0.55)
	M["flino"] = Tex.mat("tile_floor", Color(0.42, 0.5, 0.45), 0.5, 0.4)
	M["fconc"] = Tex.mat("concrete", Color(0.55, 0.55, 0.55), 0.3, 0.9)
	M["ceil"] = Tex.mat("ceiling_tile", Color(0.8, 0.78, 0.7), 0.5, 0.95)
	M["wood"] = Tex.mat("wood_dark", Color(0.55, 0.4, 0.3), 0.8, 0.65)
	M["woodl"] = Tex.mat("wood_floor", Color(0.8, 0.7, 0.55), 0.8, 0.6)
	M["metal"] = Tex.mat("metal_rust", Color(0.6, 0.62, 0.65), 0.8, 0.55, 0.6)
	M["rust"] = Tex.mat("metal_rust", Color(1.0, 0.85, 0.7), 0.8, 0.8, 0.3)
	M["steel"] = Tex.mat("metal_rust", Color(0.75, 0.78, 0.8), 0.8, 0.35, 0.8)
	M["fab_w"] = Tex.mat("fabric", Color(0.85, 0.85, 0.8), 1.5, 0.95)
	M["fab_d"] = Tex.mat("fabric", Color(0.25, 0.22, 0.2), 1.5, 0.95)
	M["fab_r"] = Tex.mat("fabric", Color(0.5, 0.12, 0.1), 1.5, 0.95)
	M["fab_g"] = Tex.mat("fabric", Color(0.3, 0.38, 0.35), 1.5, 0.95)
	M["paper"] = Tex.mat("paper", Color.WHITE, 3.0, 0.95)
	M["black"] = Tex.flat(Color(0.03, 0.03, 0.03), 0.6)
	M["brass"] = Tex.flat(Color(0.6, 0.45, 0.15), 0.4, 0.8)
	M["green"] = Tex.flat(Color(0.12, 0.2, 0.1), 0.9)
	M["dead"] = Tex.flat(Color(0.18, 0.13, 0.09), 0.95)
	M["fixture"] = Tex.glow(Color(0.9, 0.95, 1.0), 2.0)
	M["fixture_off"] = Tex.flat(Color(0.3, 0.3, 0.3), 0.6)
	M["win_b"] = Tex.glow(Color(0.12, 0.18, 0.3), 1.2)
	M["g_red"] = Tex.glow(Color(0.5, 0.05, 0.04), 1.4)
	M["g_amb"] = Tex.glow(Color(0.6, 0.35, 0.08), 1.4)
	M["g_blu"] = Tex.glow(Color(0.08, 0.14, 0.45), 1.4)
	M["candle"] = Tex.glow(Color(1, 0.8, 0.5), 2.5)
	M["door"] = Tex.mat("wood_dark", Color(0.62, 0.5, 0.4), 0.8, 0.6)
	var w = StandardMaterial3D.new()
	w.albedo_color = Color(0.04, 0.07, 0.08, 0.7)
	w.roughness = 0.05
	w.metallic = 0.3
	w.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	w.cull_mode = BaseMaterial3D.CULL_DISABLED
	M["water"] = w

# ---------------------------------------------------------------- geometry helpers
func _sb(key):
	if not B.has(key):
		var st = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		B[key] = st
	return B[key]

func _flush(root):
	for k in B.keys():
		var mi = MeshInstance3D.new()
		B[k].generate_tangents()
		mi.mesh = B[k].commit()
		mi.material_override = Tex.to_uv(M[k])
		root.add_child(mi)
	B = {}

func _add_box(st, c, s, basis = Basis.IDENTITY):
	var h = s * 0.5
	for f in FACES:
		var n = basis * f[0]
		var v = []
		for q in f[1]:
			v.append(c + basis * (q * h))
		for idx in [0, 1, 2, 0, 2, 3]:
			st.set_normal(n)
			st.set_uv(_uv(v[idx], n))
			st.add_vertex(v[idx])

func _uv(p, n):
	var ax = absf(n.x)
	var ay = absf(n.y)
	var az = absf(n.z)
	if ay >= ax and ay >= az: return Vector2(p.x, p.z)
	if ax >= az: return Vector2(p.z, -p.y)
	return Vector2(p.x, -p.y)

func _xf(v, axis):
	if axis == "x": return Vector3(v.y, -v.x, v.z)
	if axis == "z": return Vector3(v.x, -v.z, v.y)
	return v

func _add_cyl(st, c, rb, rt, h, axis = "y", segs = 14):
	var pb = []
	var pt = []
	for i in range(segs + 1):
		var a = TAU * i / segs
		pb.append(Vector3(cos(a) * rb, -h / 2.0, sin(a) * rb))
		pt.append(Vector3(cos(a) * rt, h / 2.0, sin(a) * rt))
	for i in range(segs):
		var a0 = TAU * i / segs
		var a1 = TAU * (i + 1) / segs
		var n0 = _xf(Vector3(cos(a0), 0, sin(a0)), axis)
		var n1 = _xf(Vector3(cos(a1), 0, sin(a1)), axis)
		var bl = c + _xf(pb[i + 1], axis)
		var tl = c + _xf(pt[i + 1], axis)
		var tr = c + _xf(pt[i], axis)
		var br = c + _xf(pb[i], axis)
		var qn = (n0 + n1).normalized()
		for pr in [[bl, n1], [tl, n1], [tr, n0], [bl, n1], [tr, n0], [br, n0]]:
			st.set_normal(pr[1])
			st.set_uv(_uv(pr[0], qn))
			st.add_vertex(pr[0])
		var up = _xf(Vector3(0, 1, 0), axis)
		var ct = c + _xf(Vector3(0, h / 2.0, 0), axis)
		var cb = c + _xf(Vector3(0, -h / 2.0, 0), axis)
		for p in [ct, c + _xf(pt[i], axis), c + _xf(pt[i + 1], axis)]:
			st.set_normal(up)
			st.set_uv(_uv(p, up))
			st.add_vertex(p)
		for p in [cb, c + _xf(pb[i + 1], axis), c + _xf(pb[i], axis)]:
			st.set_normal(-up)
			st.set_uv(_uv(p, up))
			st.add_vertex(p)

func _col(body, c, sz, basis = Basis.IDENTITY):
	var cs = CollisionShape3D.new()
	var bs = BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	cs.transform = Transform3D(basis, c)
	body.add_child(cs)

# ---------------------------------------------------------------- walls
func _wp(r, side, s, e, ya, yt, key):
	if e - s < 0.01 or yt - ya < 0.01: return
	var c
	var sz
	match side:
		"N":
			c = Vector3((s + e) / 2.0, (ya + yt) / 2.0, r.z + WT / 2.0)
			sz = Vector3(e - s, yt - ya, WT)
		"S":
			c = Vector3((s + e) / 2.0, (ya + yt) / 2.0, r.z + r.d - WT / 2.0)
			sz = Vector3(e - s, yt - ya, WT)
		"W":
			c = Vector3(r.x + WT / 2.0, (ya + yt) / 2.0, (s + e) / 2.0)
			sz = Vector3(WT, yt - ya, e - s)
		_:
			c = Vector3(r.x + r.w - WT / 2.0, (ya + yt) / 2.0, (s + e) / 2.0)
			sz = Vector3(WT, yt - ya, e - s)
	_add_box(_sb(key), c, sz)
	_col(_wb, c, sz)

func _overlay(r, side, s, e, ya, yt, thick, key):
	if e - s < 0.01: return
	var inward = {"N": Vector3(0, 0, 1), "S": Vector3(0, 0, -1), "W": Vector3(1, 0, 0), "E": Vector3(-1, 0, 0)}[side]
	var base
	match side:
		"N": base = Vector3((s + e) / 2.0, 0, r.z + WT)
		"S": base = Vector3((s + e) / 2.0, 0, r.z + r.d - WT)
		"W": base = Vector3(r.x + WT, 0, (s + e) / 2.0)
		_: base = Vector3(r.x + r.w - WT, 0, (s + e) / 2.0)
	var c = base + inward * (thick / 2.0)
	c.y = (ya + yt) / 2.0
	var sz = Vector3(e - s, yt - ya, thick) if side == "N" or side == "S" else Vector3(thick, yt - ya, e - s)
	_add_box(_sb(key), c, sz)

func _wseg(r, side, s, e, yb, top, wallkey, dado):
	_wp(r, side, s, e, yb, top, wallkey)
	if r.id != "ST":
		_overlay(r, side, s, e, r.y, r.y + 0.14, 0.07, "trim")
		if dado: _overlay(r, side, s, e, r.y + 0.14, r.y + 1.1, 0.04, "dado")

func _walls(r, yb, top, wallkey, dado):
	var x0 = r.x
	var z0 = r.z
	var x1 = r.x + r.w
	var z1 = r.z + r.d
	for side in ["N", "S", "W", "E"]:
		var line = 0.0
		var a0 = 0.0
		var a1 = 0.0
		var horiz = true
		match side:
			"N":
				line = z0
				a0 = x0
				a1 = x1
			"S":
				line = z1
				a0 = x0
				a1 = x1
			"W":
				line = x0
				a0 = z0
				a1 = z1
				horiz = false
			_:
				line = x1
				a0 = z0
				a1 = z1
				horiz = false
		var gaps = []
		for d in door_defs:
			if horiz and d.ax == "z" and abs(d.z - line) < 0.01 and d.x > a0 and d.x < a1:
				gaps.append([d.x, d.y])
			elif (not horiz) and d.ax == "x" and abs(d.x - line) < 0.01 and d.z > a0 and d.z < a1:
				gaps.append([d.z, d.y])
		gaps.sort_custom(func(a, b): return a[0] < b[0])
		var cur = a0
		for g in gaps:
			_wseg(r, side, cur, g[0] - DW / 2.0, yb, top, wallkey, dado)
			_wp(r, side, g[0] - DW / 2.0, g[0] + DW / 2.0, g[1] + DH, top, wallkey)
			if g[1] > yb + 0.01:
				_wp(r, side, g[0] - DW / 2.0, g[0] + DW / 2.0, yb, g[1], wallkey)
			cur = g[0] + DW / 2.0
		_wseg(r, side, cur, a1, yb, top, wallkey, dado)

# ---------------------------------------------------------------- room
func _build_room(r):
	_r = r
	_fy = r.y
	_root = Node3D.new()
	_root.name = r.id
	add_child(_root)
	_wb = StaticBody3D.new()
	_wb.collision_layer = 1
	_wb.collision_mask = 0
	_root.add_child(_wb)
	_pb = StaticBody3D.new()
	_pb.collision_layer = 2
	_pb.collision_mask = 0
	_root.add_child(_pb)
	var sty = STY[r.kind]
	var yb = BY if r.id == "ST" else r.y
	var top = r.y + r.h
	_walls(r, yb, top, sty[0], sty[1])
	var fc = Vector3(r.x + r.w / 2.0, r.y - 0.2, r.z + r.d / 2.0)
	var fs = Vector3(r.w, 0.4, r.d)
	if r.id == "ST":
		var a = atan2(-BY, float(r.w))
		var ln = sqrt(r.w * r.w + BY * BY)
		var bas = Basis(Vector3(0, 0, 1), a)
		var nrm = Vector3(-sin(a), cos(a), 0)
		var cen = Vector3(r.x + r.w / 2.0, BY / 2.0, r.z + r.d / 2.0) - nrm * 0.2
		_add_box(_sb("fconc"), cen, Vector3(ln, 0.4, r.d), bas)
		_col(_wb, cen, Vector3(ln, 0.4, r.d), bas)
	else:
		_add_box(_sb(sty[2]), fc, fs)
		_col(_wb, fc, fs)
	if sty[3] != "":
		_add_box(_sb(sty[3]), Vector3(fc.x, top + 0.2, fc.z), fs)
	_make_lights(r, sty, top)
	_decals(r)
	_props(r)
	_flush(_root)
	rooms[r.id] = {"def": r, "root": _root}

func _make_lights(r, sty, top):
	var arr = []
	lights[r.id] = arr
	if r.kind == "court":
		_light(arr, Vector3(6, 7, -5), sty[4], 1.6, 22.0, 0.0, false, false)
		return
	var nx = max(1, int(round(r.w / 9.0)))
	var nz = max(1, int(round(r.d / 9.0)))
	var cw = r.w / float(nx)
	var cd = r.d / float(nz)
	for i in range(nx):
		for j in range(nz):
			var p = Vector3(r.x + (i + 0.5) * cw, top - 0.3, r.z + (j + 0.5) * cd)
			var rg = max(cw, cd) * 0.75 + 2.5
			if r.kind == "atrium": rg = 15.0
			var dark = sty[7]
			_light(arr, p, sty[4], sty[5], rg, sty[6], dark, true)
			var fk = "fixture_off" if dark else "fixture"
			_add_box(_sb(fk), Vector3(p.x, top - 0.04, p.z), Vector3(1.4, 0.06, 0.25))

func _light(arr, pos, color, energy, rng_, amb, power, _fix):
	var L = OmniLight3D.new()
	L.set_script(FlickS)
	L.position = pos
	L.light_color = color
	L.light_energy = energy
	L.omni_range = rng_
	L.shadow_enabled = false
	L.ambient = amb * (0.6 + Game.settings.quality * 0.3)
	L.power_group = power
	L.set_meta("full", energy)
	_root.add_child(L)
	arr.append(L)
	return L

func _decals(r):
	if Game.settings.quality < 2 or r.id == "ST" or r.kind == "court": return
	var n = clampi(int(r.w * r.d / 45.0), 1, 6)
	for i in range(n):
		var dc = Decal.new()
		dc.texture_albedo = load("res://textures/stain%d.png" % (1 + i % 3))
		dc.size = Vector3(rng.randf_range(2.0, 4.0), 1.0, rng.randf_range(2.0, 4.0))
		dc.position = Vector3(rng.randf_range(r.x + 1.5, r.x + r.w - 1.5), r.y + 0.5, rng.randf_range(r.z + 1.5, r.z + r.d - 1.5))
		dc.rotation.y = rng.randf() * TAU
		_root.add_child(dc)

# ---------------------------------------------------------------- doors
func _build_door(d):
	var s = StaticBody3D.new()
	s.set_script(InterS)
	s.kind = "door"
	s.id = d.id
	s.key_id = d.key
	if d.id == "gate": s.key_id = ""
	s.ax = d.ax
	s.normal = Vector3(0, 0, 1) if d.ax == "z" else Vector3(1, 0, 0)
	s.collision_layer = 5
	s.collision_mask = 0
	var lw = DW - 0.06
	var lh = DH - 0.06
	var center = Vector3(d.x, d.y, d.z)
	s.gdata = {"center": center}
	s.hinge = s
	var msz
	var mpos
	if d.ax == "z":
		s.position = Vector3(d.x - DW / 2.0 + 0.03, d.y, d.z)
		msz = Vector3(lw, lh, 0.08)
		mpos = Vector3(lw / 2.0, lh / 2.0 + 0.02, 0)
	else:
		s.position = Vector3(d.x, d.y, d.z - DW / 2.0 + 0.03)
		msz = Vector3(0.08, lh, lw)
		mpos = Vector3(0, lh / 2.0 + 0.02, lw / 2.0)
	var mi = MeshInstance3D.new()
	var bm = BoxMesh.new()
	bm.size = msz
	mi.mesh = bm
	mi.material_override = M["door"]
	mi.position = mpos
	s.add_child(mi)
	_col(s, mpos, msz)
	for sgn in [-1.0, 1.0]:
		var k = MeshInstance3D.new()
		var sm = SphereMesh.new()
		sm.radius = 0.04
		sm.height = 0.08
		k.mesh = sm
		k.material_override = M["brass"]
		if d.ax == "z": k.position = Vector3(lw - 0.15, 1.0, sgn * 0.07)
		else: k.position = Vector3(sgn * 0.07, 1.0, lw - 0.15)
		s.add_child(k)
	add_child(s)
	doors[d.id] = s
	if d.sign != "":
		var n = {"+z": Vector3(0, 0, 1), "-z": Vector3(0, 0, -1), "+x": Vector3(1, 0, 0), "-x": Vector3(-1, 0, 0)}[d.sf]
		var rot = {"+z": 0.0, "-z": 180.0, "+x": 90.0, "-x": -90.0}[d.sf]
		var p = center + n * (WT + 0.015) + Vector3(0, 2.85, 0)
		add_child(_label(d.sign, p, rot, 0.0035, Color(0.85, 0.82, 0.7)))

func _build_doorframes():
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for d in door_defs:
		var c = Vector3(d.x, d.y, d.z)
		if d.ax == "z":
			for sg in [-1.0, 1.0]:
				_add_box(st, c + Vector3(sg * (DW / 2.0 + 0.04), DH / 2.0, 0), Vector3(0.08, DH, 0.64))
			_add_box(st, c + Vector3(0, DH + 0.04, 0), Vector3(DW + 0.16, 0.08, 0.64))
		else:
			for sg in [-1.0, 1.0]:
				_add_box(st, c + Vector3(0, DH / 2.0, sg * (DW / 2.0 + 0.04)), Vector3(0.64, DH, 0.08))
			_add_box(st, c + Vector3(0, DH + 0.04, 0), Vector3(0.64, 0.08, DW + 0.16))
	var mi = MeshInstance3D.new()
	st.generate_tangents()
	mi.mesh = st.commit()
	mi.material_override = Tex.to_uv(M["trim"])
	add_child(mi)

func _label(text, pos, rot_y, px = 0.005, color = Color(0.6, 0.05, 0.05), fsize = 64):
	var l = Label3D.new()
	l.text = text
	l.font = UI.font()
	l.font_size = fsize
	l.pixel_size = px
	l.modulate = color
	l.position = pos
	l.rotation_degrees.y = rot_y
	l.double_sided = false
	l.shaded = false
	l.outline_size = 0
	return l

# ---------------------------------------------------------------- graph and queries
func _build_graph():
	var id = 0
	for r in room_list:
		room_pts[r.id] = []
		if r.id == "FP" or r.id == "ST": continue
		graph.add_point(id, Vector3(r.x + r.w / 2.0, r.y, r.z + r.d / 2.0))
		room_center_id[r.id] = id
		room_pts[r.id].append(id)
		id += 1
	for d in door_defs:
		if d.a == "FP" or d.b == "FP": continue
		graph.add_point(id, Vector3(d.x, d.y, d.z))
		door_pt[d.id] = id
		for rid in [d.a, d.b]:
			if room_center_id.has(rid): graph.connect_points(id, room_center_id[rid])
			room_pts[rid].append(id)
		id += 1
	var sp = room_pts["ST"]
	for i in range(sp.size()):
		for j in range(i + 1, sp.size()):
			graph.connect_points(sp[i], sp[j])

func room_of(pos):
	for r in room_list:
		if pos.x >= r.x - 0.02 and pos.x <= r.x + r.w + 0.02 and pos.z >= r.z - 0.02 and pos.z <= r.z + r.d + 0.02:
			return r.id
	return ""

func floor_y(pos):
	var rid = room_of(pos)
	if rid == "ST":
		var t = clamp((pos.x + 12.0) / 12.0, 0.0, 1.0)
		return BY * (1.0 - t)
	if rid == "": return 0.0
	return rooms[rid].def.y

func room_center(rid):
	var r = rooms[rid].def
	return Vector3(r.x + r.w / 2.0, r.y, r.z + r.d / 2.0)

func _nearest_pt(rid, pos):
	var best = -1
	var bd = 1e9
	for pid in room_pts.get(rid, []):
		var dd = graph.get_point_position(pid).distance_to(Vector3(pos.x, graph.get_point_position(pid).y, pos.z))
		if dd < bd:
			bd = dd
			best = pid
	return best

func path_between(from_pos, to_pos):
	var fr = room_of(from_pos)
	var tr = room_of(to_pos)
	if fr == "" or tr == "": return []
	if fr == tr: return [to_pos]
	var s = _nearest_pt(fr, from_pos)
	var e = _nearest_pt(tr, to_pos)
	if s < 0 or e < 0: return []
	var ids = graph.get_id_path(s, e)
	var out = []
	for i in ids: out.append(graph.get_point_position(i))
	if out.size() >= 2:
		var f2 = Vector3(from_pos.x, 0, from_pos.z)
		var p0 = Vector3(out[0].x, 0, out[0].z)
		var p1 = Vector3(out[1].x, 0, out[1].z)
		if f2.distance_to(p1) < p0.distance_to(p1):
			out.remove_at(0)
	out.append(to_pos)
	return out

func update_visibility(rid):
	var seen = {rid: 0}
	var q = [rid]
	while q.size() > 0:
		var c = q.pop_front()
		if seen[c] >= 2: continue
		for n in adj.get(c, []):
			if not seen.has(n):
				seen[n] = seen[c] + 1
				q.append(n)
	if rid == "RC": seen["FP"] = 1
	for k in rooms.keys():
		var vis = seen.has(k)
		rooms[k].root.visible = vis
		var near = vis and seen[k] <= 1
		for L in lights.get(k, []):
			L.visible = near

func set_power(on):
	for rid in lights.keys():
		for L in lights[rid]:
			if L.power_group:
				L.set_base(L.get_meta("full") * (1.0 if on else 0.12))

func flicker_room(rid, t = 0.6):
	if not lights.has(rid): return
	for L in lights[rid]: L.forced = t

func door_near(pos, radius = 1.8):
	var out = []
	for k in doors.keys():
		var d = doors[k]
		if d.gdata.center.distance_to(Vector3(pos.x, d.gdata.center.y, pos.z)) < radius:
			out.append(d)
	return out

# ---------------------------------------------------------------- prop helpers
func _b(m, x, z, sx, sz, h, y0 = 0.0, col = true):
	var c = Vector3(x, _fy + y0 + h / 2.0, z)
	var s = Vector3(sx, h, sz)
	_add_box(_sb(m), c, s)
	if col: _col(_pb, c, s)

func _cyl(m, x, z, rad, h, y0 = 0.0, col = true, rt = -1.0):
	var c = Vector3(x, _fy + y0 + h / 2.0, z)
	_add_cyl(_sb(m), c, rad, rad if rt < 0.0 else rt, h)
	if col:
		var cs = CollisionShape3D.new()
		var sh = CylinderShape3D.new()
		sh.radius = rad
		sh.height = h
		cs.shape = sh
		cs.position = c
		_pb.add_child(cs)

func _hcyl(m, x, y, z, rad, length, axis):
	_add_cyl(_sb(m), Vector3(x, _fy + y, z), rad, rad, length, axis, 10)

func _free(x, z, rad = 1.5):
	for d in door_defs:
		if Vector2(d.x, d.z).distance_to(Vector2(x, z)) < rad: return false
	return true

func _win(side, a, w, y0, h, key = "win_b"):
	_overlay(_r, side, a - w / 2.0, a + w / 2.0, _fy + y0, _fy + y0 + h, 0.05, key)
	_overlay(_r, side, a - 0.03, a + 0.03, _fy + y0, _fy + y0 + h, 0.08, "trim")
	_overlay(_r, side, a - w / 2.0 - 0.06, a + w / 2.0 + 0.06, _fy + y0 + h / 2.0 - 0.03, _fy + y0 + h / 2.0 + 0.03, 0.08, "trim")
	_overlay(_r, side, a - w / 2.0 - 0.06, a + w / 2.0 + 0.06, _fy + y0 - 0.06, _fy + y0, 0.1, "trim")

func _inter(kind, id, pos, size, label, mesh = null, layer = 4):
	var s = StaticBody3D.new()
	s.set_script(InterS)
	s.kind = kind
	s.id = id
	s.label = label
	s.collision_layer = layer
	s.collision_mask = 0
	s.position = pos
	var cs = CollisionShape3D.new()
	var bs = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	s.add_child(cs)
	if mesh: s.add_child(mesh)
	_root.add_child(s)
	return s

func _cab(x, z, face, kind = "hide", id = "", item = "", label = "", mat = "metal", w = 0.7, h = 2.0):
	var sz = Vector3(w, h, w)
	var bm = BoxMesh.new()
	bm.size = sz
	var mi = MeshInstance3D.new()
	mi.mesh = bm
	mi.material_override = M[mat]
	var nid = id if id != "" else "cab_%d" % hide_spots.size()
	var node = _inter(kind, nid, Vector3(x, _fy + h / 2.0, z), sz, label, mi, 6)
	node.gdata = {"face": face, "fy": _fy}
	if item != "": node.gdata["item"] = item
	if kind == "hide": hide_spots.append(node)
	if Game.flag("used_" + nid): node.used = true
	var sl = MeshInstance3D.new()
	var sm = BoxMesh.new()
	sm.size = Vector3(0.4 if face.z != 0 else 0.02, 0.3, 0.4 if face.x != 0 else 0.02)
	sl.mesh = sm
	sl.material_override = M["black"]
	sl.position = Vector3(face.x * (w / 2.0 + 0.005), 0.4, face.z * (w / 2.0 + 0.005))
	node.add_child(sl)
	return node

func _item_mesh(id):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat
	if id == "red_fuse" or id == "blue_fuse":
		_add_cyl(st, Vector3.ZERO, 0.03, 0.03, 0.14, "z", 10)
		mat = Tex.flat(Color(0.7, 0.1, 0.08) if id == "red_fuse" else Color(0.1, 0.22, 0.8), 0.4, 0.0, 0.4)
	elif id == "shoe":
		_add_box(st, Vector3.ZERO, Vector3(0.1, 0.06, 0.22))
		mat = Tex.flat(Color(0.25, 0.12, 0.07), 0.8, 0.0, 0.15)
	elif id == "bell":
		_add_cyl(st, Vector3.ZERO, 0.055, 0.02, 0.1, "y", 12)
		mat = Tex.flat(Color(0.85, 0.65, 0.2), 0.3, 0.8, 0.35)
	elif id == "ribbon":
		_add_box(st, Vector3.ZERO, Vector3(0.22, 0.01, 0.05))
		_add_box(st, Vector3(0, 0.01, 0), Vector3(0.05, 0.03, 0.06))
		mat = Tex.flat(Color(0.03, 0.03, 0.03), 0.9, 0.0, 0.2)
	elif id == "ledger":
		_add_box(st, Vector3.ZERO, Vector3(0.28, 0.06, 0.38))
		mat = Tex.flat(Color(0.35, 0.06, 0.06), 0.6, 0.0, 0.25)
	else:
		_add_cyl(st, Vector3(0, 0, -0.07), 0.035, 0.035, 0.01, "y", 12)
		_add_box(st, Vector3(0, 0, 0.02), Vector3(0.012, 0.01, 0.14))
		_add_box(st, Vector3(0.02, 0, 0.08), Vector3(0.03, 0.01, 0.015))
		mat = Tex.flat(Color(0.75, 0.58, 0.2), 0.3, 0.8, 0.3)
	var mi = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.rotation.y = rng.randf() * TAU
	return mi

func _pickup(id, pos):
	if Game.flag("picked_" + id): return null
	return _inter("pickup", id, pos, Vector3(0.35, 0.3, 0.35), Game.ITEMS[id][0], _item_mesh(id), 4)

func _note(id, pos):
	var mi = MeshInstance3D.new()
	var bm = BoxMesh.new()
	bm.size = Vector3(0.22, 0.012, 0.3)
	mi.mesh = bm
	mi.material_override = Tex.flat(Color(0.9, 0.88, 0.75), 0.9, 0.0, 0.2)
	mi.rotation.y = rng.randf() * TAU
	return _inter("note", id, pos, Vector3(0.4, 0.25, 0.45), "Read", mi, 4)

func _wall_note(id, pos, rot_y):
	var mi = MeshInstance3D.new()
	var bm = BoxMesh.new()
	bm.size = Vector3(0.3, 0.4, 0.02)
	mi.mesh = bm
	mi.material_override = Tex.flat(Color(0.9, 0.88, 0.75), 0.9, 0.0, 0.2)
	var n = _inter("note", id, pos, Vector3(0.45, 0.55, 0.3), "Read", mi, 4)
	n.rotation.y = deg_to_rad(rot_y)
	return n

func _bed(x, z, alongx = true, sheet = "fab_w", col = true):
	var L = 2.0
	var W = 0.95
	var sx = L if alongx else W
	var sz = W if alongx else L
	_b("metal", x, z, sx, sz, 0.35, 0.15, col)
	_b(sheet, x, z, sx - 0.1, sz - 0.1, 0.18, 0.5, false)
	if alongx:
		_b("fab_w", x - L * 0.36, z, 0.4, 0.6, 0.12, 0.68, false)
		_b("metal", x - L / 2.0, z, 0.06, W, 0.85, 0.15, false)
	else:
		_b("fab_w", x, z - L * 0.36, 0.6, 0.4, 0.12, 0.68, false)
		_b("metal", x, z - L / 2.0, W, 0.06, 0.85, 0.15, false)

func _shelf(x, z, length, alongx = true, h = 2.3):
	var sx = length if alongx else 0.5
	var sz = 0.5 if alongx else length
	_b("wood", x, z, sx, sz, h)
	var n = int(length / 0.45)
	for i in range(n):
		var off = -length / 2.0 + 0.3 + i * 0.45
		var lvl = rng.randi() % 4
		var px = x + (off if alongx else 0.0)
		var pz = z + (0.0 if alongx else off)
		var bx = 0.3 if alongx else 0.55
		var bz = 0.55 if alongx else 0.3
		_b("paper", px, pz, bx, bz, 0.28, 0.35 + lvl * 0.5, false)

func _pew(x, z, length):
	_b("wood", x, z, 0.55, length, 0.45)
	_b("wood", x + 0.3, z, 0.1, length, 0.95, 0.45, false)

func _desk(x, z, w, d, alongx = true):
	_b("wood", x, z, w, d, 0.78, 0.0)
	_b("wood", x, z, w + 0.06, d + 0.06, 0.05, 0.78, false)

func _chair(x, z, face = 1.0):
	_b("wood", x, z, 0.45, 0.45, 0.45, 0.0, false)
	_b("wood", x, z + 0.2 * face, 0.45, 0.06, 0.5, 0.45, false)

func _pipe_run(r, alongx, offs, y):
	for o in offs:
		if alongx:
			_hcyl("metal", r.x + r.w / 2.0, y, r.z + o, 0.07, r.w - 0.7, "x")
		else:
			_hcyl("metal", r.x + o, y, r.z + r.d / 2.0, 0.07, r.d - 0.7, "z")

func _graffiti(text, pos, rot, size = 0.006):
	_root.add_child(_label(text, pos, rot, size, Color(0.5, 0.04, 0.04), 72))

# ---------------------------------------------------------------- rooms
func _props(r):
	var x0 = r.x
	var z0 = r.z
	var x1 = r.x + r.w
	var z1 = r.z + r.d
	match r.id:
		"FP": _p_court(r)
		"RC": _p_reception(r)
		"CC", "EH": _p_corridor(r)
		"AO": _p_office(r)
		"SL": _p_lounge(r)
		"DP": _p_dispensary(r)
		"RA": _p_archive(r)
		"KT": _p_kitchen(r)
		"P1", "P2", "P3": _p_ward(r)
		"CH": _p_chapel(r)
		"AT": _p_atrium(r)
		"DM": _p_dorm(r)
		"LD": _p_laundry(r)
		"ST": _p_stair(r)
		"SB": _p_sub(r)
		"BC": _p_tunnel(r)
		"BR": _p_boiler(r)
		"GN": _p_generator(r)
		"CS": _p_cold(r)
		"FC": _p_flooded(r)
		"SG": _p_gallery(r)

func _p_court(r):
	_b("conc_d", 2.2, -2.5, 2.4, 0.7, 0.5)
	_b("conc_d", 9.8, -2.5, 2.4, 0.7, 0.5)
	_b("dead", 2.2, -2.5, 2.0, 0.5, 0.25, 0.5, false)
	_b("dead", 9.8, -2.5, 2.0, 0.5, 0.25, 0.5, false)
	_b("wood", 10.2, -6.5, 0.6, 2.2, 0.45)
	_b("wood", 10.55, -6.5, 0.1, 2.2, 0.5, 0.45, false)
	for p in [Vector2(1.6, -8.3), Vector2(10.4, -8.8), Vector2(1.8, -5.0)]:
		_cyl("dead", p.x, p.y, 0.16, 3.4, 0.0, true, 0.05)
		_hcyl("dead", p.x + 0.5, 2.6, p.y, 0.04, 1.2, "x")
		_hcyl("dead", p.x, 3.0, p.y - 0.5, 0.04, 1.0, "z")
	_cyl("metal", 3.5, -6.0, 0.06, 3.0)
	_b("fixture", 3.5, -6.0, 0.3, 0.3, 0.2, 3.0, false)
	_light(lights[r.id], Vector3(3.5, 2.8, -6.0), Color(1, 0.75, 0.45), 1.3, 9.0, 1.5, false, false)
	_root.add_child(_label("VESPER HOLLOW\nCARE INSTITUTE", Vector3(6, 2.3, -9.69), 0.0, 0.007, Color(0.8, 0.78, 0.7), 80))
	_root.add_child(_label("NOTICE OF DEMOLITION\nMONDAY 07:00", Vector3(10.2, 1.4, -9.69), 0.0, 0.003, Color(0.8, 0.2, 0.1)))
	var p = CPUParticles3D.new()
	p.position = Vector3(6, 7, -5)
	p.amount = 250 + 200 * Game.settings.quality
	p.lifetime = 0.9
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(5.5, 0.1, 4.5)
	p.direction = Vector3(0.1, -1, 0)
	p.spread = 2.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 11.0
	p.initial_velocity_max = 13.0
	p.local_coords = false
	var bm = BoxMesh.new()
	bm.size = Vector3(0.012, 0.45, 0.012)
	var rm = StandardMaterial3D.new()
	rm.albedo_color = Color(0.7, 0.8, 1.0, 0.35)
	rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bm.material = rm
	p.mesh = bm
	_root.add_child(p)

func _p_reception(r):
	_desk(6.0, 3.2, 5.0, 1.0)
	_b("metal", 3.0, 0.75, 1.0, 0.5, 1.9)
	_b("metal", 9.0, 0.75, 1.0, 0.5, 1.9)
	_b("fab_g", 10.9, 2.4, 0.7, 2.4, 0.5)
	_b("wood", 11.25, 2.4, 0.1, 2.4, 0.9, 0.5, false)
	_b("fab_g", 10.9, 7.6, 0.7, 2.4, 0.5)
	_b("wood", 11.25, 7.6, 0.1, 2.4, 0.9, 0.5, false)
	_b("fab_r", 6.0, 6.5, 5.0, 3.0, 0.02, 0.0, false)
	_cyl("dead", 1.0, 9.0, 0.25, 0.6)
	_cyl("green", 1.0, 9.0, 0.05, 1.1, 0.6, false)
	_b("black", 2.0, 0.34, 1.4, 0.04, 0.9, 1.3, false)
	_b("black", 10.0, 0.34, 1.0, 0.04, 0.7, 1.4, false)
	_root.add_child(_label("RECEPTION", Vector3(6, 2.6, 0.31), 0.0, 0.006, Color(0.8, 0.78, 0.65), 72))
	_root.add_child(_label("11:47", Vector3(0.31, 2.4, 6.5), 90.0, 0.004, Color(0.7, 0.7, 0.6)))
	_graffiti("SOMEONE IS ALWAYS\nWATCHING", Vector3(0.31, 1.5, 3.0), 90.0)
	_note("n_night", Vector3(4.6, 0.82, 3.1))
	_pickup("admissions_key", Vector3(7.4, 0.85, 3.2))

func _p_corridor(r):
	var alongx = r.w >= r.d
	if alongx:
		_pipe_run(r, true, [0.7, r.d - 0.7], r.h - 0.4)
		var x = r.x + 3.0
		while x < r.x + r.w - 2.0:
			var side = 1 if int(x) % 2 == 0 else -1
			var z = r.z + (0.75 if side > 0 else r.d - 0.75)
			if _free(x, z, 2.0) and _free(x, r.z + (0.0 if side > 0 else r.d), 2.0):
				if int(x) % 3 == 0:
					_b("wood", x, z, 1.8, 0.5, 0.45)
				else:
					_b("metal", x, z, 0.8, 0.8, 0.9)
					_hcyl("metal", x - 0.3, 0.3, z - 0.42 * side, 0.3, 0.05, "z")
			x += 4.7
	else:
		_pipe_run(r, false, [0.7, r.w - 0.7], r.h - 0.4)
		var z = r.z + 3.0
		while z < r.z + r.d - 2.0:
			var side = 1 if int(z) % 2 == 0 else -1
			var x = r.x + (0.75 if side > 0 else r.w - 0.75)
			if _free(x + (-0.3 if side > 0 else 0.3), z, 2.0):
				if int(z) % 3 == 0: _b("wood", x, z, 0.5, 1.8, 0.45)
				else: _b("metal", x, z, 0.8, 0.8, 0.9)
			z += 4.9
	if r.id == "CC":
		_graffiti("DON'T RUN", Vector3(20.0, 1.5, 6.69), 180.0)
	else:
		_graffiti("HE LOOKS\nAFTER US", Vector3(43.69, 1.5, 22.0), -90.0)

func _p_office(r):
	_desk(17.0, -5.0, 2.2, 1.0)
	_chair(17.0, -3.9, -1.0)
	_shelf(17.0, -8.5, 6.0, true)
	_b("metal", 13.0, -8.4, 0.9, 0.6, 1.4)
	_b("metal", 21.0, -8.4, 0.9, 0.6, 1.4)
	_b("wood", 13.2, -2.0, 1.4, 0.6, 0.5)
	_win("N", 14.0, 1.4, 1.0, 1.2)
	_note("n_matron", Vector3(16.2, 0.86, -5.0))
	_wall_note("n_ao", Vector3(21.65, 1.5, -4.0), 90.0)
	_inter("container", "drawer_rec", Vector3(17.9, 0.45, -4.55), Vector3(0.7, 0.4, 0.3), "Search drawer", null, 4).gdata = {"item": "records_key"}
	_graffiti("IT LISTENS", Vector3(12.31, 1.6, -2.5), 90.0)

func _p_lounge(r):
	_b("fab_r", 27.0, -5.8, 2.8, 0.9, 0.45)
	_b("fab_r", 27.0, -6.3, 2.8, 0.2, 0.55, 0.45, false)
	_b("wood", 27.0, -3.8, 1.4, 0.7, 0.42)
	for i in range(6):
		var nid = "lounge_locker_%d" % i
		if i == 5:
			_cab(23.1 + i * 0.78, -8.5, Vector3(0, 0, 1), "container", "locker6", "red_fuse", "Open locker 6", "metal", 0.7, 2.0)
		elif i < 3:
			_cab(23.1 + i * 0.78, -8.5, Vector3(0, 0, 1), "hide", nid, "", "", "metal", 0.7, 2.0)
		else:
			_b("metal", 23.1 + i * 0.78, -8.5, 0.7, 0.7, 2.0)
	_b("steel", 31.2, -1.0, 0.8, 0.8, 1.8)
	_b("metal", 31.2, -2.2, 0.8, 0.8, 1.9)
	_b("win_b", 31.2, -2.2, 0.02, 0.5, 1.0, 0.7, false)
	var wb = MeshInstance3D.new()
	var bm = BoxMesh.new()
	bm.size = Vector3(0.05, 0.8, 1.4)
	wb.mesh = bm
	wb.material_override = Tex.flat(Color(0.85, 0.85, 0.8), 0.5, 0.0, 0.15)
	var n = _inter("note", "n_lounge", Vector3(31.6, 1.6, -5.5), Vector3(0.3, 0.9, 1.5), "Read", wb, 4)
	_win("N", 30.0, 1.4, 1.0, 1.2)

func _p_dispensary(r):
	_b("wood", 36.0, -3.0, 5.0, 0.8, 1.05)
	for row in [0, 1]:
		var z = -8.5 + row * 0.0
		_b("wood", 33.5 + row * 4.0, -8.6, 3.2, 0.5, 2.3)
	for i in range(24):
		var x = 32.4 + (i % 12) * 0.6 + (0 if i < 12 else 0.0)
		var lvl = rng.randi() % 4
		_cyl("steel", 32.9 + (i % 7) * 1.0, -8.5, 0.05, 0.2, 0.35 + lvl * 0.5, false)
	_graffiti("NO ONE SIGNS\nFOR THE LAST DOSE", Vector3(39.69, 1.5, -2.0), -90.0, 0.005)

func _p_archive(r):
	for zz in [9.6, 11.4, 14.6, 16.4]:
		_shelf(15.8, zz, 4.0, true)
		_shelf(22.2, zz, 4.0, true)
	_desk(13.6, 17.8, 1.4, 0.8)
	_chair(13.6, 18.5, -1.0)
	_cab(25.2, 18.3, Vector3(-1, 0, 0), "hide", "ra_cab1", "", "", "metal", 0.7, 2.0)
	_cab(12.8, 8.1, Vector3(1, 0, 0), "hide", "ra_cab2", "", "", "metal", 0.7, 2.0)
	_cab(25.2, 8.0, Vector3(-1, 0, 0), "container", "ra_fuses", "blue_fuse", "Search fuse crate", "wood", 0.6, 0.6)
	_pickup("ledger", Vector3(13.9, 0.86, 17.8))
	_note("n_ledger2", Vector3(13.2, 0.86, 17.7))
	_note("n_ledger1", Vector3(15.8, 1.84, 9.6))
	_graffiti("HE NEVER LEFT", Vector3(25.69, 1.7, 12.5), -90.0)

func _p_kitchen(r):
	for p in [Vector2(29.5, 10.0), Vector2(29.5, 15.5), Vector2(36.5, 10.0), Vector2(36.5, 15.5)]:
		_b("steel", p.x, p.y, 2.4, 1.0, 0.9)
	for z in [8.5, 10.5, 12.5, 14.5, 16.5]:
		_b("steel", 39.1, z, 1.0, 1.7, 0.95)
	_hcyl("metal", 39.1, 2.4, 12.5, 0.45, 10.0, "z")
	for i in range(6):
		_hcyl("metal", 30.0 + i * 1.4, 2.7, 13.0, 0.01, 0.9, "y")
		_cyl("steel", 30.0 + i * 1.4, 13.0, 0.18, 0.18, 2.1, false)
	_cab(39.2, 18.2, Vector3(-1, 0, 0), "hide", "kt_fridge", "", "", "steel", 0.9, 2.0)
	_note("n_kitchen", Vector3(27.4, 0.97, 10.0))
	_pickup("bell", Vector3(30.4, 0.98, 10.0))
	_graffiti("SOUP IS ON THE LEFT", Vector3(27.0, 1.5, 7.31), 0.0)

func _p_ward(r):
	var z0 = r.z
	for i in range(3):
		_bed(52.2, z0 + 1.8 + i * 2.7, true, "fab_w")
		_b("wood", 53.2, z0 + 3.1 + i * 2.7 - 1.35 + 0.0, 0.4, 0.4, 0.6, 0.0, false)
	_b("fab_g", 51.0, z0 + 3.1, 0.03, 0.9, 1.7, 0.0, false)
	_cyl("steel", 47.0, z0 + 2.0, 0.03, 1.8, 0.0, false)
	_chair(47.5, z0 + 7.0, 1.0)
	_win("E", z0 + 4.5, 1.4, 1.0, 1.3)
	if r.id == "P2":
		_wall_note("n_ward", Vector3(53.65, 1.4, z0 + 7.5), -90.0)
	if r.id == "P3":
		_pickup("ribbon", Vector3(53.2, 0.68, 10.75))
		_root.add_child(_label("VANCE, D.", Vector3(53.69, 1.5, z0 + 1.8), -90.0, 0.004, Color(0.8, 0.78, 0.7)))
		_graffiti("HE WAS NEVER\nALONE", Vector3(47.0, 1.8, z0 + 8.69), 180.0)
	if r.id == "P1":
		_graffiti("STAND STILL", Vector3(49.0, 1.7, z0 + 0.31), 0.0)

func _p_chapel(r):
	var rows = [47.0, 49.2, 51.4, 53.6, 55.8]
	for x in rows:
		_pew(x, 25.2, 5.4)
		_pew(x, 34.8, 5.4)
	_b("conc", 60.6, 30.0, 1.6, 3.0, 1.0)
	_b("fab_r", 60.6, 30.0, 1.7, 3.1, 0.04, 1.0, false)
	for z in [28.9, 31.1]:
		_cyl("candle", 60.6, z, 0.04, 0.3, 1.04, false)
		_light(lights[r.id], Vector3(60.4, 1.6, z), Color(1, 0.7, 0.35), 0.7, 7.0, 3.0, false, false)
	_win("E", 25.0, 1.4, 1.0, 3.2, "g_red")
	_win("E", 30.0, 1.6, 1.0, 3.6, "g_amb")
	_win("E", 35.0, 1.4, 1.0, 3.2, "g_blu")
	_cab(50.0, 21.65, Vector3(0, 0, 1), "hide", "ch_conf1", "", "", "wood", 0.9, 2.2)
	_cab(56.5, 38.35, Vector3(0, 0, -1), "hide", "ch_conf2", "", "", "wood", 0.9, 2.2)
	_note("n_tape", Vector3(60.4, 1.05, 31.0))
	_note("n_altar", Vector3(60.4, 1.05, 29.0))
	_inter("altar", "altar", Vector3(60.4, 1.15, 30.0), Vector3(0.9, 0.4, 1.0), "Put things on the altar", null, 4)
	_graffiti("THE BELL IS FOR HIM", Vector3(44.31, 1.9, 24.0), 90.0, 0.006)

func _p_atrium(r):
	for p in [Vector2(18, 25), Vector2(34, 25), Vector2(18, 33), Vector2(34, 33)]:
		_cyl("conc", p.x, p.y, 0.5, 6.0)
	_cyl("conc", 22.0, 35.0, 1.6, 0.6)
	_cyl("water", 22.0, 35.0, 1.3, 0.05, 0.6, false)
	for p in [Vector2(30, 36.5), Vector2(16, 28)]:
		_b("wood", p.x, p.y, 2.0, 0.55, 0.45)
	_b("win_b", 26.0, 29.0, 5.0, 5.0, 0.04, 5.95, false)
	_hcyl("metal", 26.0, 4.6, 29.0, 0.02, 2.2, "y")
	_cyl("dead", 37.5, 21.5, 0.3, 1.0)
	_cyl("dead", 14.5, 37.5, 0.3, 1.0)
	_b("conc_d", 28.0, 22.0, 2.5, 1.0, 0.5, 0.0, true)
	_win("S", 20.0, 3.0, 1.2, 3.5)
	_win("S", 32.0, 3.0, 1.2, 3.5)
	_root.add_child(_label("ATRIUM", Vector3(26.0, 4.6, 19.31), 0.0, 0.012, Color(0.7, 0.7, 0.62), 80))
	_graffiti("COUNT THE BEDS", Vector3(26.0, 2.0, 38.69), 180.0, 0.01)

func _p_dorm(r):
	for z in [12.2, 14.6]:
		_bed(1.4, z, true, "fab_d")
		_b("metal", 1.4, z, 1.0, 2.0, 0.05, 1.5, false)
		_bed(10.6, z + 0.0, true, "fab_d")
	_b("metal", 5.5, 22.5, 2.4, 0.5, 0.8)
	_cab(0.9, 22.9, Vector3(1, 0, 0), "hide", "dm_lock1", "", "", "metal", 0.7, 2.0)
	_cab(11.1, 12.0, Vector3(-1, 0, 0), "hide", "dm_lock2", "", "", "metal", 0.7, 2.0)
	_pickup("shoe", Vector3(5.5, 0.88, 22.5))
	_graffiti("SHE MAKES THE BEDS", Vector3(5.0, 1.8, 23.69), 180.0)

func _p_laundry(r):
	for i in range(4):
		var z = 27.0 + i * 2.2
		_b("steel", 1.7, z, 0.9, 0.9, 1.0)
		_hcyl("black", 2.16, 0.55, z, 0.26, 0.04, "x")
	_b("metal", 9.0, 35.0, 2.2, 0.9, 0.9)
	_b("wood", 9.5, 28.0, 1.4, 1.0, 0.45)
	_b("fab_w", 6.0, 37.8, 4.0, 0.03, 1.6, 0.9, false)
	_b("fab_w", 10.4, 33.0, 0.03, 3.0, 1.6, 0.9, false)
	_cab(11.0, 38.0, Vector3(-1, 0, 0), "hide", "ld_bin", "", "", "metal", 0.8, 1.2)
	_note("n_laundry", Vector3(9.5, 0.7, 28.0))
	_win("S", 5.0, 1.4, 1.2, 1.1)
	_graffiti("THE SHEETS ARE WARM", Vector3(5.0, 1.8, 24.31), 0.0)

func _p_stair(r):
	_root.add_child(_label("SERVICE STAIR\nSTAFF ONLY", Vector3(-0.31, 2.1, 20.5), -90.0, 0.005, Color(0.8, 0.7, 0.4), 72))
	_root.add_child(_label("SUB-LEVEL", Vector3(-11.69, -2.3, 12.5), 90.0, 0.008, Color(0.7, 0.2, 0.1), 72))
	_light(lights[r.id], Vector3(-9.0, -1.2, 17.0), Color(1, 0.7, 0.4), 1.0, 9.0, 0.5, false, false)
	_light(lights[r.id], Vector3(-4.0, 1.8, 14.0), Color(1, 0.75, 0.5), 0.8, 8.0, 0.3, false, false)

func _p_sub(r):
	for p in [Vector2(-18.8, 11.4), Vector2(-18.8, 12.6), Vector2(-14.0, 22.6)]:
		_cyl("rust", p.x, p.y, 0.35, 0.9)
	_b("wood", -19.0, 22.3, 1.2, 1.2, 1.2)
	_b("wood", -17.6, 22.6, 0.9, 0.9, 0.9)
	_pipe_run(r, true, [1.0, 13.0], 2.6)
	_root.add_child(_label("MAINTENANCE ONLY", Vector3(-19.69, -2.3, 12.5), 90.0, 0.005, Color(0.8, 0.7, 0.4), 72))
	_graffiti("TURN BACK", Vector3(-15.0, -2.8, 23.69), 180.0)

func _p_tunnel(r):
	_pipe_run(r, true, [0.6, 3.4], 2.7)
	_pipe_run(r, true, [0.9], 2.2)
	var x = -49.0
	while x < -22.0:
		if _free(x, 15.7, 2.0) and _free(x, 18.3, 2.0):
			if int(x) % 2 == 0: _cyl("rust", x, 15.75 if int(x) % 3 == 0 else 18.25, 0.3, 0.85)
			else: _b("wood", x, 18.3, 0.9, 0.7, 0.7)
		x += 4.1
	_graffiti("IT WALKS SLOWLY\nSO YOU WILL RUN", Vector3(-30.0, -2.8, 18.69), 180.0, 0.005)

func _p_boiler(r):
	_hcyl("rust", -33.0, 1.3, 4.5, 1.1, 6.0, "x")
	_b("rust", -33.0, 4.5, 6.0, 2.2, 0.5, 0.0, true)
	_cyl("rust", -29.0, 12.8, 0.6, 3.0)
	_pipe_run(r, true, [1.0, 5.0, 9.0], 2.9)
	for z in [3.5, 7.5, 11.5]:
		_hcyl("rust", -26.7, 1.4, z, 0.01, 0.05, "x")
	var names = [["DRAIN", 3.5], ["FEED", 7.5], ["PRESSURE", 11.5]]
	for v in names:
		var mi = MeshInstance3D.new()
		var cm = CylinderMesh.new()
		cm.top_radius = 0.22
		cm.bottom_radius = 0.22
		cm.height = 0.05
		mi.mesh = cm
		mi.rotation_degrees.z = 90.0
		mi.material_override = M["rust"]
		var vn = _inter("valve", "valve_" + v[0].to_lower(), Vector3(-26.55, -3.0, v[1]), Vector3(0.5, 0.6, 0.6), "Turn valve (" + v[0] + ")", mi, 4)
		vn.gdata = {"name": v[0]}
		_root.add_child(_label(v[0], Vector3(-26.32, -2.3, v[1]), -90.0, 0.004, Color(0.9, 0.9, 0.85), 48))
	_wall_note("n_valve", Vector3(-39.65, -3.0, 10.0), 90.0)

func _p_generator(r):
	_b("metal", -46.0, 5.0, 4.0, 1.6, 1.5)
	_cyl("metal", -44.5, 3.4, 0.25, 3.0)
	_b("black", -46.0, 5.0, 3.6, 0.04, 0.5, 0.6, false)
	_cab(-40.8, 2.3, Vector3(-1, 0, 0), "hide", "gn_cab", "", "", "metal", 0.8, 2.0)
	_pipe_run(r, false, [1.0, 11.0], 2.7)
	var mi = MeshInstance3D.new()
	var bm = BoxMesh.new()
	bm.size = Vector3(0.12, 1.1, 0.8)
	mi.mesh = bm
	mi.material_override = M["steel"]
	_inter("fuse_panel", "fuse_panel", Vector3(-51.6, -2.9, 8.0), Vector3(0.4, 1.2, 0.9), "Use fuse panel", mi, 4)
	_wall_note("n_gen", Vector3(-51.65, -2.3, 10.5), 90.0)
	_graffiti("DENNIS WAS HERE", Vector3(-45.0, -2.8, 14.69), 180.0)

func _p_cold(r):
	for x in [-37.5, -28.5]:
		for z in [23.0, 29.0]:
			_b("wood", x, z, 1.0, 5.0, 2.0)
			_b("steel", x, z, 0.9, 4.8, 0.3, 0.9, false)
	_cab(-39.2, 32.2, Vector3(1, 0, 0), "hide", "cs_crate", "", "", "wood", 0.9, 1.5)
	_note("n_cold", Vector3(-37.5, -2.4, 23.0))
	_pipe_run(r, true, [1.2], 2.6)
	_graffiti("2019. 2021. 2024.", Vector3(-33.0, -2.5, 32.69), 180.0, 0.006)

func _p_flooded(r):
	var wm = _sb("water")
	_add_box(wm, Vector3(-46.0, -4.4 + 0.12, 26.0), Vector3(11.4, 0.02, 13.4))
	_b("wood", -49.0, 22.0, 1.4, 1.0, 0.5)
	_b("fab_d", -44.0, 30.0, 1.0, 2.0, 0.2, 0.1, false)
	_pipe_run(r, false, [1.0, 11.0], 2.7)
	_wall_note("n_fc", Vector3(-51.65, -2.9, 26.0), 90.0)
	_graffiti("IT DOESN'T LEAVE", Vector3(-46.0, -2.4, 32.69), 180.0, 0.006)

func _p_gallery(r):
	var names = ["A. HOLLOWAY", "M. REYES", "T. OKAFOR", "J. LINDQVIST", "P. DESAI", "S. MARCHETTI", "R. ABARA", "E. KOWALSKI", "L. NAKAMURA", "C. BRANDT", "F. ISLAM", "H. VOSS"]
	var k = 0
	for i in range(10):
		var x = -74.0 + i * 2.2
		_bed(x, 11.5, false, "fab_w")
		if i < 9 or true:
			_bed(x, 24.5, false, "fab_w")
		_root.add_child(_label(names[k % names.size()], Vector3(x, 0.9 - 4.4 + 0.0, 13.0), 0.0, 0.0022, Color(0.75, 0.72, 0.6), 48))
		k += 1
	for p in [Vector2(-70, 18), Vector2(-62, 18), Vector2(-56, 18)]:
		_cyl("conc", p.x, p.y, 0.4, 6.0, 0.0, false)
	_bed(-74.2, 16.0, false, "fab_d", false)
	_bed(-74.2, 20.0, false, "fab_w", false)
	_root.add_child(_label("VANCE, DANIEL\nNEVER DISCHARGED", Vector3(-74.2, -2.9, 17.4), 0.0, 0.0028, Color(0.75, 0.72, 0.6), 48))
	_light(lights[r.id], Vector3(-73.0, -2.5, 18.0), Color(1, 0.8, 0.5), 1.2, 7.0, 0.0, false, false)
	var mi = MeshInstance3D.new()
	var bm = BoxMesh.new()
	bm.size = Vector3(0.4, 0.02, 0.3)
	mi.mesh = bm
	mi.material_override = Tex.flat(Color(0.9, 0.88, 0.75), 0.9, 0.0, 0.4)
	_inter("final_card", "final_card", Vector3(-74.2, -3.5, 20.5), Vector3(0.9, 0.5, 0.9), "Read the card", mi, 4)
	_graffiti("ONE MORE BED IS MADE", Vector3(-75.69, -1.5, 18.0), 90.0, 0.012)
