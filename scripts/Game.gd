extends Node

signal objective_changed(text)
signal notify(text)
signal subtitle(text, seconds)
signal items_changed
signal show_note(id)
signal interacted(obj)
signal hide_toggle(obj)
signal settings_changed

const SAVE_PATH = "user://attendant_save.json"
const SET_PATH = "user://attendant_settings.cfg"

const ITEMS = {
	"admissions_key": ["Admissions Key", "Brass key on a paper tag that says ADMISSIONS. The tag is stained brown."],
	"records_key": ["Records Key", "Small steel key. Somebody scratched an R into it."],
	"red_fuse": ["Red Fuse", "Heavy ceramic fuse with a red band. Weirdly warm."],
	"blue_fuse": ["Blue Fuse", "Heavy ceramic fuse with a blue band."],
	"ledger": ["Admissions Ledger, Vol. 9", "The book you came for. The last pages are in different handwriting."],
	"laundry_key": ["Laundry Key", "Tag says LAUNDRY in neat handwriting."],
	"shoe": ["Child's Shoe", "A small brown shoe. It is still damp."],
	"bell": ["Brass Bell", "A little hand bell. It rings by itself when you pick it up."],
	"ribbon": ["Black Ribbon", "A hair ribbon tied in a neat bow. Someone tied it recently."],
	"sublevel_key": ["Basement Key", "Long, cold, and heavier than it looks."],
}

const NOTES = {
	"n_order": ["Work Order - N. Vance", "Nora,\n\nGet the Admissions Ledger, Vol. 9, from the Records room. Grab anything with Daniel Vance's name on it too.\n\nThe crew starts tearing this place down Monday at 7 AM. Do not be on site after dark.\n\n- H. Marlowe, Estate Office"],
	"n_night": ["Night Log - Reception", "3:10 - Front door chime. Nobody there.\n3:40 - Chime again. Nobody.\n\nLeft the Admissions key on the desk for the next shift. Matron says lock the corridor door behind me. I did. It was open when I got back."],
	"n_matron": ["Memo from Matron Hale", "All staff,\n\nYou will see the Attendant. Don't bother reporting it. You can't fire it.\n\nIt hears you before it sees you. Walk slow. Only run if you have to. If it's close, get in a locker. It has never opened one.\n\nStop asking why."],
	"n_ao": ["Sticky note", "Records key is taped under the middle drawer.\n\nRed fuse is in Staff Lounge, locker 6. Put it there so Dennis would quit messing with the generator."],
	"n_lounge": ["Whiteboard", "Blue fuse is in Records, in the crate with the old files.\nFuse panel is in the generator room, down in the basement.\n\nTurn on all three boiler valves first. Then the fuses.\nAsk Dennis. (Don't ask Dennis.)"],
	"n_ledger1": ["Ledger Vol. 9 - loose page", "14 MAR 1998 - VANCE, DANIEL - age 17 - Ward 3\nAttended by: ________\n\nThe 'Attended by' column has been empty since 1996. Nobody remembers who stopped filling it in."],
	"n_ledger2": ["Ledger Vol. 9 - loose page", "The Sealed Ward was never about keeping patients in. It was shut so visitors couldn't get in.\n\nThe visitors are the ones who end up staying."],
	"n_kitchen": ["Cook's note", "Sister Agnes left the little bell on the table. The children used to ring it at night.\n\nNobody rings it now. It rings anyway.\n\nSoup's on the left."],
	"n_altar": ["Card on the altar", "THREE THINGS WERE TAKEN FROM THE CHILDREN.\nA SHOE. A BELL. A RIBBON.\n\nPUT THEM BACK.\nTHEN THE HOUSE WILL GIVE UP WHAT IT KEPT."],
	"n_tape": ["Tape 4 - Dr. Ames", "It stands where the sick are. It doesn't hurt anyone. It just watches.\n\nI think it's waiting for one more patient. I asked what it wanted and it looked at the ward door like there was one more bed made up."],
	"n_laundry": ["Laundry log", "Clean sheets show up folded at the sealed ward every night. Nobody here does the laundry.\n\nThe sheets are always warm."],
	"n_valve": ["Chalk on the boiler wall", "THREE VALVES.\nTURN THEM ALL.\nTHEN THE POWER."],
	"n_gen": ["Panel label", "TO RESTORE POWER:\n1) Turn all three boiler valves\n2) Red fuse\n3) Blue fuse"],
	"n_cold": ["Ledger Vol. 9 - final page", "After 2003 the entries keep going, in different handwriting.\n2019. 2021. 2024.\n\nThe last one is dated for a night that hasn't happened yet:\n\n'N. VANCE - expected.'"],
	"n_fc": ["Scratched into the wall", "IT DOESN'T HURT YOU.\nIT JUST DOESN'T LEAVE."],
	"n_ward": ["Patient chart", "Patient says someone stands at the foot of the bed every night. Patient says the sheets are always changed by morning.\n\nPatient says they feel 'looked after'.\n\nPatient does not want to be discharged."],
}

const DEFAULT_KEYS = {
	"forward": KEY_W, "back": KEY_S, "left": KEY_A, "right": KEY_D,
	"run": KEY_SHIFT, "crouch": KEY_CTRL, "interact": KEY_E, "light": KEY_F,
	"items": KEY_TAB, "pause": KEY_ESCAPE,
}
const KEY_LABELS = {
	"forward": "Move forward", "back": "Move back", "left": "Move left", "right": "Move right",
	"run": "Run", "crouch": "Crouch", "interact": "Use / interact", "light": "Flashlight",
	"items": "Items and notes", "pause": "Pause",
}
# Touch buttons: centre as a fraction of the screen, base radius in px
const TOUCH_DEF = {
	"interact": ["USE", 170], "crouch": ["DUCK", 130],
	"light": ["LIGHT", 120], "inv": ["BAG", 100], "pause": ["II", 84],
}
const JOY_DEF = ["MOVE", 210]
const DEFAULT_TOUCH = {
	"interact": [0.87, 0.76], "crouch": [0.93, 0.50],
	"light": [0.76, 0.66], "inv": [0.84, 0.10], "pause": [0.95, 0.10],
	"joy": [0.14, 0.72],
}

var settings = {
	"master": 0.9, "ambience": 0.8, "sfx": 0.9, "music": 0.7,
	"sensitivity": 0.5, "invert": false, "shake": true, "brightness": 1.0,
	"quality": 1, "subtitles": true, "sub_size": 1, "ctl_opacity": 0.7, "ctl_size": 1.0, "lefty": false,
	"ver": 0, "keymap": {}, "ctl_pos": {}
}
var inventory = []
var flags = {}
var objective = ""
var checkpoint = "start"
var reads = []
var playtime = 0.0

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_settings()

func load_settings():
	var cf = ConfigFile.new()
	if cf.load(SET_PATH) == OK:
		for k in settings.keys():
			settings[k] = cf.get_value("s", k, settings[k])
	if int(settings.get("ver", 0)) < 3:
		# new control layout and new graphics levels: start fresh
		settings["quality"] = 1
		settings["ctl_pos"] = {}
		settings["ver"] = 3
	if typeof(settings.keymap) != TYPE_DICTIONARY: settings.keymap = {}
	if typeof(settings.ctl_pos) != TYPE_DICTIONARY: settings.ctl_pos = {}

func apply_settings():
	var cf = ConfigFile.new()
	for k in settings.keys():
		cf.set_value("s", k, settings[k])
	cf.save(SET_PATH)
	Sfx.apply_volumes()
	settings_changed.emit()

func key(action):
	var k = settings.keymap.get(action, DEFAULT_KEYS[action])
	return int(k)

func key_name(action):
	return OS.get_keycode_string(key(action))

func set_key(action, code):
	# swap if another action already uses this key
	for a in DEFAULT_KEYS.keys():
		if a != action and key(a) == code:
			settings.keymap[a] = key(action)
	settings.keymap[action] = code
	apply_settings()

func touch_list():
	var d = TOUCH_DEF.duplicate()
	d["joy"] = JOY_DEF
	return d

func touch_pos(name):
	var p = settings.ctl_pos.get(name, DEFAULT_TOUCH[name])
	var fx = float(p[0])
	if settings.lefty: fx = 1.0 - fx
	return Vector2(fx, float(p[1]))

func set_touch_pos(name, fx, fy):
	if settings.lefty: fx = 1.0 - fx
	settings.ctl_pos[name] = [fx, fy]

func reset_controls():
	settings.keymap = {}
	settings.ctl_pos = {}
	settings.ctl_size = 1.0
	settings.ctl_opacity = 0.7
	apply_settings()

func new_game():
	inventory = []
	flags = {}
	reads = []
	objective = ""
	checkpoint = "start"
	playtime = 0.0

func has_item(id): return inventory.has(id)
func add_item(id):
	if not inventory.has(id):
		inventory.append(id)
		items_changed.emit()
func remove_item(id):
	inventory.erase(id)
	items_changed.emit()
func flag(id): return flags.get(id, false)
func set_flag(id, v = true): flags[id] = v
func set_objective(t):
	objective = t
	objective_changed.emit(t)
func read_note(id):
	if not reads.has(id): reads.append(id)
	show_note.emit(id)

func has_save(): return FileAccess.file_exists(SAVE_PATH)
func save_game(cp):
	checkpoint = cp
	var d = {"inv": inventory, "flags": flags, "obj": objective, "cp": cp, "reads": reads, "time": playtime}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))
		f.close()
func load_game():
	if not has_save(): return false
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	var d = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(d) != TYPE_DICTIONARY: return false
	inventory = Array(d.get("inv", []))
	flags = d.get("flags", {})
	objective = d.get("obj", "")
	checkpoint = d.get("cp", "start")
	reads = Array(d.get("reads", []))
	playtime = d.get("time", 0.0)
	return true
func delete_save():
	if has_save(): DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
