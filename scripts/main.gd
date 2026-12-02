extends Control

## 城堡外壳：顶栏 + 左侧导航 + 3×3 房间 + 记事/目标；训练场沿用熟练度面板。
## 只做界面，数值与存档都在 game.gd。

const Game := preload("res://scripts/game.gd")
const PixelIcon := preload("res://scripts/pixel_icon.gd")
const ExpeditionMap := preload("res://scripts/expedition_map.gd")

const BG := Color("#070609")
const TOP_BG := Color("#121016")
const NAV_BG := Color("#0a090d")
const PANEL := Color("#171319")
const PANEL2 := Color("#1c1820")
const PANEL_EMPTY := Color("#0c0a0f")
const LINE := Color("#2e2820")
const LINE_SOFT := Color("#241f27")
const GOLD := Color("#c2a05c")
const GOLD_HI := Color("#e3c07a")
const GOLD_DIM := Color("#6d5a37")
const TEXT := Color("#b6ab97")
const TEXT_DIM := Color("#8d8475")
const DIM := Color("#7d7466")
const FAINT := Color("#575045")
const BLOOD := Color("#9a3a33")
const MOSS := Color("#61744a")
const TITLE := Color("#d9c9a6")

const ICONS := {
	"sword": [
		".......##.......", ".......##.......", ".......##.......", ".......##.......",
		".......##.......", ".......##.......", ".......##.......", ".......##.......",
		"....########....", ".......##.......", ".......##.......", ".......##.......",
		".......##.......", "......####......", "................", "................",
	],
	"paw": [
		"................", "....##....##....", "...####..####...", "...####..####...",
		"....##....##....", "................", "......####......", ".....######.....",
		"....########....", "....########....", ".....######.....", "......####......",
		"................", "................", "................", "................",
	],
	"anvil": [
		"................", "................", "...##########...", "..############..",
		"..############..", ".....######.....", "......####......", "......####......",
		"......####......", ".....######.....", "....########....", "................",
		"................", "................", "................", "................",
	],
	"flask": [
		".......##.......", ".......##.......", ".......##.......", "......####......",
		"......####......", ".....######.....", "....########....", "...##########...",
		"...##########...", "...##########...", "...##########...", "....########....",
		".....######.....", "................", "................", "................",
	],
	"shield": [
		"..############..", "..############..", "..############..", "..############..",
		"..############..", "..############..", "..############..", "..############..",
		"..############..", "...##########...", "....########....", ".....######.....",
		"......####......", ".......##.......", "................", "................",
	],
	"gate": [
		"..############..", "..#..........#..", "..#..........#..", "..#..........#..",
		"..#...####...#..", "..#..######..#..", "..#..######..#..", "..#..######..#..",
		"..#..######..#..", "..#..######..#..", "..#..######..#..", "..#..######..#..",
		"..#..........#..", "..############..", "................", "................",
	],
	"tower": [
		".....#....#.....", ".....#....#.....", ".....#....#.....", "....########....",
		"....#......#....", "....#..##..#....", "....#..##..#....", "....#..##..#....",
		"....#..##..#....", "....#..##..#....", "....#..##..#....", "....#..##..#....",
		"....########....", "................", "................", "................",
	],
	"map": [
		".......##.......", "......####......", ".....######.....", "....########....",
		"...##########...", "..####....####..", "..###......###..", "..##........##..",
		"..##........##..", "..###......###..", "..####....####..", "...##########...",
		"....########....", ".....######.....", "......####......", ".......##.......",
	],
	"helm": [
		"....########....", "...##########...", "..############..", "..####....####..",
		"..####....####..", "..############..", "..############..", "..############..",
		"..####....####..", "..####....####..", "..####....####..", "...##########...",
		"....########....", "................", "................", "................",
	],
	"book": [
		"................", "..####....####..", "..####....####..", "..####....####..",
		"..####....####..", "..####....####..", "..####....####..", "..####....####..",
		"..####....####..", "..####....####..", "..####....####..", "..####....####..",
		"..############..", "................", "................", "................",
	],
	"food": [
		".......##.......", "......####......", ".....##..##.....", "....##....##....",
		"...##..##..##...", "..##...##...##..", "..##...##...##..", "...##..##..##...",
		"....##.##.##....", ".....######.....", ".......##.......", ".......##.......",
		".......##.......", "......####......", "................", "................",
	],
	"coin": [
		".....######.....", "...##########...", "..############..", "..###..##..###..",
		"..##...##...##..", "..##...##...##..", "..##...##...##..", "..###..##..###..",
		"..############..", "...##########...", ".....######.....", "................",
		"................", "................", "................", "................",
	],
	"wood": [
		"................", "................", "...##########...", "..############..",
		"..###......###..", "..##........##..", "..###......###..", "..############..",
		"...##########...", "................", "................", "................",
		"................", "................", "................", "................",
	],
	"ore": [
		"................", "................", "......####......", ".....######.....",
		"....########....", "...###..#####...", "..###....#####..", "..####....####..",
		"..#####...####..", "..###########...", "...#########....", "....#######.....",
		".....#####......", "................", "................", "................",
	],
}

const ROOMS := [
	{"id": "training", "name": "训 练 场", "icon": "sword"},
	{"id": "hunt", "name": "猎 场", "icon": "paw"},
	{"id": "workshop", "name": "工 坊", "icon": "anvil"},
	{"id": "altar", "name": "祭 坛", "icon": "flask"},
	{"id": "barracks", "name": "兵 营", "icon": "shield"},
	{"id": "gate", "name": "城 门", "icon": "gate"},
	{"id": "empty1", "name": "空 地", "icon": "", "empty": true},
	{"id": "empty2", "name": "空 地", "icon": "", "empty": true},
	{"id": "empty3", "name": "空 地", "icon": "", "empty": true},
]

const NAV := [
	{"id": "castle", "name": "城堡", "icon": "tower"},
	{"id": "training", "name": "训练", "icon": "sword"},
	{"id": "expedition", "name": "出征", "icon": "map"},
	{"id": "heroes", "name": "英雄", "icon": "helm"},
	{"id": "codex", "name": "图鉴", "icon": "book"},
]

var game := Game.new()
var view := "castle"
var shot_path := ""
var click_at := Vector2(-1, -1)
var start_view := ""
var frames := 0
var save_timer := 0.0
var notice_text := ""
var notice_time := 0.0
var flash := {}

var castle_view: Control
var training_view: Control
var hunt_view: Control
var expedition_view: Control
var exp_map: Control
var exp_card: VBoxContainer
var exp_food: Label
var exp_progress: Label
var exp_supply: Label
var exp_hint: Label
var exp_stamp := ""
var exp_choice_buttons: Array[Button] = []
var exp_choice_data: Array[Dictionary] = []
var exp_advance: Button
var exp_advance_cost := false
var exp_start: Button
var hunt_rate: Label
var hunt_level: Label
var hunt_next: Label
var hunt_cost: Label
var hunt_upgrade: Button
var hunt_pips: Array[ColorRect] = []
var hunt_food: Label
var hunt_prod: Label
var hunt_drain: Label
var hunt_net: Label
var hunt_hint: Label
var hunt_formula: Label
var preview_labels := {}
var hunt_table: Array[Dictionary] = []
var hunt_log_rows: Array[Dictionary] = []
var content: Control
var grid_holder: Control
var rooms: Array[Control] = []
var room_nodes := {}
var nav_nodes := {}

var food_label: Label
var silver_label: Label
var wood_label: Label
var ore_label: Label
var food_delta: Label
var day_label: Label

var log_box: VBoxContainer
var log_stamp := ""
var log_day: Label
var goal_count: Label
var goal_bar: ProgressBar
var goal_tip: Label
var castle_hint: Label
var training_hint: Label

var rows := {}
var effect_label: Label
var training_foot_left: Label
var breath_name: Label
var breath_tag: Label
var breath_reqs := {}
var stat_food: Label
var stat_produce: Label
var stat_drain: Label
var stat_net: Label

func _ready() -> void:
	_build_theme()
	game.load_balance()
	game.load_game()
	if game.log_entries.is_empty():
		game.seed_log()
	_build_ui()
	_parse_args()
	_show_view(start_view if start_view != "" else "castle")

func _parse_args() -> void:
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--shot" and i + 1 < args.size():
			shot_path = args[i + 1]
		if args[i] == "--click" and i + 2 < args.size():
			click_at = Vector2(float(args[i + 1]), float(args[i + 2]))
		if args[i] == "--view" and i + 1 < args.size():
			start_view = args[i + 1]

func _build_theme() -> void:
	var font: Font = load("res://assets/fonts/cjk.otf")
	if font == null:
		push_warning("中文字体没加载上，界面会是方块")
	var theme := Theme.new()
	theme.default_font = font
	theme.default_font_size = 14
	self.theme = theme

# ---------------------------------------------------------------- 通用

func _panel(bg: Color, border := Color.TRANSPARENT, bw := 0, l := 0.0, t := 0.0, r := 0.0, b := 0.0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	if bw > 0:
		sb.border_color = border
		sb.set_border_width_all(bw)
	sb.content_margin_left = l
	sb.content_margin_top = t
	sb.content_margin_right = r
	sb.content_margin_bottom = b
	return sb

func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _icon(name: String, px: int, color: Color) -> Control:
	var ic := PixelIcon.new()
	ic.custom_minimum_size = Vector2(px, px)
	ic.size = Vector2(px, px)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.setup(ICONS.get(name, ICONS["sword"]), color)
	return ic

func _glow(size: int) -> TextureRect:
	var grad := Gradient.new()
	grad.set_color(0, Color(0.76, 0.63, 0.36, 0.055))
	grad.set_color(1, Color(0.76, 0.63, 0.36, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = size
	tex.height = size
	var tr := TextureRect.new()
	tr.texture = tex
	tr.custom_minimum_size = Vector2(size, size)
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr

func _hline(color := LINE, height := 1) -> ColorRect:
	var line := ColorRect.new()
	line.color = color
	line.custom_minimum_size = Vector2(0, height)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return line

func _spacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

func _num(v: float) -> String:
	var n := int(round(v))
	var s := str(abs(n))
	var out := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		out = s[i] + out
		count += 1
		if count % 3 == 0 and i > 0:
			out = "," + out
	return ("-" if n < 0 else "") + out

func _cn(n: int) -> String:
	var chars := ["零", "一", "二", "三", "四", "五", "六"]
	return chars[n] if n >= 0 and n < chars.size() else str(n)

# ---------------------------------------------------------------- 顶栏 / 导航

func _build_ui() -> void:
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	grad.colors = PackedColorArray([Color("#15121a"), Color("#0a080c"), Color("#060508")])
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill_from = Vector2(0.5, 0.0)
	gtex.fill_to = Vector2(0.5, 1.0)
	gtex.width = 8
	gtex.height = 256
	var bg := TextureRect.new()
	bg.texture = gtex
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	_build_top()
	_build_nav()

	content = Control.new()
	content.set_anchors_preset(Control.PRESET_FULL_RECT)
	content.offset_left = 76
	content.offset_top = 56
	add_child(content)

	_build_castle()
	_build_training()
	_build_hunt()
	_build_expedition()

func _build_top() -> void:
	var bar := Panel.new()
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.offset_bottom = 56
	var sb := _panel(TOP_BG)
	sb.border_width_bottom = 1
	sb.border_color = LINE
	bar.add_theme_stylebox_override("panel", sb)
	add_child(bar)

	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 20)
	m.add_theme_constant_override("margin_right", 18)
	bar.add_child(m)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	m.add_child(h)

	h.add_child(_label("黑 水 谷", 19, TITLE))

	day_label = _label("第 1 日 · 薄雾", 10, GOLD_DIM)
	day_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(day_label)

	h.add_child(_spacer())

	var food_box := _res_box("food", 16)
	food_label = food_box["value"]
	food_delta = food_box["delta"]
	h.add_child(food_box["root"])

	var silver_box := _res_box("coin", 16)
	silver_label = silver_box["value"]
	h.add_child(silver_box["root"])

	var wood_box := _res_box("wood", 16)
	wood_label = wood_box["value"]
	h.add_child(wood_box["root"])

	var ore_box := _res_box("ore", 16)
	ore_label = ore_box["value"]
	h.add_child(ore_box["root"])

func _res_box(icon_name: String, px: int) -> Dictionary:
	var root := HBoxContainer.new()
	root.add_theme_constant_override("separation", 7)
	root.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	var ic := _icon(icon_name, px, GOLD_DIM)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	root.add_child(ic)

	var value := _label("0", 13, Color("#cbbd9f"))
	root.add_child(value)

	var delta := _label("", 10, MOSS)
	delta.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	root.add_child(delta)

	return {"root": root, "value": value, "delta": delta}

func _build_nav() -> void:
	var nav := Panel.new()
	nav.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	nav.offset_top = 56
	nav.offset_right = 76
	var sb := _panel(NAV_BG)
	sb.border_width_right = 1
	sb.border_color = LINE
	nav.add_theme_stylebox_override("panel", sb)
	add_child(nav)

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_TOP_WIDE)
	box.offset_top = 12
	box.offset_bottom = 420
	box.add_theme_constant_override("separation", 2)
	nav.add_child(box)

	for item in NAV:
		box.add_child(_nav_item(item))

func _nav_item(item: Dictionary) -> Control:
	var root := Control.new()
	root.custom_minimum_size = Vector2(76, 62)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	root.gui_input.connect(_on_nav_input.bind(str(item["id"])))
	root.mouse_entered.connect(_on_nav_hover.bind(str(item["id"]), true))
	root.mouse_exited.connect(_on_nav_hover.bind(str(item["id"]), false))

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0, 0, 0, 0)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bg)

	var bar := ColorRect.new()
	bar.position = Vector2(0, 16)
	bar.size = Vector2(2, 30)
	bar.color = GOLD
	bar.visible = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bar)

	var col := VBoxContainer.new()
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 6)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(col)

	var ic := _icon(str(item["icon"]), 22, DIM)
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(ic)

	var lab := _label(str(item["name"]), 11, DIM)
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(lab)

	nav_nodes[str(item["id"])] = {"bg": bg, "bar": bar, "icon": ic, "label": lab, "hover": false}
	return root

# ---------------------------------------------------------------- 城堡

func _build_castle() -> void:
	castle_view = Control.new()
	castle_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	content.add_child(castle_view)

	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 24)
	m.add_theme_constant_override("margin_top", 16)
	m.add_theme_constant_override("margin_right", 16)
	m.add_theme_constant_override("margin_bottom", 12)
	castle_view.add_child(m)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	m.add_child(col)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(h)

	grid_holder = Control.new()
	grid_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid_holder.custom_minimum_size = Vector2(600, 540)
	grid_holder.resized.connect(_layout_rooms)
	h.add_child(grid_holder)

	for spec in ROOMS:
		var tile := _build_room(spec)
		rooms.append(tile)
		grid_holder.add_child(tile)
	_layout_rooms.call_deferred()

	var rail := VBoxContainer.new()
	rail.custom_minimum_size = Vector2(312, 0)
	rail.add_theme_constant_override("separation", 14)
	h.add_child(rail)

	rail.add_child(_build_log_panel())
	rail.add_child(_build_goal_panel())

	var hint_row := HBoxContainer.new()
	hint_row.custom_minimum_size = Vector2(0, 22)
	col.add_child(hint_row)
	castle_hint = _label("", 10, FAINT)
	hint_row.add_child(castle_hint)
	hint_row.add_child(_spacer())
	var hint_right := _label("", 10, FAINT)
	hint_row.add_child(hint_right)
	hint_row.set_meta("right", hint_right)

func _build_room(spec: Dictionary) -> Control:
	var id := str(spec["id"])
	var empty := bool(spec.get("empty", false))

	var tile := PanelContainer.new()
	tile.custom_minimum_size = Vector2(180, 170)
	tile.mouse_filter = Control.MOUSE_FILTER_STOP
	tile.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tile.gui_input.connect(_on_room_input.bind(id))
	tile.mouse_entered.connect(_on_room_hover.bind(id, true))
	tile.mouse_exited.connect(_on_room_hover.bind(id, false))
	tile.add_theme_stylebox_override("panel", _panel(PANEL_EMPTY if empty else PANEL, LINE, 1, 12, 10, 12, 10))

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(col)

	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(head)
	var name := _label(str(spec["name"]), 14, Color("#4b453c") if empty else Color("#d5c5a3"))
	head.add_child(name)
	head.add_child(_spacer())

	var lv := PanelContainer.new()
	lv.add_theme_stylebox_override("panel", _panel(Color(0, 0, 0, 0), LINE, 1, 5, 1, 5, 1))
	lv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lv_label := _label("LV.1", 9, GOLD_DIM)
	lv.add_child(lv_label)
	if empty:
		lv.visible = false
	head.add_child(lv)

	var art := CenterContainer.new()
	art.size_flags_vertical = Control.SIZE_EXPAND_FILL
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(art)

	if empty:
		art.add_child(_label("＋", 24, Color("#4a4338")))
	else:
		art.add_child(_glow(120))
		art.add_child(_icon(str(spec["icon"]), 46, Color("#9c8a63")))

	col.add_child(_hline(LINE_SOFT))

	var foot := HBoxContainer.new()
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(foot)
	var foot_l := _label("可营造" if empty else "", 10, TEXT_DIM)
	foot.add_child(foot_l)
	foot.add_child(_spacer())
	var foot_r := _label("—" if empty else "", 10, TEXT_DIM)
	foot_r.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	foot.add_child(foot_r)

	room_nodes[id] = {"tile": tile, "name": name, "level": lv_label, "foot_l": foot_l, "foot_r": foot_r, "empty": empty, "hover": false}
	return tile

func _layout_rooms() -> void:
	if grid_holder == null or rooms.is_empty():
		return
	var gap := 14.0
	var w := (grid_holder.size.x - gap * 2.0) / 3.0
	var h := (grid_holder.size.y - gap * 2.0) / 3.0
	for i in rooms.size():
		var c := rooms[i]
		c.position = Vector2((i % 3) * (w + gap), floorf(i / 3.0) * (h + gap))
		c.size = Vector2(w, h)

func _build_log_panel() -> Control:
	var panel := PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _panel(PANEL2, LINE, 1, 14, 11, 14, 12))

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	panel.add_child(col)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	col.add_child(head)
	head.add_child(_label("◆　谷 中 记 事", 11, Color("#c9b791")))
	var rule := ColorRect.new()
	rule.color = LINE
	rule.custom_minimum_size = Vector2(0, 1)
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(rule)
	log_day = _label("1 日", 9, FAINT)
	head.add_child(log_day)

	log_box = VBoxContainer.new()
	log_box.add_theme_constant_override("separation", 9)
	log_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(log_box)
	return panel

func _build_goal_panel() -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(0, 150)
	panel.add_theme_stylebox_override("panel", _panel(PANEL2, LINE, 1, 14, 11, 14, 12))

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 9)
	panel.add_child(col)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	col.add_child(head)
	head.add_child(_label("◆　当 前 目 标", 11, Color("#c9b791")))
	var rule := ColorRect.new()
	rule.color = LINE
	rule.custom_minimum_size = Vector2(0, 1)
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(rule)

	var line := HBoxContainer.new()
	col.add_child(line)
	line.add_child(_label("五艺推至一阶圆满", 11, Color("#c9b791")))
	line.add_child(_spacer())
	goal_count = _label("0 / 5", 10, GOLD)
	line.add_child(goal_count)

	goal_bar = ProgressBar.new()
	goal_bar.show_percentage = false
	goal_bar.custom_minimum_size = Vector2(0, 3)
	goal_bar.add_theme_stylebox_override("background", _panel(Color("#221d25")))
	goal_bar.add_theme_stylebox_override("fill", _panel(GOLD))
	col.add_child(goal_bar)

	goal_tip = _label("", 9, FAINT)
	goal_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	goal_tip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(goal_tip)
	return panel

# ---------------------------------------------------------------- 训练场

func _build_training() -> void:
	training_view = Control.new()
	training_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	content.add_child(training_view)

	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 24)
	m.add_theme_constant_override("margin_top", 16)
	m.add_theme_constant_override("margin_right", 16)
	m.add_theme_constant_override("margin_bottom", 12)
	training_view.add_child(m)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	m.add_child(col)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(h)

	var ledger := PanelContainer.new()
	ledger.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ledger.add_theme_stylebox_override("panel", _panel(PANEL2, LINE, 1, 0, 0, 0, 0))
	h.add_child(ledger)

	var lcol := VBoxContainer.new()
	lcol.add_theme_constant_override("separation", 0)
	ledger.add_child(lcol)

	var head_wrap := MarginContainer.new()
	head_wrap.custom_minimum_size = Vector2(0, 46)
	head_wrap.add_theme_constant_override("margin_left", 18)
	head_wrap.add_theme_constant_override("margin_right", 18)
	lcol.add_child(head_wrap)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	head_wrap.add_child(head)
	var head_title := _label("◆　熟 练 度", 12, Color("#c9b791"))
	head_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_child(head_title)
	head.add_child(_spacer())
	var cap_note := _label("一阶 · 上限 10,000", 9, FAINT)
	cap_note.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(cap_note)

	var rows_box := VBoxContainer.new()
	rows_box.add_theme_constant_override("separation", 0)
	lcol.add_child(rows_box)
	for s in game.skills:
		var row := _build_skill_row(s)
		rows_box.add_child(row)

	var effects_wrap := MarginContainer.new()
	effects_wrap.custom_minimum_size = Vector2(0, 62)
	effects_wrap.add_theme_constant_override("margin_left", 18)
	effects_wrap.add_theme_constant_override("margin_right", 18)
	lcol.add_child(effects_wrap)
	var effects := HBoxContainer.new()
	effects.add_theme_constant_override("separation", 12)
	effects_wrap.add_child(effects)
	var et := _label("已 领 悟 特 效", 9, GOLD_DIM)
	et.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	effects.add_child(et)
	effect_label = _label("", 10, TEXT_DIM)
	effect_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	effects.add_child(effect_label)

	var foot_wrap := MarginContainer.new()
	foot_wrap.custom_minimum_size = Vector2(0, 44)
	foot_wrap.add_theme_constant_override("margin_left", 18)
	foot_wrap.add_theme_constant_override("margin_right", 18)
	lcol.add_child(foot_wrap)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	foot_wrap.add_child(foot)
	training_foot_left = _label("", 10, TEXT_DIM)
	training_foot_left.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	foot.add_child(training_foot_left)
	foot.add_child(_spacer())
	var f2 := _label("同一时间只能专注一个技能", 9, FAINT)
	f2.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	foot.add_child(f2)

	var rail := VBoxContainer.new()
	rail.custom_minimum_size = Vector2(300, 0)
	rail.add_theme_constant_override("separation", 14)
	h.add_child(rail)
	rail.add_child(_build_breath_panel())
	rail.add_child(_build_stats_panel())
	rail.add_child(_build_potion_panel())

	var hint_row := HBoxContainer.new()
	hint_row.custom_minimum_size = Vector2(0, 22)
	col.add_child(hint_row)
	training_hint = _label("", 10, FAINT)
	hint_row.add_child(training_hint)

func _make_button(text: String, font_size: int) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", Color("#c6b795"))
	b.add_theme_color_override("font_hover_color", GOLD_HI)
	b.add_theme_color_override("font_pressed_color", GOLD_HI)
	b.add_theme_color_override("font_disabled_color", FAINT)
	b.add_theme_stylebox_override("normal", _panel(Color(0, 0, 0, 0), LINE, 1, 14, 8, 14, 8))
	b.add_theme_stylebox_override("hover", _panel(Color(0.76, 0.63, 0.36, 0.05), GOLD_DIM, 1, 14, 8, 14, 8))
	b.add_theme_stylebox_override("pressed", _panel(Color(0.76, 0.63, 0.36, 0.08), GOLD, 1, 14, 8, 14, 8))
	b.add_theme_stylebox_override("disabled", _panel(Color(0, 0, 0, 0), LINE_SOFT, 1, 14, 8, 14, 8))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return b

func _build_hunt() -> void:
	hunt_view = Control.new()
	hunt_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	content.add_child(hunt_view)

	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 24)
	m.add_theme_constant_override("margin_top", 12)
	m.add_theme_constant_override("margin_right", 16)
	m.add_theme_constant_override("margin_bottom", 12)
	hunt_view.add_child(m)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	m.add_child(col)

	var top := HBoxContainer.new()
	top.custom_minimum_size = Vector2(0, 26)
	col.add_child(top)
	var back := _make_button("← 返回城堡", 10)
	back.flat = true
	back.pressed.connect(_on_back_castle)
	top.add_child(back)
	top.add_child(_spacer())

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(h)

	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _panel(PANEL2, LINE, 1, 22, 18, 22, 18))
	h.add_child(panel)

	var pc := VBoxContainer.new()
	pc.add_theme_constant_override("separation", 12)
	panel.add_child(pc)

	var head := HBoxContainer.new()
	pc.add_child(head)
	head.add_child(_label("◆　猎 场", 13, Color("#c9b791")))
	head.add_child(_spacer())
	hunt_level = _label("LV.1 / 10", 10, GOLD_DIM)
	head.add_child(hunt_level)

	hunt_rate = _label("+0.12 / 秒", 32, GOLD_HI)
	pc.add_child(hunt_rate)
	var sub_row := HBoxContainer.new()
	pc.add_child(sub_row)
	sub_row.add_child(_label("当前食物产出", 10, DIM))
	sub_row.add_child(_spacer())
	hunt_formula = _label("基础 0.12 × LV.1", 9, FAINT)
	sub_row.add_child(hunt_formula)

	var pips := HBoxContainer.new()
	pips.add_theme_constant_override("separation", 4)
	pc.add_child(pips)
	for i in 10:
		var pip := ColorRect.new()
		pip.color = LINE
		pip.custom_minimum_size = Vector2(0, 6)
		pip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pips.add_child(pip)
		hunt_pips.append(pip)

	pc.add_child(_hline(LINE_SOFT))

	var next_row := HBoxContainer.new()
	pc.add_child(next_row)
	next_row.add_child(_label("下一级产出", 10, TEXT_DIM))
	next_row.add_child(_spacer())
	hunt_next = _label("+0.24 / 秒", 10, MOSS)
	next_row.add_child(hunt_next)

	var cost_row := HBoxContainer.new()
	pc.add_child(cost_row)
	cost_row.add_child(_label("扩建消耗", 10, TEXT_DIM))
	cost_row.add_child(_spacer())
	hunt_cost = _label("30 食物", 10, GOLD)
	cost_row.add_child(hunt_cost)

	hunt_upgrade = _make_button("扩 建", 12)
	hunt_upgrade.custom_minimum_size = Vector2(190, 40)
	hunt_upgrade.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	hunt_upgrade.pressed.connect(_on_upgrade_hunt)
	pc.add_child(hunt_upgrade)

	var desc := _label("林子里的鹿越来越少。扩建猎场，能多养几个人；存粮花在这里，训练就慢一点。", 9, Color("#7c7364"))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pc.add_child(desc)

	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(fill)

	var table_head := HBoxContainer.new()
	table_head.add_theme_constant_override("separation", 8)
	pc.add_child(table_head)
	var th_lv := _label("等 级", 9, GOLD_DIM)
	th_lv.custom_minimum_size = Vector2(46, 0)
	table_head.add_child(th_lv)
	var th_rate := _label("产 出", 9, GOLD_DIM)
	th_rate.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	table_head.add_child(th_rate)
	var th_cost := _label("扩建消耗", 9, GOLD_DIM)
	th_cost.custom_minimum_size = Vector2(70, 0)
	th_cost.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	table_head.add_child(th_cost)

	for i in range(1, 11):
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		pc.add_child(row)
		var lv_l := _label("LV.%d" % i, 10, TEXT_DIM)
		lv_l.custom_minimum_size = Vector2(46, 0)
		row.add_child(lv_l)
		var rate_l := _label("+%.2f / 秒" % (game.base_produce * i), 10, TEXT_DIM)
		rate_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(rate_l)
		var cost_l := _label("", 10, TEXT_DIM)
		cost_l.custom_minimum_size = Vector2(70, 0)
		cost_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(cost_l)
		hunt_table.append({"lv": i, "lv_l": lv_l, "rate": rate_l, "cost": cost_l})

	var rail := VBoxContainer.new()
	rail.custom_minimum_size = Vector2(300, 0)
	rail.add_theme_constant_override("separation", 14)
	h.add_child(rail)
	rail.add_child(_build_hunt_stats())
	rail.add_child(_build_hunt_preview())
	rail.add_child(_build_hunt_log())
	rail.add_child(_build_hunt_note())

	var hint_row := HBoxContainer.new()
	hint_row.custom_minimum_size = Vector2(0, 22)
	col.add_child(hint_row)
	hunt_hint = _label("", 10, FAINT)
	hint_row.add_child(hunt_hint)

func _build_hunt_stats() -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel(PANEL2, LINE, 1, 16, 12, 16, 14))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 7)
	panel.add_child(col)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	col.add_child(head)
	head.add_child(_label("◆　收 支", 11, Color("#c9b791")))
	var rule := ColorRect.new()
	rule.color = LINE
	rule.custom_minimum_size = Vector2(0, 1)
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(rule)

	var made := {}
	for d in [["食物存量", "food"], ["猎场产出", "prod"], ["修习消耗", "drain"], ["净额", "net"]]:
		var line := HBoxContainer.new()
		col.add_child(line)
		line.add_child(_label(str(d[0]), 10, TEXT_DIM))
		line.add_child(_spacer())
		var v := _label("", 10, Color("#c2b294"))
		line.add_child(v)
		made[d[1]] = v
	hunt_food = made["food"]
	hunt_prod = made["prod"]
	hunt_drain = made["drain"]
	hunt_net = made["net"]
	return panel

func _build_hunt_preview() -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel(PANEL2, LINE, 1, 16, 12, 16, 14))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 7)
	panel.add_child(col)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	col.add_child(head)
	head.add_child(_label("◆　产 出 预 览", 11, Color("#c9b791")))
	var rule := ColorRect.new()
	rule.color = LINE
	rule.custom_minimum_size = Vector2(0, 1)
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(rule)
	for d in [["当前", "hunt_pv_now"], ["下一级", "hunt_pv_next"], ["满级", "hunt_pv_max"]]:
		var line := HBoxContainer.new()
		col.add_child(line)
		line.add_child(_label(str(d[0]), 10, TEXT_DIM))
		line.add_child(_spacer())
		var v := _label("", 10, Color("#c2b294"))
		line.add_child(v)
		preview_labels[str(d[1])] = v
	return panel

func _build_hunt_log() -> Control:
	var panel := PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _panel(PANEL2, LINE, 1, 16, 12, 16, 14))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	panel.add_child(col)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	col.add_child(head)
	head.add_child(_label("◆　近 期 记 事", 11, Color("#c9b791")))
	var rule := ColorRect.new()
	rule.color = LINE
	rule.custom_minimum_size = Vector2(0, 1)
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(rule)
	for i in 3:
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 7)
		col.add_child(line)
		var d := _label("", 8, Color("#4f493f"))
		d.custom_minimum_size = Vector2(24, 0)
		line.add_child(d)
		var t := _label("", 9, Color("#9a9182"))
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(t)
		hunt_log_rows.append({"day": d, "text": t})
	return panel

func _build_hunt_note() -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel(PANEL2, LINE, 1, 16, 12, 16, 14))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 7)
	panel.add_child(col)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	col.add_child(head)
	head.add_child(_label("◆　猎 场 手 记", 11, Color("#c9b791")))
	var rule := ColorRect.new()
	rule.color = LINE
	rule.custom_minimum_size = Vector2(0, 1)
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(rule)
	var tip := _label("断粮时训练会停，猎场照常出食。\n扩建是拿存粮换长期产出。", 9, Color("#7c7364"))
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(tip)
	return panel

func _refresh_hunt(net: float) -> void:
	var lv := game.hunt_level()
	var maxlv := game.hunt_max_level()
	var maxed := lv >= maxlv
	hunt_level.text = "LV.%d / %d" % [lv, maxlv]
	hunt_rate.text = "+%.2f / 秒" % game.produce
	hunt_formula.text = "基础 %.2f × LV.%d" % [game.base_produce, lv]
	hunt_next.text = "已 满" if maxed else "+%.2f / 秒" % game.hunt_next_rate()
	hunt_next.add_theme_color_override("font_color", FAINT if maxed else MOSS)
	var cost := game.hunt_cost()
	if maxed:
		hunt_cost.text = "—"
		hunt_cost.add_theme_color_override("font_color", FAINT)
	else:
		hunt_cost.text = "%s 食物" % _num(cost)
		hunt_cost.add_theme_color_override("font_color", GOLD if game.food >= cost else BLOOD)
	var can := game.can_upgrade_hunt()
	hunt_upgrade.disabled = not can
	if maxed:
		hunt_upgrade.text = "已 满"
	elif can:
		hunt_upgrade.text = "扩 建"
	else:
		hunt_upgrade.text = "存 粮 不 足"
	for i in hunt_pips.size():
		hunt_pips[i].color = GOLD if i < lv else LINE
	for row in hunt_table:
		var n := int(row["lv"])
		var col := TEXT_DIM
		if n == lv:
			col = GOLD_HI
		elif n == lv + 1:
			col = Color("#b09a6f")
		row["lv_l"].add_theme_color_override("font_color", col)
		row["rate"].add_theme_color_override("font_color", col)
		row["cost"].add_theme_color_override("font_color", col)
		row["cost"].text = "—" if n == 1 else _num(ceilf(30.0 * pow(1.55, n - 2)))
	preview_labels["hunt_pv_now"].text = "LV.%d  +%.2f" % [lv, game.produce]
	preview_labels["hunt_pv_next"].text = "已满" if maxed else "LV.%d  +%.2f" % [lv + 1, game.hunt_next_rate()]
	preview_labels["hunt_pv_max"].text = "LV.%d  +%.2f" % [maxlv, game.base_produce * maxlv]
	for i in hunt_log_rows.size():
		var row: Dictionary = hunt_log_rows[i]
		if i < game.log_entries.size():
			var e: Dictionary = game.log_entries[i]
			row["day"].text = "%d日" % int(e["day"])
			row["text"].text = str(e["text"])
		else:
			row["day"].text = ""
			row["text"].text = ""
	hunt_food.text = _num(game.food)
	hunt_prod.text = "+%.2f / 秒" % game.produce
	hunt_drain.text = "-%.2f / 秒" % game.total_drain()
	hunt_net.text = "%+.2f / 秒" % net
	hunt_net.add_theme_color_override("font_color", MOSS if net >= 0.0 else BLOOD)

func _on_upgrade_hunt() -> void:
	if game.upgrade_hunt():
		_notice("猎场扩到 LV.%d，食物 +%.2f / 秒。" % [game.hunt_level(), game.produce])
	else:
		_notice("存粮不够，先去练一会儿。" if game.hunt_level() < game.hunt_max_level() else "猎场已经扩到头了。")

func _on_back_castle() -> void:
	_show_view("castle")

func _vspacer() -> Control:
	var c := Control.new()
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

func _build_expedition() -> void:
	expedition_view = Control.new()
	expedition_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	content.add_child(expedition_view)

	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 24)
	m.add_theme_constant_override("margin_top", 12)
	m.add_theme_constant_override("margin_right", 16)
	m.add_theme_constant_override("margin_bottom", 12)
	expedition_view.add_child(m)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	m.add_child(col)

	var top := HBoxContainer.new()
	top.custom_minimum_size = Vector2(0, 26)
	col.add_child(top)
	var back := _make_button("← 返回城堡", 10)
	back.flat = true
	back.pressed.connect(_on_exp_back)
	top.add_child(back)
	top.add_child(_spacer())
	var title := _label("出 征 · 黑 水 沼 地", 12, Color("#c9b791"))
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(title)
	top.add_child(_spacer())
	exp_food = _label("", 11, Color("#cbbd9f"))
	exp_food.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(exp_food)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(h)

	var map_panel := PanelContainer.new()
	map_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_panel.add_theme_stylebox_override("panel", _panel(PANEL2, LINE, 1, 18, 14, 18, 14))
	h.add_child(map_panel)

	var mcol := VBoxContainer.new()
	mcol.add_theme_constant_override("separation", 8)
	map_panel.add_child(mcol)

	var mhead := HBoxContainer.new()
	mhead.add_theme_constant_override("separation", 8)
	mcol.add_child(mhead)
	mhead.add_child(_label("◆　黑 水 沼 地", 12, Color("#c9b791")))
	mhead.add_child(_spacer())
	mhead.add_child(_label("第 一 章 · 狼 群", 9, GOLD_DIM))

	exp_progress = _label("", 9, FAINT)
	mcol.add_child(exp_progress)

	exp_map = ExpeditionMap.new()
	exp_map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	exp_map.size_flags_vertical = Control.SIZE_EXPAND_FILL
	exp_map.custom_minimum_size = Vector2(0, 420)
	exp_map.setup(game.expedition_nodes())
	mcol.add_child(exp_map)

	var side := PanelContainer.new()
	side.custom_minimum_size = Vector2(380, 0)
	side.add_theme_stylebox_override("panel", _panel(Color("#1b1713"), Color("#4a3d2b"), 1, 18, 16, 18, 16))
	h.add_child(side)

	var side_col := VBoxContainer.new()
	side_col.add_theme_constant_override("separation", 8)
	side.add_child(side_col)

	exp_card = VBoxContainer.new()
	exp_card.add_theme_constant_override("separation", 10)
	exp_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side_col.add_child(exp_card)

	side_col.add_child(_hline(Color("#3b3122")))
	side_col.add_child(_label("队 伍　你 · 佛雷德", 9, TEXT_DIM))
	side_col.add_child(_label("随 行　小白 · 小灰 · 小胖", 9, TEXT_DIM))
	exp_supply = _label("补 给　食物 0", 9, TEXT_DIM)
	side_col.add_child(exp_supply)

	var hint_row := HBoxContainer.new()
	hint_row.custom_minimum_size = Vector2(0, 22)
	col.add_child(hint_row)
	exp_hint = _label("", 10, FAINT)
	hint_row.add_child(exp_hint)

func _refresh_expedition(net: float) -> void:
	exp_map.set_state(game.expedition_node, game.expedition_active)
	exp_food.text = "食物 %s" % _num(game.food)
	exp_supply.text = "补 给　食物 %s" % _num(game.food)
	var total := game.expedition_nodes().size()
	var seen := (game.expedition_node + 1) if game.expedition_active else 1
	exp_progress.text = "已探明 %d / %d · 每程 -%d 食物" % [mini(seen, total), total, int(game.expedition_step_cost())]

	var stamp := "%s|%d|%s|%s|%s" % [game.expedition_active, game.expedition_node, game.expedition_resolved, game.expedition_result, game.expedition_last_result]
	if stamp != exp_stamp:
		exp_stamp = stamp
		_rebuild_exp_card()

	for i in exp_choice_buttons.size():
		exp_choice_buttons[i].disabled = not game.expedition_choice_affordable(exp_choice_data[i])
	if exp_advance != null and exp_advance_cost:
		exp_advance.disabled = game.food < game.expedition_step_cost()
	if exp_start != null:
		exp_start.disabled = game.food < game.expedition_step_cost()

func _clear_exp_card() -> void:
	for c in exp_card.get_children():
		exp_card.remove_child(c)
		c.queue_free()
	exp_choice_buttons.clear()
	exp_choice_data.clear()
	exp_advance = null
	exp_advance_cost = false
	exp_start = null

func _rebuild_exp_card() -> void:
	_clear_exp_card()

	if game.expedition_active:
		var node := game.expedition_node_data()
		var ev: Dictionary = node.get("event", {})
		var title := str(ev.get("title", "路 上"))
		exp_card.add_child(_label(title, 15, Color("#dcc9a4")))
		exp_card.add_child(_label("第 %d 程 / 共 %d 程" % [game.expedition_node, game.expedition_nodes().size() - 1], 9, FAINT))
		exp_card.add_child(_hline(Color("#4a3d2b")))

		if not game.expedition_resolved:
			for line in ev.get("lines", []):
				var l := _label(str(line), 11, Color("#a99c85"))
				l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				exp_card.add_child(l)
			exp_card.add_child(_hline(Color("#3b3122")))
			var choices: Array = ev.get("choices", [])
			for i in choices.size():
				var ch: Dictionary = choices[i]
				var b := _make_button("%s　%s" % [str(ch.get("text", "")), str(ch.get("hint", ""))], 10)
				b.alignment = HORIZONTAL_ALIGNMENT_LEFT
				b.custom_minimum_size = Vector2(0, 36)
				b.pressed.connect(_on_exp_choice.bind(i))
				exp_card.add_child(b)
				exp_choice_buttons.append(b)
				exp_choice_data.append(ch)
		else:
			var res := _label(game.expedition_result, 11, Color("#d8c19a"))
			res.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			res.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			exp_card.add_child(res)
			exp_card.add_child(_vspacer())
			if game.expedition_at_end():
				exp_advance = _make_button("回 师", 12)
				exp_advance.pressed.connect(_on_exp_finish)
			else:
				exp_advance = _make_button("继续深入 · -%d 食物" % int(game.expedition_step_cost()), 12)
				exp_advance_cost = true
				exp_advance.pressed.connect(_on_exp_advance)
			exp_card.add_child(exp_advance)
			var retreat := _make_button("撤 退", 10)
			retreat.pressed.connect(_on_exp_retreat)
			exp_card.add_child(retreat)
	else:
		var heading := "归 来" if game.expedition_last_result != "" else "出 征"
		exp_card.add_child(_label(heading, 15, Color("#dcc9a4")))
		exp_card.add_child(_hline(Color("#4a3d2b")))
		var lines: Array[String] = []
		if game.expedition_last_result != "":
			lines.append(game.expedition_last_result)
		else:
			lines.append("城门外的雪还没化。佛雷德在等你的命令。")
			lines.append("狼群下了山，谷里的民兵挡不住。")
			lines.append("沿着后山走，能找到狼王的巢。")
		for line in lines:
			var l := _label(line, 11, Color("#a99c85"))
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			exp_card.add_child(l)
		if game.expedition_last_result == "":
			exp_card.add_child(_hline(Color("#3b3122")))
			exp_card.add_child(_label("任 务", 9, GOLD_DIM))
			for task in ["找到狼王的巢", "取回梅隆家的遗物", "把佛雷德活着带回来"]:
				exp_card.add_child(_label("· " + task, 10, TEXT_DIM))
		exp_card.add_child(_vspacer())
		exp_start = _make_button("出 发 · -%d 食物" % int(game.expedition_step_cost()), 12)
		exp_start.pressed.connect(_on_exp_start)
		exp_card.add_child(exp_start)
		var back := _make_button("返回城堡", 10)
		back.pressed.connect(_on_exp_back)
		exp_card.add_child(back)

func _on_exp_start() -> void:
	game.start_expedition()
	exp_stamp = ""

func _on_exp_choice(index: int) -> void:
	game.expedition_choose(index)
	exp_stamp = ""

func _on_exp_advance() -> void:
	game.expedition_advance()
	exp_stamp = ""

func _on_exp_retreat() -> void:
	game.retreat_expedition()
	exp_stamp = ""

func _on_exp_finish() -> void:
	game.finish_expedition()
	exp_stamp = ""

func _on_exp_back() -> void:
	_show_view("castle")

func _build_skill_row(s: Dictionary) -> Control:
	var id := str(s["id"])
	var row := Control.new()
	row.custom_minimum_size = Vector2(0, 80)
	row.mouse_filter = Control.MOUSE_FILTER_STOP
	row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	row.gui_input.connect(_on_row_input.bind(id))
	row.mouse_entered.connect(_on_row_hover.bind(id, true))
	row.mouse_exited.connect(_on_row_hover.bind(id, false))

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0, 0, 0, 0)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(bg)

	var sep := ColorRect.new()
	sep.color = LINE_SOFT
	sep.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	sep.offset_left = 18
	sep.offset_right = -18
	sep.offset_top = -1
	sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(sep)

	var bar := ColorRect.new()
	bar.position = Vector2(0, 10)
	bar.size = Vector2(2, 60)
	bar.color = GOLD
	bar.visible = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(bar)

	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 18)
	m.add_theme_constant_override("margin_right", 18)
	row.add_child(m)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	m.add_child(h)

	var seal := PanelContainer.new()
	seal.custom_minimum_size = Vector2(34, 34)
	seal.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	seal.add_theme_stylebox_override("panel", _panel(Color(0, 0, 0, 0), LINE, 1, 0, 0, 0, 0))
	var seal_label := _label("一", 15, Color("#a08b62"))
	seal_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	seal_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	seal.add_child(seal_label)
	h.add_child(seal)

	var names := VBoxContainer.new()
	names.custom_minimum_size = Vector2(150, 0)
	names.alignment = BoxContainer.ALIGNMENT_CENTER
	names.add_theme_constant_override("separation", 4)
	h.add_child(names)
	var nm := _label(str(s["name"]), 13, Color("#c8b998"))
	names.add_child(nm)
	var en := _label(str(s["id"]).to_upper(), 9, FAINT)
	names.add_child(en)

	var track := VBoxContainer.new()
	track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	track.alignment = BoxContainer.ALIGNMENT_CENTER
	track.add_theme_constant_override("separation", 7)
	h.add_child(track)

	var bar_pb := ProgressBar.new()
	bar_pb.show_percentage = false
	bar_pb.custom_minimum_size = Vector2(0, 3)
	bar_pb.add_theme_stylebox_override("background", _panel(Color("#211c24")))
	bar_pb.add_theme_stylebox_override("fill", _panel(GOLD))
	track.add_child(bar_pb)

	var nums := HBoxContainer.new()
	track.add_child(nums)
	var left := _label("0", 10, Color("#7d7364"))
	nums.add_child(left)
	nums.add_child(_spacer())
	var right := _label("10,000", 10, Color("#7d7364"))
	nums.add_child(right)

	var rate := VBoxContainer.new()
	rate.custom_minimum_size = Vector2(76, 0)
	rate.alignment = BoxContainer.ALIGNMENT_CENTER
	rate.add_theme_constant_override("separation", 3)
	h.add_child(rate)
	var rate_l := _label("+0.0", 11, MOSS)
	rate_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rate.add_child(rate_l)
	var rate_s := _label("每秒", 8, FAINT)
	rate_s.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rate.add_child(rate_s)

	var action := PanelContainer.new()
	action.custom_minimum_size = Vector2(58, 26)
	action.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	action.add_theme_stylebox_override("panel", _panel(Color(0, 0, 0, 0), LINE, 1, 0, 0, 0, 0))
	var act := _label("修 习", 10, Color("#c6b795"))
	act.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	act.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	action.add_child(act)
	h.add_child(action)

	rows[id] = {
		"row": row, "bg": bg, "bar": bar, "seal": seal_label, "name": nm,
		"bar_pb": bar_pb, "left": left, "right": right, "rate": rate_l,
		"rate_s": rate_s, "action": act, "hover": false,
	}
	return row

func _build_breath_panel() -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel(PANEL2, LINE, 1, 16, 12, 16, 14))

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	panel.add_child(col)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	col.add_child(head)
	head.add_child(_label("◆　呼 吸 法", 11, Color("#c9b791")))
	var rule := ColorRect.new()
	rule.color = LINE
	rule.custom_minimum_size = Vector2(0, 1)
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(rule)

	breath_name = _label("黑 蛇", 16, Color("#8f8471"))
	col.add_child(breath_name)

	breath_tag = _label("未 解 锁", 9, Color("#6b5a3e"))
	col.add_child(breath_tag)

	var desc := _label("五艺圆满者，方可听闻血脉深处的嘶鸣。此后每一次呼吸，都在把凡人的躯壳往更深处拧。", 9, Color("#7c7364"))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(desc)

	col.add_child(_hline(LINE_SOFT))

	var req_box := VBoxContainer.new()
	req_box.add_theme_constant_override("separation", 6)
	col.add_child(req_box)
	for id in ["archery", "sword", "riding", "brawl", "dance"]:
		var s := game.find(id)
		var line := HBoxContainer.new()
		req_box.add_child(line)
		line.add_child(_label(str(s["name"]), 10, TEXT_DIM))
		line.add_child(_spacer())
		var v := _label("0 / 10,000", 9, FAINT)
		line.add_child(v)
		breath_reqs[id] = v
	return panel

func _build_potion_panel() -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel(PANEL2, LINE, 1, 16, 12, 16, 14))

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 7)
	panel.add_child(col)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	col.add_child(head)
	head.add_child(_label("◆　秘 药", 11, Color("#c9b791")))
	var rule := ColorRect.new()
	rule.color = LINE
	rule.custom_minimum_size = Vector2(0, 1)
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(rule)

	col.add_child(_label("配方 0 / 3", 10, TEXT_DIM))
	var tip := _label("祭坛还空着。等有材料，再谈炼丹。", 9, Color("#7c7364"))
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(tip)
	return panel

func _build_stats_panel() -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel(PANEL2, LINE, 1, 16, 12, 16, 14))

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	panel.add_child(col)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	col.add_child(head)
	head.add_child(_label("◆　收 支", 11, Color("#c9b791")))
	var rule := ColorRect.new()
	rule.color = LINE
	rule.custom_minimum_size = Vector2(0, 1)
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(rule)

	var defs := [["食物存量", "stat_food"], ["猎场产出", "stat_produce"], ["修习消耗", "stat_drain"], ["净额", "stat_net"]]
	var made := {}
	for d in defs:
		var line := HBoxContainer.new()
		col.add_child(line)
		line.add_child(_label(str(d[0]), 10, TEXT_DIM))
		line.add_child(_spacer())
		var v := _label("", 10, Color("#c2b294"))
		line.add_child(v)
		made[d[1]] = v
	stat_food = made["stat_food"]
	stat_produce = made["stat_produce"]
	stat_drain = made["stat_drain"]
	stat_net = made["stat_net"]

	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", _panel(Color(0.76, 0.63, 0.36, 0.03), LINE, 1, 12, 10, 12, 10))
	col.add_child(box)
	var bcol := VBoxContainer.new()
	bcol.add_theme_constant_override("separation", 5)
	box.add_child(bcol)
	bcol.add_child(_label("手 动 修 习", 9, GOLD_DIM))
	bcol.add_child(_label("每一次点击，都是一次真实的挥剑。", 9, Color("#7c7364")))
	bcol.add_child(_label("+1 熟练度，不耗食物。", 9, Color("#7c7364")))
	return panel

# ---------------------------------------------------------------- 刷新

func _process(delta: float) -> void:
	frames += 1
	game.tick(delta)

	for id in flash.keys():
		flash[id] -= delta
		if flash[id] <= 0.0:
			flash.erase(id)
	if notice_time > 0.0:
		notice_time -= delta

	_refresh()

	save_timer += delta
	if save_timer > 10.0:
		save_timer = 0.0
		game.save_game()

	if click_at.x >= 0.0 and frames == 12:
		_inject_click(click_at)
		await get_tree().process_frame
		print("CLICK 结果：view=%s focus=%s 剑术=%.1f 食物=%.1f 猎场=LV.%d 产出=%.2f" % [view, game.focus, game.find("sword")["progress"], game.food, game.hunt_level(), game.produce])
		get_tree().quit()

	if shot_path != "" and frames >= 60:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(shot_path)
		get_tree().quit()

func _refresh() -> void:
	var net := game.produce - game.total_drain()
	food_label.text = _num(game.food)
	food_label.add_theme_color_override("font_color", BLOOD if game.starved else Color("#cbbd9f"))
	food_delta.text = "%+.2f" % net
	food_delta.add_theme_color_override("font_color", MOSS if net >= 0.0 else BLOOD)
	silver_label.text = _num(game.silver)
	wood_label.text = _num(game.wood)
	ore_label.text = _num(game.ore)
	day_label.text = "第 %d 日 · 薄雾" % game.day

	match view:
		"castle":
			_refresh_castle(net)
		"training":
			_refresh_training(net)
		"hunt":
			_refresh_hunt(net)
		"expedition":
			_refresh_expedition(net)

func _refresh_castle(net: float) -> void:
	var arts := 0
	for id in ["archery", "sword", "riding", "brawl", "dance"]:
		var s := game.find(id)
		if not s.is_empty() and game.maxed(s):
			arts += 1

	var train: Dictionary = room_nodes["training"]
	train["foot_l"].text = "五艺 %d/5 圆满" % arts
	train["foot_r"].text = "专注中" if game.focus != "" else "闲置"
	train["foot_r"].add_theme_color_override("font_color", GOLD if game.focus != "" else TEXT_DIM)
	train["level"].text = "LV.%d" % game.buildings.get("training", 1)

	var hunt: Dictionary = room_nodes["hunt"]
	hunt["foot_l"].text = "食物产出"
	hunt["foot_r"].text = "+%.2f / 秒" % game.produce
	hunt["foot_r"].add_theme_color_override("font_color", MOSS)
	hunt["level"].text = "LV.%d" % game.buildings.get("hunt", 1)

	for id in ["workshop", "altar", "barracks", "gate"]:
		var node: Dictionary = room_nodes[id]
		node["level"].text = "LV.%d" % game.buildings.get(id, 1)
		node["foot_r"].text = "未开放"

	var gate: Dictionary = room_nodes["gate"]
	gate["foot_l"].text = "黑水沼地"
	gate["foot_r"].text = "行军中" if game.expedition_active else "可出征"
	gate["foot_r"].add_theme_color_override("font_color", MOSS if game.expedition_active else GOLD)

	goal_count.text = "%d / 5" % arts
	goal_bar.value = arts * 20.0
	if arts >= 5:
		goal_tip.text = "五艺圆满。黑蛇呼吸法已解锁。"
	else:
		var left: Array[String] = []
		for id in ["archery", "sword", "riding", "brawl", "dance"]:
			var s := game.find(id)
			if not game.maxed(s):
				left.append(str(s["name"]))
		goal_tip.text = "尚缺：" + "、".join(left) + "。"

	_refresh_log()
	_refresh_hints()

func _refresh_log() -> void:
	if log_box == null:
		return
	if log_day != null:
		log_day.text = "%d 日" % game.day
	var stamp := "%d|%s" % [game.log_entries.size(), str(game.log_entries[0]["text"]) if game.log_entries.size() > 0 else ""]
	if stamp == log_stamp:
		return
	log_stamp = stamp
	for child in log_box.get_children():
		child.queue_free()
	var shown := 0
	for entry in game.log_entries:
		if shown >= 6:
			break
		shown += 1
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 8)
		var day := _label("%d日" % int(entry["day"]), 9, Color("#4f493f"))
		day.custom_minimum_size = Vector2(26, 0)
		line.add_child(day)
		var text := _label(str(entry["text"]), 10, Color("#9a9182"))
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(text)
		log_box.add_child(line)

func _refresh_training(net: float) -> void:
	for s in game.skills:
		var id := str(s["id"])
		var r: Dictionary = rows.get(id, {})
		if r.is_empty():
			continue
		var row: Control = r["row"]
		var unlocked := bool(s["unlocked"])
		if not unlocked:
			r["bg"].color = Color(0, 0, 0, 0)
			r["bar"].visible = false
			r["seal"].text = "—"
			r["seal"].add_theme_color_override("font_color", Color("#4b453c"))
			r["name"].add_theme_color_override("font_color", Color("#5d564b"))
			r["bar_pb"].value = 0.0
			r["left"].text = "—"
			r["right"].text = "五艺圆满后解锁"
			r["right"].add_theme_color_override("font_color", Color("#4b453c"))
			r["rate"].text = "—"
			r["rate"].text = "—"
			r["rate_s"].text = ""
			r["action"].text = "—"
			r["action"].add_theme_color_override("font_color", Color("#4b453c"))
			continue
		var focused := id == game.focus
		var lit := flash.has(id)
		var hovered := bool(r["hover"])
		var bg: ColorRect = r["bg"]
		if lit:
			bg.color = Color(0.76, 0.63, 0.36, 0.10)
		elif focused:
			bg.color = Color(0.76, 0.63, 0.36, 0.05)
		elif hovered:
			bg.color = Color(1, 1, 1, 0.02)
		else:
			bg.color = Color(0, 0, 0, 0)
		r["bar"].visible = focused
		var tier_no := int(s["tier"]) if game.maxed(s) else int(s["tier"]) + 1
		r["seal"].text = _cn(tier_no)
		r["seal"].add_theme_color_override("font_color", GOLD_HI if focused else Color("#a08b62"))
		r["name"].add_theme_color_override("font_color", Color("#e2cfa9") if focused else Color("#c8b998"))

		if game.maxed(s):
			r["bar_pb"].value = 100.0
			r["left"].text = "—"
			r["right"].text = "圆满"
			r["rate"].text = "—"
			r["rate_s"].text = "已满"
			r["action"].text = "突 破"
			r["action"].add_theme_color_override("font_color", GOLD)
		else:
			var cap := game.cap(s)
			r["bar_pb"].value = (float(s["progress"]) / cap) * 100.0 if cap > 0.0 else 0.0
			r["left"].text = _num(s["progress"])
			r["right"].text = _num(cap)
			r["rate"].text = "+%.1f" % game.speed(s)
			r["rate_s"].text = "每秒"
			r["action"].text = "修 习"

	var effects: Array[String] = []
	for s in game.skills:
		if game.maxed(s) and str(s.get("effect", "")) != "":
			effects.append("%s（%s）" % [s["name"], s["effect"]])
	if effects.is_empty():
		effect_label.text = "尚无。推满一艺，会有东西醒来。"
		effect_label.add_theme_color_override("font_color", FAINT)
	else:
		effect_label.text = "、".join(effects)
		effect_label.add_theme_color_override("font_color", Color("#c2b294"))

	var b := game.find("breathing")
	if not b.is_empty():
		var unlocked := bool(b["unlocked"])
		breath_tag.text = "第 %d 阶" % (int(b["tier"]) + 1) if unlocked else "未 解 锁"
		breath_tag.add_theme_color_override("font_color", GOLD if unlocked else Color("#6b5a3e"))
		breath_name.add_theme_color_override("font_color", Color("#d8c19a") if unlocked else Color("#8f8471"))
		for id in breath_reqs.keys():
			var s := game.find(str(id))
			var label: Label = breath_reqs[id]
			if game.maxed(s):
				label.text = "圆满"
				label.add_theme_color_override("font_color", GOLD)
			else:
				label.text = "%s / %s" % [_num(s["progress"]), _num(game.cap(s))]
				label.add_theme_color_override("font_color", FAINT)

	stat_food.text = _num(game.food)
	stat_produce.text = "+%.2f / 秒" % game.produce
	stat_drain.text = "-%.2f / 秒" % game.total_drain()
	stat_drain.add_theme_color_override("font_color", BLOOD if game.total_drain() > 0.0 else Color("#c2b294"))
	stat_net.text = "%+.2f / 秒" % net
	stat_net.add_theme_color_override("font_color", MOSS if net >= 0.0 else BLOOD)

	_refresh_hints()

func _refresh_hints() -> void:
	var net := game.produce - game.total_drain()
	var text := ""
	if notice_time > 0.0:
		text = notice_text
	if view == "castle":
		castle_hint.text = text if text != "" else "点击房间进入"
		castle_hint.add_theme_color_override("font_color", GOLD if text != "" else FAINT)
		var right: Label = castle_hint.get_parent().get_meta("right")
		right.text = "食物 %s · 净额 %+.2f / 秒" % [_num(game.food), net]
	elif view == "training":
		training_hint.text = text if text != "" else "点击技能行切换专注 · 手动点击 +1"
		training_hint.add_theme_color_override("font_color", GOLD if text != "" else FAINT)
		if training_foot_left != null:
			training_foot_left.text = "净额 %+.2f / 秒 · 断粮则修习几近停滞" % (-game.total_drain() + game.produce)
	elif view == "hunt":
		hunt_hint.text = text if text != "" else "扩建消耗存粮，产出立刻生效 · 上限 LV.10"
		hunt_hint.add_theme_color_override("font_color", GOLD if text != "" else FAINT)
	else:
		exp_hint.text = text if text != "" else "每程消耗 20 食物 · 事件处理完才能继续"
		exp_hint.add_theme_color_override("font_color", GOLD if text != "" else FAINT)

func _show_view(name: String) -> void:
	view = name
	castle_view.visible = name == "castle"
	training_view.visible = name == "training"
	hunt_view.visible = name == "hunt"
	expedition_view.visible = name == "expedition"
	for id in nav_nodes.keys():
		var n: Dictionary = nav_nodes[id]
		var on: bool = (id == "castle" and (name == "castle" or name == "hunt")) or (id == "training" and name == "training") or (id == "expedition" and name == "expedition")
		n["bar"].visible = on
		n["label"].add_theme_color_override("font_color", GOLD_HI if on else DIM)
		var ic = n["icon"]
		ic.color = GOLD_HI if on else DIM
		ic.queue_redraw()
		if on:
			n["bg"].color = Color(0.76, 0.63, 0.36, 0.06)
		elif n["hover"]:
			n["bg"].color = Color(1, 1, 1, 0.03)
		else:
			n["bg"].color = Color(0, 0, 0, 0)

# ---------------------------------------------------------------- 交互

func _on_room_input(event: InputEvent, id: String) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if id == "training":
			_show_view("training")
		elif id == "hunt":
			_show_view("hunt")
		elif id == "workshop":
			_notice("工坊还空着。等有铁再说。")
		elif id == "altar":
			_notice("祭坛落满灰。秘药还没影。")
		elif id == "barracks":
			_notice("兵营里只有三张空铺。")
		elif id == "gate":
			_show_view("expedition")
		else:
			_notice("空地长满荒草。营造还没开。")
		get_viewport().set_input_as_handled()

func _on_room_hover(id: String, entered: bool) -> void:
	var node: Dictionary = room_nodes.get(id, {})
	if node.is_empty():
		return
	node["hover"] = entered
	var empty := bool(node["empty"])
	var tile: PanelContainer = node["tile"]
	if entered:
		tile.add_theme_stylebox_override("panel", _panel(PANEL_EMPTY if empty else PANEL, GOLD_DIM, 1, 12, 10, 12, 10))
	else:
		tile.add_theme_stylebox_override("panel", _panel(PANEL_EMPTY if empty else PANEL, LINE, 1, 12, 10, 12, 10))

func _on_nav_input(event: InputEvent, id: String) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		match id:
			"castle":
				_show_view("castle")
			"training":
				_show_view("training")
			"expedition":
				_show_view("expedition")
			"heroes":
				_notice("还没有值得记下名字的人。")
			_:
				_notice("书页还是空的。")
		get_viewport().set_input_as_handled()

func _on_nav_hover(id: String, entered: bool) -> void:
	var n: Dictionary = nav_nodes.get(id, {})
	if n.is_empty():
		return
	n["hover"] = entered
	var on := (id == "castle" and (view == "castle" or view == "hunt")) or (id == "training" and view == "training") or (id == "expedition" and view == "expedition")
	if on:
		return
	n["bg"].color = Color(1, 1, 1, 0.03) if entered else Color(0, 0, 0, 0)

func _on_row_input(event: InputEvent, id: String) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var s := game.find(id)
		if s.is_empty() or not s["unlocked"]:
			return
		game.focus = id
		game.train(id)
		flash[id] = 0.12
		get_viewport().set_input_as_handled()

func _on_row_hover(id: String, entered: bool) -> void:
	var r: Dictionary = rows.get(id, {})
	if not r.is_empty():
		r["hover"] = entered

func _notice(text: String) -> void:
	notice_text = text
	notice_time = 3.0

func _inject_click(pos: Vector2) -> void:
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.position = pos
	Input.parse_input_event(down)
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = pos
	Input.parse_input_event(up)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		game.save_game()
