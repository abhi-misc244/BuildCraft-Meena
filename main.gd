extends Node2D
## BuildCraft Meena - an isometric house decorating game for kids.
##
## Everything is drawn in code (no image files), so it scales to any phone
## or tablet screen.
##
## How to play:
##   * Pick a house: Mansion, Individual House, Apartment or Unit.
##   * Start Outside: put trees, plants, hedges, a pool and paths around the
##     house, and change the house and roof colour.
##   * Go into the rooms with the arrows, the room name, or the minimap map.
##   * Pick a tab at the bottom, pick a thing, then tap the floor to put it there.
##     Small things (laptop, phone, computer, plant) can go on tables.
##   * Tap a thing again with the same tool, or use Turn, to spin it around.
##     Eraser takes it away. Everything is saved by itself.

const SAVE_PATH := "user://buildcraft_save_v2.dat"
const ZS := 1.2        # how tall one unit looks, compared with half a tile width
const WALL_H := 2.4    # wall height in units
const POOL := 99       # ground value that means pool water
const STONE := 98      # ground value that means a stone path

# ---------------------------------------------------------------- houses & rooms

const HOUSES := [
	{"id": "mansion", "name": "Mansion", "size": 9, "yard": 13, "fp": [3, 3, 6, 4], "ext": [0, 0],
		"rooms": ["Outside", "Living Room", "Dining Room", "Kitchen", "Pantry", "Garage",
		"Game Room", "Gymnastics Room", "Bed Room", "Guest Room", "Religion Room", "Work Room",
		"Front Yard", "Backyard", "Swimming Pool", "Alfresco", "Garden"]},
	{"id": "house", "name": "Individual House", "size": 8, "yard": 11, "fp": [3, 2, 4, 3], "ext": [0, 0],
		"rooms": ["Outside", "Living Room", "Kitchen", "Dining Room", "Bed Room", "Religion Room",
		"Garage", "Front Yard", "Backyard", "Garden"]},
	{"id": "apartment", "name": "Apartment", "size": 7, "yard": 9, "fp": [3, 2, 3, 3], "ext": [3, 1],
		"rooms": ["Outside", "Living Room", "Dining Room", "Kitchen", "Bed Room", "Guest Room", "Work Room"]},
	{"id": "unit", "name": "Unit", "size": 6, "yard": 8, "fp": [3, 2, 3, 2], "ext": [5, 3],
		"rooms": ["Outside", "Living Room", "Kitchen", "Bed Room"]},
]

# out = outdoor (no walls). wall / curtain = colour number.
const ROOMS := {
	"Outside": {"out": true, "outside": true, "floor": "grass"},
	"Living Room": {"out": false, "floor": "wood", "wall": 0, "curtain": 0},
	"Dining Room": {"out": false, "floor": "marble", "wall": 3, "curtain": 3},
	"Kitchen": {"out": false, "floor": "chess", "wall": 0, "curtain": 2},
	"Bed Room": {"out": false, "floor": "oak", "wall": 5, "curtain": 0},
	"Guest Room": {"out": false, "floor": "wood", "wall": 2, "curtain": 0},
	"Game Room": {"out": false, "floor": "oak", "wall": 6, "curtain": 4},
	"Gymnastics Room": {"out": false, "floor": "wood", "wall": 0, "curtain": 2},
	"Religion Room": {"out": false, "floor": "marble", "wall": 1, "curtain": 4},
	"Work Room": {"out": false, "floor": "oak", "wall": 0, "curtain": 5},
	"Pantry": {"out": false, "floor": "chess", "wall": 0, "curtain": 0},
	"Garage": {"out": false, "floor": "paving", "wall": 0, "curtain": 0},
	"Front Yard": {"out": true, "floor": "grass"},
	"Backyard": {"out": true, "floor": "grass"},
	"Garden": {"out": true, "floor": "grass"},
	"Swimming Pool": {"out": true, "floor": "paving", "pool": true},
	"Alfresco": {"out": true, "floor": "wood"},
}

# Mini map floor plans: room -> [x, y, w, h]. Top of the plan is the back of the house.
## Every indoor room touches the veranda, so each one gets a door onto it.
const PLANS := {
	"mansion": {
		"Backyard": [0, 0, 2.5, 1.6], "Swimming Pool": [2.5, 0, 2.2, 1.6], "Alfresco": [4.7, 0, 1.3, 1.6],
		"Garden": [6.0, 0, 1.5, 5.3],
		"Living Room": [0, 1.6, 1.6, 1.6], "Dining Room": [1.6, 1.6, 1.1, 1.6], "Kitchen": [2.7, 1.6, 1.1, 1.6],
		"Pantry": [3.8, 1.6, 0.8, 1.6], "Work Room": [4.6, 1.6, 1.4, 1.6],
		"Bed Room": [0, 3.7, 1.2, 1.6], "Guest Room": [1.2, 3.7, 0.85, 1.6], "Religion Room": [2.05, 3.7, 0.7, 1.6],
		"Game Room": [3.25, 3.7, 0.85, 1.6], "Gymnastics Room": [4.1, 3.7, 1.0, 1.6], "Garage": [5.1, 3.7, 0.9, 1.6],
		"Front Yard": [0, 5.3, 7.5, 1.4]},
	"house": {
		"Backyard": [0, 0, 2.6, 1.5], "Garden": [2.6, 0, 1.4, 1.5],
		"Living Room": [0, 1.5, 1.6, 1.5], "Kitchen": [1.6, 1.5, 1.2, 1.5], "Dining Room": [2.8, 1.5, 1.2, 1.5],
		"Bed Room": [0, 3.5, 1.75, 1.4], "Religion Room": [2.25, 3.5, 0.75, 1.4], "Garage": [3.0, 3.5, 1.0, 1.4],
		"Front Yard": [0, 4.9, 4, 1.3]},
	"apartment": {
		"Living Room": [0, 0, 1.6, 1.4], "Dining Room": [1.6, 0, 1.2, 1.4], "Kitchen": [2.8, 0, 1.2, 1.4],
		"Bed Room": [0, 1.9, 1.6, 1.4], "Guest Room": [1.6, 1.9, 1.2, 1.4], "Work Room": [2.8, 1.9, 1.2, 1.4]},
	"unit": {
		"Living Room": [0, 0, 1.7, 1.3], "Kitchen": [1.7, 0, 1.3, 1.3], "Bed Room": [0, 1.8, 3, 1.2]},
}

## The veranda that joins the rooms: a long hall, plus a short one out to the front where there is a yard.
const VERANDA := {
	"mansion": [[0, 3.2, 6, 0.5], [2.75, 3.7, 0.5, 1.6]],
	"house": [[0, 3.0, 4, 0.5], [1.75, 3.5, 0.5, 1.4]],
	"apartment": [[0, 1.4, 4, 0.5]],
	"unit": [[0, 1.3, 3, 0.5]],
}
const C_VERANDA := Color(0.82, 0.71, 0.56)

# ---------------------------------------------------------------- colours

const COLOR_NAMES := ["White", "Pink", "Blue", "Brown", "Red", "Green", "Purple"]
const WALL_COLORS := [
	Color(0.94, 0.93, 0.9), Color(0.91, 0.79, 0.77), Color(0.73, 0.8, 0.86),
	Color(0.68, 0.57, 0.47), Color(0.74, 0.45, 0.38), Color(0.68, 0.75, 0.63),
	Color(0.72, 0.67, 0.77)]
const CLOTH_COLORS := [
	Color(0.92, 0.91, 0.88), Color(0.86, 0.6, 0.62), Color(0.36, 0.46, 0.6),
	Color(0.56, 0.41, 0.3), Color(0.63, 0.24, 0.21), Color(0.39, 0.51, 0.36),
	Color(0.49, 0.39, 0.56)]
const ROOF_NAMES := ["Charcoal", "White", "Red", "Brown", "Blue", "Green"]
const ROOF_COLORS := [
	Color(0.25, 0.26, 0.28), Color(0.9, 0.9, 0.88), Color(0.6, 0.27, 0.22),
	Color(0.45, 0.33, 0.25), Color(0.32, 0.4, 0.5), Color(0.33, 0.43, 0.33)]
const FLOORS := ["wood", "oak", "marble", "chess", "paving", "grass"]
const FLOOR_NAMES := {"chess": "Chess", "marble": "Marble", "wood": "Wood",
	"oak": "Dark Oak", "grass": "Grass", "paving": "Paving"}

const C_WOOD_L := Color(0.78, 0.63, 0.46)
const C_WOOD_M := Color(0.6, 0.43, 0.29)
const C_WOOD_D := Color(0.33, 0.23, 0.16)
const C_WHITE := Color(0.93, 0.93, 0.91)
const C_METAL := Color(0.56, 0.58, 0.61)
const C_STEEL := Color(0.78, 0.8, 0.82)
const C_BLACK := Color(0.14, 0.14, 0.16)
const C_GLASS := Color(0.42, 0.55, 0.62)
const C_GLASS_HI := Color(0.62, 0.74, 0.8)
const C_SCREEN := Color(0.16, 0.2, 0.27)
const C_LEAF := Color(0.32, 0.49, 0.25)
const C_LEAF2 := Color(0.42, 0.6, 0.3)
const C_POT := Color(0.72, 0.43, 0.3)
const C_FABRIC := Color(0.62, 0.62, 0.6)
const C_LEATHER := Color(0.55, 0.36, 0.24)
const C_CONCRETE := Color(0.8, 0.79, 0.76)
const C_ACCENT := Color(0.93, 0.56, 0.22)
const C_INK := Color(0.2, 0.22, 0.26)

# ---------------------------------------------------------------- tabs

const TABS_IN := ["Furniture", "Gym", "Gadgets", "Decor", "Walls", "Windows", "Floor", "Carpet", "Curtains"]
const TABS_OUT := ["Furniture", "Gym", "Gadgets", "Decor", "Floor", "Carpet"]
const TABS_OUTSIDE := ["Garden", "Outdoor", "Ground", "Paths", "House", "Roof"]
const TAB_ITEMS := {
	"Furniture": ["couch", "chair", "table", "tv", "bed", "dining_table", "dining_chair",
		"cupboard", "temple", "fridge", "washer", "dryer", "comp_table", "car"],
	"Gym": ["beam", "bars", "trampoline", "vault"],
	"Gadgets": ["music", "computer", "laptop", "phone"],
	"Decor": ["plant", "tree", "hedge", "flower_bed", "bench", "lounger", "lamp", "frame", "pool"],
	"Garden": ["tree", "hedge", "plant", "flower_bed", "lamp", "pool"],
	"Outdoor": ["lounger", "bench", "table", "chair", "dining_table", "dining_chair",
		"trampoline", "bars", "car", "music"],
}

var ITEMS := {}        # id -> {"name", "parts", "fw", "fd", "small", "surface", "zmax"}

# ---------------------------------------------------------------- state

var save := {}         # house id -> {room name -> room state}
var screen := "home"   # "home" or "room"
var house_i := 0
var room_i := 0
var tab := "Garden"
var tool := {"k": "item", "v": "tree"}
var page := 0
var rooms_menu := false
var dirty := false
var save_timer := 0.0

var time := 0.0
var particles: Array = []
var pop := {}          # anchor tile -> seconds left of "pop" animation
var painting := false
var last_paint := ""

# Layout (recomputed when the screen size changes)
var view := Vector2.ZERO
var top_h := 80.0
var pal_h := 200.0
var room_o := Vector2.ZERO
var room_t := 40.0
var btn_home := Rect2()
var btn_prev := Rect2()
var btn_next := Rect2()
var btn_title := Rect2()
var tab_rects: Array = []
var tool_rects: Array = []   # [{"r": Rect2, "tool": Dictionary}]
var btn_page_prev := Rect2()
var btn_page_next := Rect2()
var card_rects: Array = []
var menu_rects: Array = []

# Mini map
var minimap: Control
var map_c := Vector2.ZERO
var map_z := 20.0

# Projection used while drawing: screen = po + ((x - y) * pt, (x + y) * pt / 2 - z * pt * ZS)
var po := Vector2.ZERO
var pt := 40.0
# Where the part list being drawn sits: position, height offset, scale and scale centre
var _lx := 0.0
var _ly := 0.0
var _lz := 0.0
var _lk := 1.0
var _lc := Vector2.ZERO
var _alpha := 1.0

var font: Font
var players: Array = []
var player_i := 0
var snd_place: AudioStreamWAV
var snd_remove: AudioStreamWAV
var snd_click: AudioStreamWAV
var snd_turn: AudioStreamWAV
var snd_bump: AudioStreamWAV


func _ready() -> void:
	font = ThemeDB.fallback_font
	_define_items()
	_load_game()
	_make_sounds()
	minimap = Control.new()
	minimap.clip_contents = true
	minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	minimap.visible = false
	add_child(minimap)
	minimap.draw.connect(_draw_minimap)
	get_viewport().size_changed.connect(_update_layout)
	_update_layout()


# ================================================================ items

func _b(u: float, v: float, z: float, w: float, d: float, h: float, c: Color, dec: Array = [], extra: Dictionary = {}) -> Dictionary:
	var p := {"b": [u, v, z, w, d, h], "c": c, "d": dec}
	p.merge(extra)
	return p


func _pyr(u: float, v: float, z: float, w: float, d: float, h: float, c: Color) -> Dictionary:
	return {"pyr": [u, v, z, w, d, h], "c": c}


func _gab(u: float, v: float, z: float, w: float, d: float, h: float, axis: int, c: Color, wall: Color) -> Dictionary:
	return {"gab": [u, v, z, w, d, h], "axis": axis, "c": c, "wc": wall}


func _cyl(cu: float, cv: float, z: float, r: float, h: float, c: Color, top := Color(0, 0, 0, 0)) -> Dictionary:
	return {"cyl": [cu - r, cv - r, z, 2 * r, 2 * r, h], "c": c, "tc": top}


func _ball(cu: float, cv: float, cz: float, r: float, c: Color) -> Dictionary:
	return {"ball": [cu - r, cv - r, cz - r, 2 * r, 2 * r, 2 * r], "c": c}


func _box_of(p: Dictionary) -> Array:
	for k in ["b", "pyr", "gab", "cyl", "ball"]:
		if p.has(k):
			return p[k]
	return [0, 0, 0, 0, 0, 0]


func _item(id: String, iname: String, parts: Array, fw := 1, fd := 1, small := false, surface := 0.0) -> void:
	var zmax := 0.0
	for p in parts:
		var b := _box_of(p)
		zmax = maxf(zmax, float(b[2]) + float(b[5]))
	ITEMS[id] = {"name": iname, "parts": parts, "fw": fw, "fd": fd, "small": small, "surface": surface, "zmax": zmax}


func _legs4(parts: Array, u0: float, v0: float, u1: float, v1: float, s: float, h: float, c: Color) -> void:
	for p in [Vector2(u0, v0), Vector2(u1 - s, v0), Vector2(u0, v1 - s), Vector2(u1 - s, v1 - s)]:
		parts.append(_b(p.x, p.y, 0, s, s, h, c))


func _define_items() -> void:
	# Parts use local units: one tile = 1. Decals are [face, s0, t0, s1, t1, colour, shape],
	# where s/t go 0..1 across the face. "+v" is the front (lower left), "+u" the right side.

	# --- Couch (2 x 1)
	var sofa := Color(0.58, 0.58, 0.56)
	var sofa_hi := Color(0.67, 0.67, 0.65)
	var couch: Array = []
	_legs4(couch, 0.1, 0.16, 1.9, 0.9, 0.05, 0.07, C_WOOD_D)
	couch.append(_b(0.04, 0.1, 0.07, 1.92, 0.2, 0.6, sofa))
	couch.append(_b(0.04, 0.3, 0.07, 1.92, 0.6, 0.22, sofa))
	couch.append(_b(0.03, 0.1, 0.07, 0.15, 0.82, 0.4, sofa))
	couch.append(_b(1.82, 0.1, 0.07, 0.15, 0.82, 0.4, sofa))
	couch.append(_b(0.2, 0.3, 0.29, 0.8, 0.14, 0.34, sofa_hi))
	couch.append(_b(1.0, 0.3, 0.29, 0.8, 0.14, 0.34, sofa_hi))
	couch.append(_b(0.19, 0.45, 0.29, 0.8, 0.45, 0.1, sofa_hi))
	couch.append(_b(1.01, 0.45, 0.29, 0.8, 0.45, 0.1, sofa_hi))
	couch.append(_b(0.28, 0.42, 0.39, 0.22, 0.07, 0.2, Color(0.8, 0.64, 0.34)))
	couch.append(_b(1.5, 0.42, 0.39, 0.22, 0.07, 0.2, Color(0.8, 0.64, 0.34)))
	_item("couch", "Couch", couch, 2, 1)

	# --- Armchair
	var chair: Array = []
	_legs4(chair, 0.18, 0.2, 0.82, 0.86, 0.05, 0.08, C_WOOD_D)
	chair.append(_b(0.14, 0.14, 0.08, 0.72, 0.2, 0.6, C_LEATHER))
	chair.append(_b(0.14, 0.32, 0.08, 0.72, 0.56, 0.24, C_LEATHER))
	chair.append(_b(0.12, 0.14, 0.08, 0.13, 0.74, 0.42, C_LEATHER))
	chair.append(_b(0.75, 0.14, 0.08, 0.13, 0.74, 0.42, C_LEATHER))
	chair.append(_b(0.25, 0.34, 0.32, 0.5, 0.52, 0.09, C_LEATHER.lightened(0.12)))
	_item("chair", "Armchair", chair)

	# --- Coffee table
	var table: Array = []
	_legs4(table, 0.12, 0.2, 0.88, 0.82, 0.04, 0.34, C_BLACK)
	table.append(_b(0.12, 0.2, 0.12, 0.76, 0.62, 0.03, C_WOOD_M))
	table.append(_b(0.08, 0.16, 0.34, 0.84, 0.7, 0.05, C_WOOD_L))
	_item("table", "Table", table, 1, 1, false, 0.39)

	# --- TV unit (2 x 1)
	_item("tv", "TV", [
		_b(0.1, 0.5, 0.08, 1.8, 0.42, 0.34, C_WOOD_M, [
			["+v", 0.02, 0.1, 0.32, 0.9, C_WOOD_M.lightened(0.06), "r"],
			["+v", 0.35, 0.1, 0.65, 0.9, C_BLACK.lightened(0.15), "r"],
			["+v", 0.68, 0.1, 0.98, 0.9, C_WOOD_M.lightened(0.06), "r"]]),
		_b(0.14, 0.54, 0, 0.05, 0.05, 0.08, C_BLACK), _b(1.81, 0.54, 0, 0.05, 0.05, 0.08, C_BLACK),
		_b(0.14, 0.86, 0, 0.05, 0.05, 0.08, C_BLACK), _b(1.81, 0.86, 0, 0.05, 0.05, 0.08, C_BLACK),
		_b(0.85, 0.6, 0.42, 0.3, 0.16, 0.02, C_BLACK),
		_b(0.97, 0.64, 0.44, 0.06, 0.04, 0.1, C_BLACK),
		_b(0.2, 0.62, 0.52, 1.6, 0.04, 0.88, C_BLACK, [
			["+v", 0.02, 0.04, 0.98, 0.96, C_SCREEN, "r"],
			["+v", 0.55, 0.55, 0.9, 0.9, C_SCREEN.lightened(0.12), "r"]]),
		_b(0.6, 0.72, 0.42, 0.8, 0.1, 0.07, C_BLACK.lightened(0.1))], 2, 1)

	# --- Bed (2 x 2)
	var linen := Color(0.86, 0.81, 0.72)
	_item("bed", "Bed", [
		_b(0.06, 0.02, 0, 1.88, 0.14, 0.95, Color(0.5, 0.5, 0.5)),
		_b(0.08, 0.16, 0, 1.84, 1.78, 0.3, C_WOOD_D),
		_b(0.12, 0.18, 0.3, 1.76, 1.72, 0.18, C_WHITE),
		_b(0.24, 0.24, 0.48, 0.68, 0.32, 0.13, Color(0.97, 0.97, 0.95)),
		_b(1.08, 0.24, 0.48, 0.68, 0.32, 0.13, Color(0.97, 0.97, 0.95)),
		_b(0.1, 0.62, 0.48, 1.8, 1.32, 0.05, linen, [
			["top", 0.0, 0.0, 1.0, 0.05, linen.lightened(0.15), "r"]]),
		_b(0.09, 1.45, 0.53, 1.82, 0.38, 0.03, Color(0.62, 0.36, 0.26))], 2, 2)

	# --- Dining table (2 x 1)
	var dt: Array = []
	_legs4(dt, 0.12, 0.16, 1.88, 0.84, 0.07, 0.72, C_WOOD_D)
	dt.append(_b(0.05, 0.08, 0.72, 1.9, 0.84, 0.06, C_WOOD_M, [
		["top", 0.35, 0.05, 0.65, 0.95, Color(0.9, 0.87, 0.8), "r"],
		["top", 0.12, 0.25, 0.27, 0.75, C_WHITE, "o"],
		["top", 0.73, 0.25, 0.88, 0.75, C_WHITE, "o"]]))
	_item("dining_table", "Dining Table", dt, 2, 1, false, 0.78)

	# --- Dining chair
	var dc: Array = []
	_legs4(dc, 0.28, 0.28, 0.72, 0.72, 0.04, 0.45, C_WOOD_D)
	dc.append(_b(0.26, 0.26, 0.45, 0.48, 0.48, 0.05, C_WOOD_M))
	dc.append(_b(0.29, 0.29, 0.5, 0.42, 0.42, 0.04, Color(0.78, 0.74, 0.66)))
	dc.append(_b(0.27, 0.24, 0.5, 0.04, 0.04, 0.55, C_WOOD_D))
	dc.append(_b(0.69, 0.24, 0.5, 0.04, 0.04, 0.55, C_WOOD_D))
	dc.append(_b(0.27, 0.24, 0.8, 0.46, 0.04, 0.22, C_WOOD_M))
	_item("dining_chair", "Dining Chair", dc)

	# --- Wardrobe (2 x 1)
	var ward := Color(0.9, 0.89, 0.86)
	_item("cupboard", "Cupboard", [
		_b(0.05, 0.36, 0, 1.9, 0.6, 2.0, ward, [
			["+v", 0.01, 0.02, 0.33, 0.98, ward.lightened(0.04), "r"],
			["+v", 0.34, 0.02, 0.66, 0.98, ward.lightened(0.04), "r"],
			["+v", 0.67, 0.02, 0.99, 0.98, ward.lightened(0.04), "r"],
			["+v", 0.29, 0.42, 0.3, 0.6, C_METAL, "r"],
			["+v", 0.37, 0.42, 0.38, 0.6, C_METAL, "r"],
			["+v", 0.7, 0.42, 0.71, 0.6, C_METAL, "r"]])], 2, 1)

	# --- Cupboard temple
	var teak := Color(0.62, 0.4, 0.24)
	_item("temple", "Cupboard Temple", [
		_b(0.12, 0.36, 0, 0.76, 0.56, 0.72, teak, [
			["+v", 0.04, 0.08, 0.48, 0.92, teak.lightened(0.08), "r"],
			["+v", 0.52, 0.08, 0.96, 0.92, teak.lightened(0.08), "r"]]),
		_b(0.15, 0.39, 0.72, 0.7, 0.5, 0.78, teak.lightened(0.1), [
			["+v", 0.16, 0.0, 0.84, 0.82, Color(0.42, 0.13, 0.1), "r"],
			["+v", 0.38, 0.12, 0.62, 0.52, Color(0.95, 0.75, 0.3), "o"],
			["+v", 0.45, 0.02, 0.55, 0.1, Color(1.0, 0.85, 0.45), "o"]]),
		_pyr(0.12, 0.36, 1.5, 0.76, 0.56, 0.38, Color(0.78, 0.6, 0.3)),
		_b(0.48, 0.62, 1.84, 0.04, 0.04, 0.2, Color(0.85, 0.5, 0.15))])

	# --- Fridge
	_item("fridge", "Fridge", [
		_b(0.1, 0.26, 0, 0.8, 0.7, 1.85, C_STEEL, [
			["+v", 0.0, 0.33, 1.0, 0.34, C_METAL, "r"],
			["+v", 0.495, 0.34, 0.505, 1.0, C_METAL, "r"],
			["+v", 0.44, 0.55, 0.46, 0.85, C_BLACK, "r"],
			["+v", 0.54, 0.55, 0.56, 0.85, C_BLACK, "r"],
			["+v", 0.3, 0.26, 0.7, 0.28, C_BLACK, "r"]])])

	# --- Washer / dryer
	_item("washer", "Washing Machine", [
		_b(0.12, 0.22, 0, 0.76, 0.72, 0.88, C_WHITE, [
			["+v", 0.0, 0.84, 1.0, 1.0, Color(0.85, 0.85, 0.85), "r"],
			["+v", 0.7, 0.87, 0.82, 0.97, C_METAL, "o"],
			["+v", 0.17, 0.12, 0.83, 0.74, C_STEEL, "o"],
			["+v", 0.24, 0.19, 0.76, 0.67, Color(0.35, 0.45, 0.52), "o"],
			["+v", 0.33, 0.45, 0.5, 0.6, Color(0.55, 0.65, 0.72), "o"]])])
	_item("dryer", "Dryer", [
		_b(0.12, 0.22, 0, 0.76, 0.72, 0.88, Color(0.86, 0.87, 0.88), [
			["+v", 0.0, 0.84, 1.0, 1.0, Color(0.32, 0.33, 0.35), "r"],
			["+v", 0.7, 0.87, 0.82, 0.97, C_STEEL, "o"],
			["+v", 0.17, 0.12, 0.83, 0.74, C_METAL, "o"],
			["+v", 0.24, 0.19, 0.76, 0.67, C_BLACK.lightened(0.1), "o"]])])

	# --- Desk (2 x 1)
	_item("comp_table", "Computer Table", [
		_b(0.08, 0.24, 0, 0.05, 0.6, 0.72, C_BLACK), _b(0.08, 0.24, 0.0, 0.05, 0.05, 0.72, C_BLACK),
		_b(1.3, 0.28, 0, 0.6, 0.6, 0.7, C_WHITE, [
			["+v", 0.04, 0.68, 0.96, 0.96, C_WHITE.lightened(0.04), "r"],
			["+v", 0.04, 0.36, 0.96, 0.64, C_WHITE.lightened(0.04), "r"],
			["+v", 0.04, 0.04, 0.96, 0.32, C_WHITE.lightened(0.04), "r"],
			["+v", 0.4, 0.8, 0.6, 0.83, C_METAL, "r"], ["+v", 0.4, 0.48, 0.6, 0.51, C_METAL, "r"],
			["+v", 0.4, 0.16, 0.6, 0.19, C_METAL, "r"]]),
		_b(0.04, 0.22, 0.72, 1.92, 0.7, 0.05, C_WOOD_L)], 2, 1, false, 0.77)

	# --- Car (2 x 1)
	var paint := Color(0.22, 0.31, 0.45)
	var wheel := ["+v", 0.08, -0.35, 0.24, 0.55, C_BLACK, "o"]
	_item("car", "Car", [
		_b(0.04, 0.14, 0.12, 1.92, 0.74, 0.3, paint, [
			wheel, ["+v", 0.76, -0.35, 0.92, 0.55, C_BLACK, "o"],
			["+v", 0.12, -0.15, 0.2, 0.35, C_METAL, "o"], ["+v", 0.8, -0.15, 0.88, 0.35, C_METAL, "o"],
			["-v", 0.08, -0.35, 0.24, 0.55, C_BLACK, "o"], ["-v", 0.76, -0.35, 0.92, 0.55, C_BLACK, "o"],
			["+u", 0.08, 0.5, 0.28, 0.8, Color(0.95, 0.93, 0.8), "r"], ["+u", 0.72, 0.5, 0.92, 0.8, Color(0.95, 0.93, 0.8), "r"],
			["+u", 0.3, 0.2, 0.7, 0.4, C_BLACK, "r"],
			["-u", 0.08, 0.5, 0.28, 0.8, Color(0.75, 0.15, 0.12), "r"], ["-u", 0.72, 0.5, 0.92, 0.8, Color(0.75, 0.15, 0.12), "r"]]),
		_b(0.5, 0.2, 0.42, 1.0, 0.62, 0.3, paint, [
			["+v", 0.04, 0.1, 0.47, 0.88, C_GLASS, "r"], ["+v", 0.53, 0.1, 0.96, 0.88, C_GLASS, "r"],
			["-v", 0.04, 0.1, 0.47, 0.88, C_GLASS, "r"], ["-v", 0.53, 0.1, 0.96, 0.88, C_GLASS, "r"],
			["+u", 0.08, 0.1, 0.92, 0.88, C_GLASS_HI, "r"], ["-u", 0.08, 0.1, 0.92, 0.88, C_GLASS, "r"]])], 2, 1)

	# --- Gym
	var suede := Color(0.8, 0.68, 0.52)
	_item("beam", "Gym Beam", [
		_b(0.25, 0.3, 0, 0.08, 0.4, 0.04, C_METAL), _b(1.67, 0.3, 0, 0.08, 0.4, 0.04, C_METAL),
		_b(0.27, 0.47, 0.04, 0.05, 0.06, 0.84, C_METAL), _b(1.68, 0.47, 0.04, 0.05, 0.06, 0.84, C_METAL),
		_b(0.0, 0.44, 0.88, 2.0, 0.12, 0.12, suede)], 2, 1)

	var bars: Array = []
	var frame_c := Color(0.35, 0.37, 0.4)
	for p in [Vector2(0.05, 0.08), Vector2(1.89, 0.08), Vector2(0.05, 0.86), Vector2(1.89, 0.86)]:
		bars.append(_b(p.x, p.y, 0, 0.06, 0.06, 1.8, frame_c))
	bars.append(_b(0.05, 0.08, 1.74, 1.9, 0.06, 0.06, frame_c))
	bars.append(_b(0.05, 0.86, 1.74, 1.9, 0.06, 0.06, frame_c))
	for i in 8:
		bars.append(_b(0.2 + 0.22 * i, 0.14, 1.75, 0.04, 0.72, 0.04, C_STEEL))
	_item("bars", "Monkey Bars", bars, 2, 1)

	var tramp: Array = []
	for a in 6:
		var ang := TAU * a / 6.0
		tramp.append(_b(1.0 + cos(ang) * 0.86 - 0.03, 1.0 + sin(ang) * 0.86 - 0.03, 0, 0.06, 0.06, 0.36, C_METAL))
	tramp.append(_cyl(1.0, 1.0, 0.34, 0.95, 0.06, Color(0.25, 0.42, 0.62), Color(0.3, 0.48, 0.7)))
	tramp.append(_cyl(1.0, 1.0, 0.4, 0.8, 0.005, C_BLACK, C_BLACK.lightened(0.08)))
	_item("trampoline", "Trampoline", tramp, 2, 2)

	_item("vault", "Vault", [
		_b(0.2, 0.25, 0, 0.6, 0.5, 0.05, C_BLACK),
		_b(0.4, 0.4, 0.05, 0.2, 0.2, 0.55, C_METAL),
		_b(0.1, 0.18, 0.6, 0.8, 0.64, 0.22, Color(0.3, 0.4, 0.55))])

	# --- Gadgets
	_item("music", "Music System", [
		_b(0.06, 0.38, 0, 0.22, 0.3, 0.75, C_WOOD_D, [
			["+v", 0.25, 0.6, 0.75, 0.82, C_BLACK, "o"], ["+v", 0.15, 0.15, 0.85, 0.52, C_BLACK, "o"]]),
		_b(0.34, 0.42, 0, 0.32, 0.26, 0.2, C_BLACK, [["+v", 0.12, 0.45, 0.6, 0.75, Color(0.4, 0.75, 0.9), "r"],
			["+v", 0.72, 0.35, 0.9, 0.85, C_METAL, "o"]]),
		_b(0.72, 0.38, 0, 0.22, 0.3, 0.75, C_WOOD_D, [
			["+v", 0.25, 0.6, 0.75, 0.82, C_BLACK, "o"], ["+v", 0.15, 0.15, 0.85, 0.52, C_BLACK, "o"]])], 1, 1, true)

	_item("computer", "Computer", [
		_b(0.42, 0.38, 0, 0.16, 0.12, 0.01, C_STEEL),
		_b(0.47, 0.4, 0.01, 0.06, 0.04, 0.12, C_STEEL),
		_b(0.18, 0.36, 0.13, 0.64, 0.04, 0.42, C_STEEL, [["+v", 0.04, 0.2, 0.96, 0.96, C_BLACK, "r"],
			["+v", 0.06, 0.24, 0.94, 0.92, C_SCREEN.lightened(0.15), "r"]]),
		_b(0.22, 0.58, 0, 0.42, 0.14, 0.015, C_WHITE),
		_b(0.7, 0.6, 0, 0.07, 0.1, 0.02, C_WHITE)], 1, 1, true)

	_item("laptop", "Laptop", [
		_b(0.25, 0.42, 0, 0.5, 0.34, 0.02, C_STEEL, [["top", 0.08, 0.08, 0.92, 0.55, C_BLACK.lightened(0.2), "r"],
			["top", 0.35, 0.65, 0.65, 0.9, C_METAL, "r"]]),
		_b(0.25, 0.38, 0.02, 0.5, 0.03, 0.32, C_STEEL, [["+v", 0.04, 0.06, 0.96, 0.94, C_SCREEN.lightened(0.1), "r"]])], 1, 1, true)

	_item("phone", "Phone", [
		_b(0.42, 0.38, 0, 0.16, 0.28, 0.015, C_BLACK, [["top", 0.08, 0.06, 0.92, 0.94, C_SCREEN.lightened(0.2), "r"]])], 1, 1, true)

	# --- Plants and garden
	_item("plant", "Plant", [
		_cyl(0.5, 0.5, 0, 0.17, 0.3, Color(0.85, 0.84, 0.8), Color(0.3, 0.22, 0.16)),
		_ball(0.5, 0.5, 0.48, 0.2, C_LEAF),
		_ball(0.38, 0.55, 0.42, 0.13, C_LEAF2),
		_ball(0.6, 0.4, 0.58, 0.14, C_LEAF2),
		_ball(0.5, 0.45, 0.66, 0.12, C_LEAF.lightened(0.1))], 1, 1, true)

	_item("tree", "Tree", [
		_cyl(0.5, 0.5, 0, 0.07, 0.95, Color(0.42, 0.3, 0.2)),
		_ball(0.5, 0.5, 1.15, 0.42, C_LEAF),
		_ball(0.3, 0.6, 1.0, 0.28, C_LEAF.darkened(0.08)),
		_ball(0.66, 0.38, 1.35, 0.3, C_LEAF2),
		_ball(0.48, 0.5, 1.55, 0.26, C_LEAF2.lightened(0.08))])

	var hedge_c := Color(0.27, 0.42, 0.22)
	var hdec: Array = []
	for i in 14:
		var s := fposmod(sin(i * 12.9898) * 43758.5453, 1.0)
		var t := fposmod(sin(i * 78.233) * 12345.678, 1.0)
		var face: String = ["+v", "+u", "top"][i % 3]
		var col := hedge_c.lightened(0.15) if i % 2 == 0 else hedge_c.darkened(0.12)
		hdec.append([face, s * 0.85, t * 0.85, s * 0.85 + 0.13, t * 0.85 + 0.13, col, "o"])
	_item("hedge", "Hedge", [_b(0.02, 0.12, 0, 0.96, 0.76, 0.72, hedge_c, hdec)])

	var fb: Array = [_b(0.06, 0.06, 0, 0.88, 0.88, 0.24, C_WOOD_M, [["top", 0.06, 0.06, 0.94, 0.94, Color(0.3, 0.22, 0.15), "r"]])]
	var fcols := [Color(0.92, 0.55, 0.65), Color(0.97, 0.95, 0.9), Color(0.95, 0.8, 0.35), Color(0.75, 0.45, 0.7)]
	for i in 9:
		var u := 0.2 + 0.3 * (i % 3)
		var v := 0.2 + 0.3 * (i / 3)
		fb.append(_ball(u, v, 0.34, 0.11, C_LEAF2))
		fb.append(_ball(u + 0.03, v - 0.02, 0.43, 0.06, fcols[i % 4]))
	_item("flower_bed", "Flower Bed", fb)

	var bench: Array = []
	_legs4(bench, 0.15, 0.3, 1.85, 0.75, 0.05, 0.4, C_BLACK)
	for i in 4:
		bench.append(_b(0.1, 0.3 + i * 0.12, 0.4, 1.8, 0.1, 0.04, C_WOOD_M))
	bench.append(_b(0.15, 0.26, 0.44, 0.05, 0.05, 0.45, C_BLACK))
	bench.append(_b(1.8, 0.26, 0.44, 0.05, 0.05, 0.45, C_BLACK))
	bench.append(_b(0.1, 0.25, 0.62, 1.8, 0.04, 0.1, C_WOOD_M))
	bench.append(_b(0.1, 0.25, 0.76, 1.8, 0.04, 0.1, C_WOOD_M))
	_item("bench", "Bench", bench, 2, 1)

	var lng: Array = []
	_legs4(lng, 0.1, 0.25, 1.9, 0.75, 0.05, 0.25, C_WHITE)
	lng.append(_b(0.08, 0.22, 0.25, 1.84, 0.56, 0.05, C_WHITE))
	lng.append(_b(0.5, 0.25, 0.3, 1.4, 0.5, 0.06, Color(0.95, 0.85, 0.55)))
	lng.append(_b(0.1, 0.25, 0.3, 0.4, 0.5, 0.25, Color(0.95, 0.85, 0.55)))
	_item("lounger", "Sun Lounger", lng, 2, 1)

	_item("lamp", "Lamp", [
		_cyl(0.5, 0.5, 0, 0.12, 0.05, C_BLACK),
		_cyl(0.5, 0.5, 0.05, 0.035, 1.3, C_BLACK),
		_b(0.4, 0.4, 1.35, 0.2, 0.2, 0.22, Color(1.0, 0.92, 0.7)),
		_pyr(0.37, 0.37, 1.57, 0.26, 0.26, 0.1, C_BLACK)])


func _rot_pt(p: Vector2, r: int, w: float, d: float) -> Vector2:
	for i in r:
		p = Vector2(d - p.y, p.x)
		var t := w
		w = d
		d = t
	return p


func _rot_dir(p: Vector2, r: int) -> Vector2:
	for i in r:
		p = Vector2(-p.y, p.x)
	return p


func _item_fp(id: String, r: int) -> Vector2i:
	var def: Dictionary = ITEMS[id]
	if r % 2 == 1:
		return Vector2i(def["fd"], def["fw"])
	return Vector2i(def["fw"], def["fd"])


# ================================================================ save / load

func _room_state(h: int, r: int) -> Dictionary:
	var hid: String = HOUSES[h]["id"]
	var rname: String = HOUSES[h]["rooms"][r]
	if not save.has(hid):
		save[hid] = {}
	var hs: Dictionary = save[hid]
	if not hs.has(rname):
		hs[rname] = _new_room(h, rname)
	var st: Dictionary = hs[rname]
	if not st.has("windows"):
		st["windows"] = {} if ROOMS[rname]["out"] else _default_windows(h, rname)
	return st


func _new_room(h: int, rname: String) -> Dictionary:
	var info: Dictionary = ROOMS[rname]
	var n := _size_of(h, rname)
	var st := {"floor": info["floor"], "wall": info.get("wall", 0), "curtain": info.get("curtain", 0),
		"roof": 0, "carpet": {}, "items": {}, "frames": {}, "windows": {}}
	if not info["out"]:
		st["windows"] = _default_windows(h, rname)
	if info.get("pool", false):
		for y in range(1, n - 2):
			for x in range(1, n - 1):
				st["carpet"][y * n + x] = POOL
	if info.get("outside", false):
		var ext: Array = HOUSES[h]["ext"]
		st["wall"] = ext[0]
		st["roof"] = ext[1]
		var fp: Array = HOUSES[h]["fp"]
		var door_x: int = fp[0] + int(fp[2] / 2)
		for y in range(fp[1] + fp[3], n):
			st["carpet"][y * n + door_x] = STONE
	return st


func _load_game() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if f:
			var data = f.get_var()
			if data is Dictionary:
				save = data


func _save_game() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_var(save)
	dirty = false


func _changed() -> void:
	dirty = true
	save_timer = 1.0


# ================================================================ room info

func _cur() -> Dictionary:
	return _room_state(house_i, room_i)


func _room_name() -> String:
	return HOUSES[house_i]["rooms"][room_i]


func _size_of(h: int, rname: String) -> int:
	if ROOMS[rname].get("outside", false):
		return int(HOUSES[h]["yard"])
	return int(HOUSES[h]["size"])


func _n() -> int:
	return _size_of(house_i, _room_name())


func _is_out() -> bool:
	return bool(ROOMS[_room_name()]["out"])


func _is_outside() -> bool:
	return bool(ROOMS[_room_name()].get("outside", false))


func _tabs() -> Array:
	if _is_outside():
		return TABS_OUTSIDE
	return TABS_OUT if _is_out() else TABS_IN


func _fp_rect() -> Rect2i:
	var fp: Array = HOUSES[house_i]["fp"]
	return Rect2i(fp[0], fp[1], fp[2], fp[3])


func _building_height() -> float:
	match HOUSES[house_i]["id"]:
		"mansion": return 3.0
		"house": return 3.6
		"apartment": return 5.0
		_: return 2.0


# ================================================================ layout

func _update_layout() -> void:
	view = get_viewport_rect().size
	top_h = clampf(view.y * 0.11, 54.0, 96.0)
	pal_h = clampf(view.y * 0.3, 160.0, 250.0)

	# Mini map, top right of the room area
	var mw := clampf(view.x * 0.2, 150.0, 300.0)
	var mh := mw * 0.82
	minimap.position = Vector2(view.x - mw - 12, top_h + 10)
	minimap.size = Vector2(mw, mh)

	# Room
	var n := _n()
	var avail := Rect2(10, top_h + 6, view.x - mw - 34, view.y - top_h - pal_h - 12)
	var up := (WALL_H + 0.25) * ZS
	if _is_outside():
		var fr := _fp_rect()
		up = maxf(2.2 * ZS, _building_height() * ZS - (fr.position.x + fr.position.y) / 2.0 + 0.4)
	elif _is_out():
		up = 2.2 * ZS
	var tw := avail.size.x / (2.0 * n + 0.6)
	var th := avail.size.y / (n + up + 0.6)
	room_t = floorf(minf(tw, th))
	var total_h := room_t * (n + up + 0.6)
	room_o = Vector2(avail.get_center().x, avail.position.y + (avail.size.y - total_h) / 2.0 + up * room_t)

	# Top bar
	var bh := top_h - 16.0
	btn_home = Rect2(8, 8, bh * 1.2, bh)
	btn_prev = Rect2(btn_home.end.x + 12, 8, bh * 1.1, bh)
	btn_next = Rect2(view.x - 8 - bh * 1.1, 8, bh * 1.1, bh)
	btn_title = Rect2(btn_prev.end.x + 10, 8, btn_next.position.x - btn_prev.end.x - 20, bh)

	# Tabs
	var tabs := _tabs()
	if not tabs.has(tab):
		tab = tabs[0]
	var tab_h := pal_h * 0.26
	var tab_w := (view.x - 16.0) / tabs.size()
	tab_rects.clear()
	for i in tabs.size():
		tab_rects.append(Rect2(8 + i * tab_w + 3, view.y - pal_h + 8, tab_w - 6, tab_h - 8))

	# Tool buttons
	tool_rects.clear()
	var row_y := view.y - pal_h + tab_h + 6
	var row_h := pal_h - tab_h - 12
	var bs := minf(row_h, 130.0)
	var gap := 8.0
	var fixed := [{"k": "erase", "v": ""}, {"k": "turn", "v": ""}]
	var opts := _tab_tools(tab)
	var x := 8.0
	for t in fixed:
		tool_rects.append({"r": Rect2(x, row_y + (row_h - bs) / 2.0, bs * 0.8, bs), "tool": t})
		x += bs * 0.8 + gap
	x += gap * 2
	var arrow_w := bs * 0.42
	var space := view.x - x - 8
	var per := maxi(1, floori((space + gap) / (bs + gap)))
	btn_page_prev = Rect2()
	btn_page_next = Rect2()
	if opts.size() > per:
		per = maxi(1, floori((space - 2 * (arrow_w + gap) + gap) / (bs + gap)))
		var pages := ceili(float(opts.size()) / per)
		page = clampi(page, 0, pages - 1)
		btn_page_prev = Rect2(x, row_y + (row_h - bs) / 2.0, arrow_w, bs)
		btn_page_next = Rect2(view.x - 8 - arrow_w, row_y + (row_h - bs) / 2.0, arrow_w, bs)
		x += arrow_w + gap
	else:
		page = 0
	var start := page * per
	var shown := mini_i(per, opts.size() - start)
	var span := shown * (bs + gap) - gap
	var right_x := btn_page_next.position.x - gap if btn_page_next.size.x > 0 else view.x - 8
	x += maxf(0.0, (right_x - x - span) / 2.0)
	for i in shown:
		tool_rects.append({"r": Rect2(x + i * (bs + gap), row_y + (row_h - bs) / 2.0, bs, bs), "tool": opts[start + i]})

	# Home screen cards
	card_rects.clear()
	var area := Rect2(24, view.y * 0.25, view.x - 48, view.y * 0.7)
	var cols := 4 if view.x > view.y else 2
	var rows := ceili(4.0 / cols)
	var cw := (area.size.x - (cols - 1) * 20) / cols
	var ch := minf((area.size.y - (rows - 1) * 20) / rows, cw * 1.3)
	for i in 4:
		card_rects.append(Rect2(area.position.x + (i % cols) * (cw + 20), area.position.y + (i / cols) * (ch + 20), cw, ch))

	# Rooms menu
	menu_rects.clear()
	var names: Array = HOUSES[house_i]["rooms"]
	var mcols := 4 if view.x > view.y else 2
	var mrows := ceili(float(names.size()) / mcols)
	var bw := minf(260.0, (view.x - 60) / mcols)
	var bhm := minf(64.0, (view.y - top_h - 80) / mrows - 10)
	var mx0 := (view.x - mcols * (bw + 10) + 10) / 2.0
	for i in names.size():
		menu_rects.append(Rect2(mx0 + (i % mcols) * (bw + 10), top_h + 50 + (i / mcols) * (bhm + 10), bw, bhm))

	_snap_map()
	queue_redraw()


func mini_i(a: int, b: int) -> int:
	return a if a < b else b


func _tab_tools(t: String) -> Array:
	var out: Array = []
	if TAB_ITEMS.has(t):
		for id in TAB_ITEMS[t]:
			if id == "frame":
				if not _is_out():
					out.append({"k": "frame", "v": ""})
			elif id == "pool":
				out.append({"k": "carpet", "v": POOL})
			else:
				out.append({"k": "item", "v": id})
	elif t == "Walls" or t == "House":
		for i in WALL_COLORS.size():
			out.append({"k": "wall", "v": i})
	elif t == "Windows":
		out.append({"k": "window", "v": 1})
		out.append({"k": "window", "v": 2})
	elif t == "Roof":
		for i in ROOF_COLORS.size():
			out.append({"k": "roof", "v": i})
	elif t == "Floor" or t == "Ground":
		for f in FLOORS:
			out.append({"k": "floor", "v": f})
	elif t == "Carpet" or t == "Paths":
		if t == "Paths":
			out.append({"k": "carpet", "v": STONE})
		for i in CLOTH_COLORS.size():
			out.append({"k": "carpet", "v": i})
	elif t == "Curtains":
		for i in CLOTH_COLORS.size():
			out.append({"k": "curtain", "v": i})
	return out


func _go_room(i: int) -> void:
	var cnt: int = HOUSES[house_i]["rooms"].size()
	room_i = (i + cnt) % cnt
	pop.clear()
	particles.clear()
	rooms_menu = false
	var tabs := _tabs()
	if not tabs.has(tab):
		tab = tabs[0]
		var opts := _tab_tools(tab)
		if not opts.is_empty() and opts[0]["k"] in ["item", "frame", "carpet", "window"]:
			tool = opts[0]
	if tool["k"] in ["frame", "window"] and _is_out():
		tool = {"k": "item", "v": "plant"}
	_update_layout()
	_play(snd_click)


# ================================================================ input

func _unhandled_input(event: InputEvent) -> void:
	var e := make_input_local(event)
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_on_press(e.position)
		else:
			painting = false
	elif e is InputEventMouseMotion and painting:
		_paint(e.position)


func _on_press(pos: Vector2) -> void:
	if screen == "home":
		for i in card_rects.size():
			if (card_rects[i] as Rect2).has_point(pos):
				house_i = i
				screen = "room"
				_go_room(0)
				_snap_map()
				return
		return

	if rooms_menu:
		for i in menu_rects.size():
			if (menu_rects[i] as Rect2).has_point(pos):
				_go_room(i)
				return
		rooms_menu = false
		_play(snd_click)
		return

	if btn_home.has_point(pos):
		screen = "home"
		_play(snd_click)
		if dirty:
			_save_game()
		return
	if btn_prev.has_point(pos):
		_go_room(room_i - 1)
		return
	if btn_next.has_point(pos):
		_go_room(room_i + 1)
		return
	if btn_title.has_point(pos):
		rooms_menu = true
		_play(snd_click)
		return
	if Rect2(minimap.position, minimap.size).has_point(pos):
		_map_tap(pos - minimap.position)
		return

	var tabs := _tabs()
	for i in tab_rects.size():
		if (tab_rects[i] as Rect2).has_point(pos):
			tab = tabs[i]
			page = 0
			var opts := _tab_tools(tab)
			if not opts.is_empty() and opts[0]["k"] in ["item", "frame", "carpet", "window"]:
				tool = opts[0]
			_update_layout()
			_play(snd_click)
			return
	if btn_page_prev.size.x > 0 and btn_page_prev.has_point(pos):
		page -= 1
		_update_layout()
		_play(snd_click)
		return
	if btn_page_next.size.x > 0 and btn_page_next.has_point(pos):
		page += 1
		_update_layout()
		_play(snd_click)
		return
	for tr in tool_rects:
		if (tr["r"] as Rect2).has_point(pos):
			_pick_tool(tr["tool"])
			return
	if pos.y > view.y - pal_h:
		return

	last_paint = ""
	_use_tool_at(pos, true)
	painting = tool["k"] in ["carpet", "erase"]


func _pick_tool(t: Dictionary) -> void:
	var st := _cur()
	if t["k"] in ["wall", "floor", "curtain", "roof"]:
		st[t["k"]] = t["v"]
		_changed()
		_play(snd_place)
	else:
		tool = t
		_play(snd_click)


func _paint(pos: Vector2) -> void:
	if pos.y > view.y - pal_h or pos.y < top_h:
		return
	if Rect2(minimap.position, minimap.size).has_point(pos):
		return
	_use_tool_at(pos, false)


## Which item covers each tile: tile -> anchor tile (-1 for the house itself).
func _occupancy() -> Dictionary:
	var st := _cur()
	var n := _n()
	var occ := {}
	for a in st["items"]:
		var it: Dictionary = st["items"][a]
		var fp := _item_fp(it["id"], int(it["r"]))
		for dy in fp.y:
			for dx in fp.x:
				occ[(a / n + dy) * n + (a % n + dx)] = a
	if _is_outside():
		var fr := _fp_rect()
		for y in range(fr.position.y, fr.end.y):
			for x in range(fr.position.x, fr.end.x):
				occ[y * n + x] = -1
	return occ


func _fits(occ: Dictionary, x: int, y: int, fp: Vector2i, ignore: int) -> bool:
	var n := _n()
	if x < 0 or y < 0 or x + fp.x > n or y + fp.y > n:
		return false
	for dy in fp.y:
		for dx in fp.x:
			var t := (y + dy) * n + (x + dx)
			if occ.has(t) and occ[t] != ignore:
				return false
	return true


## Finds an anchor so that an item of size fp covers tile (tx, ty) without overlapping.
func _find_anchor(occ: Dictionary, tx: int, ty: int, fp: Vector2i, ignore: int) -> int:
	var n := _n()
	for dy in fp.y:
		for dx in fp.x:
			var x := tx - dx
			var y := ty - dy
			if _fits(occ, x, y, fp, ignore):
				return y * n + x
	return -1


func _use_tool_at(pos: Vector2, first: bool) -> void:
	_set_room_proj()
	var hit := _hit(pos, tool["k"] == "carpet")
	if hit.is_empty():
		return
	var key := str(hit.get("i", hit.get("key", "")))
	if key == last_paint:
		return
	last_paint = key
	var st := _cur()
	var k: String = tool["k"]
	var n := _n()

	if hit["type"] == "wall":
		if not first and k != "erase":
			return
		var frames: Dictionary = st["frames"]
		var wins: Dictionary = st["windows"]
		var wk: String = hit["key"]
		var side := wk.substr(0, 1)
		var seg := int(wk.substr(1))
		var on_win := _window_at(wins, side, seg)
		if k == "frame":
			if on_win != "":
				_play(snd_bump)
				return
			frames[wk] = (int(frames.get(wk, -1)) + 1) % 3
			_burst(hit["pos"])
			_play(snd_place)
			_changed()
		elif k == "window":
			_put_window(side, seg, int(tool["v"]), hit["pos"])
		elif k == "erase" and on_win != "":
			wins.erase(on_win)
			_play(snd_remove)
			_changed()
		elif k == "erase" and frames.has(wk):
			frames.erase(wk)
			_play(snd_remove)
			_changed()
		return

	var idx: int = hit["i"]
	var tx := idx % n
	var ty := idx / n
	var items: Dictionary = st["items"]
	var carpets: Dictionary = st["carpet"]
	var occ := _occupancy()
	if occ.get(idx, 0) == -1:
		return   # that's the house
	match k:
		"item":
			if not first:
				return
			var id: String = tool["v"]
			var def: Dictionary = ITEMS[id]
			if occ.has(idx):
				var a: int = occ[idx]
				var it: Dictionary = items[a]
				var base: Dictionary = ITEMS[it["id"]]
				var tops: Dictionary = it["tops"]
				if it["id"] == id:
					_turn_item(a, occ)
				elif tops.has(idx) and tops[idx]["id"] == id:
					tops[idx]["r"] = (int(tops[idx]["r"]) + 1) % 4
					_play(snd_turn)
					_changed()
				elif def["small"] and float(base["surface"]) > 0.0:
					tops[idx] = {"id": id, "r": 0}
					_burst(_P(tx + 0.5, ty + 0.5, float(base["surface"]) + 0.2))
					_play(snd_place)
					_changed()
				else:
					# swap for the new thing, if it fits
					items.erase(a)
					occ = _occupancy()
					var na := _find_anchor(occ, tx, ty, _item_fp(id, 0), -2)
					if na < 0:
						items[a] = it
						_play(snd_bump)
					else:
						_place(na, id)
			else:
				var na2 := _find_anchor(occ, tx, ty, _item_fp(id, 0), -2)
				if na2 < 0:
					_play(snd_bump)
				else:
					_place(na2, id)
		"carpet":
			if occ.get(idx, 0) == -1:
				return
			if carpets.get(idx, -1) == tool["v"]:
				if first:
					carpets.erase(idx)
					_play(snd_remove)
			else:
				carpets[idx] = tool["v"]
				_play(snd_place)
			_changed()
		"erase":
			if occ.has(idx):
				var a: int = occ[idx]
				var it: Dictionary = items[a]
				var tops: Dictionary = it["tops"]
				if tops.has(idx):
					tops.erase(idx)
				else:
					items.erase(a)
				_play(snd_remove)
				_changed()
			elif carpets.has(idx):
				carpets.erase(idx)
				_play(snd_remove)
				_changed()
		"turn":
			if occ.has(idx) and first:
				var a: int = occ[idx]
				var tops: Dictionary = items[a]["tops"]
				if tops.has(idx):
					tops[idx]["r"] = (int(tops[idx]["r"]) + 1) % 4
					_play(snd_turn)
					_changed()
				else:
					_turn_item(a, occ)


## Puts a window of 1 or 2 tiles on a wall segment, if that wall faces outside and there is room.
func _put_window(side: String, seg: int, size: int, at: Vector2) -> void:
	var st := _cur()
	var n := _n()
	var wins: Dictionary = st["windows"]
	if not _outer_walls(house_i, _room_name()).has(side):
		_play(snd_bump)
		return
	var cur := _window_at(wins, side, seg)
	if cur != "" and int(wins[cur]) == size:
		return
	var base := seg
	if cur != "":
		base = int(cur.substr(1))
		wins.erase(cur)
	for start in [base, base - size + 1]:
		var a: int = clampi(start, 0, n - size)
		var free := true
		for d in size:
			if _window_at(wins, side, a + d) != "":
				free = false
		if free:
			wins["%s%d" % [side, a]] = size
			var frames: Dictionary = st["frames"]
			for d in size:
				frames.erase("%s%d" % [side, a + d])
			_burst(at)
			_play(snd_place)
			_changed()
			return
	if cur != "":
		wins[cur] = size
	_play(snd_bump)


func _place(anchor: int, id: String) -> void:
	var st := _cur()
	var n := _n()
	st["items"][anchor] = {"id": id, "r": 0, "tops": {}}
	pop[anchor] = 0.2
	var fp := _item_fp(id, 0)
	_burst(_P(anchor % n + fp.x / 2.0, anchor / n + fp.y / 2.0, 0.4))
	_play(snd_place)
	_changed()


func _turn_item(a: int, occ: Dictionary) -> void:
	var st := _cur()
	var n := _n()
	var it: Dictionary = st["items"][a]
	var nr := (int(it["r"]) + 1) % 4
	var fp := _item_fp(it["id"], nr)
	var ax := a % n
	var ay := a / n
	var na := -1
	if _fits(occ, ax, ay, fp, a):
		na = a
	else:
		for off in [Vector2i(-1, 0), Vector2i(0, -1), Vector2i(-1, -1)]:
			if _fits(occ, ax + off.x, ay + off.y, fp, a):
				na = (ay + off.y) * n + ax + off.x
				break
	if na < 0:
		_play(snd_bump)
		return
	it["r"] = nr
	it["tops"] = {}
	st["items"].erase(a)
	st["items"][na] = it
	pop[na] = 0.12
	_play(snd_turn)
	_changed()


## Finds what is under the finger: a thing, a floor tile or a wall spot.
func _hit(pos: Vector2, floor_only: bool) -> Dictionary:
	var st := _cur()
	var n := _n()
	var items: Dictionary = st["items"]
	if not floor_only:
		var keys := items.keys()
		keys.sort_custom(func(a, b): return _obj_depth(a) > _obj_depth(b))
		for a in keys:
			var it: Dictionary = items[a]
			var def: Dictionary = ITEMS[it["id"]]
			var fp := _item_fp(it["id"], int(it["r"]))
			var x0: float = a % n
			var y0: float = a / n
			var x1 := x0 + fp.x
			var y1 := y0 + fp.y
			var h: float = def["zmax"]
			if not (it["tops"] as Dictionary).is_empty():
				h = maxf(h, float(def["surface"]) + 0.6)
			var poly := PackedVector2Array([
				_P(x0, y0, h), _P(x1, y0, h), _P(x1, y0, 0),
				_P(x1, y1, 0), _P(x0, y1, 0), _P(x0, y1, h)])
			if Geometry2D.is_point_in_polygon(pos, poly):
				# Which of its tiles? Try the floor, then the table top.
				for z in [0.0, float(def["surface"]), h * 0.5]:
					var t := _floor_at(pos, z)
					if t.x >= x0 and t.x < x1 and t.y >= y0 and t.y < y1:
						return {"type": "tile", "i": t.y * n + t.x}
				return {"type": "tile", "i": a}
	var ft := _floor_at(pos, 0.0)
	if ft.x >= 0 and ft.y >= 0 and ft.x < n and ft.y < n:
		return {"type": "tile", "i": ft.y * n + ft.x}
	if floor_only or _is_out():
		return {}
	var s := pos - po
	var wx := s.x / pt
	var wz := (wx * pt * 0.5 - s.y) / (pt * ZS)
	if wx >= 0 and wx < n and wz >= 0 and wz <= WALL_H:
		var seg := floori(wx)
		return {"type": "wall", "key": "R%d" % seg, "pos": _P(seg + 0.5, 0, 1.3)}
	var wy := -s.x / pt
	wz = (wy * pt * 0.5 - s.y) / (pt * ZS)
	if wy >= 0 and wy < n and wz >= 0 and wz <= WALL_H:
		var seg := floori(wy)
		return {"type": "wall", "key": "L%d" % seg, "pos": _P(0, seg + 0.5, 1.3)}
	return {}


func _floor_at(pos: Vector2, z: float) -> Vector2i:
	var s := pos - po + Vector2(0, z * pt * ZS)
	var a := s.x / pt
	var b := s.y * 2.0 / pt
	return Vector2i(floori((a + b) / 2.0), floori((b - a) / 2.0))


func _obj_depth(a: int) -> float:
	var n := _n()
	var it: Dictionary = _cur()["items"][a]
	var fp := _item_fp(it["id"], int(it["r"]))
	return a % n + fp.x / 2.0 + a / n + fp.y / 2.0


# ================================================================ minimap map

func _plan() -> Dictionary:
	return PLANS[HOUSES[house_i]["id"]]


func _plan_bounds() -> Rect2:
	var bb := Rect2()
	var first := true
	for k in _plan():
		var r: Array = _plan()[k]
		var rr := Rect2(r[0], r[1], r[2], r[3])
		bb = rr if first else bb.merge(rr)
		first = false
	return bb.grow(0.45)


func _map_target() -> Array:
	var bb := _plan_bounds()
	var fit := minf(minimap.size.x / bb.size.x, (minimap.size.y - 18) / bb.size.y)
	var rname := _room_name()
	if rname == "Outside" or not _plan().has(rname):
		return [bb.get_center() - Vector2(0, 9 / fit), fit]
	var r: Array = _plan()[rname]
	var c := Vector2(r[0] + r[2] / 2.0, r[1] + r[3] / 2.0)
	var z := fit * (1.6 if bb.size.x > 6.0 else 1.15)
	var half := minimap.size / (2.0 * z)
	c.x = clampf(c.x, bb.position.x + half.x, bb.end.x - half.x) if bb.size.x > half.x * 2 else bb.get_center().x
	c.y = clampf(c.y, bb.position.y + half.y - 18 / z, bb.end.y - half.y) if bb.size.y > half.y * 2 else bb.get_center().y
	return [c, z]


func _snap_map() -> void:
	if minimap == null:
		return
	var t := _map_target()
	map_c = t[0]
	map_z = t[1]


func _map_pt(p: Vector2) -> Vector2:
	return minimap.size / 2.0 + (p - map_c) * map_z


func _map_tap(local: Vector2) -> void:
	var p := (local - minimap.size / 2.0) / map_z + map_c
	var names: Array = HOUSES[house_i]["rooms"]
	for k in _plan():
		var r: Array = _plan()[k]
		if Rect2(r[0], r[1], r[2], r[3]).has_point(p):
			var i := names.find(k)
			if i >= 0 and i != room_i:
				_go_room(i)
			return
	if _plan_bounds().has_point(p) and room_i != 0:
		_go_room(0)


func _ar(a: Array) -> Rect2:
	return Rect2(a[0], a[1], a[2], a[3])


func _veranda() -> Array:
	return VERANDA.get(HOUSES[house_i]["id"], [])


## The wall two plan rectangles share: [start, end, normal from a into b], or [] if they share none.
func _shared_edge(a: Rect2, b: Rect2) -> Array:
	const E := 0.01
	var a_above := absf(a.end.y - b.position.y) < E
	if a_above or absf(b.end.y - a.position.y) < E:
		var x0 := maxf(a.position.x, b.position.x)
		var x1 := minf(a.end.x, b.end.x)
		if x1 - x0 > 0.3:
			var y := a.end.y if a_above else a.position.y
			return [Vector2(x0, y), Vector2(x1, y), Vector2(0, 1) if a_above else Vector2(0, -1)]
	var a_left := absf(a.end.x - b.position.x) < E
	if a_left or absf(b.end.x - a.position.x) < E:
		var y0 := maxf(a.position.y, b.position.y)
		var y1 := minf(a.end.y, b.end.y)
		if y1 - y0 > 0.3:
			var x := a.end.x if a_left else a.position.x
			return [Vector2(x, y0), Vector2(x, y1), Vector2(1, 0) if a_left else Vector2(-1, 0)]
	return []


## The outline of the house on the plan: its indoor rooms and the veranda.
func _house_rect(hid: String) -> Rect2:
	var plan: Dictionary = PLANS[hid]
	var house := Rect2()
	var first := true
	for v in VERANDA.get(hid, []):
		house = _ar(v) if first else house.merge(_ar(v))
		first = false
	for k in plan:
		if not ROOMS[k]["out"]:
			house = _ar(plan[k]) if first else house.merge(_ar(plan[k]))
			first = false
	return house


## Which sides of a room face outside the house: [top, right, bottom, left].
func _sides_out(hid: String, rname: String) -> Array:
	var plan: Dictionary = PLANS[hid]
	if not plan.has(rname) or ROOMS[rname]["out"]:
		return [false, false, false, false]
	var rr := _ar(plan[rname])
	var hr := _house_rect(hid)
	return [absf(rr.position.y - hr.position.y) < 0.01, absf(rr.end.x - hr.end.x) < 0.01,
		absf(rr.end.y - hr.end.y) < 0.01, absf(rr.position.x - hr.position.x) < 0.01]


## Which way we look into a room. The back walls R and L are plan sides [k, k + 3] (top, right, bottom, left),
## turned so the outside walls are the ones we see.
func _view_rot(hid: String, rname: String) -> int:
	var so := _sides_out(hid, rname)
	var best := 0
	var best_s := -1.0
	for k in 4:
		var sc := (1.5 if so[k] else 0.0) + (1.0 if so[(k + 3) % 4] else 0.0)
		if sc > best_s:
			best_s = sc
			best = k
	return best


## The back walls of a room ("R", "L") that are outside walls of the house, so can have windows.
func _outer_walls(h: int, rname: String) -> Array:
	var hid: String = HOUSES[h]["id"]
	var so := _sides_out(hid, rname)
	var k := _view_rot(hid, rname)
	var out: Array = []
	if so[k]:
		out.append("R")
	if so[(k + 3) % 4]:
		out.append("L")
	return out


func _default_windows(h: int, rname: String) -> Dictionary:
	var walls := _outer_walls(h, rname)
	if walls.is_empty():
		return {}
	var n := _size_of(h, rname)
	return {"%s%d" % [walls[0], int(n / 2.0) - 1]: 2}


## A point in a room (0..1 across, R wall at y = 0, L wall at x = 0) turned to where it is on the plan.
func _rot_uv(p: Vector2, k: int) -> Vector2:
	match k:
		1: return Vector2(1.0 - p.y, p.x)
		2: return Vector2(1.0 - p.x, 1.0 - p.y)
		3: return Vector2(p.y, 1.0 - p.x)
	return p


## Windows of every room, as lines on the plan: [start, end].
func _plan_windows() -> Array:
	var hid: String = HOUSES[house_i]["id"]
	var plan := _plan()
	var hs: Dictionary = save.get(hid, {})
	var out: Array = []
	for k in plan:
		if ROOMS[k]["out"]:
			continue
		var wins: Dictionary = hs[k]["windows"] if hs.has(k) and hs[k].has("windows") else _default_windows(house_i, k)
		var n := float(_size_of(house_i, k))
		var rr := _ar(plan[k])
		var rot := _view_rot(hid, k)
		for key in wins:
			var a := float((key as String).substr(1))
			var a0 := (a + 0.2) / n
			var a1 := (a + int(wins[key]) - 0.2) / n
			var p0 := Vector2(a0, 0) if (key as String).begins_with("R") else Vector2(0, a0)
			var p1 := Vector2(a1, 0) if (key as String).begins_with("R") else Vector2(0, a1)
			out.append([rr.position + _rot_uv(p0, rot) * rr.size, rr.position + _rot_uv(p1, rot) * rr.size])
	return out


## Doors of the plan: one from each room onto the veranda, and the main door out of the house.
## A door is [middle, along the wall, the way it opens, width, gap colour, main door?].
func _plan_doors() -> Array:
	var plan := _plan()
	var ver := _veranda()
	var doors: Array = []
	for k in plan:
		if ROOMS[k]["out"]:
			continue
		var rr := _ar(plan[k])
		# on the longest wall it shares with the veranda
		var best: Array = []
		for v in ver:
			var e := _shared_edge(_ar(v), rr)
			if not e.is_empty() and (best.is_empty() or e[0].distance_to(e[1]) > best[0].distance_to(best[1])):
				best = e
		if not best.is_empty():
			var ln: float = best[0].distance_to(best[1])
			doors.append([(best[0] + best[1]) / 2.0, (best[1] - best[0]) / ln, best[2], minf(0.32, ln * 0.6), _plan_col(k), false])
	if ver.is_empty():
		return doors
	# Main door: from the veranda to the front yard, or at the end of the veranda in a flat
	if plan.has("Front Yard"):
		for v in ver:
			var e := _shared_edge(_ar(plan["Front Yard"]), _ar(v))
			if not e.is_empty():
				var ln: float = e[0].distance_to(e[1])
				doors.append([(e[0] + e[1]) / 2.0, (e[1] - e[0]) / ln, e[2], minf(0.4, ln * 0.8), C_VERANDA, true])
				return doors
	var v0 := _ar(ver[0])
	doors.append([Vector2(v0.position.x, v0.get_center().y), Vector2(0, 1), Vector2(1, 0), minf(0.4, v0.size.y * 0.8), C_VERANDA, true])
	return doors


func _plan_col(k: String) -> Color:
	var info: Dictionary = ROOMS[k]
	if info["out"]:
		if info.get("pool", false):
			return Color(0.45, 0.7, 0.85)
		if k == "Alfresco":
			return Color(0.7, 0.58, 0.44)
		return Color(0.5, 0.64, 0.4)
	var fl: String = info["floor"]
	if fl == "marble" or fl == "chess":
		return Color(0.9, 0.89, 0.87)
	if fl == "oak":
		return Color(0.62, 0.5, 0.4)
	if fl == "paving":
		return Color(0.75, 0.74, 0.72)
	return Color(0.86, 0.8, 0.7)


func _draw_minimap() -> void:
	var sz := minimap.size
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.2, 0.21, 0.23, 0.92)
	sb.set_corner_radius_all(14)
	minimap.draw_style_box(sb, Rect2(Vector2.ZERO, sz))
	var bb := _plan_bounds()
	var yard := Rect2(_map_pt(bb.position), bb.size * map_z)
	minimap.draw_rect(yard, Color(0.42, 0.55, 0.35))
	var rname := _room_name()
	var pulse := 0.5 + 0.5 * sin(time * 4.0)
	var plan := _plan()
	var indoor := Rect2()
	var first := true
	for k in plan:
		var r: Array = plan[k]
		var rr := Rect2(_map_pt(Vector2(r[0], r[1])), Vector2(r[2], r[3]) * map_z)
		minimap.draw_rect(rr, _plan_col(k))
		if not ROOMS[k]["out"]:
			minimap.draw_rect(rr, Color(1, 1, 1), false, 2.0)
			indoor = rr if first else indoor.merge(rr)
			first = false
	for v in _veranda():
		var vr := Rect2(_map_pt(Vector2(v[0], v[1])), Vector2(v[2], v[3]) * map_z)
		minimap.draw_rect(vr, C_VERANDA)
		indoor = vr if first else indoor.merge(vr)
		first = false
	if not first:
		minimap.draw_rect(indoor, Color(1, 1, 1), false, 4.0)
	# windows and open doors
	for w in _plan_windows():
		minimap.draw_line(_map_pt(w[0]), _map_pt(w[1]), Color(0.72, 0.88, 0.98), 5.0)
		minimap.draw_line(_map_pt(w[0]), _map_pt(w[1]), Color(0.25, 0.42, 0.58), 1.0)
	for d in _plan_doors():
		var mid: Vector2 = d[0]
		var along: Vector2 = d[1]
		var into: Vector2 = d[2]
		var w: float = d[3]
		var main: bool = d[5]
		var door_c := C_ACCENT.darkened(0.25) if main else Color(0.3, 0.24, 0.2)
		var hinge := mid - along * w / 2.0
		minimap.draw_line(_map_pt(hinge), _map_pt(mid + along * w / 2.0), d[4], 7.0 if main else 6.0)
		minimap.draw_line(_map_pt(hinge), _map_pt(hinge + into * w), door_c, 3.0 if main else 2.0)
		var a0 := into.angle()
		var a1 := a0 + signf(into.cross(along)) * PI / 2.0
		minimap.draw_arc(_map_pt(hinge), w * map_z, a0, a1, 12, Color(door_c, 0.75), 1.5 if main else 1.0, true)
	# labels
	var fs := int(clampf(map_z * 0.2, 8, 13))
	var ver := _veranda()
	if not ver.is_empty():
		var vr := Rect2(_map_pt(Vector2(ver[0][0], ver[0][1])), Vector2(ver[0][2], ver[0][3]) * map_z)
		var vs := font.get_string_size("Veranda", HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
		if vs.x < vr.size.x * 0.4 and vs.y < vr.size.y + 4:
			minimap.draw_string(font, Vector2(vr.position.x, vr.get_center().y + fs * 0.35), "Veranda",
				HORIZONTAL_ALIGNMENT_CENTER, vr.size.x, fs, Color(0.3, 0.22, 0.15, 0.8))
	for k in plan:
		var r: Array = plan[k]
		var rr := Rect2(_map_pt(Vector2(r[0], r[1])), Vector2(r[2], r[3]) * map_z)
		var label: String = k.replace(" Room", "").replace("Gymnastics", "Gym").replace("Swimming ", "")
		var tsz := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
		if tsz.x < rr.size.x - 4 and tsz.y < rr.size.y:
			minimap.draw_string(font, Vector2(rr.position.x, rr.get_center().y + fs * 0.35), label,
				HORIZONTAL_ALIGNMENT_CENTER, rr.size.x, fs, Color(0.15, 0.16, 0.18, 0.85))
	# highlight
	if plan.has(rname):
		var r: Array = plan[rname]
		var rr := Rect2(_map_pt(Vector2(r[0], r[1])), Vector2(r[2], r[3]) * map_z)
		minimap.draw_rect(rr, Color(C_ACCENT.r, C_ACCENT.g, C_ACCENT.b, 0.25 + 0.2 * pulse))
		minimap.draw_rect(rr.grow(1), C_ACCENT, false, 3.0)
	elif rname == "Outside":
		minimap.draw_rect(yard, Color(C_ACCENT.r, C_ACCENT.g, C_ACCENT.b, 0.12 + 0.12 * pulse))
		minimap.draw_rect(yard.grow(-2), C_ACCENT, false, 4.0)
	# header
	minimap.draw_rect(Rect2(0, 0, sz.x, 20), Color(0.12, 0.13, 0.15, 0.85))
	var head := "MAP  -  %s" % ("Outside" if rname == "Outside" else rname)
	minimap.draw_string(font, Vector2(8, 15), head, HORIZONTAL_ALIGNMENT_LEFT, sz.x - 16, 12, Color(1, 1, 1, 0.9))


# ================================================================ update

func _process(delta: float) -> void:
	time += delta
	for k in pop.keys():
		pop[k] -= delta
		if pop[k] <= 0.0:
			pop.erase(k)
	var alive: Array = []
	for p in particles:
		p["vel"] *= 1.0 - 3.0 * delta
		p["vel"] += Vector2(0, -20) * delta
		p["pos"] += p["vel"] * delta
		p["life"] -= delta
		if p["life"] > 0.0:
			alive.append(p)
	particles = alive
	if dirty:
		save_timer -= delta
		if save_timer <= 0.0:
			_save_game()
	minimap.visible = screen == "room" and not rooms_menu
	if minimap.visible:
		var t := _map_target()
		var f := 1.0 - exp(-6.0 * delta)
		map_c = map_c.lerp(t[0], f)
		map_z = lerpf(map_z, t[1], f)
		minimap.queue_redraw()
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED \
			or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if dirty:
			_save_game()


func _burst(at: Vector2) -> void:
	for i in 12:
		var a := randf() * TAU
		var speed := randf_range(40, 140)
		particles.append({
			"pos": at, "vel": Vector2(cos(a), sin(a) * 0.5) * speed,
			"size": randf_range(room_t * 0.08, room_t * 0.16),
			"color": Color(1, 0.97, 0.88) if i % 2 == 0 else Color(1.0, 0.85, 0.5),
			"life": randf_range(0.35, 0.7),
		})


# ================================================================ 3D-ish drawing

func _P(x: float, y: float, z: float) -> Vector2:
	return po + Vector2((x - y) * pt, (x + y) * pt * 0.5 - z * pt * ZS)


## Local point (inside the part list being drawn) to screen.
func _L(u: float, v: float, z: float) -> Vector2:
	return _P(_lx + _lc.x + (u - _lc.x) * _lk, _ly + _lc.y + (v - _lc.y) * _lk, _lz + z * _lk)


func _place_at(x: float, y: float, z: float, k := 1.0, center := Vector2.ZERO) -> void:
	_lx = x
	_ly = y
	_lz = z
	_lk = k
	_lc = center


func _set_room_proj() -> void:
	po = room_o
	pt = room_t


func _poly(pts: PackedVector2Array, c: Color, edge := true) -> void:
	c.a *= _alpha
	draw_colored_polygon(pts, c)
	if edge:
		var closed := pts.duplicate()
		closed.append(pts[0])
		draw_polyline(closed, Color(0, 0, 0, 0.07 * c.a), maxf(1.0, pt * 0.02), true)


func _shade(c: Color, side: int) -> Color:
	# side 0 = top, 1 = front-left (lit), 2 = front-right (shade)
	match side:
		0: return c.lightened(0.1)
		1: return c.darkened(0.04)
		_: return c.darkened(0.24)


## Draws a list of parts. Call _place_at first. w/d = footprint size before turning.
func _draw_parts(parts: Array, rot: int, w := 1.0, d := 1.0) -> void:
	var list: Array = []
	for p in parts:
		var b := _box_of(p)
		var c0 := _rot_pt(Vector2(b[0], b[1]), rot, w, d)
		var c1 := _rot_pt(Vector2(b[0] + b[3], b[1] + b[4]), rot, w, d)
		var mn := Vector2(minf(c0.x, c1.x), minf(c0.y, c1.y))
		var mx := Vector2(maxf(c0.x, c1.x), maxf(c0.y, c1.y))
		var key: float = (mn.x + mx.x) * 0.5 + (mn.y + mx.y) * 0.5 + float(b[2]) * 12.0
		list.append({"p": p, "mn": mn, "mx": mx, "key": key})
	list.sort_custom(func(a, b): return a["key"] < b["key"])
	for e in list:
		var p: Dictionary = e["p"]
		var mn: Vector2 = e["mn"]
		var mx: Vector2 = e["mx"]
		var c: Color = p["c"]
		var b := _box_of(p)
		var z0: float = b[2]
		var z1: float = z0 + float(b[5])
		if p.has("pyr"):
			var apex := _L((mn.x + mx.x) / 2.0, (mn.y + mx.y) / 2.0, z1)
			_poly(PackedVector2Array([_L(mn.x, mn.y, z0), _L(mx.x, mn.y, z0), apex]), c.lightened(0.05))
			_poly(PackedVector2Array([_L(mn.x, mn.y, z0), _L(mn.x, mx.y, z0), apex]), c.lightened(0.08))
			_poly(PackedVector2Array([_L(mn.x, mx.y, z0), _L(mx.x, mx.y, z0), apex]), c)
			_poly(PackedVector2Array([_L(mx.x, mn.y, z0), _L(mx.x, mx.y, z0), apex]), c.darkened(0.22))
		elif p.has("gab"):
			_draw_gable(p, mn, mx, z0, z1, rot)
		elif p.has("cyl"):
			_draw_cyl(p, mn, mx, z0, z1)
		elif p.has("ball"):
			var cen := _L((mn.x + mx.x) / 2.0, (mn.y + mx.y) / 2.0, (z0 + z1) / 2.0)
			var rad := (mx.x - mn.x) / 2.0 * pt * _lk * 1.25
			var cc := c
			cc.a *= _alpha
			draw_circle(cen, rad, cc.darkened(0.18))
			draw_circle(cen + Vector2(-rad * 0.12, -rad * 0.12), rad * 0.86, cc)
			draw_circle(cen + Vector2(-rad * 0.3, -rad * 0.32), rad * 0.45, cc.lightened(0.12))
		else:
			var tc: Color = p.get("tc", c)
			_poly(PackedVector2Array([_L(mn.x, mn.y, z1), _L(mx.x, mn.y, z1), _L(mx.x, mx.y, z1), _L(mn.x, mx.y, z1)]), _shade(tc, 0))
			_poly(PackedVector2Array([_L(mn.x, mx.y, z0), _L(mx.x, mx.y, z0), _L(mx.x, mx.y, z1), _L(mn.x, mx.y, z1)]), _shade(c, 1))
			_poly(PackedVector2Array([_L(mx.x, mn.y, z0), _L(mx.x, mx.y, z0), _L(mx.x, mx.y, z1), _L(mx.x, mn.y, z1)]), _shade(c, 2))
			for dd in p["d"]:
				_draw_decal(b, dd, rot, w, d)


func _draw_gable(p: Dictionary, mn: Vector2, mx: Vector2, z0: float, z1: float, rot: int) -> void:
	var c: Color = p["c"]
	var wc: Color = p["wc"]
	var axis: int = (int(p["axis"]) + rot) % 2
	if axis == 0:   # ridge runs along u (x)
		var vm := (mn.y + mx.y) / 2.0
		_poly(PackedVector2Array([_L(mn.x, mn.y, z0), _L(mx.x, mn.y, z0), _L(mx.x, vm, z1), _L(mn.x, vm, z1)]), c.lightened(0.1))
		_poly(PackedVector2Array([_L(mx.x, mn.y, z0), _L(mx.x, mx.y, z0), _L(mx.x, vm, z1)]), _shade(wc, 2))
		_poly(PackedVector2Array([_L(mn.x, mx.y, z0), _L(mx.x, mx.y, z0), _L(mx.x, vm, z1), _L(mn.x, vm, z1)]), c)
		draw_line(_L(mn.x, vm, z1), _L(mx.x, vm, z1), c.darkened(0.3), maxf(1.0, pt * 0.04))
	else:           # ridge runs along v (y)
		var um := (mn.x + mx.x) / 2.0
		_poly(PackedVector2Array([_L(mn.x, mn.y, z0), _L(mn.x, mx.y, z0), _L(um, mx.y, z1), _L(um, mn.y, z1)]), c.lightened(0.1))
		_poly(PackedVector2Array([_L(mn.x, mx.y, z0), _L(mx.x, mx.y, z0), _L(um, mx.y, z1)]), _shade(wc, 1))
		_poly(PackedVector2Array([_L(mx.x, mn.y, z0), _L(mx.x, mx.y, z0), _L(um, mx.y, z1), _L(um, mn.y, z1)]), c.darkened(0.22))
		draw_line(_L(um, mn.y, z1), _L(um, mx.y, z1), c.darkened(0.3), maxf(1.0, pt * 0.04))


func _draw_cyl(p: Dictionary, mn: Vector2, mx: Vector2, z0: float, z1: float) -> void:
	var c: Color = p["c"]
	var tc: Color = p["tc"]
	if tc.a == 0.0:
		tc = c.lightened(0.1)
	var cu := (mn.x + mx.x) / 2.0
	var cv := (mn.y + mx.y) / 2.0
	var r := (mx.x - mn.x) / 2.0
	var steps := 20
	var side_l := PackedVector2Array()
	var side_r := PackedVector2Array()
	# front half: angle -45 .. 135 degrees (in u/v space)
	for i in steps + 1:
		var a := deg_to_rad(-45.0 + 180.0 * i / steps)
		var q := _L(cu + cos(a) * r, cv + sin(a) * r, z0)
		if i <= steps / 2:
			side_r.append(q)
		if i >= steps / 2:
			side_l.append(q)
	for i in range(steps, -1, -1):
		var a := deg_to_rad(-45.0 + 180.0 * i / steps)
		var q := _L(cu + cos(a) * r, cv + sin(a) * r, z1)
		if i <= steps / 2:
			side_r.append(q)
		if i >= steps / 2:
			side_l.append(q)
	_poly(side_l, _shade(c, 1), false)
	_poly(side_r, _shade(c, 2), false)
	var top := PackedVector2Array()
	for i in 28:
		var a := TAU * i / 28.0
		top.append(_L(cu + cos(a) * r, cv + sin(a) * r, z1))
	_poly(top, tc, false)


func _draw_decal(b: Array, d: Array, rot: int, w: float, dpt: float) -> void:
	var face: String = d[0]
	var normal := Vector2.ZERO
	match face:
		"+v": normal = Vector2(0, 1)
		"-v": normal = Vector2(0, -1)
		"+u": normal = Vector2(1, 0)
		"-u": normal = Vector2(-1, 0)
	var shade := 1
	if face != "top":
		var rn := _rot_dir(normal, rot)
		if rn.x < 0.5 and rn.y < 0.5:
			return   # this side is facing away
		shade = 2 if rn.x > 0.5 else 1
	else:
		shade = 0
	var pts2: Array = []
	var s0: float = d[1]
	var t0: float = d[2]
	var s1: float = d[3]
	var t1: float = d[4]
	if d[6] == "o":
		for i in 20:
			var a := TAU * i / 20.0
			pts2.append(Vector2((s0 + s1) / 2.0 + cos(a) * (s1 - s0) / 2.0, (t0 + t1) / 2.0 + sin(a) * (t1 - t0) / 2.0))
	else:
		pts2 = [Vector2(s0, t0), Vector2(s1, t0), Vector2(s1, t1), Vector2(s0, t1)]
	var pts := PackedVector2Array()
	var u0: float = b[0]
	var v0: float = b[1]
	var z0: float = b[2]
	var bw: float = b[3]
	var bd: float = b[4]
	var h: float = b[5]
	for st in pts2:
		var s: float = st.x
		var t: float = st.y
		var q := Vector3.ZERO
		match face:
			"+v": q = Vector3(u0 + s * bw, v0 + bd, z0 + t * h)
			"-v": q = Vector3(u0 + (1 - s) * bw, v0, z0 + t * h)
			"+u": q = Vector3(u0 + bw, v0 + (1 - s) * bd, z0 + t * h)
			"-u": q = Vector3(u0, v0 + s * bd, z0 + t * h)
			_: q = Vector3(u0 + s * bw, v0 + t * bd, z0 + h)
		var r := _rot_pt(Vector2(q.x, q.y), rot, w, dpt)
		pts.append(_L(r.x, r.y, q.z))
	_poly(pts, _shade(d[5], shade), false)


## Sets the projection so a part list fits inside a rectangle.
func _fit_parts(parts: Array, r: Rect2, max_t: float = 1e9) -> void:
	po = Vector2.ZERO
	pt = 1.0
	_place_at(0, 0, 0)
	var bb := Rect2()
	var first := true
	for p in parts:
		var b := _box_of(p)
		for cx in [b[0], b[0] + b[3]]:
			for cy in [b[1], b[1] + b[4]]:
				for cz in [b[2], b[2] + b[5]]:
					var q := _L(cx, cy, cz)
					if first:
						bb = Rect2(q, Vector2.ZERO)
						first = false
					else:
						bb = bb.expand(q)
	var sc := minf(r.size.x / maxf(bb.size.x, 0.01), r.size.y / maxf(bb.size.y, 0.01))
	sc = minf(sc, max_t)
	pt = sc
	po = r.get_center() - bb.get_center() * sc


func _hash(x: float, y: float, k: float) -> float:
	return fposmod(sin(x * 12.9898 + y * 78.233 + k * 37.719) * 43758.5453, 1.0)


# ================================================================ house outsides

func _win(dec: Array, face: String, flen: float, fh: float, a0: float, z0: float, a1: float, z1: float) -> void:
	dec.append([face, a0 / flen, z0 / fh, a1 / flen, z1 / fh, C_BLACK.lightened(0.1), "r"])
	var m := 0.04
	dec.append([face, (a0 + m) / flen, (z0 + m) / fh, (a1 - m) / flen, (z1 - m) / fh, C_GLASS, "r"])
	dec.append([face, (a0 + m) / flen, (z0 + (z1 - z0) * 0.6) / fh, (a1 - m) / flen, (z1 - m) / fh, C_GLASS_HI, "r"])


func _door(dec: Array, face: String, flen: float, fh: float, a0: float, a1: float, h: float) -> void:
	dec.append([face, (a0 - 0.05) / flen, 0, (a1 + 0.05) / flen, (h + 0.05) / fh, C_BLACK.lightened(0.1), "r"])
	dec.append([face, a0 / flen, 0, a1 / flen, h / fh, C_WOOD_M, "r"])
	dec.append([face, (a1 - 0.08) / flen, h * 0.45 / fh, (a1 - 0.05) / flen, h * 0.6 / fh, C_STEEL, "r"])


## The house seen from outside, in footprint units (0..w, 0..d).
func _building_parts(id: String, wc: Color, rc: Color) -> Array:
	var trim := Color(0.95, 0.95, 0.93)
	var clad := Color(0.55, 0.38, 0.25)
	var glass_rail := Color(0.7, 0.82, 0.86, 0.4)
	match id:
		"mansion":
			var g: Array = []
			_win(g, "+v", 6, 1.4, 0.3, 0.12, 2.2, 1.25)
			_door(g, "+v", 6, 1.4, 2.75, 3.25, 1.05)
			_win(g, "+v", 6, 1.4, 3.8, 0.12, 5.7, 1.25)
			_win(g, "+u", 4, 1.4, 0.3, 0.12, 3.7, 1.25)
			var clad_dec := [["+v", 2.45 / 6.0, 0, 3.55 / 6.0, 1, clad, "r"]]
			var up: Array = []
			_win(up, "+v", 4, 1.3, 0.3, 0.15, 3.7, 1.15)
			_win(up, "+u", 3, 1.3, 0.3, 0.15, 1.3, 1.15)
			_win(up, "+u", 3, 1.3, 1.7, 0.15, 2.7, 1.15)
			return [
				_b(0, 0, 0, 6, 4, 1.4, wc, clad_dec + g),
				_b(-0.12, -0.12, 1.4, 6.24, 4.24, 0.12, trim),
				_b(0, 0, 1.52, 4, 3, 1.3, wc, up),
				_b(-0.12, -0.12, 2.82, 4.24, 3.24, 0.14, trim, [], {"tc": rc}),
				_b(0.0, 3.94, 1.52, 6.0, 0.04, 0.38, glass_rail),
				_b(5.94, 0.0, 1.52, 0.04, 3.94, 0.38, glass_rail),
				_b(2.55, 4.0, 0, 0.9, 0.35, 0.08, C_CONCRETE)]
		"house":
			var g: Array = []
			_win(g, "+v", 4, 1.3, 0.3, 0.2, 1.5, 1.1)
			_door(g, "+v", 4, 1.3, 1.85, 2.25, 1.0)
			_win(g, "+v", 4, 1.3, 2.6, 0.2, 3.7, 1.1)
			_win(g, "+u", 3, 1.3, 0.4, 0.2, 2.6, 1.1)
			var up: Array = []
			_win(up, "+v", 4, 1.2, 0.7, 0.1, 2.3, 1.05)
			_win(up, "+v", 4, 1.2, 2.8, 0.25, 3.6, 1.0)
			_win(up, "+u", 3, 1.2, 0.8, 0.25, 2.2, 1.0)
			return [
				_b(0, 0, 0, 4, 3, 1.3, wc, g),
				_b(0, 0, 1.3, 4, 3, 1.2, wc, up),
				_b(0.6, 3.0, 1.26, 1.8, 0.55, 0.06, C_WOOD_M),
				_b(0.6, 3.51, 1.32, 1.8, 0.04, 0.36, C_WOOD_D),
				_b(2.36, 3.0, 1.32, 0.04, 0.55, 0.36, C_WOOD_D),
				_gab(-0.15, -0.18, 2.5, 4.3, 3.36, 1.1, 0, rc, wc),
				_b(2.9, 0.55, 2.9, 0.3, 0.3, 0.9, Color(0.55, 0.36, 0.3)),
				_b(1.75, 3.0, 0, 0.9, 0.3, 0.06, C_CONCRETE)]
		"apartment":
			var g: Array = []
			var fh := 1.2
			var floors := 4
			var hh := fh * floors
			for f in floors:
				_win(g, "+u", 3, hh, 0.3, f * fh + 0.2, 1.3, f * fh + 1.0)
				_win(g, "+u", 3, hh, 1.7, f * fh + 0.2, 2.7, f * fh + 1.0)
				if f == 0:
					_win(g, "+v", 3, hh, 0.2, 0.2, 1.0, 1.0)
					_door(g, "+v", 3, hh, 1.25, 1.75, 0.95)
					_win(g, "+v", 3, hh, 2.0, 0.2, 2.8, 1.0)
				else:
					_win(g, "+v", 3, hh, 0.4, f * fh + 0.08, 2.6, f * fh + 1.0)
			var parts: Array = [_b(0, 0, 0, 3, 3, hh, wc, g)]
			for f in range(1, floors):
				parts.append(_b(0.3, 3.0, f * fh, 2.4, 0.5, 0.08, C_CONCRETE))
				parts.append(_b(0.3, 3.46, f * fh + 0.08, 2.4, 0.04, 0.42, glass_rail))
			parts.append(_b(-0.05, -0.05, hh, 3.1, 3.1, 0.15, trim, [], {"tc": rc}))
			parts.append(_b(0.5, 0.5, hh + 0.15, 0.8, 0.6, 0.35, C_METAL))
			parts.append(_b(1.0, 3.0, 1.05, 1.0, 0.4, 0.06, trim))
			return parts
		_:
			var g: Array = []
			_win(g, "+v", 3, 1.2, 0.25, 0.25, 1.15, 1.0)
			_door(g, "+v", 3, 1.2, 1.4, 1.8, 0.95)
			_win(g, "+v", 3, 1.2, 2.1, 0.25, 2.8, 1.0)
			_win(g, "+u", 2, 1.2, 0.4, 0.25, 1.6, 1.0)
			return [
				_b(0, 0, 0, 3, 2, 1.2, wc, g),
				_gab(-0.15, -0.15, 1.2, 3.3, 2.3, 0.75, 0, rc, wc),
				_b(1.2, 2.0, 0, 0.8, 0.4, 0.06, C_CONCRETE),
				_b(1.22, 2.32, 0.06, 0.05, 0.05, 1.0, C_WOOD_L),
				_b(1.93, 2.32, 0.06, 0.05, 0.05, 1.0, C_WOOD_L),
				_b(1.15, 2.0, 1.06, 0.9, 0.42, 0.06, rc)]


# ================================================================ drawing

func _draw() -> void:
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(view.x, 0), view, Vector2(0, view.y)]),
		PackedColorArray([Color(0.95, 0.95, 0.94), Color(0.95, 0.95, 0.94), Color(0.83, 0.85, 0.86), Color(0.83, 0.85, 0.86)]))
	if screen == "home":
		_draw_home()
	else:
		_draw_room()
		_draw_top_bar()
		_draw_palette()
		if rooms_menu:
			_draw_rooms_menu()
	for p in particles:
		var col: Color = p["color"]
		col.a = clampf(p["life"] * 2.0, 0.0, 0.9)
		draw_circle(p["pos"], p["size"], col)


func _draw_home() -> void:
	var fs := int(clampf(view.y * 0.085, 32, 80))
	var y := view.y * 0.13
	draw_string(font, Vector2(0, y), "BuildCraft Meena", HORIZONTAL_ALIGNMENT_CENTER, view.x, fs, C_INK)
	var sfs := int(fs * 0.38)
	draw_string(font, Vector2(0, y + sfs * 1.8), "Pick a house to decorate", HORIZONTAL_ALIGNMENT_CENTER, view.x, sfs, Color(0.4, 0.42, 0.46))

	for i in card_rects.size():
		var r: Rect2 = card_rects[i]
		_rbox(Rect2(r.position + Vector2(0, 8), r.size), Color(0, 0, 0, 0.08), 20)
		_rbox(r, Color(1, 1, 1), 20)
		var lfs := int(clampf(r.size.x * 0.085, 15, 30))
		var pic := Rect2(r.position + Vector2(r.size.x * 0.08, r.size.y * 0.06), Vector2(r.size.x * 0.84, r.size.y * 0.72))
		var h: Dictionary = HOUSES[i]
		var fp: Array = h["fp"]
		var ext: Array = h["ext"]
		var parts := _building_parts(h["id"], WALL_COLORS[ext[0]], ROOF_COLORS[ext[1]])
		var base := _b(-0.6, -0.6, -0.25, fp[2] + 1.2, fp[3] + 1.4, 0.25, Color(0.42, 0.58, 0.3), [], {"tc": Color(0.45, 0.62, 0.32)})
		var all := [base] + parts
		_fit_parts(all, pic)
		_draw_parts([base], 0)
		_draw_parts(parts, 0)
		draw_string(font, Vector2(r.position.x, r.end.y - lfs * 0.9), h["name"],
			HORIZONTAL_ALIGNMENT_CENTER, r.size.x, lfs, C_INK)


func _draw_room() -> void:
	_set_room_proj()
	var st := _cur()
	var n := _n()
	var out := _is_out()
	_place_at(0, 0, 0)

	# Base slab
	var slab := Color(0.3, 0.3, 0.32)
	if out:
		slab = Color(0.38, 0.3, 0.22)
	_draw_parts([_b(0, 0, -0.4, n, n, 0.4, slab)], 0)

	# Walls
	if not out:
		var wc: Color = WALL_COLORS[int(st["wall"])]
		var cap := Color(0.97, 0.97, 0.96)
		_draw_parts([_b(-0.12, -0.12, 0, 0.12, n + 0.12, WALL_H, wc, [], {"tc": cap})], 0)
		_draw_parts([_b(0, -0.12, 0, n, 0.12, WALL_H, wc, [], {"tc": cap})], 0)
		_wall_quad("R", 0, 0, n, 0.1, Color(0.96, 0.96, 0.95))
		_wall_quad("L", 0, 0, n, 0.1, Color(0.9, 0.9, 0.89))
		if tool["k"] == "window":
			# show which walls can take a window
			var glow := Color(C_ACCENT.r, C_ACCENT.g, C_ACCENT.b, 0.16 + 0.1 * sin(time * 4.0))
			for side in _outer_walls(house_i, _room_name()):
				_wall_quad(side, 0.05, 0.15, n - 0.05, WALL_H - 0.1, glow)
		var curtain: Color = CLOTH_COLORS[int(st["curtain"])]
		var wins: Dictionary = st["windows"]
		for key in wins:
			var seg := int((key as String).substr(1))
			if seg + int(wins[key]) <= n:
				_draw_window((key as String).substr(0, 1), seg, int(wins[key]), curtain)
		var frames: Dictionary = st["frames"]
		for key in frames:
			var side: String = (key as String).substr(0, 1)
			var seg := int((key as String).substr(1))
			if seg < n and _window_at(wins, side, seg) == "":
				_draw_frame(side, seg, int(frames[key]))

	# Floor
	var fl: String = st["floor"]
	for y in n:
		for x in n:
			_draw_floor_tile(x, y, fl)
	var carpets: Dictionary = st["carpet"]
	for idx in carpets:
		_draw_carpet(idx, carpets, n)

	# Soft shade where the floor meets the walls
	if not out:
		var dark := Color(0, 0, 0, 0.16)
		var clear := Color(0, 0, 0, 0)
		draw_polygon(PackedVector2Array([_P(0, 0, 0), _P(n, 0, 0), _P(n, 0.45, 0), _P(0, 0.45, 0)]),
			PackedColorArray([dark, dark, clear, clear]))
		draw_polygon(PackedVector2Array([_P(0, 0, 0), _P(0, n, 0), _P(0.45, n, 0), _P(0.45, 0, 0)]),
			PackedColorArray([dark, dark, clear, clear]))

	# Shadows
	var items: Dictionary = st["items"]
	for a in items:
		var it: Dictionary = items[a]
		var fp := _item_fp(it["id"], int(it["r"]))
		var x0: float = a % n
		var y0: float = a / n
		var tall: float = ITEMS[it["id"]]["zmax"]
		var off := clampf(tall * 0.12, 0.04, 0.25)
		draw_colored_polygon(PackedVector2Array([_P(x0 + 0.06 + off, y0 + 0.06, 0), _P(x0 + fp.x - 0.04 + off, y0 + 0.06, 0),
			_P(x0 + fp.x - 0.04 + off, y0 + fp.y - 0.04, 0), _P(x0 + 0.06 + off, y0 + fp.y - 0.04, 0)]), Color(0, 0, 0, 0.13))
		draw_colored_polygon(PackedVector2Array([_P(x0 + 0.1, y0 + 0.1, 0), _P(x0 + fp.x - 0.1, y0 + 0.1, 0),
			_P(x0 + fp.x - 0.1, y0 + fp.y - 0.1, 0), _P(x0 + 0.1, y0 + fp.y - 0.1, 0)]), Color(0, 0, 0, 0.1))
	if _is_outside():
		var fr := _fp_rect()
		var bh := _building_height() * 0.25
		draw_colored_polygon(PackedVector2Array([_P(fr.position.x, fr.position.y, 0), _P(fr.end.x + bh, fr.position.y, 0),
			_P(fr.end.x + bh, fr.end.y + 0.15, 0), _P(fr.position.x, fr.end.y + 0.15, 0)]), Color(0, 0, 0, 0.14))

	# Things and the house, back to front
	for o in _draw_order():
		if o["a"] == -1:
			var fr := _fp_rect()
			var hid: String = HOUSES[house_i]["id"]
			_place_at(fr.position.x, fr.position.y, 0)
			_draw_parts(_building_parts(hid, WALL_COLORS[int(st["wall"])], ROOF_COLORS[int(st["roof"])]), 0)
			continue
		var a: int = o["a"]
		var it: Dictionary = items[a]
		var def: Dictionary = ITEMS[it["id"]]
		var fp := _item_fp(it["id"], int(it["r"]))
		var k := 1.0
		if pop.has(a):
			k = 1.0 - 0.3 * (float(pop[a]) / 0.2)
		_place_at(a % n, a / n, 0, k, Vector2(fp.x / 2.0, fp.y / 2.0))
		_draw_parts(def["parts"], int(it["r"]), def["fw"], def["fd"])
		var tops: Dictionary = it["tops"]
		for t in tops:
			var top: Dictionary = tops[t]
			_place_at(t % n, t / n, float(def["surface"]), 1.0, Vector2(0.5, 0.5))
			_draw_parts(ITEMS[top["id"]]["parts"], int(top["r"]))


## Orders things (and the house) so that nearer ones are drawn last.
func _draw_order() -> Array:
	var n := _n()
	var objs: Array = []
	var items: Dictionary = _cur()["items"]
	for a in items:
		var it: Dictionary = items[a]
		var fp := _item_fp(it["id"], int(it["r"]))
		objs.append({"a": a, "r": Rect2(a % n, a / n, fp.x, fp.y)})
	if _is_outside():
		var fr := _fp_rect()
		objs.append({"a": -1, "r": Rect2(fr.position, fr.size)})
	var cnt := objs.size()
	var before: Array = []   # before[j] = list of i that must be drawn before j
	var indeg: Array = []
	for j in cnt:
		before.append([])
		indeg.append(0)
	for i in cnt:
		for j in cnt:
			if i == j:
				continue
			var ri: Rect2 = objs[i]["r"]
			var rj: Rect2 = objs[j]["r"]
			var behind := false
			if ri.end.x <= rj.position.x and ri.end.y > rj.position.y and rj.end.y > ri.position.y:
				behind = true
			elif ri.end.y <= rj.position.y and ri.end.x > rj.position.x and rj.end.x > ri.position.x:
				behind = true
			elif ri.end.x <= rj.position.x and ri.end.y <= rj.position.y:
				behind = true
			if behind:
				before[j].append(i)
				indeg[j] += 1
	var order: Array = []
	var done := {}
	var guard := 0
	while order.size() < cnt and guard < cnt * cnt + 5:
		guard += 1
		var best := -1
		var best_key := 1e9
		for j in cnt:
			if done.has(j) or indeg[j] > 0:
				continue
			var r: Rect2 = objs[j]["r"]
			var key := r.get_center().x + r.get_center().y
			if key < best_key:
				best_key = key
				best = j
		if best < 0:
			# a loop: take the farthest one left
			for j in cnt:
				if not done.has(j):
					var r: Rect2 = objs[j]["r"]
					var key := r.get_center().x + r.get_center().y
					if key < best_key:
						best_key = key
						best = j
		done[best] = true
		order.append(objs[best])
		for j in cnt:
			if before[j].has(best):
				indeg[j] -= 1
	return order


## Which window covers this wall segment: its key, or "".
func _window_at(wins: Dictionary, side: String, seg: int) -> String:
	for key in wins:
		if (key as String).substr(0, 1) == side:
			var a := int((key as String).substr(1))
			if seg >= a and seg < a + int(wins[key]):
				return key
	return ""


## A point on the inside of a back wall. a = along the wall, z = height.
func _wall_pt(side: String, a: float, z: float) -> Vector2:
	return _P(a, 0, z) if side == "R" else _P(0, a, z)


func _wall_quad(side: String, a0: float, z0: float, a1: float, z1: float, c: Color, edge := false) -> void:
	if side == "L":
		c = c.darkened(0.06)
	_poly(PackedVector2Array([_wall_pt(side, a0, z0), _wall_pt(side, a1, z0),
		_wall_pt(side, a1, z1), _wall_pt(side, a0, z1)]), c, edge)


## size 1 = single window (one tile wide), 2 = double window.
func _draw_window(side: String, k: int, size: int, curtain: Color) -> void:
	var a := float(k)
	var x0 := a + 0.2
	var x1 := a + size - 0.2
	_wall_quad(side, x0 - 0.06, 0.7, x1 + 0.06, 2.05, Color(0.97, 0.97, 0.96))
	_wall_quad(side, x0, 0.76, x1, 1.99, Color(0.72, 0.84, 0.9))
	_wall_quad(side, x0, 0.76, x1, 1.1, Color(0.55, 0.7, 0.5))
	_wall_quad(side, x0 + 0.1 * size, 1.4, x0 + 0.35 * size, 1.99, Color(0.82, 0.9, 0.94))
	if size > 1:
		_wall_quad(side, (x0 + x1) / 2.0 - 0.025, 0.76, (x0 + x1) / 2.0 + 0.025, 1.99, Color(0.97, 0.97, 0.96))
	_wall_quad(side, x0 - 0.1, 0.66, x1 + 0.1, 0.72, Color(0.9, 0.9, 0.89))
	# Curtains with folds
	for side_x in [x0 - 0.22, x1 - 0.12]:
		_wall_quad(side, side_x, 0.55, side_x + 0.34, 2.12, curtain)
		for f in 3:
			var fx: float = side_x + 0.06 + f * 0.1
			_wall_quad(side, fx, 0.55, fx + 0.035, 2.12, curtain.darkened(0.15))
	_wall_quad(side, x0 - 0.3, 2.12, x1 + 0.3, 2.16, C_BLACK.lightened(0.2))


func _draw_frame(side: String, k: int, pic: int) -> void:
	var a := float(k)
	_wall_quad(side, a + 0.2, 1.0, a + 0.8, 1.75, C_BLACK.lightened(0.15))
	_wall_quad(side, a + 0.24, 1.04, a + 0.76, 1.71, Color(0.97, 0.96, 0.94))
	_wall_quad(side, a + 0.3, 1.1, a + 0.7, 1.65, Color(0.78, 0.86, 0.9))
	match pic:
		0:
			_poly(PackedVector2Array([_wall_pt(side, a + 0.3, 1.1), _wall_pt(side, a + 0.7, 1.1),
				_wall_pt(side, a + 0.7, 1.3), _wall_pt(side, a + 0.5, 1.42), _wall_pt(side, a + 0.3, 1.28)]), Color(0.45, 0.58, 0.4), false)
			_wall_quad(side, a + 0.56, 1.48, a + 0.63, 1.56, Color(0.98, 0.85, 0.5))
		1:
			_wall_quad(side, a + 0.3, 1.1, a + 0.7, 1.65, Color(0.86, 0.8, 0.72))
			_wall_quad(side, a + 0.34, 1.2, a + 0.52, 1.5, Color(0.72, 0.45, 0.35))
			_wall_quad(side, a + 0.5, 1.3, a + 0.66, 1.58, Color(0.35, 0.45, 0.55))
		_:
			_wall_quad(side, a + 0.3, 1.1, a + 0.7, 1.65, Color(0.3, 0.42, 0.55))
			_wall_quad(side, a + 0.3, 1.1, a + 0.7, 1.25, Color(0.85, 0.78, 0.6))
			_wall_quad(side, a + 0.55, 1.45, a + 0.62, 1.53, Color(0.97, 0.95, 0.85))


func _floor_pts(x: float, y: float, z := 0.0) -> PackedVector2Array:
	return PackedVector2Array([_P(x, y, z), _P(x + 1, y, z), _P(x + 1, y + 1, z), _P(x, y + 1, z)])


func _quad(x0: float, y0: float, x1: float, y1: float, c: Color, z := 0.0) -> void:
	draw_colored_polygon(PackedVector2Array([_P(x0, y0, z), _P(x1, y0, z), _P(x1, y1, z), _P(x0, y1, z)]), c)


func _draw_floor_tile(x: int, y: int, fl: String) -> void:
	var lw := maxf(1.0, pt * 0.02)
	var h := _hash(x, y, 1)
	match fl:
		"wood", "oak":
			var base := Color(0.76, 0.6, 0.43) if fl == "wood" else Color(0.36, 0.25, 0.17)
			for p in 4:
				var v := 0.9 + 0.2 * _hash(x, y * 4 + p, 2)
				var c := Color(base.r * v, base.g * v, base.b * v)
				_quad(x, y + p * 0.25, x + 1, y + (p + 1) * 0.25, c)
				draw_line(_P(x, y + p * 0.25, 0), _P(x + 1, y + p * 0.25, 0), base.darkened(0.25), lw)
				var j := _hash(x, y * 4 + p, 3)
				draw_line(_P(x + j, y + p * 0.25, 0), _P(x + j, y + (p + 1) * 0.25, 0), base.darkened(0.25), lw)
		"marble", "chess":
			var c := Color(0.93, 0.92, 0.9).darkened(h * 0.04)
			if fl == "chess" and (x + y) % 2 == 1:
				c = Color(0.18, 0.18, 0.2).lightened(h * 0.05)
			_quad(x, y, x + 1, y + 1, c)
			var vein := Color(0.6, 0.6, 0.62, 0.35) if c.v > 0.5 else Color(0.5, 0.5, 0.55, 0.3)
			var a := _hash(x, y, 4)
			draw_polyline(PackedVector2Array([_P(x, y + a, 0), _P(x + 0.35, y + a * 0.6 + 0.2, 0),
				_P(x + 0.7, y + 1.0 - a * 0.7, 0), _P(x + 1, y + 0.5 * a + 0.3, 0)]), vein, lw)
			var cl := _floor_pts(x, y)
			cl.append(cl[0])
			draw_polyline(cl, Color(0.75, 0.75, 0.74, 0.6) if c.v > 0.5 else Color(0.1, 0.1, 0.1, 0.6), lw)
		"paving":
			for q in 4:
				var qx := x + (q % 2) * 0.5
				var qy := y + (q / 2) * 0.5
				var v := 0.92 + 0.1 * _hash(x * 2 + q, y, 5)
				_quad(qx, qy, qx + 0.5, qy + 0.5, Color(0.74 * v, 0.73 * v, 0.7 * v))
			_quad(x, y + 0.49, x + 1, y + 0.51, Color(0.55, 0.55, 0.53))
			_quad(x + 0.49, y, x + 0.51, y + 1, Color(0.55, 0.55, 0.53))
		_:
			var g := Color(0.42, 0.6, 0.29).darkened(h * 0.08)
			_quad(x, y, x + 1, y + 1, g)
			for i in 7:
				var gx := _hash(x, y, 10 + i)
				var gy := _hash(x, y, 20 + i)
				var col := g.lightened(0.12) if i % 2 == 0 else g.darkened(0.12)
				_quad(x + gx * 0.85, y + gy * 0.85, x + gx * 0.85 + 0.12, y + gy * 0.85 + 0.08, col)


func _draw_carpet(idx: int, carpets: Dictionary, n: int) -> void:
	var x := idx % n
	var y := idx / n
	var v: int = carpets[idx]
	var lw := maxf(1.5, pt * 0.05)
	var same := func(dx: int, dy: int) -> bool:
		var nx := x + dx
		var ny := y + dy
		return nx >= 0 and ny >= 0 and nx < n and ny < n and carpets.get(ny * n + nx, -1) == v
	if v == POOL:
		var water := Color(0.33, 0.64, 0.8)
		_quad(x, y, x + 1, y + 1, water)
		# the pool's inside walls, seen over the back edges
		if not same.call(0, -1):
			_quad(x, y, x + 1, y + 0.16, Color(0.62, 0.8, 0.86))
		if not same.call(-1, 0):
			_quad(x, y, x + 0.12, y + 1, Color(0.7, 0.85, 0.9))
		var wave := Color(1, 1, 1, 0.35)
		var o := 0.08 * sin(time * 1.5 + x * 0.7 + y)
		draw_line(_P(x + 0.15, y + 0.35 + o, 0), _P(x + 0.55, y + 0.35 + o, 0), wave, lw * 0.5)
		draw_line(_P(x + 0.45, y + 0.75 - o, 0), _P(x + 0.85, y + 0.75 - o, 0), wave, lw * 0.5)
		var coping := Color(0.88, 0.87, 0.84)
		var cw := 0.07
		if not same.call(0, -1):
			_quad(x - cw, y - cw, x + 1 + cw, y, coping)
		if not same.call(-1, 0):
			_quad(x - cw, y - cw, x, y + 1 + cw, coping)
		if not same.call(1, 0):
			_quad(x + 1, y - cw, x + 1 + cw, y + 1 + cw, coping)
		if not same.call(0, 1):
			_quad(x - cw, y + 1, x + 1 + cw, y + 1 + cw, coping)
		return
	if v == STONE:
		_quad(x, y, x + 1, y + 1, Color(0.66, 0.63, 0.58))
		for q in 4:
			var qx := x + (q % 2) * 0.5 + 0.05 + _hash(x, y, q) * 0.04
			var qy := y + (q / 2) * 0.5 + 0.05 + _hash(y, x, q) * 0.04
			var c := Color(0.82, 0.8, 0.76).darkened(_hash(x + q, y, 9) * 0.12)
			_quad(qx, qy, qx + 0.4, qy + 0.4, c)
		return
	var c: Color = CLOTH_COLORS[v]
	_quad(x, y, x + 1, y + 1, c)
	# subtle weave
	for i in 3:
		var f := 0.25 + i * 0.25
		draw_line(_P(x, y + f, 0), _P(x + 1, y + f, 0), Color(c.darkened(0.08), 0.5), lw * 0.4)
	# border band and fringe where the rug ends
	var band := c.darkened(0.25) if v != 0 else Color(0.75, 0.72, 0.66)
	var bw := 0.09
	if not same.call(0, -1):
		_quad(x, y + 0.05, x + 1, y + 0.05 + bw, band)
	if not same.call(-1, 0):
		_quad(x + 0.05, y, x + 0.05 + bw, y + 1, band)
	if not same.call(1, 0):
		_quad(x + 0.95 - bw, y, x + 0.95, y + 1, band)
	if not same.call(0, 1):
		_quad(x, y + 0.95 - bw, x + 1, y + 0.95, band)


func _draw_top_bar() -> void:
	_button(btn_home, Color(1, 1, 1))
	_house_icon(btn_home)
	_button(btn_prev, Color(1, 1, 1))
	_arrow(btn_prev, -1)
	_button(btn_next, Color(1, 1, 1))
	_arrow(btn_next, 1)
	_button(btn_title, Color(1, 1, 1))
	var fs := int(btn_title.size.y * 0.4)
	draw_string(font, Vector2(btn_title.position.x, btn_title.position.y + btn_title.size.y * 0.55), _room_name(),
		HORIZONTAL_ALIGNMENT_CENTER, btn_title.size.x, fs, C_INK)
	var sfs := int(fs * 0.5)
	var sub := "%s  -  %d of %d  -  tap for all rooms" % [HOUSES[house_i]["name"], room_i + 1, HOUSES[house_i]["rooms"].size()]
	draw_string(font, Vector2(btn_title.position.x, btn_title.end.y - sfs * 0.5), sub,
		HORIZONTAL_ALIGNMENT_CENTER, btn_title.size.x, sfs, Color(0.45, 0.47, 0.5))


func _draw_palette() -> void:
	var top := view.y - pal_h
	draw_rect(Rect2(0, top, view.x, pal_h), Color(0.97, 0.97, 0.96, 0.96))
	draw_rect(Rect2(0, top, view.x, 1), Color(0, 0, 0, 0.08))
	var tabs := _tabs()
	for i in tab_rects.size():
		var r: Rect2 = tab_rects[i]
		var sel: bool = tabs[i] == tab
		_rbox(r, C_INK if sel else Color(1, 1, 1), r.size.y / 2.0)
		var fs := int(clampf(minf(r.size.y * 0.42, r.size.x * 0.15), 11, 24))
		draw_string(font, Vector2(r.position.x, r.get_center().y + fs * 0.35), tabs[i],
			HORIZONTAL_ALIGNMENT_CENTER, r.size.x, fs, Color.WHITE if sel else C_INK)

	var st := _cur()
	for tr in tool_rects:
		var r: Rect2 = tr["r"]
		var t: Dictionary = tr["tool"]
		var sel := false
		match t["k"]:
			"wall", "curtain", "roof": sel = int(st[t["k"]]) == int(t["v"])
			"floor": sel = st["floor"] == t["v"]
			_: sel = t["k"] == tool["k"] and str(t["v"]) == str(tool["v"])
		if sel:
			_rbox(r.grow(4), C_ACCENT, 16)
		_rbox(r, Color(1, 1, 1), 13)
		var icon := Rect2(r.position + r.size * Vector2(0.1, 0.06), r.size * Vector2(0.8, 0.66))
		var label := ""
		match t["k"]:
			"item":
				var def: Dictionary = ITEMS[t["v"]]
				_fit_parts(def["parts"], icon, r.size.x * 0.4)
				_draw_parts(def["parts"], 0, def["fw"], def["fd"])
				label = def["name"]
			"frame":
				_icon_frame(icon)
				label = "Photo Frame"
			"window":
				_icon_window(icon, int(t["v"]))
				label = "Single" if int(t["v"]) == 1 else "Double"
			"wall":
				_icon_wall(icon, WALL_COLORS[int(t["v"])])
				label = COLOR_NAMES[int(t["v"])]
			"roof":
				var rp := [_gab(0, 0, 0, 1.4, 1, 0.6, 0, ROOF_COLORS[int(t["v"])], Color(0.94, 0.93, 0.9))]
				_fit_parts(rp, icon)
				_draw_parts(rp, 0)
				label = ROOF_NAMES[int(t["v"])]
			"floor":
				_icon_floor(icon, t["v"])
				label = FLOOR_NAMES[t["v"]]
			"carpet":
				_icon_carpet(icon, int(t["v"]))
				var cv := int(t["v"])
				label = "Pool" if cv == POOL else ("Stone" if cv == STONE else COLOR_NAMES[cv])
			"curtain":
				_icon_curtain(icon, CLOTH_COLORS[int(t["v"])])
				label = COLOR_NAMES[int(t["v"])]
			"erase":
				_icon_eraser(icon)
				label = "Eraser"
			"turn":
				_icon_turn(icon)
				label = "Turn"
		var fs := int(clampf(r.size.x * 0.12, 10, 16))
		draw_string(font, Vector2(r.position.x + 2, r.end.y - fs * 0.55), label,
			HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 4, fs, Color(0.35, 0.37, 0.4))

	if btn_page_prev.size.x > 0:
		_button(btn_page_prev, Color(1, 1, 1))
		_arrow(btn_page_prev, -1)
		_button(btn_page_next, Color(1, 1, 1))
		_arrow(btn_page_next, 1)


func _draw_rooms_menu() -> void:
	draw_rect(Rect2(Vector2.ZERO, view), Color(0.1, 0.11, 0.13, 0.6))
	var names: Array = HOUSES[house_i]["rooms"]
	var fs := 22
	if not menu_rects.is_empty():
		fs = int(clampf((menu_rects[0] as Rect2).size.y * 0.33, 13, 22))
	draw_string(font, Vector2(0, top_h + 28), "Pick a room", HORIZONTAL_ALIGNMENT_CENTER, view.x, 28, Color.WHITE)
	for i in menu_rects.size():
		var r: Rect2 = menu_rects[i]
		var out: bool = ROOMS[names[i]]["out"]
		var col := Color(1, 1, 1) if not out else Color(0.86, 0.92, 0.82)
		if i == room_i:
			col = C_ACCENT
		_rbox(r, col, 12)
		draw_string(font, Vector2(r.position.x, r.get_center().y + fs * 0.35), names[i],
			HORIZONTAL_ALIGNMENT_CENTER, r.size.x, fs, C_INK)


# ================================================================ icons

func _icon_frame(r: Rect2) -> void:
	var f := Rect2(r.get_center() - Vector2(r.size.y * 0.38, r.size.y * 0.34), Vector2(r.size.y * 0.76, r.size.y * 0.68))
	draw_rect(f, C_BLACK.lightened(0.15))
	var m := f.grow(-f.size.x * 0.06)
	draw_rect(m, Color(0.97, 0.96, 0.94))
	var p := m.grow(-m.size.x * 0.1)
	draw_rect(p, Color(0.78, 0.86, 0.9))
	draw_rect(Rect2(p.position.x, p.end.y - p.size.y * 0.35, p.size.x, p.size.y * 0.35), Color(0.45, 0.58, 0.4))


func _icon_window(r: Rect2, size: int) -> void:
	var h := r.size.y * 0.72
	var w := h * (0.55 if size == 1 else 1.1)
	var f := Rect2(r.get_center() - Vector2(w, h) / 2.0, Vector2(w, h))
	draw_rect(f, Color(0.97, 0.97, 0.96))
	draw_rect(f, Color(0.7, 0.7, 0.68), false, 1.5)
	var g := f.grow(-h * 0.07)
	draw_rect(g, Color(0.72, 0.84, 0.9))
	draw_rect(Rect2(g.position.x, g.end.y - g.size.y * 0.28, g.size.x, g.size.y * 0.28), Color(0.55, 0.7, 0.5))
	if size > 1:
		draw_rect(Rect2(g.get_center().x - 1.5, g.position.y, 3, g.size.y), Color(0.97, 0.97, 0.96))


func _icon_wall(r: Rect2, c: Color) -> void:
	var parts := [_b(-0.12, -0.12, 0, 0.12, 1.6, 1.3, c, [], {"tc": Color(0.97, 0.97, 0.96)}),
		_b(0, -0.12, 0, 1.5, 0.12, 1.3, c, [], {"tc": Color(0.97, 0.97, 0.96)})]
	_fit_parts(parts, r)
	_draw_parts([parts[0]], 0)
	_draw_parts([parts[1]], 0)


func _icon_floor(r: Rect2, fl: String) -> void:
	pt = minf(r.size.x / 4.0, r.size.y / 2.0)
	po = r.get_center() - Vector2(0, pt)
	for y in 2:
		for x in 2:
			_draw_floor_tile(x, y, fl)


func _icon_carpet(r: Rect2, v: int) -> void:
	pt = minf(r.size.x / 4.0, r.size.y / 2.0)
	po = r.get_center() - Vector2(0, pt)
	var c := {}
	for i in 4:
		c[i] = v
	for i in 4:
		_draw_carpet(i, c, 2)


func _icon_curtain(r: Rect2, c: Color) -> void:
	var w := r.size.y * 0.9
	var x0 := r.get_center().x - w / 2.0
	var y0 := r.position.y + r.size.y * 0.05
	draw_rect(Rect2(x0 + w * 0.15, y0 + w * 0.1, w * 0.7, w * 0.72), Color(0.72, 0.84, 0.9))
	draw_rect(Rect2(x0, y0, w, w * 0.05), C_BLACK.lightened(0.2))
	for xx in [x0 + w * 0.02, x0 + w * 0.68]:
		draw_rect(Rect2(xx, y0 + w * 0.05, w * 0.3, w * 0.88), c)
		for f in 3:
			draw_rect(Rect2(xx + w * (0.05 + f * 0.09), y0 + w * 0.05, w * 0.03, w * 0.88), c.darkened(0.15))


func _icon_eraser(r: Rect2) -> void:
	var e := Rect2(r.get_center() - r.size * Vector2(0.36, 0.18), r.size * Vector2(0.72, 0.36))
	_rbox(e, Color(0.95, 0.7, 0.68), 6)
	_rbox(Rect2(e.position, Vector2(e.size.x * 0.38, e.size.y)), Color(0.45, 0.55, 0.7), 6)


func _icon_turn(r: Rect2) -> void:
	var c := r.get_center()
	var rad := minf(r.size.x, r.size.y) * 0.3
	draw_arc(c, rad, -PI * 0.1, PI * 1.5, 24, C_INK, rad * 0.22, true)
	var tip := c + Vector2(0, -rad)
	draw_colored_polygon(PackedVector2Array([tip + Vector2(rad * 0.42, 0), tip + Vector2(-rad * 0.15, -rad * 0.38),
		tip + Vector2(-rad * 0.15, rad * 0.38)]), C_INK)


func _house_icon(r: Rect2) -> void:
	var c := r.get_center()
	var s := r.size.y * 0.26
	draw_rect(Rect2(c.x - s * 0.8, c.y - s * 0.1, s * 1.6, s * 1.1), C_INK)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 1.15, -s * 0.05), c + Vector2(0, -s * 1.1),
		c + Vector2(s * 1.15, -s * 0.05)]), C_INK)
	draw_rect(Rect2(c.x - s * 0.22, c.y + s * 0.35, s * 0.44, s * 0.65), Color(1, 1, 1))


# ================================================================ small helpers

func _rbox(r: Rect2, col: Color, radius: float) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(int(radius))
	sb.anti_aliasing = true
	draw_style_box(sb, r)


func _button(r: Rect2, col: Color) -> void:
	_rbox(Rect2(r.position + Vector2(0, 3), r.size), Color(0, 0, 0, 0.08), 14)
	_rbox(r, col, 14)


func _arrow(r: Rect2, dir: int) -> void:
	var c := r.get_center()
	var s := minf(r.size.x, r.size.y) * 0.2
	var pts := PackedVector2Array([
		c + Vector2(s * dir, 0), c + Vector2(-s * dir, -s), c + Vector2(-s * dir, s)])
	draw_colored_polygon(pts, C_INK)


# ================================================================ sound

func _make_sounds() -> void:
	for i in 4:
		var pl := AudioStreamPlayer.new()
		add_child(pl)
		players.append(pl)
	snd_place = _tone([520.0, 780.0], 0.12, 0.3)
	snd_remove = _tone([420.0, 300.0], 0.12, 0.25)
	snd_click = _tone([900.0], 0.04, 0.15)
	snd_turn = _tone([500.0, 600.0, 700.0], 0.12, 0.25)
	snd_bump = _tone([200.0, 180.0], 0.12, 0.3)


func _play(s: AudioStream) -> void:
	if s == null or players.is_empty():
		return
	var pl: AudioStreamPlayer = players[player_i]
	player_i = (player_i + 1) % players.size()
	pl.stream = s
	pl.play()


## Builds a tiny beep sound: plays each frequency in turn.
func _tone(freqs: Array, dur: float, vol: float) -> AudioStreamWAV:
	var rate := 22050
	var n := int(rate * dur)
	var seg_len := maxi(1, n / freqs.size())
	var data := PackedByteArray()
	data.resize(n * 2)
	var phase := 0.0
	for i in n:
		var seg := mini_i(i / seg_len, freqs.size() - 1)
		var f: float = freqs[seg]
		phase += TAU * f / rate
		var in_seg := float(i - seg * seg_len) / seg_len
		var env := clampf(1.0 - in_seg, 0.0, 1.0) * clampf(in_seg * 20.0, 0.0, 1.0)
		var v := sin(phase) * env * vol
		data.encode_s16(i * 2, int(v * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = data
	return w
