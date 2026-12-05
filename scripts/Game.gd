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
	"admissions_key": ["Admissions Key", "A brass key on a paper tag: ADMISSIONS. The tag is stained with something old."],
	"records_key": ["Records Key", "Small steel key. Someone scratched 'R' into the bow."],
	"red_fuse": ["Red Fuse", "A heavy ceramic fuse with a red band. Still warm, somehow."],
	"blue_fuse": ["Blue Fuse", "A heavy ceramic fuse with a blue band."],
	"ledger": ["Admissions Ledger, Vol. 9", "The book you came for. The last pages are in a different hand."],
	"laundry_key": ["Laundry Key", "Tagged in neat nun's handwriting: LAUNDRY."],
	"sublevel_key": ["Sub-level Key", "Long, cold, and heavier than it should be."],
}

const NOTES = {
	"n_order": ["Work Order - N. Vance", "Retrieve Admissions Ledger, Vol. 9, from Records. Also any file bearing the name Daniel Vance.\n\nDemolition begins Monday 07:00. Do not remain on site after dark.\n\n- H. Marlowe, Estate Office"],
	"n_night": ["Night Log - Reception", "03:10 - Chime at the front door again. Nobody there.\n03:40 - Chime again. Still nobody.\n\nLeft the Admissions key on the desk for my relief. Matron says lock the corridor door behind you. I did. It was open when I came back."],
	"n_matron": ["Memo from Matron Hale", "To all staff:\n\nYou will see the Attendant. It is not on the payroll and it will not be dismissed.\n\nIt listens before it looks. Walk softly. Do not run unless you must. In all my years it has never once opened a locker.\n\nPlease stop asking why."],
	"n_ao": ["Sticky note", "Records key taped under the middle drawer.\n\nRed fuse is in Lounge locker 6. I put it there so Dennis would stop playing with the generator."],
	"n_lounge": ["Whiteboard", "BLUE fuse went to Records with the ledgers.\nFuse panel: generator room, SUB-LEVEL.\n\nBoiler first. Then fuses. THEN the lever.\nAsk Dennis. (Don't ask Dennis.)"],
	"n_ledger1": ["Ledger Vol. 9 - loose page", "14 MAR 1998 - VANCE, DANIEL - 17 yrs - Ward 3\nAttended by: ________\n\nThe Attendant column has been blank since 1996. No one remembers who stopped writing the name."],
	"n_ledger2": ["Ledger Vol. 9 - loose page", "The Sealed Ward is not sealed against patients leaving. It is sealed against visitors arriving.\n\nVisitors are always the ones who stay."],
	"n_kitchen": ["Cook's note", "Sister Agnes took the Laundry key to the chapel after the bell. I am not going to ask her to fetch it.\n\nSoup on the left. Do not use the pantry after eleven."],
	"n_tape": ["Tape 4 - Dr. Ames", "It stands where the sick are. It isn't cruel. It is attentive.\n\nI think it is waiting for a last patient, to complete the round. I asked what it wanted. It looked at the door of the ward as if to say: there is one more bed made."],
	"n_laundry": ["Laundry log", "Sheets come back pressed and folded to the sealed ward every night. Nobody does the laundry.\n\nSub-level key hangs on the hook behind washer 3."],
	"n_valve": ["Chalk on the boiler wall", "FEED.\nthen PRESSURE.\nthen DRAIN.\n\nNever drain first."],
	"n_gen": ["Panel label", "RESTORE:\n1) Boiler feed\n2) Red fuse\n3) Blue fuse\n4) Lever"],
	"n_cold": ["Ledger Vol. 9 - final page", "After 2003 the entries continue in a different hand.\n2019. 2021. 2024.\n\nThe last is dated for a night not yet arrived:\n\n'N. VANCE - expected.'"],
	"n_fc": ["Scratched into the wall", "IT DOESN'T HURT YOU.\nIT JUST DOESN'T LEAVE."],
	"n_ward": ["Patient chart", "Patient reports someone standing at the foot of the bed every night. Patient reports the sheets are always changed by morning.\n\nPatient reports feeling 'looked after'.\n\nPatient does not wish to be discharged."],
}

var settings = {
	"master": 0.9, "ambience": 0.8, "sfx": 0.9, "music": 0.7,
	"sensitivity": 0.5, "invert": false, "shake": true, "brightness": 1.0,
	"quality": 1, "subtitles": true, "sub_size": 1, "ctl_opacity": 0.6, "ctl_size": 1.0, "lefty": false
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

func apply_settings():
	var cf = ConfigFile.new()
	for k in settings.keys():
		cf.set_value("s", k, settings[k])
	cf.save(SET_PATH)
	Sfx.apply_volumes()
	settings_changed.emit()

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
